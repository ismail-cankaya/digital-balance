import 'package:flutter/foundation.dart';

import 'model.dart';

const _day = 24 * 60;

/// Bir gün başlayan saat aralığı: gün içindeki dakikalar. [to] 1440'ı aşarsa ertesi güne sarkar.
@immutable
class HourSpan {
  const HourSpan(this.from, this.to) : assert(from < to);

  /// Saatlerden; bitiş başlangıçtan önceyse ertesi gündür. Aynıysa null.
  static HourSpan? clock(int from, int to) =>
      from == to ? null : HourSpan(from, to > from ? to : to + _day);

  final int from, to;
  int get end => to % _day;
  bool get overnight => to > _day;

  /// Ertesi günün başından ne kadarını kapladığı.
  int get tail => overnight ? to - _day : 0;

  @override
  bool operator ==(Object other) =>
      other is HourSpan && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(from, to);
  @override
  String toString() => '$from-$to';
}

/// Haftanın düzenlenen saatleri. Bir günün listesi null ise o gün serbest, boşsa kapalıdır.
@immutable
class WeekHours {
  const WeekHours._(this._days);

  /// Her gün serbest.
  WeekHours.free() : this._(List.filled(7, null));

  /// Bilgisayardaki aralıklar; aynı güne düşen ve kesişenler birleşir.
  factory WeekHours.of(
    List<BalanceWindow> windows, {
    List<int> closed = const [],
  }) {
    var w = WeekHours.free();
    final days = List<List<HourSpan>?>.filled(7, null);
    for (final d in closed) {
      if (d >= 1 && d <= 7) days[d - 1] = [];
    }
    for (final x in windows) {
      final span = HourSpan.clock(_minute(x.from), _minute(x.to));
      if (span == null) continue;
      for (final d in x.days) {
        if (d >= 1 && d <= 7) (days[d - 1] ??= []).add(span);
      }
    }
    for (var d = 1; d <= 7; d++) {
      w = w.put(d, days[d - 1]);
    }
    return w;
  }

  /// Okul gecelerinde 20.30'a, cuma ve cumartesi 22.00'ye kadar.
  factory WeekHours.school() {
    const early = [HourSpan(9 * 60, 20 * 60 + 30)];
    const late = [HourSpan(9 * 60, 22 * 60)];
    return WeekHours._([
      for (var d = 1; d <= 7; d++) d == 5 || d == 6 ? late : early,
    ]);
  }

  final List<List<HourSpan>?> _days;

  /// [day] gününün (1 pazartesi) aralıkları, başlangıç sırasıyla; null: serbest.
  List<HourSpan>? on(int day) => _days[day - 1];

  /// Önceki günden sarkan aralığın bittiği dakika; 0: yok. Serbest güne sarkmanın önemi yoktur.
  int tail(int day) {
    if (on(day) == null) return 0;
    return [
      0,
      for (final s in on(day == 1 ? 7 : day - 1) ?? const <HourSpan>[]) s.tail,
    ].reduce((a, b) => a > b ? a : b);
  }

  bool get isFree => _days.every((d) => d == null);

  /// Bütün gün kapalı günler.
  List<int> get closed => [
    for (var d = 1; d <= 7; d++)
      if (on(d)?.isEmpty ?? false) d,
  ];

  /// [day] gününü değiştirir. Kesişen ya da uç uca gelen aralıklar birleşir, bütün günü kaplayan
  /// gün serbest olur.
  WeekHours put(int day, List<HourSpan>? spans) {
    final days = [..._days];
    days[day - 1] = spans == null ? null : _merge(spans);
    return WeekHours._(List.unmodifiable(days));
  }

  WeekHours copy(int from, Iterable<int> to) {
    final days = [..._days];
    for (final d in to) {
      days[d - 1] = _days[from - 1];
    }
    return WeekHours._(List.unmodifiable(days));
  }

  static List<HourSpan>? _merge(List<HourSpan> spans) {
    final out = <HourSpan>[];
    for (final s in [...spans]..sort((a, b) => a.from - b.from)) {
      if (out.lastOrNull case final last? when s.from <= last.to) {
        if (s.to > last.to) out.last = HourSpan(last.from, s.to);
      } else {
        out.add(s);
      }
    }
    if (out case [HourSpan(from: 0, :final to)] when to == _day) return null;
    return List.unmodifiable(out);
  }

  /// Kaydedilecek aralıklar: aynı saatler tek satırda, günleri birlikte.
  List<BalanceWindow> get windows {
    final days = <HourSpan, List<int>>{};
    for (var d = 1; d <= 7; d++) {
      for (final s in on(d) ?? const <HourSpan>[]) {
        // Bir günden uzun aralık tek satıra sığmaz.
        final parts = s.to - s.from < _day
            ? [s]
            : [
                HourSpan(s.from, s.from + _day ~/ 2),
                HourSpan(s.from + _day ~/ 2, s.to),
              ];
        for (final p in parts) {
          (days[p] ??= []).add(d);
        }
      }
    }
    return [
      for (final MapEntry(key: s, value: d) in days.entries)
        BalanceWindow(days: d, from: minuteText(s.from), to: minuteText(s.end)),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is WeekHours &&
      [for (var i = 0; i < 7; i++) i]
          .every((i) => listEquals(other._days[i], _days[i]));
  @override
  int get hashCode => Object.hashAll([
    for (final d in _days) Object.hashAll(d ?? const [-1]),
  ]);
}

int _minute(String s) {
  final p = s.split(':').map(int.tryParse).toList();
  return ((p.firstOrNull ?? 0) * 60 + (p.elementAtOrNull(1) ?? 0)) % _day;
}

/// "09:05"; 1440 gece yarısıdır.
String minuteText(int m) =>
    '${(m ~/ 60 % 24).toString().padLeft(2, '0')}:'
    '${(m % 60).toString().padLeft(2, '0')}';
