import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:digital_balance_ui/src/screens/phone_limit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements PhoneLimitApi {
  PhoneLimit now = const PhoneLimit(allowed: true);
  final log = <String>[];
  Object? error;

  @override
  Future<PhoneLimit> get() async => now;

  @override
  Future<PhoneLimit> set({
    required List<int> days,
    required int from,
    required int to,
    required Set<String> apps,
  }) async {
    if (error case final e?) throw e;
    log.add('set $days $from-$to ${apps.join(',')}');
    return now = PhoneLimit(
      allowed: true,
      days: days,
      from: from,
      to: to,
      apps: apps,
      today: days.first,
      left: Duration(minutes: days.first),
    );
  }

  @override
  Future<PhoneLimit> give(int minutes) async {
    log.add('give $minutes');
    return now;
  }

  @override
  Future<PhoneLimit> free(bool on) async {
    log.add('free $on');
    return now;
  }

  @override
  Future<List<ChildModeApp>> apps() async => const [
    (package: 'z', label: 'Zil'),
    (package: 'd', label: 'Ders'),
  ];
}

class _Host extends BalanceHost {
  const _Host(this._phone);
  final PhoneLimitApi? _phone;
  @override
  bool get local => false;
  @override
  String name(BuildContext context) => 'Telefon';
  @override
  Future<BalanceApi?> api(Ref ref) async => null;
  @override
  Future<PhoneLimitApi?> phone(Ref ref) async => _phone;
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

void main() {
  setUpAll(initializeDateFormatting);
  final l10n = balanceL10nOf('en');

  Future<_Api> open(WidgetTester t, [PhoneLimit? now]) async {
    t.view.physicalSize = const Size(1500, 3000);
    addTearDown(t.view.reset);
    final api = _Api();
    if (now != null) api.now = now;
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: PhoneLimitView(host: _Host(api))),
        ),
      ),
    );
    await t.pumpAndSettle();
    return api;
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.tap(find.text(text).last);
    await t.pumpAndSettle();
  }

  testWidgets('telefonda kapalıysa nereden açılacağını yazar', (t) async {
    await open(t, const PhoneLimit());
    expect(find.text(l10n.phoneLimitOffHow), findsOne);
    expect(find.text(l10n.phoneLimitDaily), findsNothing);
  });

  testWidgets('süre, saat ve uygulama konur, kaldırılır', (t) async {
    final api = await open(t);
    expect(find.text(l10n.balanceNoLimit), findsOne);
    expect(find.text(l10n.phoneLimitFree), findsNothing);

    await tap(t, l10n.phoneLimitDaily);
    await tap(t, l10n.balanceSave);
    expect(api.log.last, 'set [120, 120, 120, 120, 120, 120, 120] 0-0 ');

    await tap(t, l10n.balanceHoursTitle);
    await tap(t, l10n.balanceSave);
    expect(api.log.last, 'set [120, 120, 120, 120, 120, 120, 120] 480-1260 ');
    expect(find.text('08:00–21:00'), findsOne);

    await tap(t, l10n.phoneLimitApps);
    expect(
      t.getTopLeft(find.text('Ders')).dy < t.getTopLeft(find.text('Zil')).dy,
      isTrue,
    );
    await tap(t, 'Ders');
    await tap(t, l10n.balanceSave);
    expect(api.log.last, endsWith('480-1260 d'));

    await tap(t, l10n.phoneLimitDaily);
    await tap(t, l10n.balanceRemove);
    expect(api.log.last, 'set [0, 0, 0, 0, 0, 0, 0] 480-1260 d');
    await tap(t, l10n.balanceHoursTitle);
    await tap(t, l10n.balanceRemove);
    expect(api.log.last, 'set [0, 0, 0, 0, 0, 0, 0] 0-0 d');
  });

  testWidgets('süre verilir, bugün sınır kaldırılır', (t) async {
    final api = await open(
      t,
      const PhoneLimit(
        allowed: true,
        access: false,
        days: [60, 60, 60, 60, 60, 120, 120],
        today: 60,
        used: Duration(minutes: 60),
        left: Duration.zero,
        over: true,
      ),
    );
    expect(find.text(l10n.phoneLimitNoAccess), findsOne);
    expect(find.text(l10n.balanceOver), findsOne);
    await tap(t, l10n.giveTime(l10n.balanceMinutes(15)));
    await tap(t, l10n.quickGiveOther);
    await tap(t, l10n.balanceMinutes(30));
    await tap(t, l10n.phoneLimitFree);
    expect(api.log, ['give 15', 'give 30', 'free true']);
  });

  testWidgets('kaydedilemezse nedeni yazar', (t) async {
    final api = await open(t);
    api.error = 'olmadı';
    await tap(t, l10n.phoneLimitDaily);
    await tap(t, l10n.balanceSave);
    expect(find.text(l10n.settingSaveFailed('olmadı')), findsOne);
  });

  test('yanıt çözülür, bozuk yanıt geçmez', () {
    final m = <String, Object?>{
      'allowed': true,
      'access': true,
      'days': [60, 60, 60, 60, 60, 0, 0],
      'from': 480,
      'to': 1260,
      'apps': ['a'],
      'today': 60,
      'used': 90,
      'left': 30,
      'over': 'hours',
      'free': false,
    };
    final s = PhoneLimit.fromJson(m);
    expect(s.outside && s.over && s.hasHours && s.on, isTrue);
    expect(s.left, const Duration(seconds: 30));
    expect(PhoneLimit.fromJson({...m}..remove('left')).left, isNull);
    for (final bad in [
      {
        'days': <Object?>[1],
      },
      {'used': 'x'},
      {'allowed': null},
    ]) {
      expect(
        () => PhoneLimit.fromJson({...m, ...bad}),
        throwsA(isA<BalanceFormatError>()),
      );
    }
    expect(
      phoneDaysText(l10n, s.days),
      allOf(contains(l10n.automationWeekdays), contains(l10n.balanceDayFree)),
    );
  });
}
