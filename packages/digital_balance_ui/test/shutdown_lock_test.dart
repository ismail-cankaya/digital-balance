import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:digital_balance_ui/src/screens/general_page.dart';
import 'package:digital_balance_ui/src/screens/protection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Ayarı saklayan bilgisayar.
class _Link implements BalanceLink {
  bool? lock = false;
  bool parentSet = true;
  final sent = <Map<String, Object?>>[];
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<Object?> request(
    String method,
    Map<String, Object?> params,
    Duration timeout,
  ) async {
    if (method == 'balance.shutdownLock') {
      sent.add(params);
      if (params['password'] != 'gizli') throw 'yanlış';
      lock = params['on'] as bool;
    }
    return {
      'accounts': <Object?>[],
      'parent': {'set': parentSet, 'resetRemote': false},
      'shutdownLock': ?lock,
    };
  }
}

class _Host extends BalanceHost {
  const _Host(this.link);
  final _Link link;
  @override
  bool get local => false;
  @override
  Future<BalanceApi?> api(Ref ref) async => BalanceClient(link);
  @override
  Future<T> admin<T>(BuildContext context, Future<T> Function() op) => op();
  @override
  Future<bool> openAdmin(BuildContext context) async => true;
  @override
  Future<void> beginAdmin(
    BuildContext context, {
    required String password,
    String? account,
  }) async {}
  @override
  String errorText(String language, Object error) => '$error';
  @override
  String proofErrorText(String language, Object error) => '$error';
  @override
  String? reasonOf(Object error) => null;
  @override
  bool unsupported(Object error) => false;
}

void main() {
  for (final (on, seen) in [
    (true, 'Engellenemeyenler'),
    (false, 'Kapatmak şifre istemiyor'),
    (null, null),
  ]) {
    testWidgets('koruma sayfası: $on', (t) async {
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('tr'),
            localizationsDelegates: BalanceLocalizations.localizationsDelegates,
            supportedLocales: BalanceLocalizations.supportedLocales,
            home: ProtectionPage(
              host: _Host(_Link()),
              doors: const [],
              shutdownLock: on,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.text('Ekran kararmışken kapatma'),
        seen == null ? findsNothing : findsOneWidget,
      );
      if (seen != null) expect(find.text(seen), findsOneWidget);
    });
  }

  Future<void> open(WidgetTester t, _Link link) async {
    final host = _Host(link);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: BalanceLocalizations.localizationsDelegates,
          supportedLocales: BalanceLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (_, ref, _) =>
                  switch (ref.watch(balanceProvider(host)).value) {
                    final list? => BalanceGeneral(host: host, list: list),
                    null => const SizedBox.shrink(),
                  },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Ebeveyn parolası'));
    await t.pumpAndSettle();
  }

  Future<void> type(WidgetTester t, String button, String password) async {
    await t.enterText(find.byKey(const Key('secretProof')), password);
    await t.tap(find.widgetWithText(FilledButton, button));
    await t.pumpAndSettle();
  }

  final row = find.text('Kapatmadan önce şifre sor');

  testWidgets('açmak ve kapatmak şifre ister', (t) async {
    final link = _Link();
    await open(t, link);
    await t.tap(row);
    await t.pumpAndSettle();
    expect(link.sent, isEmpty);
    await type(t, 'Aç', 'bilmiyorum');
    expect(find.text('yanlış'), findsOneWidget);
    expect(link.lock, isFalse);
    await type(t, 'Aç', 'gizli');
    expect(link.sent.last, {'on': true, 'password': 'gizli'});
    await t.tap(row);
    await t.pumpAndSettle();
    await type(t, 'Kapat', 'gizli');
    expect(link.lock, isFalse);
  });

  testWidgets('ebeveyn parolası yokken Windows hesabı sorulur', (t) async {
    final link = _Link()..parentSet = false;
    await open(t, link);
    await t.tap(row);
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('secretAccount')), 'anne');
    await type(t, 'Aç', 'gizli');
    expect(link.sent.single, {
      'on': true,
      'account': 'anne',
      'password': 'gizli',
    });
  });

  testWidgets('eski motorda ayar görünmez', (t) async {
    await open(t, _Link()..lock = null);
    expect(row, findsNothing);
  });
}
