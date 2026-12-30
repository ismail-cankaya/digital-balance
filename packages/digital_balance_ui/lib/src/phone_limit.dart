import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'host.dart';
import 'model.dart';
import 'screens/child_mode.dart' show ChildModeApp;

/// Telefonun günlük süresi ve kullanım saatleri (contract/README.md "Telefon").
class PhoneLimit {
  const PhoneLimit({
    this.allowed = false,
    this.access = true,
    this.days = const [0, 0, 0, 0, 0, 0, 0],
    this.from = 0,
    this.to = 0,
    this.apps = const {},
    this.today = 0,
    this.used = Duration.zero,
    this.left,
    this.over = false,
    this.outside = false,
    this.free = false,
  });

  /// Telefonda "Süreyi başka cihazdan ayarla" açık.
  final bool allowed;

  /// Telefonda erişilebilirlik izni açık; kapalıyken süre işlemez.
  final bool access;

  /// Pazartesiden başlayan günlük süreler, dakika; 0: sınır yok.
  final List<int> days;

  /// Kullanım saatleri, gün başından dakika; ikisi aynıysa saat sınırı yok.
  final int from, to;

  /// Süre dolunca da açılan ve sayılmayan paketler.
  final Set<String> apps;

  /// Bugünün sınırı, dakika; 0: yok.
  final int today;
  final Duration used;

  /// Kapanmaya kalan; null: bugün kapanmayacak.
  final Duration? left;

  /// Telefon şu an kapalı; [outside] ise kullanım saati dışında olduğu için.
  final bool over, outside;

  /// Bugün sınır uygulanmıyor.
  final bool free;

  bool get hasHours => from != to;
  bool get on => hasHours || days.any((m) => m > 0);

  factory PhoneLimit.fromJson(Map<String, Object?> m) {
    T at<T>(String k) => switch (m[k]) {
      final T v => v,
      _ => throw BalanceFormatError(k),
    };
    final days = [
      for (final d in at<List<Object?>>('days'))
        if (d is int) d else throw const BalanceFormatError('days'),
    ];
    if (days.length != 7) throw const BalanceFormatError('days');
    return PhoneLimit(
      allowed: at('allowed'),
      access: at('access'),
      days: days,
      from: at('from'),
      to: at('to'),
      apps: {
        for (final a in at<List<Object?>>('apps'))
          if (a is String) a,
      },
      today: at('today'),
      used: Duration(seconds: at('used')),
      left: switch (at<int?>('left')) {
        final s? => Duration(seconds: s),
        null => null,
      },
      over: at<String?>('over') != null,
      outside: m['over'] == 'hours',
      free: at('free'),
    );
  }
}

/// Telefona giden istekler; her değişiklik yeni durumu döner.
abstract interface class PhoneLimitApi {
  Future<PhoneLimit> get();
  Future<PhoneLimit> set({
    required List<int> days,
    required int from,
    required int to,
    required Set<String> apps,
  });

  /// Bugün için [minutes] dakika ekler.
  Future<PhoneLimit> give(int minutes);

  /// Bugün sınır uygulanmasın.
  Future<PhoneLimit> free(bool on);

  /// Telefondaki uygulamalar.
  Future<List<ChildModeApp>> apps();
}

/// Bir telefonun süresi; null: telefon desteklemiyor.
class PhoneLimitNotifier extends AsyncNotifier<PhoneLimit?> {
  PhoneLimitNotifier(this.host);
  final BalanceHost host;

  static const refreshEvery = Duration(seconds: 30);

  PhoneLimitApi? _api;
  int _changes = 0;

  @override
  Future<PhoneLimit?> build() async {
    _api = null;
    final api = await host.phone(ref);
    if (api == null || !ref.mounted) return null;
    _api = api;
    final timer = Timer.periodic(refreshEvery, (_) => unawaited(_refresh(api)));
    ref.onDispose(timer.cancel);
    return api.get();
  }

  Future<void> _refresh(PhoneLimitApi api) async {
    final at = ++_changes;
    try {
      final next = await api.get();
      if (ref.mounted && identical(api, _api) && at == _changes) {
        state = AsyncData(next);
      }
    } catch (_) {} // sonraki tazelemede yeniden denenir
  }

  Future<List<ChildModeApp>> apps() =>
      _api?.apps() ?? Future.error(const BalanceClosedError());

  Future<void> change(Future<PhoneLimit> Function(PhoneLimitApi api) f) async {
    final api = _api;
    if (api == null) throw const BalanceClosedError();
    final next = await f(api);
    _changes++; // süren tazeleme eski olabilir
    if (ref.mounted && identical(api, _api)) state = AsyncData(next);
  }
}

final phoneLimitProvider = AsyncNotifierProvider.autoDispose
    .family<PhoneLimitNotifier, PhoneLimit?, BalanceHost>(
      PhoneLimitNotifier.new,
      retry: (_, _) => null,
    );
