import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../motion.dart';
import '../phone_limit.dart';
import '../text.dart';
import '../wheel.dart';
import '../widgets.dart';
import 'child_mode.dart' show ChildModeApp;
import 'day_limits.dart';
import 'frame.dart';
import 'give_time.dart';
import 'person_page.dart' show PersonMeter;

/// Bir telefonun günlük süresi: bugün kalan, süre verme ve kurallar.
class PhoneLimitView extends ConsumerStatefulWidget {
  const PhoneLimitView({
    super.key,
    required this.host,
    this.top,
    this.padding = EdgeInsets.zero,
  });
  final BalanceHost host;
  final Widget? top;
  final EdgeInsets padding;

  @override
  ConsumerState<PhoneLimitView> createState() => _PhoneLimitViewState();
}

class _PhoneLimitViewState extends ConsumerState<PhoneLimitView> {
  bool _busy = false;
  BalanceHost get host => widget.host;

  Future<void> _change(
    Future<PhoneLimit> Function(PhoneLimitApi api) f, {
    String? done,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final n = ref.read(phoneLimitProvider(host).notifier);
    final ok = await saveSetting(context, host, () => n.change(f));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) balanceDone(context, host, done ?? balanceL10n(context).doneSaved);
  }

  Future<void> _set(
    PhoneLimit s, {
    List<int>? days,
    (int, int)? hours,
    Set<String>? apps,
  }) => _change(
    (api) => api.set(
      days: days ?? s.days,
      from: hours?.$1 ?? s.from,
      to: hours?.$2 ?? s.to,
      apps: apps ?? s.apps,
    ),
  );

  Future<void> _give(int minutes) => _change(
    (api) => api.give(minutes),
    done: balanceL10n(context)
        .doneGiven(giveTimeText(balanceL10n(context), minutes)),
  );

  Future<void> _giveOther() async {
    final l10n = balanceL10n(context);
    final m = await showGiveTime(
      context,
      title: l10n.phoneLimitGive,
      subtitle: l10n.giveWhere(host.name(context)),
      max: 24 * 60,
    );
    if (m != null && mounted) await _give(m);
  }

  Future<void> _editDays(PhoneLimit s) async {
    final days = await showBalanceDialog<List<int>>(
      context: context,
      builder: (_) => _DaysDialog(s.days),
    );
    if (days != null && mounted) await _set(s, days: days);
  }

  Future<void> _editHours(PhoneLimit s) async {
    final hours = await showBalanceDialog<(int, int)>(
      context: context,
      builder: (_) => _HoursDialog(s),
    );
    if (hours != null && mounted) await _set(s, hours: hours);
  }

  Future<void> _editApps(PhoneLimit s) async {
    final apps = await Navigator.of(context).push(
      MaterialPageRoute<Set<String>>(
        builder: (_) => PhoneAppsPage(
          selected: s.apps,
          load: ref.read(phoneLimitProvider(host).notifier).apps,
        ),
      ),
    );
    if (apps != null && mounted) await _set(s, apps: apps);
  }

  List<Widget> _content(BuildContext context, PhoneLimit s) {
    final l10n = balanceL10n(context);
    if (!s.allowed) {
      return [
        SettingsGroup(
          children: [
            SettingRow(
              leading: const IconTileBox(Icons.lock_outline, active: false),
              title: l10n.phoneLimitOff,
              subtitle: l10n.phoneLimitOffHow,
            ),
          ],
        ),
      ];
    }
    return [
      if (!s.access)
        SettingsGroup(
          children: [
            SettingRow(
              leading: const IconTileBox(Icons.warning_amber, active: false),
              title: l10n.phoneLimitNoAccess,
              subtitle: l10n.phoneLimitNoAccessHow,
            ),
          ],
        ),
      _Today(s, busy: _busy, give: _give, giveOther: _giveOther),
      SettingsGroup(
        children: [
          NavRow(
            title: l10n.phoneLimitDaily,
            value: phoneDaysText(l10n, s.days),
            onTap: _busy ? null : () => _editDays(s),
          ),
          NavRow(
            title: l10n.balanceHoursTitle,
            value: s.hasHours
                ? '${_clock(s.from)}–${_clock(s.to)}'
                : l10n.phoneLimitAllDay,
            onTap: _busy ? null : () => _editHours(s),
          ),
          NavRow(
            title: l10n.phoneLimitApps,
            subtitle: l10n.phoneLimitAppsHint,
            value: l10n.phoneChildAppsCount(s.apps.length),
            onTap: _busy ? null : () => _editApps(s),
          ),
          if (s.on)
            SwitchRow(
              title: l10n.phoneLimitFree,
              value: s.free,
              onChanged: _busy ? null : (on) => _change((api) => api.free(on)),
            ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final state = ref.watch(phoneLimitProvider(host));
    final s = state.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?widget.top,
        Expanded(
          child: s != null
              ? ListView(
                  padding: widget.padding + const EdgeInsets.only(bottom: 24),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _content(context, s),
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: state.hasError
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                host.errorText(l10n.localeName, state.error!),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              SoftButton(
                                label: l10n.retry,
                                onPressed: () =>
                                    ref.invalidate(phoneLimitProvider(host)),
                              ),
                            ],
                          ),
                        )
                      : const CircularProgressIndicator(),
                ),
        ),
      ],
    );
  }
}

String _clock(int m) => clockText(TimeOfDay(hour: m ~/ 60, minute: m % 60));

/// "1 sa", "Hafta içi: 1 sa · Cmt, Paz: 2 sa" ya da "Sınır yok".
String phoneDaysText(BalanceLocalizations l10n, List<int> days) {
  String time(int m) =>
      m == 0 ? l10n.balanceDayFree : balanceTime(l10n, Duration(minutes: m));
  final groups = <int, List<int>>{};
  for (final (i, m) in days.indexed) {
    (groups[m] ??= []).add(i + 1);
  }
  return groups.length == 1
      ? time(days.first)
      : [
          for (final MapEntry(key: m, value: d) in groups.entries)
            '${balanceDays(l10n, d)}: ${time(m)}',
        ].join(' · ');
}

class _Today extends StatelessWidget {
  const _Today(
    this.s, {
    required this.busy,
    required this.give,
    required this.giveOther,
  });
  final PhoneLimit s;
  final bool busy;
  final ValueChanged<int> give;
  final VoidCallback giveOther;

  static const _short = 15;

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final head = !s.on
        ? l10n.balanceNoLimit
        : s.free
        ? l10n.balanceNowDayOff
        : s.outside
        ? l10n.phoneLimitOutside(_clock(s.from))
        : s.over
        ? l10n.balanceOver
        : switch (s.left) {
            final left? => l10n.balanceLeft(
              balanceTime(l10n, left, roundUp: true),
            ),
            null => l10n.balanceNowDayOff,
          };
    final used = balanceTime(l10n, s.used);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(head, style: text.headlineSmall),
              if (s.on) ...[
                if (s.today > 0 && !s.free) ...[
                  const SizedBox(height: 12),
                  PersonMeter((s.used.inSeconds / (s.today * 60)).clamp(0, 1)),
                ],
                const SizedBox(height: 8),
                Text(
                  s.today > 0
                      ? l10n.todayUsedOf(
                          used,
                          balanceTime(l10n, Duration(minutes: s.today)),
                        )
                      : l10n.todayUsed(used),
                  style: muted,
                ),
                if (!s.free && s.left != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: busy ? null : () => give(_short),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(
                            l10n.giveTime(
                              balanceTime(
                                l10n,
                                const Duration(minutes: _short),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SoftButton(
                          label: l10n.quickGiveOther,
                          onPressed: busy ? null : giveOther,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Günlük süre; yedi günün dakikalarını döner.
class _DaysDialog extends StatefulWidget {
  const _DaysDialog(this.days);
  final List<int> days;
  @override
  State<_DaysDialog> createState() => _DaysDialogState();
}

class _DaysDialogState extends State<_DaysDialog> {
  late final bool _has = widget.days.any((m) => m > 0);
  late final _days = _has
      ? DayLimits.days([...widget.days])
      : DayLimits.of(null, 120);
  late int _minutes = widget.days.firstWhere((m) => m > 0, orElse: () => 120);

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.phoneLimitDaily),
      content: SizedBox(
        width: 420,
        child: DayLimitsPicker(
          value: _days,
          minutes: _minutes,
          onChanged: () => setState(() {}),
          child: DurationField(
            label: l10n.balanceTimeLabel,
            minutes: _minutes,
            onChanged: (m) => setState(() => _minutes = m),
          ),
        ),
      ),
      actions: _actions(
        context,
        remove: _has ? () => Navigator.pop(context, List.filled(7, 0)) : null,
        save: _days.valid
            ? () => Navigator.pop(
                context,
                _days.same ? List.filled(7, _minutes) : _days.dayMinutes,
              )
            : null,
      ),
    );
  }
}

/// Kullanım saatleri; başlangıç ve bitişi dakika olarak döner.
class _HoursDialog extends StatefulWidget {
  const _HoursDialog(this.s);
  final PhoneLimit s;
  @override
  State<_HoursDialog> createState() => _HoursDialogState();
}

class _HoursDialogState extends State<_HoursDialog> {
  late int _from = widget.s.hasHours ? widget.s.from : 8 * 60;
  late int _to = widget.s.hasHours ? widget.s.to : 21 * 60;

  Widget _field(String label, int value, ValueChanged<int> set) => PickField(
    label: label,
    value: _clock(value),
    icon: Icons.schedule,
    onTap: () async {
      final t = await pickClock(
        context,
        TimeOfDay(hour: value ~/ 60, minute: value % 60),
        title: label,
      );
      if (t != null && mounted) setState(() => set(t.hour * 60 + t.minute));
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.balanceHoursTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(l10n.balanceFrom, _from, (v) => _from = v),
            const SizedBox(height: 12),
            _field(l10n.balanceTo, _to, (v) => _to = v),
            const SizedBox(height: 12),
            Text(
              _from == _to ? l10n.balanceWindowSame : l10n.phoneLimitHoursNote,
            ),
          ],
        ),
      ),
      actions: _actions(
        context,
        remove: widget.s.hasHours ? () => Navigator.pop(context, (0, 0)) : null,
        save: _from == _to ? null : () => Navigator.pop(context, (_from, _to)),
      ),
    );
  }
}

List<Widget> _actions(
  BuildContext context, {
  required VoidCallback? remove,
  required VoidCallback? save,
}) {
  final l10n = balanceL10n(context);
  return [
    if (remove != null)
      TextButton(onPressed: remove, child: Text(l10n.balanceRemove)),
    TextButton(
      onPressed: () => Navigator.pop(context),
      child: Text(l10n.cancel),
    ),
    FilledButton(onPressed: save, child: Text(l10n.balanceSave)),
  ];
}

/// Süre dolunca da açılacak uygulamalar; kaydedince seçimi döner.
class PhoneAppsPage extends StatefulWidget {
  const PhoneAppsPage({super.key, required this.selected, required this.load});
  final Set<String> selected;
  final Future<List<ChildModeApp>> Function() load;
  @override
  State<PhoneAppsPage> createState() => _PhoneAppsPageState();
}

class _PhoneAppsPageState extends State<PhoneAppsPage> {
  late final _selected = {...widget.selected};
  late Future<List<ChildModeApp>> _apps = _load();
  var _query = '';

  Future<List<ChildModeApp>> _load() async =>
      [...await widget.load()]
        ..sort((a, b) => compareTurkish(a.label, b.label));

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final q = foldForSearch(_query.trim());
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.phoneLimitApps),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: () => Navigator.pop(context, _selected),
              child: Text(l10n.balanceSave),
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _apps,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: SoftButton(
                label: l10n.retry,
                onPressed: () => setState(() => _apps = _load()),
              ),
            );
          }
          final shown = [
            for (final a in snap.data!)
              if (foldForSearch(a.label).contains(q)) a,
          ];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.phoneChildSearch,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: shown.length,
                  itemBuilder: (_, i) => SwitchRow(
                    key: ValueKey(shown[i].package),
                    title: shown[i].label,
                    value: _selected.contains(shown[i].package),
                    onChanged: (on) => setState(
                      () => on
                          ? _selected.add(shown[i].package)
                          : _selected.remove(shown[i].package),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
