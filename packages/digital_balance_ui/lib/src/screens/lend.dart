import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../widgets.dart';
import 'frame.dart';
import 'kids.dart';
import 'parent_password.dart';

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

/// Kurulu hesapta büyük düğme: verdim, geri aldım.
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

  Future<void> _give() async {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final kids = widget.list.kids ?? const <BalanceAccount>[];
    // Bağlı kişi varsa sorulmaz; yoksa kimin aldığı seçilir.
    String? kid;
    if (!a.hasProfile && kids.isNotEmpty) {
      kid = kids.length == 1
          ? kids.single.sid
          : await showKidPicker(context, kids, title: l10n.balanceKidWho);
      if (kid == null || !mounted) return;
    }
    await change((api) => api.child(a.sid, true, kid: kid), done: l10n.lendOn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final kid = widget.list
        .where((k) => k.sid == a.profile)
        .firstOrNull
        ?.shortName;
    final on = a.child == BalanceChild.on;
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (on)
              SoftButton(
                icon: Icons.lock_open,
                label: l10n.lendBack,
                onPressed: busy
                    ? null
                    : () => change(
                        (api) => api.child(a.sid, false),
                        done: l10n.lendOff,
                      ),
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
            const SizedBox(height: 10),
            Text(switch ((on, kid)) {
              (true, final k?) => l10n.lendOnKid(k),
              (true, null) => l10n.lendOnHint,
              (false, final k?) => l10n.lendOffKid(k),
              (false, null) => l10n.lendOffHint,
            }, style: muted),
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
