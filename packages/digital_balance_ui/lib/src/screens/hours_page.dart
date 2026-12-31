import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../motion.dart';
import '../week_hours.dart';
import '../wheel.dart';
import '../widgets.dart';
import 'frame.dart';

/// Haftanın saatleri: her gün bir satır, dokununca o günün sayfası. Değişiklikler Kaydet'e kadar
/// yalnız ekrandadır.
class WeekHoursPage extends StatefulWidget {
  const WeekHoursPage({
    super.key,
    required this.title,
    required this.host,
    required this.note,
    required this.initial,
    required this.fresh,
    required this.save,
    this.bar,
    this.max = 20,
    this.school = false,
    this.closes = false,
    this.homework = false,
    this.extra,
    this.extraChanged,
  });
  final String title, note;
  final BalanceHost host;
  final BalanceBar? bar;
  final WeekHours initial;

  /// Serbest gün saatli olunca gelen aralık.
  final HourSpan fresh;

  /// Bilgisayarın tutabildiği farklı aralık sayısı.
  final int max;

  /// Hazır okul düzeni sunulur.
  final bool school;

  /// Bir gün bütünüyle kapatılabilir.
  final bool closes;

  /// Ödev saatleri: aralığı olmayan gün serbest değil, ödevsizdir.
  final bool homework;

  /// true: kaydedildi, sayfa kapanır.
  final Future<bool> Function(WeekHours hours) save;

  /// Haftanın altındaki ayarlar; [refresh] sayfayı yeniden çizer.
  final Widget Function(BuildContext context, VoidCallback refresh)? extra;

  /// [extra]'da kaydedilmemiş değişiklik var.
  final bool Function()? extraChanged;

  @override
  State<WeekHoursPage> createState() => _WeekHoursPageState();
}

class _WeekHoursPageState extends State<WeekHoursPage> {
  late final _hours = ValueNotifier(widget.initial);
  bool _busy = false, _leaving = false;

  @override
  void initState() {
    super.initState();
    _hours.addListener(_refresh);
  }

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  bool get _changed =>
      _hours.value != widget.initial || (widget.extraChanged?.call() ?? false);

  void _leave() {
    // Geri alma düğmesi sayfayla birlikte gider.
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    setState(() => _leaving = true);
    // Çıkışa izin veren [PopScope] sonraki karede kurulur.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _ask() async {
    if (_busy) return;
    final l10n = balanceL10n(context);
    final ok = await confirmDialog(
      context,
      title: l10n.hoursLeave,
      confirmLabel: l10n.hoursLeaveDo,
      cancelLabel: l10n.back,
    );
    if (ok && mounted) _leave();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final ok = await widget.save(_hours.value);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) _leave();
  }

  void _put(WeekHours next, String done) =>
      _change(context, _hours, next, done);

  void _open(int day) => Navigator.of(context).push(
    balanceRoute(
      (_) => _DayPage(
        host: widget.host,
        bar: widget.bar,
        hours: _hours,
        day: day,
        fresh: widget.fresh,
        closes: widget.closes,
        homework: widget.homework,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final hours = _hours.value;
    final error = hours.windows.length > widget.max
        ? l10n.hoursTooMany(widget.max)
        : hours.closed.length == 7
        ? l10n.hoursAllClosed
        : null;
    return PopScope(
      canPop: _leaving || !_changed && !_busy,
      onPopInvokedWithResult: (done, _) {
        if (!done) _ask();
      },
      child: BalanceFrame(
        title: widget.title,
        host: widget.host,
        bar: widget.bar,
        bottom: _changed || _busy
            ? _SaveBar(
                error: error,
                onBack: _busy ? null : _leave,
                onSave: _busy || error != null ? null : _save,
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.note),
            const SizedBox(height: 16),
            SettingsGroup(
              children: [
                const _Axis(),
                for (var d = 1; d <= 7; d++)
                  _DayRow(
                    key: ValueKey(('hoursDay', d)),
                    hours: hours,
                    day: d,
                    homework: widget.homework,
                    onTap: _busy ? null : () => _open(d),
                  ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.school)
                  SoftButton(
                    icon: Icons.school_outlined,
                    label: l10n.hoursSchool,
                    onPressed: _busy
                        ? null
                        : () => _put(WeekHours.school(), l10n.hoursSchoolDone),
                  ),
                SoftButton(
                  icon: widget.homework
                      ? Icons.delete_outline
                      : Icons.lock_open_outlined,
                  label: widget.homework
                      ? l10n.homeworkRemoveAll
                      : l10n.hoursAllFree,
                  onPressed: _busy || hours.isFree
                      ? null
                      : () => _put(
                          WeekHours.free(),
                          widget.homework
                              ? l10n.homeworkRemoved
                              : l10n.hoursAllFreeDone,
                        ),
                ),
              ],
            ),
            if (widget.school)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.balanceSchoolNightHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 20),
            ?widget.extra?.call(context, _refresh),
          ],
        ),
      ),
    );
  }
}

/// Değişikliği yapar ve geri alma düğmesini gösterir.
void _change(
  BuildContext context,
  ValueNotifier<WeekHours> hours,
  WeekHours next,
  String done,
) {
  final before = hours.value;
  if (next == before) return;
  hours.value = next;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(done),
        action: SnackBarAction(
          label: balanceL10n(context).hoursUndo,
          onPressed: () => hours.value = before,
        ),
      ),
    );
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.error,
    required this.onBack,
    required this.onSave,
  });
  final String? error;
  final VoidCallback? onBack, onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final c = Theme.of(context).colorScheme;
    return Material(
      color: c.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error case final e?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(e, style: TextStyle(color: c.error)),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onBack,
                      child: Text(l10n.back),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: onSave,
                      child: Text(l10n.balanceSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gün adının ve çubuğun sütunları.
const _nameWidth = 46.0, _gap = 10.0, _arrow = 20.0;

/// "00 06 12 18 24".
class _Axis extends StatelessWidget {
  const _Axis();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          const SizedBox(width: _nameWidth + _gap),
          for (final (i, h) in const ['00', '06', '12', '18'].indexed)
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(h, style: Theme.of(context).textTheme.labelSmall),
                  if (i == 3)
                    Text('24', style: Theme.of(context).textTheme.labelSmall),
                ],
              ),
            ),
          const SizedBox(width: _gap + _arrow),
        ],
      ),
    ),
  );
}

String _spanText(HourSpan s) => '${minuteText(s.from)}–${minuteText(s.end)}';

String _dayName(BuildContext context, int day) =>
    DateFormat.EEEE(balanceL10n(context).localeName)
        .format(DateTime(2026, 1, 4 + day)); // 5 Ocak 2026 pazartesidir

class _DayRow extends StatelessWidget {
  const _DayRow({
    super.key,
    required this.hours,
    required this.day,
    required this.homework,
    required this.onTap,
  });
  final WeekHours hours;
  final int day;
  final bool homework;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final t = Theme.of(context);
    final spans = hours.on(day), tail = hours.tail(day);
    final text = spans == null && (!homework || tail == 0)
        ? (homework ? l10n.homeworkNone : l10n.hoursFree)
        : [
            if (tail > 0) l10n.hoursTail(minuteText(tail)),
            if (spans?.isEmpty ?? false) l10n.hoursClosed,
            for (final s in spans ?? const <HourSpan>[]) _spanText(s),
          ].join(', ');
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: _dayName(context, day),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                SizedBox(
                  width: _nameWidth,
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        weekdayName(l10n, day),
                        style: t.textTheme.titleSmall,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: _gap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DayBar(hours, day, homework: homework),
                      const SizedBox(height: 5),
                      Text(
                        text,
                        style: t.textTheme.bodySmall?.copyWith(
                          color: t.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: _gap),
                Icon(
                  Icons.chevron_right,
                  size: _arrow,
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Günün 24 saati. Açık saatler dolu, önceki günden sarkan ve serbest gün daha soluktur.
class _DayBar extends StatelessWidget {
  const _DayBar(this.hours, this.day, {required this.homework});
  final WeekHours hours;
  final int day;
  final bool homework;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final soft = Color.lerp(c.surface, c.primary, .35)!;
    final spans = hours.on(day);
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, 14),
        painter: _BarPainter(
          track: c.surfaceContainerHighest,
          parts: [
            if (spans == null && !homework) (0, 1440, soft),
            if (hours.tail(day) case final m when m > 0) (0, m, soft),
            for (final s in spans ?? const <HourSpan>[])
              (s.from, s.to > 1440 ? 1440 : s.to, c.primary),
          ],
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.track, required this.parts});
  final Color track;
  final List<(int, int, Color)> parts;

  @override
  void paint(Canvas canvas, Size size) {
    const r = Radius.circular(5);
    final whole = RRect.fromRectAndRadius(Offset.zero & size, r);
    canvas
      ..drawRRect(whole, Paint()..color = track)
      ..clipRRect(whole);
    for (final (from, to, color) in parts) {
      final left = size.width * from / 1440, right = size.width * to / 1440;
      canvas.drawRRect(
        RRect.fromLTRBR(
          left,
          0,
          // Kısa aralık da görünsün.
          right - left < 3 ? left + 3 : right,
          size.height,
          const Radius.circular(3),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.track != track || old.parts.toString() != parts.toString();
}

enum _Mode { timed, free, closed }

/// Bir günün aralıkları.
class _DayPage extends StatefulWidget {
  const _DayPage({
    required this.host,
    required this.bar,
    required this.hours,
    required this.day,
    required this.fresh,
    required this.closes,
    required this.homework,
  });
  final BalanceHost host;
  final BalanceBar? bar;
  final bool closes, homework;
  final ValueNotifier<WeekHours> hours;
  final int day;
  final HourSpan fresh;

  @override
  State<_DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<_DayPage> {
  /// Serbest ya da kapalı yapılan günün saatleri; yeniden Saatli seçilince geri gelir.
  List<HourSpan>? _before;

  WeekHours get _hours => widget.hours.value;
  List<HourSpan>? get _spans => _hours.on(widget.day);

  void _set(List<HourSpan>? spans) =>
      widget.hours.value = _hours.put(widget.day, spans);

  void _mode(_Mode m) {
    if (_spans case final s? when s.isNotEmpty) _before = s;
    _set(switch (m) {
      _Mode.timed => _before ?? [widget.fresh],
      _Mode.free => null,
      _Mode.closed => const [],
    });
  }

  /// Yeni aralık son aralıktan bir saat sonra başlar, gün biterse boş yere konur.
  HourSpan get _next {
    final last = _spans?.lastOrNull;
    if (last == null) return widget.fresh;
    return last.to + 120 <= 1440
        ? HourSpan(last.to + 60, last.to + 120)
        : widget.fresh;
  }

  Future<void> _edit([HourSpan? old]) async {
    final span = await showBalanceDialog<HourSpan>(
      context: context,
      builder: (_) => _SpanDialog(old ?? _next, add: old == null),
    );
    if (span == null || !mounted) return;
    _set([
      for (final s in _spans ?? const <HourSpan>[])
        if (s != old) s,
      span,
    ]);
  }

  Future<void> _copy() async {
    final l10n = balanceL10n(context);
    final days = await showBalanceSheet<Set<int>>(
      context,
      title: l10n.hoursCopyTitle,
      subtitle: _dayName(context, widget.day),
      children: [_CopyDays(widget.day)],
    );
    if (days == null || !mounted) return;
    _change(
      context,
      widget.hours,
      _hours.copy(widget.day, days),
      l10n.hoursCopied(balanceDays(l10n, days.toList()..sort())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return ValueListenableBuilder(
      valueListenable: widget.hours,
      builder: (context, hours, _) {
        final spans = _spans, tail = hours.tail(widget.day);
        return BalanceFrame(
          title: _dayName(context, widget.day),
          host: widget.host,
          bar: widget.bar,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceButtons<_Mode>(
                options: {
                  _Mode.timed: l10n.hoursTimed,
                  _Mode.free: widget.homework
                      ? l10n.homeworkNone
                      : l10n.hoursFree,
                  if (widget.closes) _Mode.closed: l10n.hoursClosed,
                },
                value: spans == null
                    ? _Mode.free
                    : spans.isEmpty
                    ? _Mode.closed
                    : _Mode.timed,
                onChanged: _mode,
              ),
              const SizedBox(height: 20),
              _DayBar(hours, widget.day, homework: widget.homework),
              const SizedBox(height: 16),
              if (tail > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(l10n.hoursTailNote(minuteText(tail))),
                ),
              if (spans == null)
                Text(
                  widget.homework ? l10n.homeworkNoneNote : l10n.hoursFreeNote,
                )
              else if (spans.isEmpty)
                Text(l10n.hoursClosedNote)
              else ...[
                SettingsGroup(
                  children: [
                    for (final s in spans)
                      ListTile(
                        title: Text(_spanText(s)),
                        subtitle: s.overnight
                            ? Text(l10n.balanceOvernight)
                            : null,
                        onTap: () => _edit(s),
                        trailing: spans.length == 1 && !widget.closes
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: l10n.balanceWindowRemove,
                                onPressed: () => _change(
                                  context,
                                  widget.hours,
                                  hours.put(widget.day, [
                                    for (final x in spans)
                                      if (x != s) x,
                                  ]),
                                  l10n.hoursRemoved(_spanText(s)),
                                ),
                              ),
                      ),
                  ],
                ),
                SoftButton(
                  icon: Icons.add,
                  label: l10n.balanceWindowAdd,
                  onPressed: _edit,
                ),
              ],
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: Text(l10n.hoursCopy),
                onPressed: _copy,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SpanDialog extends StatefulWidget {
  const _SpanDialog(this.span, {required this.add});
  final HourSpan span;
  final bool add;

  @override
  State<_SpanDialog> createState() => _SpanDialogState();
}

class _SpanDialogState extends State<_SpanDialog> {
  late int _from = widget.span.from, _to = widget.span.end;

  Widget _field(String label, int value, ValueChanged<int> set) => PickField(
    label: label,
    value: minuteText(value),
    onTap: () async {
      final t = await pickClock(
        context,
        TimeOfDay(hour: value ~/ 60, minute: value % 60),
        title: label,
      );
      if (t != null && mounted) {
        setState(() => set(t.hour * 60 + t.minute));
      }
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final span = HourSpan.clock(_from, _to);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.add ? l10n.balanceWindowAdd : l10n.hoursEdit),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(l10n.balanceFrom, _from, (v) => _from = v),
            const SizedBox(height: 14),
            _field(l10n.balanceTo, _to, (v) => _to = v),
            if (span == null || span.overnight)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  span == null ? l10n.balanceWindowSame : l10n.balanceOvernight,
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: span == null
              ? null
              : () => Navigator.of(context).pop(span),
          child: Text(l10n.filesOk),
        ),
      ],
    );
  }
}

/// Kopyalanacak günler; Kopyala deyince seçimi döner.
class _CopyDays extends StatefulWidget {
  const _CopyDays(this.from);
  final int from;

  @override
  State<_CopyDays> createState() => _CopyDaysState();
}

class _CopyDaysState extends State<_CopyDays> {
  final _days = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, days) in [
              (l10n.balanceDaysSchool, const {1, 2, 3, 4, 5}),
              (l10n.balanceDaysWeekend, const {6, 7}),
              (l10n.hoursCopyAll, const {1, 2, 3, 4, 5, 6, 7}),
            ])
              ActionChip(
                label: Text(label),
                onPressed: () => setState(
                  () => _days
                    ..clear()
                    ..addAll(days)
                    ..remove(widget.from),
                ),
              ),
          ],
        ),
        const Divider(height: 28),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var d = 1; d <= 7; d++)
              if (d != widget.from)
                FilterChip(
                  label: Text(weekdayName(l10n, d)),
                  selected: _days.contains(d),
                  onSelected: (on) =>
                      setState(() => on ? _days.add(d) : _days.remove(d)),
                ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _days.isEmpty
              ? null
              : () => Navigator.of(context).pop(_days),
          child: Text(l10n.hoursCopyDo),
        ),
      ],
    );
  }
}
