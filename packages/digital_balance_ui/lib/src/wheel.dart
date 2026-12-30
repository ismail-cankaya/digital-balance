// Kaydırılan silindirle süre, saat ve tarih seçimi. Dokunma, fare tekerleği, klavye (oklar, Page Up/Down,
// Home/End, rakamlar, Enter) ve ekran okuyucuyla çalışır.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'motion.dart';
import 'text.dart';
import 'widgets.dart';

/// Tek silindir. [loop]: sondan başa döner.
class Wheel extends StatefulWidget {
  const Wheel({
    super.key,
    required this.label,
    required this.values,
    required this.value,
    required this.onChanged,
    this.text,
    this.loop = false,
    this.autofocus = false,
  });
  final String label;
  final List<int> values;
  final int value;
  final ValueChanged<int> onChanged;

  /// Değerin yazılışı; verilmezse sayının kendisi.
  final String Function(int v)? text;
  final bool loop, autofocus;

  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  late int _value = widget.value;
  late var _controller = _fresh();
  final _focus = FocusNode();

  /// Süren kaydırmanın hedefi; art arda basılan tuşlar ondan sayar.
  int? _target;
  var _typed = '';
  var _typedAt = Duration.zero;

  FixedExtentScrollController _fresh() => FixedExtentScrollController(
    initialItem: widget.values.indexOf(widget.value),
  );

  @override
  void didUpdateWidget(Wheel old) {
    super.didUpdateWidget(old);
    if (listEquals(old.values, widget.values) && widget.value == _value) return;
    final before = _controller;
    // Eski silindir bu karenin sonunda ağaçtan çıkar.
    WidgetsBinding.instance.addPostFrameCallback((_) => before.dispose());
    _value = widget.value;
    _target = null;
    _controller = _fresh();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _text(int v) => widget.text?.call(v) ?? '$v';

  void _go(int item) {
    final to = widget.loop ? item : item.clamp(0, widget.values.length - 1);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToItem(to);
      return;
    }
    _target = to;
    _controller
        .animateToItem(
          to,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
        )
        .whenComplete(() {
          if (_target == to) _target = null;
        });
  }

  void _step(int by) => _go((_target ?? _controller.selectedItem) + by);

  void _goValue(int v) {
    final n = widget.values.length;
    final now = _target ?? _controller.selectedItem;
    var by = widget.values.indexOf(v) - now % n;
    // Dönen silindirde kısa yoldan gidilir.
    if (widget.loop && by.abs() > n / 2) by -= by.sign * n;
    _go(now + by);
  }

  void _type(String digit, Duration at) {
    if (at - _typedAt > const Duration(seconds: 1)) _typed = '';
    _typedAt = at;
    final longest = widget.values
        .map((v) => '$v'.length)
        .fold(2, (a, b) => a > b ? a : b);
    for (final s in {_typed + digit, digit}) {
      final v = int.parse(s);
      final known = s.length <= longest && widget.values.contains(v);
      if (known || widget.values.any((x) => '$x'.startsWith(s))) {
        _typed = s;
        if (known) _goValue(v);
        return;
      }
    }
    // Baştaki sıfır: "05".
    _typed = digit == '0' ? digit : '';
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    switch (e.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _step(-1);
      case LogicalKeyboardKey.arrowDown:
        _step(1);
      case LogicalKeyboardKey.pageUp:
        _step(-5);
      case LogicalKeyboardKey.pageDown:
        _step(5);
      case LogicalKeyboardKey.home:
        _goValue(widget.values.first);
      case LogicalKeyboardKey.end:
        _goValue(widget.values.last);
      default:
        final c = e.character;
        if (c == null || !RegExp(r'^[0-9]$').hasMatch(c)) {
          return KeyEventResult.ignored;
        }
        _type(c, e.timeStamp);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.headlineSmall;
    final scaler = MediaQuery.textScalerOf(context);
    final extent = (scaler.scale(style?.fontSize ?? 24) * 1.6).clamp(
      44.0,
      96.0,
    );
    final few =
        scaler.scale(1) >= 1.4 || MediaQuery.sizeOf(context).height < 480;
    final items = [
      for (final v in widget.values)
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_text(v), style: style, maxLines: 1),
          ),
        ),
    ];
    final at = widget.values.indexOf(_value), n = items.length;
    String? near(int by) => widget.loop
        ? _text(widget.values[(at + by) % n])
        : at + by >= 0 && at + by < n
        ? _text(widget.values[at + by])
        : null;
    final before = near(-1), after = near(1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          container: true,
          slider: true,
          label: widget.label,
          value: _text(_value),
          increasedValue: after,
          decreasedValue: before,
          onIncrease: after == null ? null : () => _step(1),
          onDecrease: before == null ? null : () => _step(-1),
          child: Focus(
            focusNode: _focus,
            autofocus: widget.autofocus,
            onKeyEvent: _onKey,
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                _focus.requestFocus();
                final middle = extent * (few ? 3 : 5) / 2;
                final by = ((d.localPosition.dy - middle) / extent).round();
                if (by != 0) _step(by);
              },
              child: SizedBox(
                height: extent * (few ? 3 : 5),
                child: Stack(
                  children: [
                    Center(
                      child: ListenableBuilder(
                        listenable: _focus,
                        builder: (_, _) => Container(
                          height: extent,
                          decoration: BoxDecoration(
                            color: c.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                _focus.hasFocus &&
                                    FocusManager.instance.highlightMode ==
                                        FocusHighlightMode.traditional
                                ? Border.all(color: c.primary, width: 2)
                                : null,
                          ),
                        ),
                      ),
                    ),
                    ExcludeSemantics(
                      child: ScrollConfiguration(
                        // Fareyle de sürüklenir; kaydırma çubuğu çizilmez.
                        behavior: ScrollConfiguration.of(context).copyWith(
                          scrollbars: false,
                          dragDevices: PointerDeviceKind.values.toSet(),
                        ),
                        child: ListWheelScrollView.useDelegate(
                          key: ObjectKey(_controller),
                          controller: _controller,
                          physics: const FixedExtentScrollPhysics(),
                          itemExtent: extent,
                          diameterRatio: 1.8,
                          overAndUnderCenterOpacity: 0.45,
                          onSelectedItemChanged: (i) {
                            final v = widget.values[i];
                            if (v == _value) return;
                            setState(() => _value = v);
                            widget.onChanged(v);
                          },
                          childDelegate: widget.loop
                              ? ListWheelChildLoopingListDelegate(
                                  children: items,
                                )
                              : ListWheelChildListDelegate(children: items),
                        ),
                      ),
                    ),
                    // Tekerleğin her tıkı bir değerdir; arkadaki pencere kaymaz.
                    Positioned.fill(
                      child: Listener(
                        behavior: HitTestBehavior.translucent,
                        onPointerSignal: (e) {
                          if (e is! PointerScrollEvent ||
                              e.scrollDelta.dy == 0) {
                            return;
                          }
                          GestureBinding.instance.pointerSignalResolver
                              .register(
                                e,
                                (_) => _step(e.scrollDelta.dy.sign.toInt()),
                              );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

List<int> _range(int from, int to) => [for (var i = from; i <= to; i++) i];

/// Saat ve dakika silindirleri; toplam [min] ile [max] dakika arasında kalır.
class DurationWheels extends StatefulWidget {
  const DurationWheels({
    super.key,
    required this.minutes,
    this.min = 1,
    this.max = 24 * 60,
    required this.onChanged,
  });
  final int minutes, min, max;
  final ValueChanged<int> onChanged;

  @override
  State<DurationWheels> createState() => _DurationWheelsState();
}

class _DurationWheelsState extends State<DurationWheels> {
  // Seçilen dakika saklanır: saat 24'ten geri gelince yeniden görünür.
  late int _h = widget.minutes ~/ 60, _m = widget.minutes % 60;

  int get _from => _h == widget.min ~/ 60 ? widget.min % 60 : 0;
  int get _to => _h == widget.max ~/ 60 ? widget.max % 60 : 59;

  void _set(VoidCallback f) {
    setState(f);
    widget.onChanged(_h * 60 + _m.clamp(_from, _to));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return Row(
      children: [
        Expanded(
          child: Wheel(
            label: l10n.balanceHoursLabel,
            autofocus: true,
            values: _range(widget.min ~/ 60, widget.max ~/ 60),
            value: _h,
            onChanged: (v) => _set(() => _h = v),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Wheel(
            label: l10n.balanceMinutesLabel,
            values: _range(_from, _to),
            value: _m.clamp(_from, _to),
            loop: _to - _from == 59,
            onChanged: (v) => _set(() => _m = v),
          ),
        ),
      ],
    );
  }
}

/// Silindirli pencere. [none] verilirse seçimsiz kapatan düğmenin adı ve döndürdüğü değerdir.
class _WheelDialog<T> extends StatelessWidget {
  const _WheelDialog({
    required this.title,
    required this.wheels,
    required this.result,
    this.none,
  });
  final String title;
  final Widget wheels;
  final T Function() result;
  final (String, T)? none;

  @override
  Widget build(BuildContext context) {
    void ok() => Navigator.of(context).pop(result());
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(title),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.enter): ok,
                const SingleActivator(LogicalKeyboardKey.numpadEnter): ok,
              },
              child: wheels,
            ),
            if (none case (final label, final value)) ...[
              const SizedBox(height: 16),
              SoftButton(
                label: label,
                onPressed: () => Navigator.of(context).pop(value),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(balanceL10n(context).cancel),
        ),
        FilledButton(onPressed: ok, child: Text(balanceL10n(context).filesOk)),
      ],
    );
  }
}

/// Süre seçtirir, dakika döner; vazgeçilirse null. [none] verilirse o adla bir düğme çıkar ve 0 döner.
Future<int?> pickDuration(
  BuildContext context, {
  required String title,
  required int minutes,
  int max = 24 * 60,
  String? none,
}) {
  var value = minutes.clamp(1, max);
  return showBalanceDialog<int>(
    context: context,
    builder: (_) => _WheelDialog<int>(
      title: title,
      result: () => value,
      none: none == null ? null : (none, 0),
      wheels: DurationWheels(
        minutes: value,
        max: max,
        onChanged: (v) => value = v,
      ),
    ),
  );
}

/// 24 saatlik saat seçimi; vazgeçilirse null.
Future<TimeOfDay?> pickClock(
  BuildContext context,
  TimeOfDay initial, {
  String? title,
}) {
  final l10n = balanceL10n(context);
  var hour = initial.hour, minute = initial.minute;
  String two(int v) => v.toString().padLeft(2, '0');
  return showBalanceDialog<TimeOfDay>(
    context: context,
    builder: (_) => _WheelDialog<TimeOfDay>(
      title: title ?? l10n.balanceHoursLabel,
      result: () => TimeOfDay(hour: hour, minute: minute),
      wheels: Row(
        children: [
          Expanded(
            child: Wheel(
              label: l10n.balanceHoursLabel,
              autofocus: true,
              values: _range(0, 23),
              value: hour,
              text: two,
              loop: true,
              onChanged: (v) => hour = v,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wheel(
              label: l10n.balanceMinutesLabel,
              values: _range(0, 59),
              value: minute,
              text: two,
              loop: true,
              onChanged: (v) => minute = v,
            ),
          ),
        ],
      ),
    ),
  );
}

/// [first] ile [last] arasında bir gün; vazgeçilirse null.
Future<DateTime?> pickDate(
  BuildContext context, {
  required String title,
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) {
  var value = initial;
  return showBalanceDialog<DateTime>(
    context: context,
    builder: (_) => _WheelDialog<DateTime>(
      title: title,
      result: () => value,
      wheels: _DateWheels(
        initial: initial,
        first: first,
        last: last,
        onChanged: (v) => value = v,
      ),
    ),
  );
}

class _DateWheels extends StatefulWidget {
  const _DateWheels({
    required this.initial,
    required this.first,
    required this.last,
    required this.onChanged,
  });
  final DateTime initial, first, last;
  final ValueChanged<DateTime> onChanged;

  @override
  State<_DateWheels> createState() => _DateWheelsState();
}

class _DateWheelsState extends State<_DateWheels> {
  late int _y = widget.initial.year,
      _m = widget.initial.month,
      _d = widget.initial.day;

  bool _at(DateTime t, int month) => t.year == _y && t.month == month;
  List<int> get _months => _range(
    _y == widget.first.year ? widget.first.month : 1,
    _y == widget.last.year ? widget.last.month : 12,
  );
  int get _month => _m.clamp(_months.first, _months.last);
  List<int> get _days => _range(
    _at(widget.first, _month) ? widget.first.day : 1,
    _at(widget.last, _month)
        ? widget.last.day
        : DateUtils.getDaysInMonth(_y, _month),
  );
  int get _day => _d.clamp(_days.first, _days.last);

  void _set(VoidCallback f) {
    setState(f);
    widget.onChanged(DateTime(_y, _month, _day));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final month = DateFormat('LLLL', l10n.localeName);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Wheel(
            label: l10n.pickDay,
            autofocus: true,
            values: _days,
            value: _day,
            onChanged: (v) => _set(() => _d = v),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: Wheel(
            label: l10n.pickMonth,
            values: _months,
            value: _month,
            text: (m) => month.format(DateTime(2026, m)),
            onChanged: (v) => _set(() => _m = v),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Wheel(
            label: l10n.pickYear,
            values: _range(widget.first.year, widget.last.year),
            value: _y,
            onChanged: (v) => _set(() => _y = v),
          ),
        ),
      ],
    );
  }
}

/// Dokununca seçim penceresi açan alan.
class PickField extends StatelessWidget {
  const PickField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = Icons.schedule,
  });
  final String label, value;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: Icon(icon),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(value),
        ),
      ),
    ),
  );
}

/// [PickField] ile süre; [none] verilirse 0 o adla görünür ve seçilebilir.
class DurationField extends StatelessWidget {
  const DurationField({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
    this.none,
  });
  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;
  final String? none;

  @override
  Widget build(BuildContext context) => PickField(
    label: label,
    value: minutes == 0 && none != null
        ? none!
        : balanceTime(balanceL10n(context), Duration(minutes: minutes)),
    onTap: () async {
      final m = await pickDuration(
        context,
        title: label,
        minutes: minutes == 0 ? 60 : minutes,
        none: none,
      );
      if (m != null && context.mounted) onChanged(m);
    },
  );
}
