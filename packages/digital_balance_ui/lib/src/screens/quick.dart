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
import 'parent_password.dart';

/// Bir hesabın telefondan hızlı işlemleri: ara ver, devam et, süre ver. Yönetici
/// Modu açık olsa da her işlem parmak izi ya da şifre ister.
class QuickButtons extends ConsumerStatefulWidget {
  const QuickButtons({
    super.key,
    required this.host,
    required this.account,
    required this.list,
    required this.admin,
  });
  final BalanceHost host;
  final BalanceAccount account;
  final BalanceList list;

  /// Şifre penceresine önceden yazılan Windows yöneticisi.
  final String admin;

  static bool shows(BalanceList list, BalanceAccount a) =>
      list.quickKey != null && (a.limited || a.kid || a.shared);

  @override
  ConsumerState<QuickButtons> createState() => _QuickButtonsState();
}

class _QuickButtonsState extends ConsumerState<QuickButtons> {
  bool _busy = false;

  Future<void> _run(BalanceQuick q, String title, String done) async {
    setState(() => _busy = true);
    var sent = false;
    await saveSetting(context, widget.host, () async {
      if (sent = await _approve(q, title)) return;
      if (!mounted) return;
      await showProofDialog(
        context,
        host: widget.host,
        title: title,
        windows: !(widget.list.parent?.set ?? false),
        admin: widget.admin,
        submit: (proof, account) async {
          await _send((api) => api.quick(q, account: account, password: proof));
          sent = true;
        },
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (sent) {
      balanceDone(context, widget.host, done, person: widget.account.shortName);
    }
  }

  Future<void> _send(Future<BalanceList> Function(BalanceApi api) f) =>
      ref.read(balanceProvider(widget.host).notifier).change(f);

  /// Parmak iziyle yapar. false: şifre sorulmalı.
  Future<bool> _approve(BalanceQuick q, String title) async {
    final approver = widget.host.approver(ref);
    if (approver == null || widget.list.quickKey != true) return false;
    final l10n = balanceL10n(context);
    try {
      if (!await approver.has()) return false;
      var done = false;
      await _send((api) async {
        final signature = await approver.sign(
          q,
          await api.quickNonce(),
          title: title,
          cancel: l10n.quickUsePassword,
        );
        if (signature == null) {
          return ref.read(balanceProvider(widget.host)).value ?? widget.list;
        }
        done = true;
        return api.quick(q, signature: signature);
      });
      return done;
    } on BalanceApproverError {
      return false; // anahtar geçersiz
    } catch (e) {
      if (widget.host.reasonOf(e) == 'bad_signature') return false;
      rethrow;
    }
  }

  static const _short = 15;

  /// [now] boşsa süre seçtirilir.
  Future<void> _give([int? now]) async {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final title = l10n.quickGiveTitle(a.shortName);
    final minutes =
        now ??
        await showGiveTime(
          context,
          title: title,
          subtitle: l10n.giveWhere(widget.host.name(context)),
          max: widget.list.giveMax,
        );
    if (minutes != null && mounted) {
      await _run(
        BalanceQuick.give(a.sid, minutes),
        title,
        l10n.doneGiven(giveTimeText(l10n, minutes)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final a = widget.account;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (a.limit != null || (a.hours?.over ?? false)) ...[
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _give(_short),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    l10n.giveTime(
                      balanceTime(l10n, const Duration(minutes: _short)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: SoftButton(
                icon: a.paused ? Icons.play_arrow : Icons.lock_outline,
                label: a.paused ? l10n.quickResume : l10n.quickPauseShort,
                onPressed: _busy
                    ? null
                    : () => _run(
                        BalanceQuick.pause(a.sid, !a.paused),
                        a.paused
                            ? l10n.quickResumeTitle(a.shortName)
                            : l10n.quickPauseTitle(a.shortName),
                        a.paused ? l10n.doneResumed : l10n.donePaused,
                      ),
              ),
            ),
          ],
        ),
        if (a.limit != null || (a.hours?.over ?? false))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _busy ? null : _give,
              child: Text(l10n.quickGiveOther),
            ),
          )
        else
          const SizedBox(height: 8),
        Text(
          a.paused ? l10n.quickPausedHint : l10n.quickPauseHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Parmak iziyle onayı açan anahtar; yalnız telefonda ve ekran kilidi varsa görünür.
class QuickApproveGroup extends ConsumerStatefulWidget {
  const QuickApproveGroup({
    super.key,
    required this.host,
    required this.registered,
  });
  final BalanceHost host;

  /// Bilgisayar bu telefonun anahtarını biliyor.
  final bool registered;

  @override
  ConsumerState<QuickApproveGroup> createState() => _QuickApproveGroupState();
}

class _QuickApproveGroupState extends ConsumerState<QuickApproveGroup> {
  bool _busy = false;

  Future<void> _set(BalanceApprover approver, bool on) async {
    setState(() => _busy = true);
    final n = ref.read(balanceProvider(widget.host).notifier);
    await saveSetting(context, widget.host, () async {
      final key = on ? await approver.create() : '';
      if (!mounted) return;
      await widget.host.admin(
        context,
        () => n.change((api) => api.quickKey(key)),
      );
      if (!on) await approver.delete();
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final approver = widget.host.approver(ref);
    if (approver == null || !approver.ready(ref)) {
      return const SizedBox.shrink();
    }
    final l10n = balanceL10n(context);
    return SettingsGroup(
      title: l10n.quickTitle,
      children: [
        SwitchRow(
          title: l10n.quickFinger,
          subtitle: l10n.quickFingerHint,
          value: widget.registered,
          onChanged: _busy ? null : (on) => _set(approver, on),
        ),
      ],
    );
  }
}
