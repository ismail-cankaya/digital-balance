import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../motion.dart';
import '../state.dart';
import '../widgets.dart';

/// Çubuktaki kişi seçimi; null: çubukta yalnız cihaz görünür.
typedef BalancePersonPick = ({String name, VoidCallback onTap});

/// Yönetilen cihazı gösteren üst çubuk; uygulama çizer.
typedef BalanceBar = Widget Function(
  BuildContext context,
  BalancePersonPick? person,
);

const _routeName = 'digital_balance';

/// Bu ekranların alt sayfası; [balancePopHome] hepsini birden kapatır.
Route<void> balanceRoute(WidgetBuilder builder) => MaterialPageRoute<void>(
  settings: const RouteSettings(name: _routeName),
  builder: builder,
);

/// Dijital dengenin ilk sayfasına döner.
void balancePopHome(BuildContext context) =>
    Navigator.of(context).popUntil((r) => r.settings.name != _routeName);

/// Alt sayfa: başlık, sabit çubuk ve kaydırılan içerik.
class BalanceFrame extends StatelessWidget {
  const BalanceFrame({
    super.key,
    required this.title,
    required this.host,
    required this.child,
    this.bar,
    this.person,
    this.bottom,
  });
  final String title;
  final BalanceHost host;
  final BalanceBar? bar;
  final BalancePersonPick? person;
  final Widget child;

  /// Altta sabit duran çubuk.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    bottomNavigationBar: bottom,
    body: host.activity(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bar case final b?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: b(context, person),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(width: 760, child: child),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Geniş yerde iki sütun, dar yerde önce [left] sonra [right].
class BalanceColumns extends StatelessWidget {
  const BalanceColumns({super.key, required this.left, required this.right});
  final List<Widget> left, right;

  static bool wide(double width) => width >= 600;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
      if (!wide(box.maxWidth)) return column([...left, ...right]);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: column(left)),
          const SizedBox(width: 16),
          Expanded(child: column(right)),
        ],
      );
    },
  );
}

/// Dar ekranda alttan açılan sayfa, geniş ekranda pencere.
Future<T?> showBalanceSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<Widget> children,
}) {
  Widget body(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: text.titleLarge)),
          if (subtitle case final s?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                s,
                style: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  if (MediaQuery.sizeOf(context).width < 600) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: body,
    );
  }
  return showBalanceDialog<T>(
    context: context,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: body(context),
      ),
    ),
  );
}

/// "Çalışma PC, Ece: 30 dk verildi".
void balanceDone(
  BuildContext context,
  BalanceHost host,
  String what, {
  String? person,
}) {
  final where = [
    if (host.name(context) case final n when n.isNotEmpty) n,
    ?person,
  ].join(', ');
  final messenger = ScaffoldMessenger.maybeOf(context)?..hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        where.isEmpty ? what : balanceL10n(context).doneAt(where, what),
      ),
    ),
  );
}

/// Yönetici Modu isteyen değişiklikler: aynı anda bir tane, sonunda nereye gittiği yazılır.
mixin BalanceChanges<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  BalanceHost get host;
  bool busy = false;

  Future<bool> change(
    Future<BalanceList> Function(BalanceApi api) f, {
    String? person,
    String? done,
  }) async {
    if (busy) return false;
    setState(() => busy = true);
    final n = ref.read(balanceProvider(host).notifier);
    final ok = await saveSetting(
      context,
      host,
      () => host.admin(context, () => n.change(f)),
    );
    if (mounted) {
      setState(() => busy = false);
      if (ok) {
        balanceDone(
          context,
          host,
          done ?? balanceL10n(context).doneSaved,
          person: person,
        );
      }
    }
    return ok;
  }
}
