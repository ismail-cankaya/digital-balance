import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../text.dart';
import 'frame.dart';

/// Hazır ya da özel süre seçtirir, dakika döner; vazgeçilirse null. [max] bilgisayarın bir kerede
/// kabul ettiği en uzun süre: 60 ise yalnız 15, 30 ve 60 dakika verilebilir.
Future<int?> showGiveTime(
  BuildContext context, {
  required String title,
  required String subtitle,
  required int max,
}) => showBalanceSheet<int>(
  context,
  title: title,
  subtitle: subtitle,
  children: [_GiveTime(max: max)],
);

class _GiveTime extends StatefulWidget {
  const _GiveTime({required this.max});
  final int max;

  @override
  State<_GiveTime> createState() => _GiveTimeState();
}

class _GiveTimeState extends State<_GiveTime> {
  static const _day = 24 * 60;
  bool _custom = false;
  int _days = 0, _hours = 1, _minutes = 0;

  int get _total => _days * _day + _hours * 60 + _minutes;

  void _set({int? days, int? hours, int? minutes}) => setState(() {
    final d = (days ?? _days).clamp(0, widget.max ~/ _day);
    final h = (hours ?? _hours).clamp(0, 23);
    final m = (minutes ?? _minutes).clamp(0, 55);
    // Gün artınca toplam sınırı aşıyorsa saat ve dakika sıfırlanır.
    final over = d * _day + h * 60 + m > widget.max;
    if (over && days == null) return;
    _days = d;
    _hours = over ? 0 : h;
    _minutes = over ? 0 : m;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    void give(int m) => Navigator.of(context).pop(m);
    Widget preset(int m) => Expanded(
      child: FilledButton.tonal(
        onPressed: () => give(m),
        child: Text(
          balanceTime(l10n, Duration(minutes: m)),
          semanticsLabel: l10n.balanceGive(m),
        ),
      ),
    );
    Widget part(String label, int value, int step, void Function(int v) set) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: c.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(label, style: text.bodySmall),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.giveMore(label),
                  onPressed: () => set(value + step),
                ),
                Text('$value', style: text.headlineSmall),
                IconButton(
                  icon: const Icon(Icons.remove),
                  tooltip: l10n.giveLess(label),
                  onPressed: value == 0 ? null : () => set(value - step),
                ),
              ],
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [preset(15), const SizedBox(width: 10), preset(30)]),
        const SizedBox(height: 10),
        Row(
          children: [
            preset(60),
            if (widget.max >= 120) ...[const SizedBox(width: 10), preset(120)],
          ],
        ),
        if (widget.max > 60) ...[
          const SizedBox(height: 12),
          Semantics(
            button: true,
            expanded: _custom,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _custom = !_custom),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.schedule),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.giveCustom, style: text.titleSmall),
                          Text(
                            l10n.giveCustomHint,
                            style: text.bodySmall?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(_custom ? Icons.expand_less : Icons.expand_more),
                  ],
                ),
              ),
            ),
          ),
          if (_custom) ...[
            Row(
              children: [
                if (widget.max >= _day) ...[
                  part(l10n.giveDays, _days, 1, (v) => _set(days: v)),
                  const SizedBox(width: 10),
                ],
                part(l10n.balanceHoursLabel, _hours, 1, (v) => _set(hours: v)),
                const SizedBox(width: 10),
                part(
                  l10n.balanceMinutesLabel,
                  _minutes,
                  5,
                  (v) => _set(minutes: v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _total == 0 ? null : () => give(_total),
              child: Text(
                _total == 0
                    ? l10n.giveNothing
                    : l10n.giveTime(giveTimeText(l10n, _total)),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// "1 gün", "2 sa 30 dk".
String giveTimeText(BalanceLocalizations l10n, int minutes) =>
    minutes == 24 * 60
    ? l10n.giveDay(1)
    : balanceTime(l10n, Duration(minutes: minutes));
