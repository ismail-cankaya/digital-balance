import 'package:digital_balance_ui/src/wheel.dart';
import 'package:digital_balance_ui/src/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  /// Düğmesi [open] ile pencere açan sayfa; pencere açık döner.
  Future<List<Object?>> show(
    WidgetTester t,
    Future<Object?> Function(BuildContext c) open, {
    Size size = const Size(800, 900),
    double scale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final results = <Object?>[];
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: const [Locale('tr'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () async => results.add(await open(c)),
              child: const Text('aç'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    return results;
  }

  Finder wheel(String label) =>
      find.byWidgetPredicate((w) => w is Wheel && w.label == label);
  int value(WidgetTester t, String label) =>
      t.widget<Wheel>(wheel(label)).value;
  Finder list(String label) =>
      find.descendant(of: wheel(label), matching: find.byType(Listener)).last;

  Future<void> keys(WidgetTester t, List<LogicalKeyboardKey> all) async {
    for (final k in all) {
      await t.sendKeyEvent(k);
      await t.pumpAndSettle();
    }
  }

  Future<List<Object?>> duration(
    WidgetTester t, {
    int minutes = 120,
    int max = 1440,
    String? none,
    Size size = const Size(800, 900),
    double scale = 1,
  }) => show(
    t,
    (c) =>
        pickDuration(c, title: 'Süre', minutes: minutes, max: max, none: none),
    size: size,
    scale: scale,
  );

  Future<void> ok(WidgetTester t) async {
    await t.tap(find.text('Tamam'));
    await t.pumpAndSettle();
  }

  testWidgets('parmakla kaydırılır', (t) async {
    final r = await duration(t);
    final extent = t
        .widget<ListWheelScrollView>(find.byType(ListWheelScrollView).first)
        .itemExtent;
    await t.timedDrag(
      wheel('Dakika'),
      Offset(0, -extent * 7 - 18),
      const Duration(seconds: 2),
    );
    await t.pumpAndSettle();
    final m = value(t, 'Dakika');
    expect(m, inInclusiveRange(5, 9));
    await ok(t);
    expect(r, [120 + m]);
  });

  testWidgets('fare tekerleğinin her tıkı bir değerdir', (t) async {
    final r = await duration(t);
    final p = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(t.getCenter(list('Saat')));
    await t.sendEventToBinding(p.scroll(const Offset(0, 100)));
    await t.sendEventToBinding(p.scroll(const Offset(0, 100)));
    await t.pumpAndSettle();
    expect(value(t, 'Saat'), 4);
    p.hover(t.getCenter(list('Dakika')));
    await t.sendEventToBinding(p.scroll(const Offset(0, -100)));
    await t.pumpAndSettle();
    expect(value(t, 'Dakika'), 59, reason: 'baştan sona döner');
    await ok(t);
    expect(r, [4 * 60 + 59]);
  });

  testWidgets('klavye: oklar, rakamlar ve Enter', (t) async {
    final r = await duration(t);
    await keys(t, [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown]);
    expect(value(t, 'Saat'), 4);
    await keys(t, [LogicalKeyboardKey.arrowUp]);
    expect(value(t, 'Saat'), 3);
    await keys(t, [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit7,
    ]);
    expect(value(t, 'Dakika'), 47);
    await keys(t, [LogicalKeyboardKey.enter]);
    expect(r, [3 * 60 + 47]);
  });

  testWidgets('ekran okuyucu değeri okur ve değiştirir', (t) async {
    final h = t.ensureSemantics();
    await duration(t);
    final node = t.getSemantics(find.bySemanticsLabel('Saat'));
    expect(
      node,
      isSemantics(
        label: 'Saat',
        value: '2',
        increasedValue: '3',
        decreasedValue: '1',
        isSlider: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    node.owner!.performAction(node.id, SemanticsAction.increase);
    await t.pumpAndSettle();
    expect(value(t, 'Saat'), 3);
    h.dispose();
  });

  testWidgets('en az 1 dakika, en çok 24 saat; dakika unutulmaz', (t) async {
    final r = await duration(t, minutes: 90);
    await keys(t, [LogicalKeyboardKey.end]);
    expect((value(t, 'Saat'), value(t, 'Dakika')), (24, 0));
    await keys(t, [LogicalKeyboardKey.arrowUp]);
    expect((value(t, 'Saat'), value(t, 'Dakika')), (23, 30));
    await keys(t, [LogicalKeyboardKey.end]);
    await ok(t);
    expect(r, [1440]);
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    await keys(t, [
      LogicalKeyboardKey.home,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.home,
    ]);
    expect((value(t, 'Saat'), value(t, 'Dakika')), (0, 1));
    await ok(t);
    expect(r.last, 1);
  });

  testWidgets('sınır yok 0, vazgeçince null', (t) async {
    final r = await duration(t, none: 'Sınır yok');
    await t.tap(find.text('Sınır yok'));
    await t.pumpAndSettle();
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    await t.tap(find.text('İptal'));
    await t.pumpAndSettle();
    expect(r, [0, null]);
  });

  testWidgets('saat: 00 ile 23 arasında döner', (t) async {
    final r = await show(
      t,
      (c) => pickClock(c, const TimeOfDay(hour: 23, minute: 5)),
    );
    expect(find.text('05'), findsWidgets);
    await keys(t, [LogicalKeyboardKey.arrowDown]);
    await ok(t);
    expect(r, [const TimeOfDay(hour: 0, minute: 5)]);
  });

  testWidgets('tarih sınırların dışına çıkmaz', (t) async {
    final r = await show(
      t,
      (c) => pickDate(
        c,
        title: 'İlk gün',
        initial: DateTime(2026, 12, 31),
        first: DateTime(2026, 12, 29),
        last: DateTime(2027, 12, 29),
      ),
    );
    expect(find.text('Aralık'), findsWidgets);
    await keys(t, [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.end,
    ]);
    // 31 Aralık 2027 sınırdan sonra.
    expect((value(t, 'Gün'), value(t, 'Yıl')), (29, 2027));
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await keys(t, [LogicalKeyboardKey.tab]);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await keys(t, [LogicalKeyboardKey.digit2]);
    expect((value(t, 'Gün'), value(t, 'Ay')), (28, 2));
    await ok(t);
    expect(r, [DateTime(2027, 2, 28)]);
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('360 dp telefonda taşmaz, yazı $scale', (t) async {
      await duration(
        t,
        none: 'Sınır yok',
        size: const Size(360, 640),
        scale: scale,
      );
      expect(t.takeException(), isNull);
      await t.tap(find.text('İptal'));
      await t.pumpAndSettle();
      await show(
        t,
        (c) => pickDate(
          c,
          title: 'İlk gün',
          initial: DateTime(2026, 12, 31),
          first: DateTime(2026, 12, 29),
          last: DateTime(2027, 12, 29),
        ),
        size: const Size(360, 640),
        scale: scale,
      );
      expect(t.takeException(), isNull);
    });
  }

  for (final (width, scale, buttons) in [
    (232.0, 1.0, false),
    (232.0, 1.3, false),
    (700.0, 1.0, true),
    (700.0, 1.4, false),
  ]) {
    testWidgets('seçenekler kelime ortasından bölünmez: $width, $scale', (
      t,
    ) async {
      var picked = 0;
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Material(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: ChoiceButtons<int>(
                    options: const {
                      0: 'Yalnız uyar',
                      1: 'Kilitle',
                      2: 'Karart',
                      3: 'Uyut',
                    },
                    value: 0,
                    onChanged: (v) => picked = v,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byType(SegmentedButton<int>),
        buttons ? findsOne : findsNothing,
      );
      for (final s in ['Yalnız uyar', 'Kilitle', 'Karart', 'Uyut']) {
        final p = t.renderObject<RenderBox>(find.text(s));
        final word = s
            .split(' ')
            .map((w) => w.length)
            .reduce((a, b) => a > b ? a : b);
        // Sınama yazı tipinde her harf yazı boyu kadar geniştir.
        expect(p.size.width, greaterThanOrEqualTo(word * 14 * scale));
      }
      await t.tap(find.text('Karart'));
      expect(picked, 2);
    });
  }
}
