import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../widgets.dart';
import 'app_picker.dart';

String balanceCategoryName(BalanceLocalizations l10n, BalanceCategory? c) =>
    switch (c) {
      BalanceCategory.game => l10n.categoryGame,
      BalanceCategory.video => l10n.categoryVideo,
      BalanceCategory.chat => l10n.categoryChat,
      BalanceCategory.study => l10n.categoryStudy,
      null => l10n.categoryNone,
    };

/// Sınır konacak kategoriyi seçtirir; vazgeçilirse null.
Future<BalanceApp?> pickBalanceCategory(BuildContext context) =>
    showDialog<BalanceApp>(
      context: context,
      builder: (context) {
        final l10n = balanceL10n(context);
        return SimpleDialog(
          title: Text(l10n.categoryLimit),
          children: [
            for (final c in BalanceCategory.values)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(
                  BalanceApp(id: c.appId, name: balanceCategoryName(l10n, c)),
                ),
                child: Text(balanceCategoryName(l10n, c)),
              ),
          ],
        );
      },
    );

/// Uygulamaların kategorileri (5.6.10): bugün kullanılanlar ve elle seçilenler.
class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key, required this.host});
  final BalanceHost host;

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  bool _busy = false;

  Future<void> _pick(BalanceApp app, {required bool manual}) async {
    final l10n = balanceL10n(context);
    final f = await showDialog<Future<BalanceList> Function(BalanceApi)>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(app.name),
        children: [
          for (final c in [...BalanceCategory.values, null])
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.of(context)
                      .pop((BalanceApi api) => api.category(app.id, c)),
              child: Text(balanceCategoryName(l10n, c)),
            ),
          if (manual)
            SimpleDialogOption(
              onPressed: () => Navigator.of(
                context,
              ).pop((BalanceApi api) => api.category(app.id, null, auto: true)),
              child: Text(l10n.categoryAuto),
            ),
        ],
      ),
    );
    if (f == null || !mounted || _busy) return;
    setState(() => _busy = true);
    final n = ref.read(balanceProvider(widget.host).notifier);
    await saveSetting(
      context,
      widget.host,
      () => widget.host.admin(context, () => n.change(f)),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final list = ref.watch(balanceProvider(widget.host)).value;
    final manual = {
      for (final x in list?.categorized ?? const <BalanceApp>[]) x.id: x,
    };
    final apps = {
      for (final a in list ?? const <BalanceAccount>[])
        for (final x in a.apps ?? const <BalanceApp>[]) x.id: x,
      ...manual,
    }.values.toList()..sort((a, b) => compareTurkish(a.name, b.name));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoryTitle)),
      body: widget.host.activity(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(
                width: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                      child: Text(l10n.categoryHint),
                    ),
                    SettingsGroup(
                      children: [
                        for (final x in apps)
                          NavRow(
                            title: x.name,
                            subtitle: manual.containsKey(x.id)
                                ? l10n.categoryManual
                                : null,
                            value: balanceCategoryName(l10n, x.category),
                            onTap: _busy
                                ? null
                                : () => _pick(
                                    x,
                                    manual: manual.containsKey(x.id),
                                  ),
                          ),
                        ActionRow(
                          title: l10n.categoryAdd,
                          label: l10n.balancePick,
                          onPressed: _busy
                              ? null
                              : () async {
                                  final app = await pickBalanceApp(
                                    context,
                                    ref,
                                    widget.host,
                                  );
                                  if (app != null && mounted) {
                                    await _pick(
                                      app,
                                      manual: manual.containsKey(app.id),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
