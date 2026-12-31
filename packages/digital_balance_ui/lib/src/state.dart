import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'host.dart';
import 'l10n.dart';
import 'model.dart';
import 'text.dart';

/// Bilgisayarın yapabildiği eylemler; 5.2 öncesi yalnız uyarır ve kilitler.
List<BalanceAction> balanceActions(WidgetRef ref, BalanceHost host) =>
    host.canDim(ref)
    ? BalanceAction.values
    : const [BalanceAction.warn, BalanceAction.lock];

/// Ortak hesapta kilit ve uyku yoktur: ekranı ebeveynin parolası açar.
const balanceSharedActions = [BalanceAction.warn, BalanceAction.dim];

/// Bir bilgisayarın süre sayacı; null: desteklenmiyor.
class BalanceNotifier extends AsyncNotifier<BalanceList?> {
  BalanceNotifier(this.host);
  final BalanceHost host;

  /// Kullanılan süre bu sıklıkta tazelenir; değişiklikler olayla hemen gelir.
  static const refreshEvery = Duration(seconds: 30);

  BalanceApi? _source;
  int _changes = 0;

  @override
  Future<BalanceList?> build() async {
    _source = null;
    final api = await host.api(ref);
    if (api == null || !ref.mounted) return null;
    _source = api;
    final sub = api.changes.listen(
      (_) => unawaited(_refresh(api)),
      onError: (Object _) {},
    );
    // Yönetici Modu açılınca öteki hesapların kullanımı da gelir, kapanınca kalkar.
    host.listenAdmin(ref, () => unawaited(_refresh(api)));
    final timer = Timer.periodic(refreshEvery, (_) => unawaited(_refresh(api)));
    ref.onDispose(() {
      sub.cancel();
      timer.cancel();
    });
    try {
      return await api.get();
    } catch (e) {
      // 5.0 öncesi servis ya da sayaç açılamadı.
      if (host.unsupported(e)) return null;
      rethrow;
    }
  }

  Future<void> _refresh(BalanceApi api) async {
    final at = ++_changes;
    try {
      final next = await api.get();
      if (ref.mounted && identical(api, _source) && at == _changes) {
        state = AsyncData(next);
      }
    } catch (_) {} // sonraki tazelemede yeniden denenir
  }

  Future<BalanceAppList> apps() async {
    final api = _source;
    if (api == null) throw const BalanceClosedError();
    return api.apps();
  }

  Future<BalanceWeek> week(String sid, int back) async {
    final api = _source;
    if (api == null) throw const BalanceClosedError();
    return api.week(sid, back);
  }

  /// Bilgisayarın öbür bilgisayara tanıtılacak hâli.
  Future<BalancePc> computer() async {
    final api = _source;
    if (api == null) throw const BalanceClosedError();
    return api.linkInfo();
  }

  Future<void> change(Future<BalanceList> Function(BalanceApi api) f) async {
    final api = _source;
    if (api == null) throw const BalanceClosedError();
    final next = await f(api);
    _changes++; // süren tazeleme eski olabilir
    if (ref.mounted && identical(api, _source)) state = AsyncData(next);
  }
}

final balanceProvider = AsyncNotifierProvider.autoDispose
    .family<BalanceNotifier, BalanceList?, BalanceHost>(
      BalanceNotifier.new,
      retry: (_, _) => null,
    );

/// Süresi işleyen hesap: ekrandaki çocuk profili, yoksa Windows hesabı.
BalanceAccount? balanceOnScreen(List<BalanceAccount>? accounts) =>
    accounts?.where((a) => a.current && a.kid).firstOrNull ??
    accounts?.where((a) => a.current).firstOrNull;

/// Hesap verilip geri alınacak biçimde kurulmuş.
bool lendReady(BalanceAccount a) =>
    a.shared && (a.child == BalanceChild.off || a.child == BalanceChild.on);

/// Hesap başkasına verilebilir: kurulu ya da ilk verişte kurulabilir. Denetlenen birinin kendi hesabı
/// verilmez.
bool canLend(BalanceList list, BalanceAccount a) =>
    !a.kid &&
    list.parent != null &&
    list.kids != null &&
    (lendReady(a) ||
        (a.admin || a.shared) && !a.private && !a.limited && !a.hasProfile);

/// Bilgisayarda açık olan ve verilebilen hesap.
BalanceAccount? balanceLender(BalanceList list) =>
    list.where((a) => a.current && canLend(list, a)).firstOrNull;

/// Kişiye bağlanınca hesabın kendi sınırları ve süresi de kişiye geçer. Sahibinin başkasına verdiği
/// ortak hesapta geçmez: oradaki süre ve sınırlar sahibinindir.
bool balanceMoves(BalanceAccount a) =>
    !a.shared || a.limited && a.child == BalanceChild.always;

/// Kişinin kendi hesabı olarak bağlanabilecek Windows hesapları. Yetki verebilecek başka yönetici
/// kalmıyorsa hesap önce ortak yapılmalıdır, burada seçilmez.
List<BalanceAccount> balanceFree(BalanceList list) => [
  for (final a in list)
    if (!a.kid &&
        !a.hasProfile &&
        !a.private &&
        !a.shared &&
        (!a.limited || list.canAdopt) &&
        list.any((x) => x.sid != a.sid && x.canAdmin))
      a,
];

/// Denetlenenler (kişiler ve sınırı olan hesaplar) ile öteki Windows hesapları.
({List<BalanceAccount> people, List<BalanceAccount> accounts}) balanceGroups(
  List<BalanceAccount> shown,
) {
  bool watched(BalanceAccount a) =>
      a.kid || a.limited && !a.hasProfile && !lendReady(a);
  return (
    people: [
      ...shown.where((a) => a.kid),
      ...shown.where((a) => !a.kid && watched(a)),
    ],
    accounts: [...shown.where((a) => !watched(a))],
  );
}

/// [account]'u [kid] kişisine bağlar.
Future<BalanceList> linkAccount(
  BalanceApi api,
  BalanceList list,
  BalanceAccount account,
  String kid,
) => list.canAdopt && balanceMoves(account)
    ? api.adopt(account.sid, kid: kid)
    : api.profile(account.sid, kid);

/// Kişi ekler; [account] onun Windows hesabı, [school] ve [free] okul günü ile hafta sonunun
/// süresidir (dakika). Hesabın kendi sınırı varsa o geçer, süre yazılmaz. Yarıda kalıp yinelenirse
/// açılmış kişi yeniden kullanılır.
class PersonAdd {
  PersonAdd({
    required this.name,
    this.age = '',
    this.account,
    this.school,
    this.free,
  });
  final String name, age;
  final String? account;
  final int? school, free;
  String? _made;

  Future<BalanceList> call(BalanceApi api) async {
    var list = await api.get();
    final from = list.where((a) => a.sid == account).firstOrNull;
    if (_made == null) {
      final before = {for (final a in list) a.sid};
      list = from != null && list.canAdopt && balanceMoves(from)
          ? await api.adopt(from.sid, name: name, age: age)
          : await api.kid(null, name, age);
      _made = list.firstWhere((a) => a.kid && !before.contains(a.sid)).sid;
    }
    final kid = _made!;
    BalanceAccount? now(String? sid) =>
        list.where((a) => a.sid == sid).firstOrNull;
    if (now(account) case final a? when !a.hasProfile) {
      list = await api.profile(a.sid, kid);
    }
    if (school case final m? when !(now(kid)?.limited ?? true)) {
      list = await api.save(
        kid,
        minutes: m,
        action: BalanceAction.dim,
        offDays: const [],
        dayMinutes: [for (var d = 1; d <= 7; d++) d < 6 ? m : free ?? m],
      );
    }
    return list;
  }

  /// Eklenen kişi.
  String? get sid => _made;
}

/// Ekrandaki hesapta "Şimdi çocuk kullanıyor" varsa hesap; yoksa null.
BalanceAccount? balanceTrayChild(List<BalanceAccount>? accounts) =>
    switch (accounts?.where((a) => a.current && !a.kid).firstOrNull) {
      final a? when a.child == BalanceChild.on || a.child == BalanceChild.off =>
        a,
      _ => null,
    };

/// Menüden dokununca sayfa açılır: geri almak parola ister.
bool balanceTrayOpens(List<BalanceAccount>? accounts) =>
    balanceTrayChild(accounts)?.child == BalanceChild.on;

/// Menüde "Birine ver" altında seçilecek kişiler.
List<BalanceAccount> balanceTrayPeople(List<BalanceAccount>? accounts) =>
    balanceTrayChild(accounts)?.child == BalanceChild.off
    ? [
        for (final a in accounts!)
          if (a.kid) a,
      ]
    : const [];

/// Bu bilgisayarda ekrandaki hesabın tepsi satırı; sınırı yoksa null.
String? balanceTrayLine(
  BalanceLocalizations l10n,
  List<BalanceAccount>? accounts,
) {
  switch (balanceOnScreen(accounts)?.now?.reason) {
    case BalanceReason.parent:
      return l10n.balanceNowParent;
    case BalanceReason.paused:
      return l10n.balanceNowPaused;
    case _:
  }
  final rule = balanceTrayRule(accounts);
  return rule == null
      ? null
      : balanceTrayText(l10n, rule, balanceOnScreen(accounts)!.day);
}

/// Bu kural için ek süre istenebilir: bugün uygulanıyor, istek beklemiyor.
bool balanceCanAsk(BalanceRule r) =>
    !r.skipped &&
    !r.off &&
    !r.exempt &&
    !r.asking &&
    !(r.isHours && r.until == null && !r.over);

/// Tepside gösterilen, menüden ek süre istenen sınır.
BalanceRule? balanceTrayRule(List<BalanceAccount>? accounts) {
  final account = balanceOnScreen(accounts);
  if (account?.now?.reason == BalanceReason.parent) return null; // işlemiyor
  // Bilgisayarda uygulanan kural; bildirmiyorsa (eski servis, istisna) bilgisayarın sınırı.
  final now = account?.allRules
      .where((r) => r.id == account.now?.rule)
      .firstOrNull;
  if (now != null) return now;
  final apps = [...?account?.appRules.where((r) => !r.skipped)]
    ..sort((a, b) => a.remaining.compareTo(b.remaining));
  return account?.limit ?? account?.hours ?? apps.firstOrNull;
}
