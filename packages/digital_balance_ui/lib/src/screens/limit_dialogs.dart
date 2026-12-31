part of 'person_page.dart';

// Süre penceresi seçimi döner, kaydetmez. Saatler hours_page.dart sayfasındadır.

sealed class _LimitChoice {
  const _LimitChoice();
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
          label: l10n.balanceRemoveTitle,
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

/// Ödev saatleri sayfasının altı: bugün uygulamama.
class _HomeworkExtra extends ConsumerWidget {
  const _HomeworkExtra({
    required this.host,
    required this.sid,
    required this.onSkip,
  });
  final BalanceHost host;
  final String sid;
  final ValueChanged<bool> onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    final h = ref
        .watch(balanceProvider(host))
        .value
        ?.where((a) => a.sid == sid)
        .firstOrNull
        ?.homework;
    if (h == null || h.windows.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SoftButton(
        label: h.skipped ? l10n.balanceApplyAgain : l10n.balanceSkipToday,
        onPressed: () => onSkip(!h.skipped),
      ),
    );
  }
}
