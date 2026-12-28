import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../widgets.dart';
import 'frame.dart';

/// Tatiller; bilgisayardaki bütün hesaplara ortaktır.
class HolidayGroup extends ConsumerStatefulWidget {
  const HolidayGroup({super.key, required this.host, required this.holidays});
  final BalanceHost host;
  final List<BalanceHoliday> holidays;

  @override
  ConsumerState<HolidayGroup> createState() => _HolidayGroupState();
}

class _HolidayGroupState extends ConsumerState<HolidayGroup>
    with BalanceChanges<HolidayGroup> {
  @override
  BalanceHost get host => widget.host;

  Future<void> _save(List<BalanceHoliday> list) =>
      change((api) => api.holidays(list));

  Future<void> _add() async {
    final l10n = balanceL10n(context);
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
      helpText: l10n.balanceHolidayPick,
    );
    if (r == null || !mounted) return;
    final h = BalanceHoliday(r.start, r.end);
    final error = h.days > BalanceHoliday.maxDays
        ? l10n.balanceHolidayLong(BalanceHoliday.maxDays)
        : widget.holidays.any(h.overlaps)
        ? l10n.balanceHolidayOverlap
        : null;
    if (error != null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await _save([...widget.holidays, h]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final f = DateFormat('d MMMM', l10n.localeName);
    return SettingsGroup(
      children: [
        for (final h in widget.holidays)
          ActionRow(
            title: h.days == 1
                ? f.format(h.first)
                : '${f.format(h.first)} – ${f.format(h.last)}',
            label: l10n.balanceRemove,
            danger: true,
            onPressed: busy
                ? null
                : () => _save([
                    for (final x in widget.holidays)
                      if (!identical(x, h)) x,
                  ]),
          ),
        ActionRow(
          title: l10n.balanceHolidayAdd,
          subtitle: l10n.balanceHolidayHint,
          label: l10n.balancePick,
          onPressed: busy ? null : _add,
        ),
      ],
    );
  }
}
