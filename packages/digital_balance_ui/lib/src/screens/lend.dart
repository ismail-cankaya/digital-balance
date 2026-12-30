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
import 'person_page.dart';

// Bilgisayarı denetlenen birine vermek: ortak hesap, "Benim sürem sayılmasın" ve kişinin profili
// tek seçimle kurulur. Motorun kuralları değişmez.

/// [from] hesabının kurallarının aynısı profile yazılır: profile bağlanan hesabın kendi kuralları
/// uygulanmaz. Profilde kilit ve uyku yoktur, yerlerine ekran kararır.
Future<void> copyBalanceRules(
  BalanceApi api,
  BalanceAccount from,
  String to,
) async {
  BalanceAction action(BalanceAction a) =>
      balanceSharedActions.contains(a) ? a : BalanceAction.dim;
  for (final r in from.rules) {
    await api.save(
      to,
      app: r.app?.id,
      minutes: r.minutes,
      action: action(r.action),
      offDays: from.now == null ? null : r.offDays,
      dayMinutes: r.dayMinutes.isEmpty ? null : r.dayMinutes,
    );
  }
  if (from.hours case final h?) {
    await api.hours(to, h.windows, action(h.action));
  }
  for (final x in from.exempt) {
    await api.exempt(to, x.id, true);
  }
  if (from.homework case final h? when h.windows.isNotEmpty) {
    await api.homework(to, h.windows);
  }
  if (from.breaks case final b? when !b.isOff) await api.breaks(to, b);
  if (from.gate case final g?) {
    for (final x in g.apps) {
      await api.gateApp(to, x.app.id, x.rule);
    }
    if (g.mode != BalanceGateMode.open) await api.gate(to, g.mode);
  }
  for (final t in from.tasks ?? const <BalanceTask>[]) {
    await api.taskSave(
      to,
      BalanceTask(name: t.name, minutes: t.minutes, daily: t.daily, app: t.app),
    );
  }
}

/// Windows hesabını kişiye bağlar. Kişinin kuralı yoksa hesabınkiler taşınır; kuralları görünmeyen
/// hesap bağlanmaz, sınırları sessizce kalkardı.
Future<BalanceList> linkAccount(BalanceApi api, String sid, String kid) async {
  final list = await api.get();
  final from = list.firstWhere((a) => a.sid == sid);
  final to = list.firstWhere((a) => a.sid == kid);
  if (from.private) throw const BalanceClosedError();
  if (!to.limited && !from.shared && !from.hasProfile) {
    await copyBalanceRules(api, from, kid);
  }
  return api.profile(sid, kid);
}

/// Kişi ekler, [account] verilirse onun Windows hesabını bağlar. Yarıda kalıp yinelenirse açılmış
/// profil ([made]) yeniden kullanılır.
Future<BalanceList> addPerson(
  BalanceApi api, {
  required String name,
  String age = '',
  String? account,
  String? made,
  void Function(String sid)? onMade,
}) async {
  var list = await api.get();
  var kid = made;
  if (kid == null) {
    final before = {for (final x in list) x.sid};
    list = await api.kid(null, name, age);
    kid = list.firstWhere((x) => x.kid && !before.contains(x.sid)).sid;
    onMade?.call(kid);
  }
  return account == null ? list : linkAccount(api, account, kid);
}

/// Ekrandaki [sid] hesabını [kid] kullanmaya başlar. [setup]: hesap ilk kez veriliyor.
Future<BalanceList> lendAccount(
  BalanceApi api,
  String sid,
  String kid, {
  required bool setup,
}) async {
  if (setup) await api.childOnly(sid, true);
  return api.child(sid, true, kid: kid);
}

/// "Bu bilgisayarı kime veriyorsun?": kişiler adıyla listelenir; biri kullanırken geri alınır.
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

  /// Kendi hesabıyla sınırlanan kişi; seçilince profili açılır.
  List<BalanceAccount> get _accounts => [
    for (final x in widget.list)
      if (x.sid != _a.sid && x.limited && !x.admin && canLink(x)) x,
  ];

  Future<void> _give(BalanceAccount who) async {
    final l10n = balanceL10n(context);
    final setup = !lendReady(_a);
    if (setup && _a.limited) {
      // Hesabın kendi sınırı artık işlemez; sessizce kalkmasın.
      final ok = await confirmDialog(
        context,
        title: l10n.lendOwnLimit(_a.shortName),
        body: l10n.lendOwnLimitBody(who.shortName),
        confirmLabel: l10n.lendConfirm,
        cancelLabel: l10n.back,
      );
      if (!ok || !mounted) return;
    }
    // Parola yalnız ilk seferde, burada sorulur; Yönetici Modu'nu da açar.
    if (!_a.shared &&
        !await showShareDialog(
          context,
          host: host,
          account: _a,
          parent: widget.list.parent!,
          admin: _a.canAdmin
              ? _a.shortName
              : widget.list.where((x) => x.canAdmin).firstOrNull?.shortName ??
                    '',
        )) {
      return;
    }
    if (!mounted) return;
    String? made;
    await change(person: who.shortName, done: l10n.lendOn, (api) async {
      if (!who.kid) {
        await addPerson(
          api,
          name: who.shortName,
          account: who.sid,
          made: made,
          onMade: (sid) => made = sid,
        );
      }
      return lendAccount(api, _a.sid, who.kid ? who.sid : made!, setup: setup);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final kids = widget.list.kids ?? const <BalanceAccount>[];
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    if (_a.child == BalanceChild.on && _a.shared) {
      final who = kids.where((k) => k.sid == _a.profile).firstOrNull;
      return Card(
        margin: const EdgeInsets.only(bottom: 20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                who == null ? l10n.lendUsing : l10n.lendUsingBy(who.shortName),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(l10n.lendUsingHint, style: muted),
              const SizedBox(height: 12),
              SoftButton(
                icon: Icons.lock_open,
                label: l10n.lendBack,
                onPressed: busy
                    ? null
                    : () => change(
                        (api) => api.child(_a.sid, false),
                        done: l10n.lendOff,
                      ),
              ),
            ],
          ),
        ),
      );
    }
    return SettingsGroup(
      title: l10n.lendWho,
      children: [
        for (final k in kids)
          NavRow(
            icon: Icons.person_outline,
            title: k.shortName,
            subtitle: k.private ? null : personState(l10n, widget.list, k),
            onTap: busy ? null : () => _give(k),
          ),
        for (final x in _accounts)
          NavRow(
            icon: Icons.person_outline,
            title: x.shortName,
            subtitle: l10n.lendAccountHint,
            onTap: busy ? null : () => _give(x),
          ),
        if (kids.isEmpty && _accounts.isEmpty) KidAddRow(host: host),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Text(
            lendReady(_a) ? l10n.lendHint : l10n.lendFirstHint,
            style: muted,
          ),
        ),
      ],
    );
  }
}
