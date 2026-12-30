import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../motion.dart';
import '../wheel.dart';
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
    final h = await showBalanceDialog<BalanceHoliday>(
      context: context,
      builder: (_) => const _HolidayDialog(),
    );
    if (h == null || !mounted) return;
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

/// Tatilin ilk ve son günü; vazgeçilirse null.
class _HolidayDialog extends StatefulWidget {
  const _HolidayDialog();

  @override
  State<_HolidayDialog> createState() => _HolidayDialogState();
}

class _HolidayDialogState extends State<_HolidayDialog> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _first = _today, _last = _today;

  Widget _field(
    String label,
    DateTime value,
    DateTime from,
    ValueChanged<DateTime> set,
  ) => PickField(
    icon: Icons.calendar_today,
    label: label,
    value: DateFormat(
      'd MMMM y, EEEE',
      balanceL10n(context).localeName,
    ).format(value),
    onTap: () async {
      final d = await pickDate(
        context,
        title: label,
        initial: value,
        first: from,
        last: DateTime(_today.year + 1, _today.month, _today.day),
      );
      if (d != null && mounted) setState(() => set(d));
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.balanceHolidayPick),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            _field(l10n.holidayFirst, _first, _today, (d) {
              _first = d;
              if (_last.isBefore(d)) _last = d;
            }),
            const SizedBox(height: 16),
            _field(l10n.holidayLast, _last, _first, (d) => _last = d),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(BalanceHoliday(_first, _last)),
          child: Text(l10n.balanceSave),
        ),
      ],
    );
  }
}
