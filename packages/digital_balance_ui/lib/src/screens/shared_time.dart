import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../text.dart';
import '../widgets.dart';
import 'frame.dart';

/// Öbür bilgisayar yanıt vermezse beklenen en uzun süre.
const _wait = Duration(seconds: 15);

/// [host] bilgisayarının listesi [f] bitene kadar açık tutulur; ulaşılamıyorsa null.
Future<T> withComputer<T>(
  WidgetRef ref,
  BalanceHost host,
  Future<T> Function(BalanceList? list) f,
) async {
  final open = ref.listenManual(balanceProvider(host), (_, _) {});
  try {
    BalanceList? list;
    try {
      list = await ref.read(balanceProvider(host).future).timeout(_wait);
    } catch (_) {} // kapalı ya da bağlanamıyor
    return await f(list);
  } finally {
    open.close();
  }
}

/// Günlük sınırı öbür bilgisayardaki hesaba da yazar.
Future<void> _copyLimit(
  BuildContext context,
  WidgetRef ref,
  BalanceHost to,
  BalanceAccount account,
  BalanceRule r,
) => to.admin(
  context,
  () => ref
      .read(balanceProvider(to).notifier)
      .change(
        (api) => api.save(
          account.sid,
          minutes: r.minutes,
          action:
              (account.kid || account.shared) &&
                  !balanceSharedActions.contains(r.action)
              ? BalanceAction.dim
              : r.action,
          offDays: r.offDays,
          dayMinutes: r.dayMinutes.isEmpty ? List.filled(7, 0) : r.dayMinutes,
        ),
      ),
);

bool _sameLimit(BalanceRule? a, BalanceRule? b) =>
    a?.minutes == b?.minutes &&
    '${a?.offDays}' == '${b?.offDays}' &&
    '${a?.dayMinutes}' == '${b?.dayMinutes}';

/// [sid] hesabının sınırı değişince ortak süresi olan bilgisayarlara da yazar; yazılamayanların
/// adlarını döner.
Future<List<String>> copyLimitToShared(
  BuildContext context,
  WidgetRef ref,
  BalanceHost host,
  String sid,
) async {
  final list = ref.read(balanceProvider(host)).value;
  final limit = list?.where((a) => a.sid == sid).firstOrNull?.limit;
  if (limit == null) return const [];
  final missed = <String>[];
  for (final link in list!.linksOf(sid)) {
    var done = false;
    for (final p in host.peers(ref)) {
      if (done || !context.mounted) break;
      done = await withComputer(ref, p.host, (there) async {
        final other = there?.links?.where((x) => x.id == link.id).firstOrNull;
        final a = there?.where((a) => a.sid == other?.sid).firstOrNull;
        if (a == null || !context.mounted) return false;
        try {
          if (!_sameLimit(a.limit, limit)) {
            await _copyLimit(context, ref, p.host, a, limit);
          }
          return true;
        } catch (_) {
          return false; // onay verilmedi ya da bağlantı koptu
        }
      });
    }
    if (!done) missed.add(link.peerName);
  }
  return missed;
}

/// Kişinin başka bilgisayarlarla ortak süresi; bilgisayar desteklemiyorsa yer kaplamaz.
class SharedTimeGroup extends ConsumerStatefulWidget {
  const SharedTimeGroup({
    super.key,
    required this.host,
    required this.account,
    required this.list,
  });
  final BalanceHost host;
  final BalanceAccount account;
  final BalanceList list;

  @override
  ConsumerState<SharedTimeGroup> createState() => _SharedTimeGroupState();
}

class _SharedTimeGroupState extends ConsumerState<SharedTimeGroup>
    with BalanceChanges<SharedTimeGroup> {
  @override
  BalanceHost get host => widget.host;

  void _say(String text) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _add(List<BalancePeer> peers) async {
    final l10n = balanceL10n(context);
    final to = await showBalanceSheet<BalancePeer>(
      context,
      title: l10n.sharedPickComputer,
      children: [
        for (final p in peers)
          Builder(
            builder: (context) => NavRow(
              icon: Icons.computer_outlined,
              title: p.name,
              onTap: () => Navigator.of(context).pop(p),
            ),
          ),
      ],
    );
    if (to == null || !mounted || busy) return;
    setState(() => busy = true);
    await withComputer(ref, to.host, (list) => _addTo(to, list));
    if (mounted) setState(() => busy = false);
  }

  Future<void> _addTo(BalancePeer to, BalanceList? there) async {
    if (!mounted) return;
    final l10n = balanceL10n(context);
    if (there == null) return _say(l10n.sharedOff(to.name));
    if (there.links == null) return _say(l10n.sharedOld(to.name));
    final here = widget.account;
    final people = [
      for (final a in there)
        if (!a.private && !a.hasProfile && !lendReady(a)) a,
    ];
    // Aynı adlı kişi başta.
    int rank(BalanceAccount a) =>
        a.shortName.toLowerCase() == here.shortName.toLowerCase()
        ? 0
        : a.kid
        ? 1
        : 2;
    people.sort((a, b) => rank(a).compareTo(rank(b)));
    final sid = await showBalanceSheet<String>(
      context,
      title: l10n.sharedPickPerson(to.name),
      children: [
        for (final a in people)
          Builder(
            builder: (context) => NavRow(
              icon: Icons.person_outline,
              title: a.shortName,
              onTap: () => Navigator.of(context).pop(a.sid),
            ),
          ),
      ],
    );
    if (sid == null || !mounted) return;
    final other = people.firstWhere((a) => a.sid == sid);
    final limit = here.limit ?? other.limit;
    final ok = await confirmDialog(
      context,
      title: l10n.sharedConfirm(here.shortName),
      body: [
        l10n.sharedConfirmBody,
        if (limit != null && !_sameLimit(here.limit, other.limit))
          l10n.sharedConfirmLimit(
            balanceTime(l10n, Duration(minutes: limit.minutes)),
          ),
      ].join(' '),
      confirmLabel: l10n.sharedJoin,
      cancelLabel: l10n.back,
    );
    if (!ok || !mounted) return;
    final saved = await saveSetting(
      context,
      to.host,
      () => _link(to, other, limit),
    );
    if (saved && mounted) {
      balanceDone(context, host, l10n.doneSaved, person: here.shortName);
    }
  }

  /// İki bilgisayarı birbirine tanıtır. İkincisi olmazsa ilki geri alınır.
  Future<void> _link(
    BalancePeer to,
    BalanceAccount other,
    BalanceRule? limit,
  ) async {
    final here = widget.account;
    final mine = ref.read(balanceProvider(host).notifier);
    final theirs = ref.read(balanceProvider(to.host).notifier);
    final (a, b) = (await mine.computer(), await theirs.computer());
    final random = Random.secure();
    List<int> bytes(int n) => [for (var i = 0; i < n; i++) random.nextInt(256)];
    final id = [for (final x in bytes(16)) x.toRadixString(16).padLeft(2, '0')]
        .join();
    final key = base64Encode(bytes(32));
    if (!mounted) return;
    await host.admin(
      context,
      () => mine.change((api) => api.link(here.sid, id: id, key: key, peer: b)),
    );
    try {
      if (!mounted) throw const BalanceClosedError();
      await to.host.admin(
        context,
        () => theirs.change(
          (api) => api.link(other.sid, id: id, key: key, peer: a),
        ),
      );
    } catch (_) {
      await mine.change((api) => api.unlink(id));
      rethrow;
    }
    if (limit == null) return;
    for (final (h, x) in [(host, here), (to.host, other)]) {
      if (mounted && !_sameLimit(x.limit, limit)) {
        await _copyLimit(context, ref, h, x, limit);
      }
    }
  }

  Future<void> _remove(SharedTime link) async {
    final l10n = balanceL10n(context);
    final ok = await confirmDialog(
      context,
      title: l10n.sharedRemove(link.peerName),
      body: l10n.sharedRemoveBody,
      confirmLabel: l10n.balanceRemove,
      cancelLabel: l10n.back,
    );
    if (ok && mounted) {
      await change(
        (api) => api.unlink(link.id),
        person: widget.account.shortName,
        done: l10n.doneRemoved,
      );
    }
  }

  String _seen(SharedTime link) {
    final l10n = balanceL10n(context);
    final at = link.seenAt?.toLocal();
    if (at == null) return l10n.sharedNever;
    if (DateTime.now().difference(at) < const Duration(minutes: 2)) {
      return l10n.sharedNow;
    }
    final m = MaterialLocalizations.of(context);
    final time = m.formatTimeOfDay(
      TimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return l10n.sharedSeen(
      DateUtils.isSameDay(at, DateTime.now())
          ? time
          : '${m.formatShortMonthDay(at)} $time',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final peers = host.peers(ref);
    if (widget.list.links == null ||
        a.private ||
        a.hasProfile ||
        lendReady(a)) {
      return const SizedBox.shrink();
    }
    final links = widget.list.linksOf(a.sid);
    if (links.isEmpty && peers.isEmpty) return const SizedBox.shrink();
    return SettingsGroup(
      title: l10n.sharedTitle,
      children: [
        for (final x in links)
          ActionRow(
            title: x.peerName,
            subtitle: _seen(x),
            label: l10n.balanceRemove,
            danger: true,
            onPressed: busy ? null : () => _remove(x),
          ),
        if (peers.isNotEmpty)
          NavRow(
            icon: Icons.computer_outlined,
            title: l10n.sharedAdd,
            subtitle: links.isEmpty ? l10n.sharedHint : null,
            onTap: busy ? null : () => _add(peers),
          ),
      ],
    );
  }
}
