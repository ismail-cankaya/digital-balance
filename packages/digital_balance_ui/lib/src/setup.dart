import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'model.dart';
import 'widgets.dart';

/// Motorun bu bilgisayardaki kurulumu.
class BalanceSetup {
  const BalanceSetup({
    required this.wanted,
    this.installed,
    this.running = false,
    this.percent,
  });

  /// Uygulamanın kuracağı sürüm.
  final String wanted;

  /// Kurulu sürüm; null: kurulu değil.
  final String? installed;

  /// İndirme ya da kurma sürüyor.
  final bool running;

  /// İndirme yüzdesi; inmiyorsa null.
  final int? percent;

  /// Kurulu sürüm eski. Daha yenisi olduğu gibi kalır.
  bool get outdated => switch (installed) {
    final have? => _older(have, wanted),
    null => false,
  };

  static bool _older(String have, String want) {
    List<int> parts(String v) => [
      for (final p in v.split('.')) int.tryParse(p) ?? -1,
    ];
    final h = parts(have), w = parts(want);
    for (final (i, b) in w.indexed) {
      final a = i < h.length ? h[i] : 0;
      if (a != b) return a < b;
    }
    return false;
  }
}

enum BalanceSetupResult {
  done,
  cancelled,
  offline,
  missing,
  untrusted,
  busy,
  failed,
}

/// Motoru indiren, doğrulayan, kuran ve kaldıran taraf; uygulama sağlar.
abstract interface class BalanceInstaller {
  /// null: uygulamadan kurulamaz.
  Future<BalanceSetup?> state();

  /// Bitene kadar bekler.
  Future<BalanceSetupResult> install();

  /// false: vazgeçildi ya da yapılamadı.
  Future<bool> uninstall();
}

/// Kurma ve güncelleme kutusu, kuruluysa kaldırma satırı. [engine] null: motor çalışıyor.
class BalanceSetupGroup extends StatefulWidget {
  const BalanceSetupGroup({
    super.key,
    required this.installer,
    required this.engine,
    required this.onDone,
  });
  final BalanceInstaller installer;
  final BalanceEngine? engine;
  final void Function() onDone;

  static const poll = Duration(seconds: 1);

  @override
  State<BalanceSetupGroup> createState() => _BalanceSetupGroupState();
}

class _BalanceSetupGroupState extends State<BalanceSetupGroup> {
  BalanceSetup? _s;
  BalanceSetupResult? _result;
  bool _installing = false, _removing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  @override
  void didUpdateWidget(BalanceSetupGroup old) {
    super.didUpdateWidget(old);
    if (old.engine?.state != widget.engine?.state) unawaited(_refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    _timer?.cancel();
    final before = _s;
    final s = await widget.installer.state();
    if (!mounted) return;
    setState(() => _s = s);
    if (before != null && before.installed != s?.installed) widget.onDone();
    if (_installing || (s?.running ?? false)) {
      _timer?.cancel();
      _timer = Timer(BalanceSetupGroup.poll, _refresh);
    }
  }

  Future<void> _install(BalanceSetup s) async {
    final l10n = balanceL10n(context);
    final update = s.installed != null;
    final yes = await confirmDialog(
      context,
      title: update ? l10n.setupUpdateTitle : l10n.setupInstallTitle,
      body: [
        l10n.setupInstallBody(s.wanted),
        update ? l10n.setupUpdateKeeps : l10n.setupInstallEffect,
      ].join('\n\n'),
      confirmLabel: update ? l10n.setupUpdate : l10n.setupInstall,
    );
    if (!yes || !mounted || _installing) return;
    setState(() {
      _installing = true;
      _result = null;
    });
    unawaited(_refresh());
    final r = await widget.installer.install();
    if (!mounted) return;
    setState(() {
      _installing = false;
      _result = r;
    });
    await _refresh();
  }

  Future<void> _remove() async {
    final l10n = balanceL10n(context);
    final messenger = ScaffoldMessenger.of(context);
    final yes = await confirmDialog(
      context,
      title: l10n.setupRemoveTitle,
      body: l10n.setupRemoveBody,
      confirmLabel: l10n.setupRemoveYes,
    );
    if (!yes || !mounted || _removing) return;
    setState(() => _removing = true);
    final ok = await widget.installer.uninstall();
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.setupRemoveFailed)));
    }
    if (!mounted) return;
    setState(() => _removing = false);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final s = _s;
    if (s == null) return const SizedBox.shrink();
    final l10n = balanceL10n(context);
    final busy = _installing || s.running;
    if (busy) {
      return SettingsGroup(
        children: [
          Semantics(
            liveRegion: true,
            child: ValueRow(
              title: l10n.balanceSetupName,
              subtitle: s.percent == null
                  ? l10n.setupInstalling
                  : l10n.setupDownloading(s.percent!),
              value: '',
            ),
          ),
          LinearProgressIndicator(
            value: s.percent == null ? null : s.percent! / 100,
          ),
        ],
      );
    }
    final problem = _problem(l10n, _result);
    return SettingsGroup(
      children: [
        if (s.installed == null || s.outdated)
          ActionRow(
            title: s.installed == null
                ? l10n.setupAbsent
                : l10n.setupNewVersion(s.wanted),
            subtitle:
                problem ??
                (s.installed == null
                    ? widget.engine?.limits ?? false
                          ? l10n.setupWaiting
                          : l10n.setupAbsentHint
                    : l10n.setupOldVersion(s.installed!)),
            label: problem != null
                ? l10n.retry
                : s.installed == null
                ? l10n.setupInstall
                : l10n.setupUpdate,
            onPressed: () => unawaited(_install(s)),
          ),
        if (s.installed != null)
          ActionRow(
            title: l10n.setupRemove,
            subtitle: l10n.setupRemoveHint,
            label: l10n.setupRemoveYes,
            danger: true,
            onPressed: _removing ? null : () => unawaited(_remove()),
          ),
      ],
    );
  }

  static String? _problem(BalanceLocalizations l10n, BalanceSetupResult? r) =>
      switch (r) {
        null || BalanceSetupResult.done => null,
        BalanceSetupResult.cancelled => l10n.setupCancelled,
        BalanceSetupResult.offline => l10n.setupOffline,
        BalanceSetupResult.missing => l10n.setupMissing,
        BalanceSetupResult.untrusted => l10n.setupUntrusted,
        BalanceSetupResult.busy => l10n.setupBusy,
        BalanceSetupResult.failed => l10n.setupFailed,
      };
}
