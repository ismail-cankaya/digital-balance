import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../widgets.dart';
import 'frame.dart';

/// Koruma rehberi: sınırın aşılabileceği açık kapılar ve kapatma adımları.
/// Adımları ebeveyn uygular; uygulamanın değiştirdiği tek Windows ayarı kapatma yollarıdır.
class ProtectionPage extends StatelessWidget {
  const ProtectionPage({
    super.key,
    required this.host,
    required this.doors,
    this.bar,
    this.shutdownLock,
  });

  /// Kapatma şifresi; null: motor bilmiyor.
  final bool? shutdownLock;
  final BalanceHost host;
  final BalanceBar? bar;
  final List<BalanceDoor> doors;

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return BalanceFrame(
      title: l10n.protectTitle,
      host: host,
      bar: bar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text(l10n.protectHint),
          ),
          SettingsGroup(
            title: l10n.protectDoors,
            children: [
              if (doors.isEmpty)
                SettingRow(
                  leading: const Icon(Icons.check_circle_outline),
                  title: l10n.protectNoDoors,
                  subtitle: l10n.protectNoDoorsHint,
                ),
              for (final d in doors)
                if (_door(l10n, d) case (final title, final hint))
                  SettingRow(
                    leading: Icon(
                      Icons.meeting_room_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: title,
                    subtitle: hint,
                  ),
            ],
          ),
          if (shutdownLock case final on?)
            SettingsGroup(
              title: l10n.protectShutdown,
              children: [
                SettingRow(
                  leading: Icon(
                    on ? Icons.check_circle_outline : Icons.power_settings_new,
                  ),
                  title: on ? l10n.protectShutdownOn : l10n.protectShutdownOff,
                  subtitle: on
                      ? l10n.protectShutdownOnHint
                      : l10n.protectShutdownOffHint,
                ),
                if (on)
                  SettingRow(
                    leading: const Icon(Icons.info_outline),
                    title: l10n.protectShutdownLeft,
                    subtitle: l10n.protectShutdownLeftHint,
                  ),
              ],
            ),
          SettingsGroup(
            title: l10n.protectSteps,
            children: [
              for (final (title, steps) in [
                (l10n.protectAccount, l10n.protectAccountSteps),
                (l10n.protectUac, l10n.protectUacSteps),
                (l10n.protectPhone, l10n.protectPhoneSteps),
                (l10n.protectSafe, l10n.protectSafeSteps),
              ])
                ExpansionTile(
                  title: Text(title),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [SelectableText(steps)],
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(l10n.protectAlerts),
          ),
        ],
      ),
    );
  }

  static (String, String)? _door(BalanceLocalizations l10n, BalanceDoor d) =>
      switch (d.kind) {
        'admin' => (
          l10n.protectDoorAdmin(d.account ?? ''),
          l10n.protectDoorAdminHint,
        ),
        'uac' => (l10n.protectDoorUac, l10n.protectDoorUacHint),
        'unlimited' => (
          l10n.protectDoorUnlimited(d.account ?? ''),
          l10n.protectDoorUnlimitedHint,
        ),
        _ => null, // daha yeni bilgisayar
      };
}
