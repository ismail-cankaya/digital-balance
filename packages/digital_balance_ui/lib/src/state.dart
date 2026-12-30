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

/// Hesap denetlenen birine verilebilir. Bir kişinin kendi hesabı verilmez, süresi zaten onundur.
bool canLend(BalanceList list, BalanceAccount a) =>
    !a.kid &&
    !a.private &&
    (lendReady(a) ||
        list.parent != null &&
            list.kids != null &&
            !a.hasProfile &&
            (a.admin || a.shared));

/// Denetlenen kişiye bağlanabilecek Windows hesabı.
bool canLink(BalanceAccount a) =>
    !a.kid && !a.hasProfile && !a.shared && !a.private;

/// Ekrandaki verilebilir hesap; yoksa null.
BalanceAccount? balanceLendable(BalanceList? list) =>
    switch (list?.where((a) => a.current && !a.kid).firstOrNull) {
      final a? when canLend(list!, a) => a,
      _ => null,
    };

/// Tepsi menüsündeki "Bu bilgisayarı ver": [people] verilebilecek kişiler, [using] şu an kullanan
/// (adı bilinmiyorsa boş). [opens]: seçince sayfa açılır; geri almak ve ilk kurulum parola ister.
typedef BalanceTrayLend = ({
  List<({String sid, String name})> people,
  String? using,
  bool opens,
});

/// Verilecek kimse yoksa null.
BalanceTrayLend? balanceTrayLend(BalanceList? list) {
  final a = balanceLendable(list);
  if (a == null) return null;
  final kids = list!.kids ?? const <BalanceAccount>[];
  if (a.child == BalanceChild.on && a.shared) {
    final who = kids.where((k) => k.sid == a.profile).firstOrNull;
    return (people: const [], using: who?.shortName ?? '', opens: true);
  }
  if (kids.isEmpty) return null;
  return (
    people: [for (final k in kids) (sid: k.sid, name: k.shortName)],
    using: null,
    opens: !lendReady(a),
  );
}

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
    !(r.isHours && r.until == null);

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
