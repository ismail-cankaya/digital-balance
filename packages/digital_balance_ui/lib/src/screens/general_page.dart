import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../setup.dart';
import '../state.dart';
import '../widgets.dart';
import 'categories.dart';
import 'frame.dart';
import 'holidays.dart';
import 'parent_password.dart';
import 'protection.dart';
import 'quick.dart';

/// Kişiye bağlı olmayan ayarlar.
class BalanceGeneral extends ConsumerWidget {
  const BalanceGeneral({
    super.key,
    required this.host,
    required this.list,
    this.bar,
    this.installer,
  });
  final BalanceHost host;
  final BalanceList list;
  final BalanceBar? bar;
  final BalanceInstaller? installer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    final limited = list.any((a) => a.limited);
    final device = host.name(context);
    void open(WidgetBuilder page) =>
        Navigator.of(context).push(balanceRoute(page));
    final rows = [
      if (list.parent case final p?)
        NavRow(
          icon: Icons.key_outlined,
          title: l10n.balanceParentTitle,
          subtitle: p.set ? l10n.balanceParentIsSet : l10n.balanceParentNone,
          onTap: () => open((_) => _ParentPage(host: host, bar: bar)),
        ),
      if (list.doors case final doors? when limited)
        NavRow(
          icon: Icons.shield_outlined,
          title: l10n.protectTitle,
          subtitle: doors.isEmpty
              ? l10n.protectNoDoors
              : l10n.protectCount(doors.length),
          onTap: () => open(
            (_) => ProtectionPage(
              host: host,
              bar: bar,
              doors: doors,
              shutdownLock: list.shutdownLock,
            ),
          ),
        ),
      if (list.categorized != null &&
          list.any((a) => a.limited || (a.apps?.isNotEmpty ?? false)))
        NavRow(
          icon: Icons.category_outlined,
          title: l10n.categoryTitle,
          onTap: () => open((_) => CategoriesPage(host: host, bar: bar)),
        ),
      if (list.holidays case final days? when limited)
        NavRow(
          icon: Icons.event_outlined,
          title: l10n.balanceHolidays,
          subtitle: l10n.balanceHolidayHint,
          value: days.isEmpty ? null : '${days.length}',
          onTap: () => open((_) => _HolidayPage(host: host, bar: bar)),
        ),
      if (list.any((a) => a.private))
        ActionRow(
          title: l10n.balancePrivate,
          subtitle: [
            [
              for (final a in list)
                if (a.private) a.shortName,
            ].join(', '),
            l10n.balancePrivateHint,
          ].join('\n'),
          label: l10n.balancePrivateShow,
          onPressed: () => unawaited(host.openAdmin(context)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty)
          SettingsGroup(
            title: device.isEmpty ? l10n.generalTitle : l10n.generalOf(device),
            children: rows,
          ),
        if (list.quickKey case final key?
            when !host.local && list.any((a) => QuickButtons.shows(list, a)))
          QuickApproveGroup(host: host, registered: key),
        if (installer case final i? when list.engine == null)
          BalanceSetupGroup(
            installer: i,
            engine: null,
            onDone: () => ref.invalidate(balanceProvider(host)),
          ),
        if (list.engine == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(l10n.balanceHint),
          ),
      ],
    );
  }
}

/// Ebeveyn parolası penceresinde hazır gelen yönetici hesabı.
String parentAdmin(BalanceList list) =>
    (list.where((a) => a.canAdmin && a.current).firstOrNull ??
            list.where((a) => a.canAdmin).firstOrNull)
        ?.shortName ??
    '';

class _ParentPage extends ConsumerWidget {
  const _ParentPage({required this.host, this.bar});
  final BalanceHost host;
  final BalanceBar? bar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(balanceProvider(host)).value;
    return BalanceFrame(
      title: balanceL10n(context).balanceParentTitle,
      host: host,
      bar: bar,
      child: switch (list?.parent) {
        final p? => ParentPasswordGroup(
          host: host,
          parent: p,
          titled: false,
          shutdownLock: list!.shutdownLock,
          admin: parentAdmin(list),
        ),
        null => const SizedBox.shrink(),
      },
    );
  }
}

class _HolidayPage extends ConsumerWidget {
  const _HolidayPage({required this.host, this.bar});
  final BalanceHost host;
  final BalanceBar? bar;

  @override
  Widget build(BuildContext context, WidgetRef ref) => BalanceFrame(
    title: balanceL10n(context).balanceHolidays,
    host: host,
    bar: bar,
    child: HolidayGroup(
      host: host,
      holidays: ref.watch(balanceProvider(host)).value?.holidays ?? const [],
    ),
  );
}
