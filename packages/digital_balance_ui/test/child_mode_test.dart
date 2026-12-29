import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:digital_balance_ui/src/wheel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Control implements ChildModeControl {
  int minutes = 0;
  @override
  Future<ChildModeSettings> get() async => ChildModeSettings(
    apps: const {'a'},
    minutes: minutes,
    biometric: false,
    password: true,
    finger: false,
    access: true,
  );
  @override
  Future<void> set({
    required Set<String> apps,
    required int minutes,
    required bool biometric,
  }) async => this.minutes = minutes;
  @override
  Future<void> setPassword(String p) async {}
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
}
