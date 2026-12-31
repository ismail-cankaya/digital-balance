import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../motion.dart';
import '../state.dart';
import '../widgets.dart';

/// Bilgisayarda yüklü bir uygulama seçtirir; vazgeçilirse null.
Future<BalanceApp?> pickBalanceApp(
  BuildContext context,
  WidgetRef ref,
  BalanceHost host,
) {
  final n = ref.read(balanceProvider(host).notifier);
  return showBalanceDialog<BalanceApp>(
    context: context,
    builder: (_) => _AppPicker(
      host: host,
      load: n.apps,
      sites: ref.read(balanceProvider(host)).value?.sites ?? false,
    ),
  );
}

/// Yüklü uygulamalardan biri; bilgisayar listeyi hazırlarken yeniden sorulur.
class _AppPicker extends StatefulWidget {
  const _AppPicker({
    required this.host,
    required this.load,
    required this.sites,
  });
  final bool sites;
  final BalanceHost host;
  final Future<BalanceAppList> Function() load;

  @override
  State<_AppPicker> createState() => _AppPickerState();
}

class _AppPickerState extends State<_AppPicker> {
  List<BalanceApp> _apps = const [];
  bool _loading = true;
  Object? _error;
  String _query = '';
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final l = await widget.load();
      if (!mounted) return;
      setState(() {
        _apps = [...l.apps]..sort((a, b) => compareTurkish(a.name, b.name));
        _loading = !l.ready;
      });
      if (!l.ready) _retry = Timer(const Duration(seconds: 1), _load);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final q = foldForSearch(_query.trim());
    final shown = [
      for (final a in _apps)
        if (q.isEmpty || foldForSearch(a.name).contains(q)) a,
    ];
    final site = widget.sites ? balanceSite(_query) : null;
    return AlertDialog(
      title: Text(l10n.balancePickApp),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: widget.sites
                    ? l10n.balanceSearchAppOrSite
                    : l10n.balanceSearchApp,
                hintText: widget.sites ? 'poki.com' : null,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            if (_loading) const LinearProgressIndicator(),
            if (site != null)
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(site.name),
                subtitle: Text(l10n.balanceSite),
                onTap: () => Navigator.of(context).pop(site),
              ),
            Expanded(
              child: shown.isEmpty && site != null
                  ? const SizedBox()
                  : shown.isEmpty && !_loading
                  ? Center(
                      child: Text(
                        _error == null
                            ? l10n.balanceNoApps
                            : widget.host.errorText(l10n.localeName, _error!),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) => ListTile(
                        title: Text(shown[i].name),
                        onTap: () => Navigator.of(
                          context,
                        ).pop(BalanceApp(id: shown[i].id, name: shown[i].name)),
                      ),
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
      ],
    );
  }
}
