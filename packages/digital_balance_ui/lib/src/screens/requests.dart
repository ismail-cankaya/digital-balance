import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../text.dart';
import '../widgets.dart';
import 'frame.dart';
import 'give_time.dart';
import 'tasks.dart';

/// Kişinin yanıt bekleyen istekleri: ek süre, yeni uygulama ve biten görev. İstek yoksa boş.
class PersonRequests extends ConsumerStatefulWidget {
  const PersonRequests({super.key, required this.host, required this.account});
  final BalanceHost host;
  final BalanceAccount account;

  @override
  ConsumerState<PersonRequests> createState() => _PersonRequestsState();
}

class _PersonRequestsState extends ConsumerState<PersonRequests>
    with BalanceChanges<PersonRequests> {
  @override
  BalanceHost get host => widget.host;

  Future<void> _send(
    Future<BalanceList> Function(BalanceApi api) f,
    String done,
  ) => change(f, person: widget.account.shortName, done: done);

  /// Başka cihaz önce yanıtladıysa süre yeniden eklenmez.
  Future<void> _time(BalanceRule r, {required bool give}) async {
    final l10n = balanceL10n(context);
    var minutes = 0;
    if (give) {
      final m = await showGiveTime(
        context,
        title: _title(l10n, r),
        subtitle: l10n.giveWhere(host.name(context)),
        max: ref.read(balanceProvider(host)).value?.giveMax ?? 60,
      );
      if (m == null || !mounted) return;
      minutes = m;
    }
    await _send(
      (api) => api.answer(
        widget.account.sid,
        r.id,
        request: r.request!.id,
        minutes: minutes,
      ),
      give ? l10n.doneGiven(giveTimeText(l10n, minutes)) : l10n.doneDenied,
    );
  }

  String _title(BalanceLocalizations l10n, BalanceRule r) => r.app == null
      ? l10n.balanceAsking(widget.account.shortName)
      : l10n.balanceAskingApp(widget.account.shortName, r.app!.name);

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final a = widget.account;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in a.allRules)
          if (r.asking)
            _card(
              title: _title(l10n, r),
              subtitle: balanceRuleState(l10n, r, a.day),
              yes: l10n.askGive,
              no: l10n.balanceDeny,
              onYes: () => _time(r, give: true),
              onNo: () => _time(r, give: false),
            ),
        for (final q in a.gate?.requests ?? const <BalanceAppRequest>[])
          _card(
            title: l10n.gateAsking(a.shortName, q.app.name),
            subtitle: l10n.gateAskingHint,
            yes: l10n.gateAllow,
            no: l10n.gateDeny,
            onYes: () => _send(
              (api) => api.appAnswer(a.sid, q.id, allow: true),
              l10n.doneAllowed,
            ),
            onNo: () => _send(
              (api) => api.appAnswer(a.sid, q.id, allow: false),
              l10n.doneBlocked,
            ),
          ),
        for (final t in a.tasks ?? const <BalanceTask>[])
          if (t.state == BalanceTaskState.waiting)
            _card(
              title: l10n.taskAsking(a.shortName, t.name),
              subtitle: balanceTaskText(l10n, a, t),
              yes: l10n.taskApproveGive(t.minutes),
              no: l10n.balanceDeny,
              onYes: () => _send(
                (api) => api.taskAnswer(a.sid, t.id, allow: true),
                l10n.doneGiven(balanceTime(l10n, Duration(minutes: t.minutes))),
              ),
              onNo: () => _send(
                (api) => api.taskAnswer(a.sid, t.id, allow: false),
                l10n.doneDenied,
              ),
            ),
      ],
    );
  }

  Widget _card({
    required String title,
    required String subtitle,
    required String yes,
    required String no,
    required VoidCallback onYes,
    required VoidCallback onNo,
  }) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: text.titleSmall),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : onYes,
                    child: Text(yes, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SoftButton(label: no, onPressed: busy ? null : onNo),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
