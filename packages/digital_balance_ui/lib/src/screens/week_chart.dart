import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../text.dart';
import '../widgets.dart';

/// Hesabın bugün biten yedi günü; bilgisayar vermiyorsa ya da okunamadıysa null.
final balanceWeekProvider = FutureProvider.autoDispose
    .family<BalanceWeek?, (BalanceHost, String)>((ref, key) async {
      final (host, sid) = key;
      // Gün değişince yeniden okunur; bugünkü süreyi ekran hesaptan alır.
      final day = ref.watch(
        balanceProvider(host).select((v) {
          final list = v.value;
          return list == null || !list.hasWeek
              ? null
              : list.where((a) => a.sid == sid).firstOrNull?.day;
        }),
      );
      if (day == null) return null;
      try {
        final w = await ref.read(balanceProvider(host).notifier).week(sid, 0);
        return w.days.isEmpty ? null : w;
      } catch (_) {
        return null; // grafik olmadan da sayfa eksiksizdir
      }
    }, retry: (_, _) => null);

/// [accounts] için son yedi günün toplamı; hiçbirinin kaydı yoksa null.
List<BalanceDay>? balanceWeekTotal(
  WidgetRef ref,
  BalanceHost host,
  List<BalanceAccount> accounts,
) {
  final sum = <DateTime, Duration>{};
  for (final a in accounts) {
    final days = ref.watch(balanceWeekProvider((host, a.sid))).value?.days;
    if (days == null) continue;
    for (final (i, d) in days.indexed) {
      final used = i == days.length - 1 ? a.used : d.used;
      sum[d.day] = (sum[d.day] ?? Duration.zero) + used;
    }
  }
  if (sum.isEmpty) return null;
  return [
    for (final day in sum.keys.toList()..sort())
      BalanceDay(day: day, used: sum[day]!),
  ];
}

/// Günlerin süresi; son gün bugündür. Her çubuğun değeri üstünde yazar.
class WeekChart extends StatelessWidget {
  const WeekChart(this.days, {super.key});
  final List<BalanceDay> days;

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.bodySmall;
    final hours = NumberFormat('0.#', l10n.localeName);
    final most = days.fold(
      1,
      (m, d) => d.used.inSeconds > m ? d.used.inSeconds : m,
    );
    String name(int i) => i == days.length - 1
        ? l10n.todayPlain
        : weekdayName(l10n, days[i].day.weekday);
    return Semantics(
      label: [
        for (final (i, d) in days.indexed)
          '${name(i)} ${balanceTime(l10n, d.used)}',
      ].join(', '),
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, d) in days.indexed)
              Expanded(
                child: Tooltip(
                  message: '${name(i)}: ${balanceTime(l10n, d.used)}',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (j, w) in [
                          Text(hours.format(d.used.inMinutes / 60)),
                          Container(
                            height: 88 * d.used.inSeconds / most,
                            constraints: const BoxConstraints(maxWidth: 34),
                            margin: const EdgeInsets.only(top: 4, bottom: 6),
                            decoration: BoxDecoration(
                              color: i == days.length - 1
                                  ? c.primary
                                  : Color.lerp(c.surface, c.primary, 0.45),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                            ),
                          ),
                          Text(name(i)),
                        ].indexed)
                          j == 1
                              ? w
                              : FittedBox(
                                  child: DefaultTextStyle.merge(
                                    style: text?.copyWith(
                                      color: i == days.length - 1
                                          ? c.onSurface
                                          : c.onSurfaceVariant,
                                      fontWeight: i == days.length - 1
                                          ? FontWeight.w700
                                          : null,
                                    ),
                                    child: w,
                                  ),
                                ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
