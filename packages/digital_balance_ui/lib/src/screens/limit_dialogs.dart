part of 'person_page.dart';

// Süre ve saat pencereleri; seçimi döner, kaydetmez.

sealed class _LimitChoice {
  const _LimitChoice();
}

class _SaveHours extends _LimitChoice {
  const _SaveHours(this.windows, this.action);
  final List<BalanceWindow> windows;
  final BalanceAction action;
}

class _SaveHomework extends _LimitChoice {
  const _SaveHomework(this.windows);
  final List<BalanceWindow> windows;
}

class _SaveLimit extends _LimitChoice {
  const _SaveLimit(this.minutes, this.action, this.offDays, this.dayMinutes);

  /// null: bilgisayar günlere ayrı süre tutmuyor (5.6.3 öncesi).
  final List<int>? dayMinutes;

  /// null: bilgisayar uygulanmayan günleri bilmiyor (5.4 öncesi).
  final List<int>? offDays;
  final int minutes;
  final BalanceAction action;
}

class _SkipLimit extends _LimitChoice {
  const _SkipLimit(this.on);
  final bool on;
}

class _AskMore extends _LimitChoice {
  const _AskMore();
}

class _RemoveLimit extends _LimitChoice {
  const _RemoveLimit();
}

/// Pencerenin gösterdiği: kişinin sayfasında süre ile eylem ayrı satırdır. Gösterilmeyen değişmez.
enum _LimitPart { all, time, action }

/// Süre ve eylem seçimi. Uygulama kuralında durdurma ve kaldırma da buradadır.
class _LimitDialog extends StatefulWidget {
  const _LimitDialog({
    required this.actions,
    required this.account,
    required this.note,
    this.rule,
    this.app,
    this.canAsk = false,
    this.perDay = false,
    this.part = _LimitPart.all,
  });
  final bool canAsk, perDay;
  final _LimitPart part;
  final BalanceAccount account;
  final BalanceRule? rule;
  final BalanceApp? app;
  final List<BalanceAction> actions;

  /// Sınırın Yönetici Modu'na ya da kararan ekrana etkisi.
  final String note;

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late int _minutes = widget.rule?.minutes ?? (widget.app == null ? 120 : 60);
  late BalanceAction _action =
      widget.rule?.action ??
      (widget.account.shared || widget.account.kid
          ? BalanceAction.dim
          : BalanceAction.lock);
  late final Set<int> _off = {...?widget.rule?.offDays};
  late final _days = DayLimits.of(widget.rule, _minutes);

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final time = DurationField(
      key: const Key('balanceTime'),
      label: l10n.balanceTimeLabel,
      minutes: _minutes,
      onChanged: (m) => setState(() => _minutes = m),
    );
    return AlertDialog(
      scrollable: true,
      title: Text(
        l10n.balanceDialogTitle(widget.app?.name ?? widget.account.shortName),
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.part == _LimitPart.action)
              const SizedBox.shrink()
            else if (widget.perDay)
              DayLimitsPicker(
                value: _days,
                minutes: _minutes,
                onChanged: () => setState(() {}),
                child: time,
              )
            else
              time,
            const SizedBox(height: 16),
            if (widget.part != _LimitPart.time) ...[
              Text(
                l10n.balanceActionLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ChoiceButtons<BalanceAction>(
                options: {
                  for (final a in widget.actions) a: balanceActionText(l10n, a),
                },
                value: _action,
                onChanged: (a) => setState(() => _action = a),
              ),
              const SizedBox(height: 16),
              if (balanceActionHint(l10n, _action, app: widget.app != null)
                  case final hint?) ...[
                Text(hint),
                const SizedBox(height: 12),
              ],
            ],
            if (widget.account.now != null &&
                !widget.perDay &&
                widget.part != _LimitPart.action) ...[
              Text(
                l10n.balanceOffDays,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              WeekdayChips(
                days: _off,
                onToggle: (d, on) =>
                    setState(() => on ? _off.add(d) : _off.remove(d)),
              ),
              const SizedBox(height: 16),
            ],
            if (widget.app != null && widget.rule != null) ...[
              _RuleButtons(rule: widget.rule!, canAsk: widget.canAsk),
              const SizedBox(height: 16),
            ],
            if (widget.account.admin) ...[
              Text(
                widget.account.shared
                    ? l10n.balanceSharedAdminWarning
                    : l10n.balanceAdminWarning,
              ),
              const SizedBox(height: 12),
            ],
            Text(widget.note),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: widget.perDay && !_days.valid
              ? null
              : () => Navigator.of(context).pop(
                  widget.perDay
                      ? _SaveLimit(
                          _days.minutes(_minutes),
                          _action,
                          _days.offDays,
                          _days.dayMinutes,
                        )
                      : _SaveLimit(
                          _minutes,
                          _action,
                          widget.account.now == null
                              ? null
                              : (_off.toList()..sort()),
                          null,
                        ),
                ),
          child: Text(l10n.balanceSave),
        ),
      ],
    );
  }
}

/// Kuralın ek süre, durdurma ve kaldırma düğmeleri; iletişim kutusunu seçimle kapatır.
class _RuleButtons extends StatelessWidget {
  const _RuleButtons({required this.rule, required this.canAsk});
  final BalanceRule rule;
  final bool canAsk;

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    void pick(_LimitChoice c) => Navigator.of(context).pop(c);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (canAsk)
          SoftButton(
            label: l10n.balanceAskMore,
            onPressed: () => pick(const _AskMore()),
          ),
        SoftButton(
          label: rule.skipped ? l10n.balanceApplyAgain : l10n.balanceSkipToday,
          onPressed: () => pick(_SkipLimit(!rule.skipped)),
        ),
        SoftButton(
          label: rule.isHours
              ? l10n.balanceHoursRemove
              : l10n.balanceRemoveTitle,
          danger: true,
          onPressed: () => pick(const _RemoveLimit()),
        ),
      ],
    );
  }
}

/// Kullanım saatleri sayfasının altı: saat dışında ne olacağı, ek süre ve bugün uygulamama.
class _HoursExtra extends ConsumerWidget {
  const _HoursExtra({
    required this.host,
    required this.account,
    required this.note,
    required this.canAsk,
    required this.onAsk,
    required this.onSkip,
    required this.action,
    required this.onAction,
  });
  final BalanceHost host;
  final BalanceAccount account;
  final String note;
  final bool Function(BalanceRule r) canAsk;
  final void Function(BalanceRule r) onAsk, onSkip;
  final BalanceAction action;
  final ValueChanged<BalanceAction> onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    // Sayfa açıkken durum değişebilir.
    final rule = ref
        .watch(balanceProvider(host))
        .value
        ?.where((a) => a.sid == account.sid)
        .firstOrNull
        ?.hours;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTitle(l10n.balanceHoursActionLabel),
        ChoiceButtons<BalanceAction>(
          options: {
            for (final a
                in account.shared || account.kid
                    ? balanceSharedActions
                    : balanceActions(ref, host))
              a: balanceActionText(l10n, a),
          },
          value: action,
          onChanged: onAction,
        ),
        const SizedBox(height: 16),
        if (rule case final r?) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (canAsk(r))
                SoftButton(
                  label: l10n.balanceAskMore,
                  onPressed: () => onAsk(r),
                ),
              SoftButton(
                label: r.skipped
                    ? l10n.balanceApplyAgain
                    : l10n.balanceSkipToday,
                onPressed: () => onSkip(r),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (account.admin) ...[
          Text(
            account.shared
                ? l10n.balanceSharedAdminWarning
                : l10n.balanceAdminWarning,
          ),
          const SizedBox(height: 12),
        ],
        Text(note),
      ],
    );
  }
}

/// Düzenlenen bir kullanım saati.
class _Window {
  _Window(this.days, this.from, this.to);
  final Set<int> days;
  TimeOfDay from, to;

  static TimeOfDay _parse(String s) {
    final p = s.split(':').map(int.tryParse).toList();
    return TimeOfDay(
      hour: p.firstOrNull ?? 0,
      minute: p.length > 1 ? p[1] ?? 0 : 0,
    );
  }

  factory _Window.of(BalanceWindow w) =>
      _Window({...w.days}, _parse(w.from), _parse(w.to));

  bool get valid => days.isNotEmpty && from != to;
  bool get overnight => to.hour * 60 + to.minute < from.hour * 60 + from.minute;
  BalanceWindow get value => BalanceWindow(
    days: days.toList()..sort(),
    from: clockText(from),
    to: clockText(to),
  );
}

/// Bilgisayarın kullanım saatleri ve saat dolunca yapılacak eylem.
class _HoursDialog extends StatefulWidget {
  const _HoursDialog({
    required this.account,
    required this.note,
    required this.canAsk,
    this.homework,
  });
  final BalanceAccount account;
  final String note;
  final bool canAsk;

  /// Doluysa kullanım saati değil, ödev saati düzenlenir.
  final BalanceHomework? homework;

  @override
  State<_HoursDialog> createState() => _HoursDialogState();
}

class _HoursDialogState extends State<_HoursDialog> {
  static const _max = 20;
  late final List<_Window> _windows = [
    for (final w
        in widget.homework?.windows ??
            widget.account.hours?.windows ??
            const <BalanceWindow>[])
      _Window.of(w),
    if (widget.homework?.windows.isEmpty ?? widget.account.hours == null)
      _fresh(),
  ];
  late BalanceAction _action =
      widget.account.hours?.action ??
      (widget.account.shared || widget.account.kid
          ? BalanceAction.dim
          : BalanceAction.lock);

  _Window _fresh() => widget.homework == null
      ? _Window(
          {1, 2, 3, 4, 5, 6, 7},
          const TimeOfDay(hour: 9, minute: 0),
          const TimeOfDay(hour: 21, minute: 0),
        )
      : _Window(
          {1, 2, 3, 4, 5},
          const TimeOfDay(hour: 17, minute: 0),
          const TimeOfDay(hour: 18, minute: 0),
        );

  Widget _clock(String label, TimeOfDay value, ValueChanged<TimeOfDay> set) =>
      OutlinedButton(
        onPressed: () async {
          final t = await pickClock(context, value, title: label);
          if (t != null && mounted) setState(() => set(t));
        },
        child: Text('$label ${clockText(value)}'),
      );

  @override
  Widget build(BuildContext context) {
    final study = widget.homework;
    final l10n = balanceL10n(context);
    return AlertDialog(
      scrollable: true,
      title: Text(
        study == null
            ? l10n.balanceHoursDialog(widget.account.shortName)
            : l10n.homeworkDialog(widget.account.shortName),
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(study == null ? l10n.balanceHoursNote : l10n.homeworkNote),
            const SizedBox(height: 16),
            for (final w in _windows) ...[
              WeekdayChips(
                days: w.days,
                onToggle: (d, on) =>
                    setState(() => on ? w.days.add(d) : w.days.remove(d)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _clock(l10n.balanceFrom, w.from, (t) => w.from = t),
                  _clock(l10n.balanceTo, w.to, (t) => w.to = t),
                  if (_windows.length > 1)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.balanceWindowRemove,
                      onPressed: () => setState(() => _windows.remove(w)),
                    ),
                ],
              ),
              if (!w.valid || w.overnight)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    w.days.isEmpty
                        ? l10n.balanceWindowNoDay
                        : w.valid
                        ? l10n.balanceOvernight
                        : l10n.balanceWindowSame,
                  ),
                ),
              const Divider(height: 24),
            ],
            if (study == null)
              SoftButton(
                label: l10n.balanceSchoolNight,
                onPressed: () => setState(
                  () => _windows
                    ..clear()
                    ..addAll([
                      _Window(
                        {1, 2, 3, 4, 7},
                        const TimeOfDay(hour: 9, minute: 0),
                        const TimeOfDay(hour: 20, minute: 30),
                      ),
                      _Window(
                        {5, 6},
                        const TimeOfDay(hour: 9, minute: 0),
                        const TimeOfDay(hour: 22, minute: 0),
                      ),
                    ]),
                ),
              ),
            if (study == null)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: Text(l10n.balanceSchoolNightHint),
              ),
            if (_windows.length < _max)
              SoftButton(
                label: l10n.balanceWindowAdd,
                onPressed: () => setState(() => _windows.add(_fresh())),
              ),
            const SizedBox(height: 16),
            if (study != null) ...[
              if (study.windows.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SoftButton(
                      label: study.skipped
                          ? l10n.balanceApplyAgain
                          : l10n.balanceSkipToday,
                      onPressed: () =>
                          Navigator.of(context).pop(_SkipLimit(!study.skipped)),
                    ),
                    SoftButton(
                      label: l10n.homeworkRemove,
                      danger: true,
                      onPressed: () =>
                          Navigator.of(context).pop(const _SaveHomework([])),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ] else ...[
              Text(
                l10n.balanceHoursActionLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ChoiceButtons<BalanceAction>(
                options: {
                  for (final a
                      in widget.account.shared || widget.account.kid
                          ? balanceSharedActions
                          : BalanceAction.values)
                    a: balanceActionText(l10n, a),
                },
                value: _action,
                onChanged: (a) => setState(() => _action = a),
              ),
              const SizedBox(height: 16),
            ],
            if (widget.account.hours case final r? when study == null) ...[
              _RuleButtons(rule: r, canAsk: widget.canAsk),
              const SizedBox(height: 16),
            ],
            if (widget.account.admin) ...[
              Text(
                widget.account.shared
                    ? l10n.balanceSharedAdminWarning
                    : l10n.balanceAdminWarning,
              ),
              const SizedBox(height: 12),
            ],
            Text(widget.note),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _windows.every((w) => w.valid)
              ? () => Navigator.of(context).pop(
                  study == null
                      ? _SaveHours([for (final w in _windows) w.value], _action)
                      : _SaveHomework([for (final w in _windows) w.value]),
                )
              : null,
          child: Text(l10n.balanceSave),
        ),
      ],
    );
  }
}
