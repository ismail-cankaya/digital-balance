import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:digital_balance_ui/src/wheel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Control implements ChildModeControl {
  int minutes = 0;
  bool remote = false, limited = false;
  String password = '';
  @override
  Future<ChildModeSettings> get() async => ChildModeSettings(
    apps: const {'a'},
    minutes: minutes,
    biometric: false,
    password: true,
    finger: false,
    access: true,
    remote: remote,
    limited: limited,
  );
  @override
  Future<void> set({
    required Set<String> apps,
    required int minutes,
    required bool biometric,
  }) async => this.minutes = minutes;
  @override
  Future<String?> setPassword(String p, {String? old}) async {
    if (limited && old != '1234') return 'wrong';
    password = p;
    return null;
  }

  @override
  Future<String?> setRemote(bool on, {String? password}) async {
    if (limited && password != '1234') return 'wrong';
    remote = on;
    return null;
  }

  @override
  Future<String?> start() async => null;
}

class _Phone extends ChildModePhone {
  _Phone(this.control);
  @override
  final _Control control;
  @override
  Stream<void> get permissionsChanged => const Stream.empty();
  @override
  Future<List<ChildModeApp>> apps() async => const [];
  @override
  Future<void> openAccess() async {}
  @override
  Widget page(
    BuildContext context, {
    required String title,
    required Widget child,
  }) => Scaffold(body: child);
  @override
  String errorText(String language, Object error) => '$error';
}

void main() {
  testWidgets('çocuk modunun süresi silindirle seçilir, en çok 12 saat', (
    t,
  ) async {
    final control = _Control();
    await t.pumpWidget(
      ProviderScope(
        overrides: [childModePhoneProvider.overrideWithValue(_Phone(control))],
        child: const MaterialApp(home: ChildModePage()),
      ),
    );
    await t.pumpAndSettle();
    final l10n = balanceL10nOf('en');
    expect(find.text(l10n.phoneChildNoLimit), findsOne);

    await t.tap(find.text(l10n.phoneChildTime));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.end);
    await t.pumpAndSettle();
    expect(
      [for (final w in t.widgetList<Wheel>(find.byType(Wheel))) w.value],
      [12, 0],
    );
    await t.tap(find.text(l10n.filesOk));
    await t.pumpAndSettle();
    expect(control.minutes, 12 * 60);

    await t.tap(find.text(l10n.phoneChildTime));
    await t.pumpAndSettle();
    await t.tap(find.text(l10n.phoneChildNoLimit));
    await t.pumpAndSettle();
    expect(control.minutes, 0);
  });

  testWidgets('konmuş süre parolasız kapatılamaz, parola da değişmez', (
    t,
  ) async {
    t.view.physicalSize = const Size(1200, 3000);
    addTearDown(t.view.reset);
    final control = _Control();
    await t.pumpWidget(
      ProviderScope(
        overrides: [childModePhoneProvider.overrideWithValue(_Phone(control))],
        child: const MaterialApp(home: ChildModePage()),
      ),
    );
    await t.pumpAndSettle();
    final l10n = balanceL10nOf('en');
    await t.tap(find.text(l10n.phoneLimitRemote));
    await t.pumpAndSettle();
    expect(control.remote, isTrue);

    control.limited = true;
    ProviderScope.containerOf(t.element(find.byType(ChildModePage)))
        .invalidate(childModeProvider);
    await t.pumpAndSettle();
    for (final (typed, on) in [('9999', true), ('1234', false)]) {
      await t.tap(find.text(l10n.phoneLimitRemote));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), typed);
      await t.tap(find.text(l10n.filesOk));
      await t.pumpAndSettle();
      expect(control.remote, on);
      expect(find.text(l10n.phoneChildWrong), on ? findsOne : findsNothing);
      ScaffoldMessenger.of(t.element(find.byType(ListView)))
          .removeCurrentSnackBar();
      await t.pumpAndSettle();
    }

    await t.tap(find.text(l10n.phoneChildPassword));
    await t.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    for (final (i, v) in ['1111', '5678', '5678'].indexed) {
      await t.enterText(fields.at(i), v);
    }
    await t.tap(find.text(l10n.balanceSave));
    await t.pumpAndSettle();
    expect(find.text(l10n.phoneChildWrong), findsOne);
    await t.enterText(fields.first, '1234');
    await t.tap(find.text(l10n.balanceSave));
    await t.pumpAndSettle();
    expect(control.password, '5678');
  });
}
