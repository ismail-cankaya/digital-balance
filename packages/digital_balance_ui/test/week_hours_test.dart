import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:digital_balance_ui/src/week_hours.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

BalanceWindow w(List<int> days, String from, String to) =>
    BalanceWindow(days: days, from: from, to: to);
List<String> text(WeekHours h) => [
  for (final x in h.windows) '${x.days.join()} ${x.from}-${x.to}',
];

void main() {
  setUpAll(() => initializeDateFormatting('tr'));

  test('kayıtlı saatler korunur ve aynı saatler tek satır olur', () {
    final h = WeekHours.of([
      w([1, 2, 3, 4, 7], '09:00', '20:30'),
      w([5], '09:00', '22:00'),
      w([6], '09:00', '22:00'),
    ]);
    expect(h, WeekHours.school());
    expect(text(h), ['12347 09:00-20:30', '56 09:00-22:00']);
    expect(WeekHours.of(h.windows), h);
  });

  test('kesişen ve uç uca gelen aralıklar birleşir', () {
    final h = WeekHours.of([
      w([1], '14:00', '16:00'),
      w([1], '09:00', '12:00'),
      w([1], '15:00', '18:00'),
      w([1], '12:00', '12:30'),
    ]);
    expect(h.on(1), const [HourSpan(540, 750), HourSpan(840, 1080)]);
    expect(h.on(2), isNull);
  });

  test('gece yarısını geçen aralık ertesi günün başında görünür', () {
    final h = WeekHours.of([
      w([6], '20:00', '01:30'),
      w([7, 1], '10:00', '00:00'),
    ]);
    expect(h.tail(7), 90);
    expect(h.tail(1), 0, reason: '00:00 o günün sonudur');
    expect(h.tail(2), 0, reason: 'serbest gün');
    expect(text(h), ['17 10:00-00:00', '6 20:00-01:30']);
  });

  test('bütün gün serbesttir, daha uzunu iki satır', () {
    var h = WeekHours.free().put(1, const [
      HourSpan(0, 720),
      HourSpan(600, 1440),
    ]);
    expect(h.on(1), isNull);
    h = h.put(1, const [HourSpan(0, 720), HourSpan(700, 1560)]);
    expect(text(h), ['1 00:00-12:00', '1 12:00-02:00']);
    expect(WeekHours.of(h.windows), h);
  });

  test('kapalı gün', () {
    final h = WeekHours.of(
      [
        w([6], '20:00', '01:30'),
      ],
      closed: const [7],
    );
    expect(h.on(7), isEmpty);
    expect(h.closed, [7]);
    expect(h.tail(7), 90, reason: 'cumartesinin saati sürer');
    expect(h.isFree, isFalse);
    expect(h.windows.single.days, [6]);
    expect(h == h.put(7, null), isFalse);
    final r = BalanceRule.fromJson(const {
      'id': 1,
      'action': 'dim',
      'windows': <Object?>[],
      'closed': [7],
      'over': true,
    })!;
    expect(r.isHours, isTrue);
    expect(balanceHoursLines(balanceL10nOf('tr'), r.windows, r.closed), [
      'Paz kapalı',
    ]);
  });

  test('kopyalama ve eşitlik', () {
    final h = WeekHours.free().put(1, const [HourSpan(540, 1260)]);
    expect(h.copy(1, [2, 3, 4, 5]).windows.single.days, [1, 2, 3, 4, 5]);
    expect(h.copy(2, [1]).isFree, isTrue);
    expect(h == WeekHours.free(), isFalse);
    expect(
      h,
      WeekHours.of([
        w([1], '09:00', '21:00'),
      ]),
    );
  });
}
