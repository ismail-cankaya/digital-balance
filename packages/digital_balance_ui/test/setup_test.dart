import 'dart:async';

import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Yalnız `balance.get` yanıtını veren bağlantı.
class _Link implements BalanceLink {
  Object? engine = {'state': 'absent', 'limits': true};
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<Object?> request(
    String method,
    Map<String, Object?> params,
    Duration timeout,
  ) async => {
    'accounts': <Object?>[],
    'parent': {'set': true, 'resetRemote': false},
    'engine': ?engine,
  };
}

class _Host extends BalanceHost {
  const _Host(this.link);
  final _Link link;
  @override
  bool get local => true;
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
  String? reasonOf(Object error) => null;
  @override
  bool unsupported(Object error) => false;
}

class _Installer implements BalanceInstaller {
  _Installer(this.link);
  final _Link link;
  BalanceSetup? now = const BalanceSetup(wanted: '1.0.0');
  var result = BalanceSetupResult.done;
  var removes = true;
  var installs = 0;
  Completer<void>? wait;

  @override
  Future<BalanceSetup?> state() async => now;
  @override
  Future<BalanceSetupResult> install() async {
    installs++;
    await wait?.future;
    if (result == BalanceSetupResult.done) {
      now = const BalanceSetup(wanted: '1.0.0', installed: '1.0.0');
      link.engine = null;
    }
    return result;
  }

  @override
  Future<bool> uninstall() async {
    if (!removes) return false;
    now = const BalanceSetup(wanted: '1.0.0');
    link.engine = {'state': 'absent', 'limits': false};
    return true;
  }
}

void main() {
  Future<void> pump(WidgetTester t, _Link link, _Installer installer) async {
    t.view.physicalSize = const Size(1000, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: BalanceView(host: _Host(link), installer: installer),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> close(WidgetTester t) => t.pumpWidget(const SizedBox());

  testWidgets('eski sınırlar beklerken kurulur; vazgeçilince söylenir', (
    t,
  ) async {
    final l10n = balanceL10nOf('en');
    final link = _Link();
    final installer = _Installer(link)..result = BalanceSetupResult.cancelled;
    await pump(t, link, installer);
    expect(find.text(l10n.setupAbsent), findsOneWidget);
    expect(find.text(l10n.setupWaiting), findsOneWidget);
    expect(find.byType(ParentPasswordGroup), findsOneWidget);

    await t.tap(find.text(l10n.setupInstall));
    await t.pumpAndSettle();
    expect(find.text(l10n.setupInstallTitle), findsOneWidget);
    await t.tap(find.text(l10n.cancel));
    await t.pumpAndSettle();
    expect(installer.installs, 0);

    Future<void> install(String label) async {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
      await t.tap(find.text(l10n.setupInstall).last);
      await t.pump();
    }

    await install(l10n.setupInstall);
    await t.pumpAndSettle();
    expect(find.text(l10n.setupCancelled), findsOneWidget);

    // Kurulurken yüzde görünür, bitince kart gider ve kaldırma satırı gelir.
    installer
      ..result = BalanceSetupResult.done
      ..wait = Completer<void>()
      ..now = const BalanceSetup(wanted: '1.0.0', running: true, percent: 40);
    await install(l10n.retry);
    await t.pump(BalanceSetupGroup.poll);
    await t.pump();
    expect(find.text(l10n.setupDownloading(40)), findsOneWidget);
    installer.wait!.complete();
    await t.pumpAndSettle();
    expect(find.text(l10n.setupAbsent), findsNothing);
    await t.tap(find.text(l10n.generalTitle));
    await t.pumpAndSettle();
    expect(find.text(l10n.setupRemove), findsOneWidget);
    await close(t);
  });

  testWidgets('kaldırılır; yapılamazsa söylenir', (t) async {
    final l10n = balanceL10nOf('en');
    final link = _Link()..engine = null;
    final installer = _Installer(link)
      ..now = const BalanceSetup(wanted: '1.0.0', installed: '1.0.0')
      ..removes = false;
    await pump(t, link, installer);
    await t.tap(find.text(l10n.generalTitle));
    await t.pumpAndSettle();
    Future<void> remove() async {
      // Ebeveyn parolasının da "Kaldır" düğmesi var; bu satır en alttadır.
      await t.tap(find.text(l10n.setupRemoveYes).last);
      await t.pumpAndSettle();
      expect(find.text(l10n.setupRemoveBody), findsOneWidget);
      await t.tap(find.text(l10n.setupRemoveYes).last);
      await t.pumpAndSettle();
    }

    await remove();
    expect(find.text(l10n.setupRemoveFailed), findsOneWidget);
    expect(find.text(l10n.setupRemove), findsOneWidget);
    installer.removes = true;
    await remove();
    expect(find.text(l10n.setupAbsent), findsOneWidget);
    expect(find.text(l10n.setupAbsentHint), findsOneWidget);
    await close(t);
  });

  testWidgets('çalışmayan ve uyuşmayan motor söylenir', (t) async {
    final l10n = balanceL10nOf('en');
    for (final (state, text) in [
      ('stopped', l10n.setupStopped),
      ('update', l10n.setupMismatch),
    ]) {
      final link = _Link()..engine = {'state': state};
      final installer = _Installer(link)
        ..now = const BalanceSetup(wanted: '1.0.1', installed: '1.0.0');
      await pump(t, link, installer);
      expect(find.text(text), findsOneWidget);
      expect(find.text(l10n.setupNewVersion('1.0.1')), findsOneWidget);
      await close(t);
    }
  });

  test('sürüm karşılaştırması', () {
    bool old(String? have, String want) =>
        BalanceSetup(wanted: want, installed: have).outdated;
    expect(old(null, '1.0.0'), isFalse);
    expect(old('1.0.0', '1.0.0'), isFalse);
    expect(old('1.9.0', '1.10.0'), isTrue);
    expect(old('2.0.0', '1.10.0'), isFalse);
  });
}
