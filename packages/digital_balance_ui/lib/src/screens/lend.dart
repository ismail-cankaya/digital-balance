import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../widgets.dart';
import 'frame.dart';
import 'general_page.dart';
import 'kids.dart';
import 'parent_password.dart';
import 'person_page.dart';

// Hesabı başkasına vermek: ortak hesap, "Benim sürem sayılmasın", kişi ve "Şimdi çocuk kullanıyor"
// tek ayar ve tek düğme olarak görünür. Motorun kuralları değişmez.

/// Ortak [sid] hesabını [who] ile paylaşır: bir kişi, kendi Windows hesabı ya da null ise [add].
/// Kendi hesabı seçilirse sınırları ve süresiyle kişiye çevrilir, iki hesap ona bağlanır.
Future<BalanceList> lendAccount(
  BalanceApi api,
  String sid, {
  String? who,
  PersonAdd? add,
}) async {
  // Önce bu: sahibinin süresi kurulum sırasında da sayılmaz. Yetki de burada denetlenir.
  await api.childOnly(sid, true);
  final from = (await api.get()).where((x) => x.sid == who).firstOrNull;
  var kid = from == null || from.kid ? who : from.profile.nullIfEmpty;
  if (kid == null) {
    add ??= PersonAdd(name: from!.shortName, account: from.sid);
    await add(api);
    kid = add.sid!;
  }
  return api.profile(sid, kid);
}

/// [sid] hesabını [kid] ya da [add] ile eklenen kişi kullanmaya başlar. [setup]: hesap ilk kez
/// veriliyor.
Future<BalanceList> giveAccount(
  BalanceApi api,
  String sid, {
  String? kid,
  PersonAdd? add,
  required bool setup,
}) async {
  if (setup) await api.childOnly(sid, true);
  if (add != null) {
    await add(api);
    kid = add.sid;
  }
  return api.child(sid, true, kid: kid);
}

/// Bilgisayarı kimin kullandığı; kişi seçerek verilir, parolayla geri alınır.
class LendCard extends ConsumerStatefulWidget {
  const LendCard({
    super.key,
    required this.host,
    required this.account,
    required this.list,
  });
  final BalanceHost host;
  final BalanceAccount account;
  final BalanceList list;

  @override
  ConsumerState<LendCard> createState() => _LendCardState();
}

class _LendCardState extends ConsumerState<LendCard>
    with BalanceChanges<LendCard> {
  @override
  BalanceHost get host => widget.host;
  BalanceAccount get _a => widget.account;
  bool get _on => lendReady(_a) && _a.child == BalanceChild.on;

  /// Şu an kullanan kişi.
  BalanceAccount? get _user =>
      _on ? widget.list.where((k) => k.sid == _a.profile).firstOrNull : null;

  Future<void> _give() async {
    final l10n = balanceL10n(context);
    final kids = widget.list.kids;
    // Kişi yok: hesabın kendi sınırları işler. 5.6.4 öncesi bilgisayar kişi bilmez.
    if (kids == null || kids.isEmpty && lendReady(_a) && _a.limited) {
      await change((api) => api.child(_a.sid, true), done: l10n.lendOn);
      return;
    }
    // Sınırı olan hesaplar da listededir; seçilince önce kişiye çevrilir.
    final accounts = [
      for (final x in balanceFree(widget.list))
        if (x.limited && x.sid != _a.sid) x,
    ];
    final who = await showBalanceSheet<String>(
      context,
      title: l10n.lendTo,
      subtitle: l10n.lendToHint,
      children: [
        for (final p in [
          ...kids.where((k) => k.sid != _user?.sid),
          ...accounts,
        ])
          Builder(
            builder: (context) => NavRow(
              icon: Icons.person_outline,
              title: p.shortName,
              subtitle: p.private ? null : personState(l10n, widget.list, p),
              onTap: () => Navigator.of(context).pop(p.sid),
            ),
          ),
        Builder(
          builder: (context) => NavRow(
            icon: Icons.person_add_alt,
            title: l10n.lendNew,
            onTap: () => Navigator.of(context).pop(pickNew),
          ),
        ),
      ],
    );
    if (who == null || !mounted) return;
    final account = accounts.where((x) => x.sid == who).firstOrNull;
    PersonAdd? add;
    if (who == pickNew || account != null) {
      add = await showPersonDialog(
        context,
        list: widget.list,
        account: account,
        without: _a.sid,
      );
      if (add == null || !mounted) return;
    }
    // Yalnız ilk seferde: geri alırken sorulacak parola. Yönetici Modu'nu da açar.
    if (!_a.shared &&
        !await showShareDialog(
          context,
          host: host,
          account: _a,
          parent: widget.list.parent!,
          admin: parentAdmin(widget.list),
        )) {
      return;
    }
    if (!mounted) return;
    final setup = !lendReady(_a);
    await change(
      person:
          add?.name ??
          widget.list.where((k) => k.sid == who).firstOrNull?.shortName,
      done: l10n.lendOn,
      (api) => giveAccount(
        api,
        _a.sid,
        kid: add == null ? who : null,
        add: add,
        setup: setup,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final user = _user;
    final where = host.name(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (where.isNotEmpty) Text(where, style: muted),
            Text(switch ((_on, user)) {
              (false, _) => l10n.lendYou,
              (true, final u?) => l10n.lendUsing(u.shortName),
              (true, null) => l10n.lendUsingAny,
            }, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              !_on
                  ? lendReady(_a)
                        ? l10n.lendYouOff
                        : l10n.lendYouNew
                  : (user ?? _a).limited
                  ? personState(l10n, widget.list, user ?? _a)
                  : l10n.lendNoLimit,
              style: muted,
            ),
            const SizedBox(height: 14),
            if (_on)
              // Uzun yazı ve büyük harfte alt alta geçer.
              OverflowBar(
                spacing: 10,
                overflowSpacing: 8,
                overflowAlignment: OverflowBarAlignment.end,
                alignment: MainAxisAlignment.end,
                children: [
                  SoftButton(
                    label: l10n.lendOther,
                    onPressed: busy ? null : _give,
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.lock_open, size: 18),
                    label: Text(l10n.lendBack),
                    onPressed: busy
                        ? null
                        : () => change(
                            (api) => api.child(_a.sid, false),
                            done: l10n.lendOff,
                          ),
                  ),
                ],
              )
            else
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: busy ? null : _give,
                icon: const Icon(Icons.switch_account_outlined),
                label: Text(l10n.lendGive),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Bu hesabı başkası da kullanıyor" ayarı; açmak gerekenlerin hepsini kurar.
class LendSetting extends ConsumerStatefulWidget {
  const LendSetting({
    super.key,
    required this.host,
    required this.account,
    required this.list,
    required this.parent,
    required this.admin,
  });
  final BalanceHost host;
  final BalanceAccount account;
  final BalanceList list;
  final BalanceParent parent;

  /// Parola penceresine önceden yazılan Windows yöneticisi.
  final String admin;

  @override
  ConsumerState<LendSetting> createState() => _LendSettingState();
}

class _LendSettingState extends ConsumerState<LendSetting>
    with BalanceChanges<LendSetting> {
  @override
  BalanceHost get host => widget.host;
  BalanceAccount get _a => widget.account;

  /// Kişinin kendi hesabı olabilecekler: bağlı olan zaten kişisiyle listededir.
  List<BalanceAccount> get _others => [
    for (final x in balanceFree(widget.list))
      if (x.sid != _a.sid) x,
  ];

  Future<String?> _who() {
    final l10n = balanceL10n(context);
    Widget row(String value, IconData icon, String title, String? hint) =>
        Builder(
          builder: (context) => NavRow(
            icon: icon,
            title: title,
            subtitle: hint,
            onTap: () => Navigator.of(context).pop(value),
          ),
        );
    return showBalanceSheet<String>(
      context,
      title: l10n.lendWho,
      subtitle: l10n.lendWhoHint,
      children: [
        for (final k in widget.list.kids ?? const <BalanceAccount>[])
          row(k.sid, Icons.person_outline, k.shortName, null),
        for (final x in _others)
          row(x.sid, Icons.person_outline, x.shortName, l10n.lendOwnAccount),
        row('', Icons.person_add_alt, l10n.lendNew, l10n.lendNewHint),
      ],
    );
  }

  Future<void> _setup() async {
    final l10n = balanceL10n(context);
    final who = await _who();
    if (who == null || !mounted) return;
    PersonAdd? add;
    if (who.isEmpty) {
      add = await showPersonDialog(context, list: null);
      if (add == null || !mounted) return;
    }
    // Parola burada bir kez sorulur; Yönetici Modu'nu da açar.
    if (!_a.shared &&
        !await showShareDialog(
          context,
          host: host,
          account: _a,
          parent: widget.parent,
          admin: widget.admin,
        )) {
      return;
    }
    if (!mounted) return;
    await change(
      person: _a.shortName,
      done: l10n.lendDone,
      (api) =>
          lendAccount(api, _a.sid, who: who.isEmpty ? null : who, add: add),
    );
  }

  Future<void> _stop() async {
    final l10n = balanceL10n(context);
    final ok = await confirmDialog(
      context,
      title: l10n.lendStop,
      body: l10n.lendStopBody,
      confirmLabel: l10n.lendStopConfirm,
      cancelLabel: l10n.back,
    );
    if (!ok || !mounted) return;
    await change(person: _a.shortName, (api) async {
      if (_a.hasProfile) await api.profile(_a.sid, '');
      return api.share(_a.sid, false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final on = lendReady(_a);
    final kid = widget.list.where((k) => k.sid == _a.profile).firstOrNull;
    final linked = [
      for (final x in widget.list)
        if (kid != null && x.profile == kid.sid) x.shortName,
    ];
    return SettingsGroup(
      children: [
        SwitchRow(
          title: l10n.lendTitle,
          subtitle: !on
              ? l10n.lendHint
              : linked.length > 1
              ? l10n.lendTotal(kid!.shortName, linked.join(', '))
              : l10n.lendAlone,
          value: on,
          onChanged: busy ? null : (v) => v ? _setup() : _stop(),
        ),
      ],
    );
  }
}

extension on String? {
  String? get nullIfEmpty => (this ?? '').isEmpty ? null : this;
}
