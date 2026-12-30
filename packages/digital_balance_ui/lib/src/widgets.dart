// Uygulamanın ayar satırlarıyla aynı görünen küçük parçalar. Uygulama ile bu paket birbirinin iç
// kodunu kullanmadığı için kopyadır; renkler uygulamanın temasındaki ColorScheme'den gelir.
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'host.dart';
import 'l10n.dart';
import 'motion.dart';

/// Ayarı kaydeder; kaydedilemezse nedeni bildirimle gösterir. Kaydedildiyse true.
Future<bool> saveSetting(
  BuildContext context,
  ErrorTexts host,
  Future<void> Function() save,
) async {
  final l10n = balanceL10n(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await save();
    return true;
  } catch (e) {
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          l10n.settingSaveFailed(host.errorText(l10n.localeName, e)),
        ),
      ),
    );
    return false;
  }
}

/// "Her gün", "Hafta içi" ya da "Pzt, Çar".
String balanceDays(BalanceLocalizations l10n, List<int> days) {
  if (days.length == 7) return l10n.automationEveryDay;
  if (days.length == 5 && days.every((d) => d <= 5)) {
    return l10n.automationWeekdays;
  }
  return days.map((d) => weekdayName(l10n, d)).join(', ');
}

/// Aramada büyük/küçük ve noktalı/noktasız ı ayrılmaz.
String foldForSearch(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i');

/// Onay penceresi; onaylanırsa true.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
  String? cancelLabel,
}) async {
  final l10n = balanceL10n(context);
  final ok = await showBalanceDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel ?? l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Haftanın gününün kısa adı; 1 pazartesi, 7 pazar. (5 Ocak 2026 pazartesidir.)
String weekdayName(BalanceLocalizations l10n, int d) =>
    DateFormat.E(l10n.localeName).format(DateTime(2026, 1, 4 + d));

/// Gün seçimi; [onToggle] seçimi [days] üzerinde değiştirir.
class WeekdayChips extends StatelessWidget {
  const WeekdayChips({super.key, required this.days, required this.onToggle});
  final Set<int> days;
  final void Function(int day, bool on) onToggle;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (var d = 1; d <= 7; d++)
        FilterChip(
          label: Text(weekdayName(balanceL10n(context), d)),
          selected: days.contains(d),
          onSelected: (on) => onToggle(d, on),
        ),
    ],
  );
}

/// "09:05".
String clockText(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

/// Sayfa içi küçük bölüm başlığı.
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
}

/// Ayar satırlarının kutusu; satırlar ince çizgiyle ayrılır.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final t?) GroupTitle(t),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, w) in children.indexed) ...[
                if (i > 0) const Divider(),
                w,
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Satır düzeni: solda ad ve açıklama, sağda [end]. Dar yerde ya da büyük yazıda [end] alta geçer.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.end,
    this.stackEnd = false,
    this.enabled = true,
  });
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? end;

  /// true: [end] her zaman alt satırda ve tam genişlikte.
  final bool stackEnd;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: text.titleSmall?.copyWith(
            color: enabled ? c.onSurface : c.onSurfaceVariant,
          ),
        ),
        if (subtitle case final s?)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              s,
              style: text.bodySmall?.copyWith(color: c.onSurfaceVariant),
            ),
          ),
      ],
    );
    final head = Row(
      children: [
        if (leading case final w?) ...[w, const SizedBox(width: 14)],
        Expanded(child: label),
        if (end case final w? when !stackEnd) ...[
          const SizedBox(width: 12),
          Flexible(flex: 0, child: w),
        ],
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: end != null && stackEnd
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [head, const SizedBox(height: 10), end!],
              )
            : head,
      ),
    );
  }
}

/// Yalnız gösterilen değer.
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    this.trailing,
  });
  final String title;
  final String? subtitle;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: SettingRow(
      title: title,
      subtitle: subtitle,
      end: Row(
        mainAxisSize: MainAxisSize.min,
        children: [ValueText(value), ?trailing],
      ),
    ),
  );
}

/// Satırın sağındaki değer; uzunsa ada yer bırakır.
class ValueText extends StatelessWidget {
  const ValueText(this.value, {super.key});
  final String value;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.42,
    ),
    child: Text(
      value,
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// Dokununca bir yere giden ya da pencere açan satır.
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.value,
    required this.onTap,
    this.selected = false,
  });
  final IconData? icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: SettingRow(
            leading: icon == null ? null : IconTileBox(icon!),
            title: title,
            subtitle: subtitle,
            enabled: onTap != null,
            end: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (value case final v?) ...[
                  ValueText(v),
                  const SizedBox(width: 8),
                ],
                Icon(Icons.chevron_right, color: c.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Aç/kapa satırı; [onChanged] null ise pasif.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: SettingRow(
        title: title,
        subtitle: subtitle,
        enabled: onChanged != null,
        end: ExcludeFocus(
          child: Switch(value: value, onChanged: onChanged),
        ),
      ),
    ),
  );
}

/// Birkaç seçenekten biri; seçenekler yan yana düğmelerdir.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String? subtitle;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide =
          box.maxWidth >= 560 &&
          MediaQuery.textScalerOf(context).scale(1) < 1.4;
      final buttons = ChoiceButtons<T>(
        options: options,
        value: value,
        onChanged: onChanged,
      );
      return SettingRow(
        title: title,
        subtitle: subtitle,
        stackEnd: !wide,
        end: wide ? SizedBox(width: 330, child: buttons) : buttons,
      );
    },
  );
}

/// Yan yana seçenek düğmeleri. Büyük yazıda ve yazılar düğmelere sığmayınca alt alta liste: kelime
/// ortasından bölünmez.
class ChoiceButtons<T> extends StatelessWidget {
  const ChoiceButtons({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// Her yazı, [width] genişliğindeki düğmesine en çok iki satırda ve kelimeler bütün olarak sığar.
  bool _fits(BuildContext context, double width) {
    // Düğmenin kenar boşluğu ve çizgisi.
    final room = width / options.length - 28;
    if (room <= 0) return false;
    for (final label in options.values) {
      final p = TextPainter(
        text: TextSpan(
          text: label,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 2,
      )..layout(maxWidth: room);
      final ok = !p.didExceedMaxLines && p.minIntrinsicWidth <= room;
      p.dispose();
      if (!ok) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) >= 1.4
      ? _list()
      : _NoIntrinsics(
          child: LayoutBuilder(
            builder: (context, box) =>
                _fits(context, box.maxWidth) ? _buttons() : _list(),
          ),
        );

  Widget _list() => RadioGroup<T>(
    groupValue: value,
    onChanged: (v) {
      if (v is T) onChanged(v);
    },
    child: Column(
      children: [
        for (final e in options.entries)
          RadioListTile<T>(
            value: e.key,
            contentPadding: EdgeInsets.zero,
            title: Text(e.value),
          ),
      ],
    ),
  );

  Widget _buttons() => SegmentedButton<T>(
    showSelectedIcon: false,
    expandedInsets: EdgeInsets.zero,
    segments: [
      for (final e in options.entries)
        ButtonSegment(
          value: e.key,
          label: Text(e.value, textAlign: TextAlign.center),
        ),
    ],
    selected: {value},
    onSelectionChanged: (s) => onChanged(s.first),
  );
}

/// [LayoutBuilder] doğal boyutunu bildiremez, `AlertDialog` ise sorar: 0 yanıtlar. Pencerenin
/// genişliği içeriğindeki `SizedBox`'tan gelir.
class _NoIntrinsics extends SingleChildRenderObjectWidget {
  const _NoIntrinsics({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNoIntrinsics();
}

class _RenderNoIntrinsics extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
  @override
  double computeMinIntrinsicHeight(double width) => 0;
  @override
  double computeMaxIntrinsicHeight(double width) => 0;
}

/// Sağında düğmesi olan satır. [disabledReason] verilirse düğme pasif ve neden yazılır.
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.label,
    required this.onPressed,
    this.danger = false,
    this.disabledReason,
  });
  final String title;
  final String? subtitle;
  final String label;
  final VoidCallback? onPressed;
  final bool danger;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) => SettingRow(
    title: title,
    subtitle: disabledReason ?? subtitle,
    enabled: disabledReason == null,
    end: SoftButton(
      label: label,
      danger: danger,
      onPressed: disabledReason == null ? onPressed : null,
    ),
  );
}

/// İkincil düğme: seçili renginde, tehlikeli eylemde hata renginde zemin.
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
    this.semanticLabel,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;

  /// Ekran okuyucu için daha açık ad (ör. "Salon PC: İptal et").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final style = FilledButton.styleFrom(
      backgroundColor: danger ? c.errorContainer : c.secondaryContainer,
      foregroundColor: danger ? c.error : c.onSecondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 14),
    );
    final text = Text(label, semanticsLabel: semanticLabel);
    return icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: text)
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: text,
          );
  }
}

/// Satır başındaki kare zeminli simge.
class IconTileBox extends StatelessWidget {
  const IconTileBox(this.icon, {super.key, this.size = 40, this.active = true});
  final IconData icon;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: active ? c.secondaryContainer : c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: size * 0.5,
        color: active ? c.onSecondaryContainer : c.onSurfaceVariant,
      ),
    );
  }
}

const _alphabet = 'abcçdefgğhıijklmnoöpqrsştuüvwxyz';

/// Türkçe alfabeye göre, büyük/küçük harf ayırmadan karşılaştırır.
int compareTurkish(String a, String b) {
  final x = _lower(a), y = _lower(b);
  for (var i = 0; i < x.length && i < y.length; i++) {
    if (x[i] == y[i]) continue;
    final p = _alphabet.indexOf(x[i]), q = _alphabet.indexOf(y[i]);
    // Harf olmayan (sayı, imler) önce gelir.
    if (p >= 0 && q >= 0) return p.compareTo(q);
    if (p >= 0 || q >= 0) return p >= 0 ? 1 : -1;
    return x.codeUnitAt(i).compareTo(y.codeUnitAt(i));
  }
  final c = x.length.compareTo(y.length);
  return c != 0 ? c : a.compareTo(b);
}

String _lower(String s) =>
    s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
