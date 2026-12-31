import 'package:digital_balance_ui/digital_balance_ui.dart';
import 'package:digital_balance_ui/src/screens/person_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// Sahte bilgisayar: sözleşmenin yanıtlarını üretir.
class _Pc implements BalanceLink {
  _Pc(this.name, {this.minutes});
  final String name;
  int? minutes;
  var action = 'dim';
  var links = <Map<String, Object?>>[];
  var elsewhere = 0;
  bool old = false, refuse = false;
  final sent = <String>[];

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<Object?> request(
    String method,
    Map<String, Object?> p,
    Duration timeout,
  ) async {
    if (method != 'balance.get') sent.add(method);
    switch (method) {
      case 'balance.linkInfo':
        return {'id': name, 'name': name};
      case 'balance.link':
        if (refuse) throw StateError('olmadı');
        links.add(p);
      case 'balance.unlink':
        links.removeWhere((x) => x['id'] == p['id']);
      case 'balance.save':
        minutes = p['minutes']! as int;
        action = p['action']! as String;
    }
    return {
      'accounts': [
        {
          'sid': 'child:$name',
          'name': 'Ali',
          'kid': true,
          'age': '',
          'usedSeconds': 1200,
          if (elsewhere > 0)
            'elsewhere': [
              {'peer': 'x', 'name': 'Salon', 'usedSeconds': elsewhere},
            ],
          'rules': [
            if (minutes case final m?)
              {
                'id': 1,
                'minutes': m,
                'action': action,
                'remainingSeconds': m * 60 - 1200 - elsewhere,
              },
          ],
        },
      ],
      if (!old)
        'links': [
          for (final x in links)
            {'id': x['id'], 'sid': x['sid'], 'peer': x['peer']},
        ],
    };
  }
}

class _Host extends BalanceHost {
  const _Host(this.pc, [this.others = const []]);
  final _Pc? pc;
  final List<_Host> others;
  @override
  bool operator ==(Object other) => other is _Host && other.pc == pc;
  @override
  int get hashCode => pc.hashCode;
  @override
  bool get local => false;
  @override
  String name(BuildContext context) => pc?.name ?? 'Kapalı';
  @override
  List<BalancePeer> peers(WidgetRef ref) => [
    for (final h in others) (host: h, name: h.pc?.name ?? 'Kapalı'),
  ];
  @override
  Future<BalanceApi?> api(Ref ref) async =>
      pc == null ? null : BalanceClient(pc!);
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

  Future<void> open(WidgetTester t, _Pc here, List<_Pc?> others) async {
    t.view.physicalSize = const Size(2700, 4200);
    addTearDown(t.view.reset);
    final host = _Host(here, [for (final p in others) _Host(p)]);
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) =>
                  switch (ref.watch(balanceProvider(host)).value) {
                    final list? => SingleChildScrollView(
                      child: PersonBody(
                        host: host,
                        account: list.first,
                        list: list,
                        section: PersonSection.time,
                        onGone: () {},
                        onOpen: (_) {},
                        onPerson: (_) {},
                      ),
                    ),
                    null => const SizedBox(),
                  },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.tap(find.text(text).last);
    await t.pumpAndSettle();
  }

  Future<void> join(WidgetTester t) async {
    await tap(t, l10n.sharedAdd);
    await tap(t, 'Salon');
    await tap(t, 'Ali');
    await tap(t, l10n.sharedJoin);
  }

  testWidgets('iki bilgisayar aynı kimlikle tanışır, sınır aynı olur', (
    t,
  ) async {
    final a = _Pc('Oda', minutes: 60), b = _Pc('Salon');
    await open(t, a, [b]);
    await join(t);
    final (x, y) = (a.links.single, b.links.single);
    expect((x['id'], x['key']), (y['id'], y['key']));
    expect((x['id']! as String).length, 32);
    expect((x['sid'], y['sid']), ('child:Oda', 'child:Salon'));
    expect((x['peer']! as Map)['name'], 'Salon');
    expect((y['peer']! as Map)['name'], 'Oda');
    expect(b.minutes, 60);
    expect(find.text(l10n.sharedNever), findsOne);

    await tap(t, l10n.balanceRemove);
    await tap(t, l10n.balanceRemove);
    expect(a.links, isEmpty);
  });

  testWidgets('öbür bilgisayar kabul etmezse ilki geri alınır', (t) async {
    final a = _Pc('Oda', minutes: 60), b = _Pc('Salon')..refuse = true;
    await open(t, a, [b]);
    await join(t);
    expect(a.links, isEmpty);
    expect(b.minutes, null);
    expect(find.textContaining('olmadı'), findsOne);
  });

  testWidgets('kapalı ve eski bilgisayarda nedeni yazar', (t) async {
    final a = _Pc('Oda', minutes: 60);
    await open(t, a, [null, _Pc('Salon')..old = true]);
    await tap(t, l10n.sharedAdd);
    await tap(t, 'Kapalı');
    expect(find.text(l10n.sharedOff('Kapalı')), findsOne);
    await tap(t, l10n.sharedAdd);
    await tap(t, 'Salon');
    expect(find.text(l10n.sharedOld('Salon')), findsOne);
  });

  testWidgets('desteklemeyen bilgisayarda görünmez', (t) async {
    await open(t, _Pc('Oda')..old = true, [_Pc('Salon')]);
    expect(find.text(l10n.sharedAdd), findsNothing);
  });

  test('öbür bilgisayardaki süre günlük sürede sayılır', () async {
    final pc = _Pc('Oda', minutes: 60)..elsewhere = 1200;
    final a = (await BalanceClient(pc).get()).single;
    expect(a.used, const Duration(minutes: 20));
    expect(a.counted, const Duration(minutes: 40));
    expect(personMeter(a), closeTo(2 / 3, .01));
  });
}
