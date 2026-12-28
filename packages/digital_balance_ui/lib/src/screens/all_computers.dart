import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../text.dart';
import '../widgets.dart';

/// Özette görünen hesaplar: çocuklar ve sınırı olanlar. Çocuk profilinin Windows hesabı
/// ayrıca yazılmaz, süre çocuğundur.
List<BalanceAccount> balanceSummaryAccounts(BalanceList list) => [
  for (final a in list)
    if (!a.private && !a.hasProfile && (a.kid || a.limited)) a,
];

/// Aynı adlı hesapların bugünkü toplamı; yalnız birden çok bilgisayarda görünenler.
Map<String, (Duration, int)> balanceTotals(Iterable<BalanceList> computers) {
  final names = <String, String>{};
  final out = <String, (Duration, int)>{};
  for (final list in computers) {
    final here = <String, Duration>{};
    for (final a in balanceSummaryAccounts(list)) {
      // Türkçe büyük/küçük I ayrımı yazım farkı sayılır.
      final key = a.shortName
          .trim()
          .replaceAll(RegExp('[Iİı]'), 'i')
          .toLowerCase();
      names.putIfAbsent(key, () => a.shortName);
      here[key] = (here[key] ?? Duration.zero) + a.used;
    }
    here.forEach((key, used) {
      final (sum, n) = out[key] ?? (Duration.zero, 0);
      out[key] = (sum + used, n + 1);
    });
  }
  return {
    for (final MapEntry(:key, value: (sum, n)) in out.entries)
      if (n > 1) names[key]!: (sum, n),
  };
}

/// Eşleşmiş bütün bilgisayarların bugünü tek yerde (5.6.15).
class AllComputersPage extends ConsumerWidget {
  const AllComputersPage({super.key, required this.computers});

  /// Eşleşmiş bilgisayarlar; [ref] ile izlenir.
  final List<BalanceComputer> Function(BuildContext context, WidgetRef ref)
  computers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    final computers = this.computers(context, ref);
    final lists = [
      for (final a in computers) ?ref.watch(balanceProvider(a.host)).value,
    ];
    final totals = balanceTotals(lists);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.allBalanceTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (totals.isNotEmpty)
                    SettingsGroup(
                      title: l10n.allBalanceTotal,
                      children: [
                        for (final MapEntry(key: name, value: (sum, n))
                            in totals.entries)
                          ValueRow(
                            title: name,
                            subtitle: l10n.allBalanceOn(n),
                            value: balanceTime(l10n, sum),
                          ),
                      ],
                    ),
                  if (totals.isNotEmpty && lists.length < computers.length)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
                      child: Text(l10n.allBalanceMissing),
                    ),
                  for (final a in computers) _Computer(a),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(l10n.allBalanceSeparate),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Computer extends ConsumerWidget {
  const _Computer(this.computer);
  final BalanceComputer computer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    final state = ref.watch(balanceProvider(computer.host));
    final list = state.value;
    final accounts = list == null
        ? const <BalanceAccount>[]
        : balanceSummaryAccounts(list);
    final error = computer.error ?? state.error;
    return SettingsGroup(
      title: computer.name,
      children: [
        if (list == null && error != null)
          ActionRow(
            title: l10n.allBalanceNoReach,
            subtitle: computer.host.errorText(l10n.localeName, error),
            label: l10n.retry,
            onPressed: computer.retry,
          )
        else if (list == null)
          SettingRow(
            // Yetenek gelmeden sayaç da boştur: henüz bilinmiyor.
            title: computer.known && !state.isLoading
                ? l10n.balanceUnsupported
                : l10n.allBalanceLoading,
          )
        else ...[
          for (final a in accounts)
            NavRow(
              title: a.shortName,
              subtitle: [
                if (a.current) l10n.balanceCurrent,
                if (a.now case final now?) balanceNowText(l10n, now, a.day),
              ].join(' · '),
              value: balanceTime(l10n, a.used),
              onTap: computer.open,
            ),
          if (accounts.isEmpty)
            NavRow(
              title: l10n.allBalanceNone,
              subtitle: l10n.allBalanceNoneHint,
              onTap: computer.open,
            ),
        ],
      ],
    );
  }
}
