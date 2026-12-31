import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../motion.dart';
import '../state.dart';
import '../text.dart';
import '../week_hours.dart';
import '../wheel.dart';
import '../widgets.dart';
import 'app_picker.dart';
import 'app_rules.dart';
import 'breaks.dart';
import 'categories.dart';
import 'day_limits.dart';
import 'frame.dart';
import 'hours_page.dart';
import 'kids.dart';
import 'lend.dart';
import 'parent_password.dart';
import 'quick.dart';
import 'requests.dart';
import 'shared_time.dart';
import 'tasks.dart';
import 'week_chart.dart';
import 'week_page.dart';

part 'limit_dialogs.dart';

/// Kişi sayfasının başlıkları.
enum PersonSection {
  summary,
  time,
  apps,
  tasks,
  profile,

  /// Telefonda "Diğer ayarlar": öteki başlıklar ve rapor.
  more,
}

String personSectionName(BalanceLocalizations l10n, PersonSection s) =>
    switch (s) {
      PersonSection.summary => l10n.tabSummary,
      PersonSection.time => l10n.tabTime,
      PersonSection.apps => l10n.tabApps,
      PersonSection.tasks => l10n.taskTitle,
      PersonSection.profile => l10n.tabProfile,
      PersonSection.more => l10n.personMore,
    };

/// Hesapta açılabilen başlıklar. Çocuğa bağlı ya da gizli hesabın kuralı burada değişmez; eski
/// bilgisayarda uygulama ve görev yoktur.
List<PersonSection> personSections(BalanceAccount a) => [
  PersonSection.summary,
  if (!a.hasProfile && !a.private) ...[
    PersonSection.time,
    if (a.apps != null) PersonSection.apps,
    if (a.tasks != null) PersonSection.tasks,
  ],
  PersonSection.profile,
];

/// Kişinin tek satırlık durumu: kalan süre, yoksa neden olmadığı.
String personState(
  BalanceLocalizations l10n,
  BalanceList list,
  BalanceAccount a,
) {
  if (a.private) return l10n.personPrivate;
  if (lendReady(a) && a.child == BalanceChild.off) return l10n.balanceNowParent;
  if (a.hasProfile) {
    return l10n.personUsedBy(
      list.where((k) => k.sid == a.profile).firstOrNull?.shortName ?? '',
    );
  }
  if (a.paused) return l10n.quickPaused;
  if (a.now?.reason == BalanceReason.parent) return l10n.balanceNowParent;
  return switch ((a.limit, a.hours)) {
    (final r?, _) => balanceRuleState(l10n, r),
    (null, final h?) => balanceRuleState(l10n, h, a.day),
    _ => l10n.balanceNoLimit,
  };
}

/// Bugünkü sınırın ne kadarının kullanıldığı; sınır işlemiyorsa null.
double? personMeter(BalanceAccount a) => switch (a.limit) {
  final r? when !a.private && !a.hasProfile && !r.skipped && !r.off =>
    r.over || a.counted + r.remaining == Duration.zero
        ? 1
        : a.counted.inSeconds / (a.counted + r.remaining).inSeconds,
  _ => null,
};

class PersonMeter extends StatelessWidget {
  const PersonMeter(this.value, {super.key});
  final double value;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: value,
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  );
}

/// Telefonda kişinin sayfası ve başlıklarının sayfaları. [who] açık sayfaların ortak kişisidir.
class BalancePersonPage extends ConsumerWidget {
  const BalancePersonPage({
    super.key,
    required this.host,
    required this.bar,
    required this.who,
    this.section = PersonSection.summary,
  });
  final BalanceHost host;
  final BalanceBar? bar;
  final ValueNotifier<String> who;
  final PersonSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    final list = ref.watch(balanceProvider(host)).value;
    return ValueListenableBuilder(
      valueListenable: who,
      builder: (context, sid, _) {
        final a = list?.where((a) => a.sid == sid).firstOrNull;
        return BalanceFrame(
          title: section == PersonSection.summary && a != null
              ? a.shortName
              : personSectionName(l10n, section),
          host: host,
          bar: bar,
          person: list == null
              ? null
              : (name: a?.shortName ?? '', onTap: () => _pick(context, list)),
          child: a == null || list == null
              ? Text(l10n.personGone)
              : PersonBody(
                  key: ValueKey(a.sid),
                  host: host,
                  account: a,
                  list: list,
                  bar: bar,
                  section: section,
                  onGone: () => balancePopHome(context),
                  onPerson: (sid) {
                    if (section != PersonSection.summary) {
                      Navigator.of(context).pop();
                    }
                    who.value = sid;
                  },
                  onOpen: (s) => Navigator.of(context).push(
                    balanceRoute(
                      (_) => BalancePersonPage(
                        host: host,
                        bar: bar,
                        who: who,
                        section: s,
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Future<void> _pick(BuildContext context, BalanceList list) async {
    final sid = await showPersonPicker(context, host, list, who.value);
    if (sid == null || !context.mounted) return;
    if (sid.isEmpty) return balancePopHome(context);
    who.value = sid;
    final a = list.where((a) => a.sid == sid).firstOrNull;
    if (a != null &&
        section != PersonSection.more &&
        !personSections(a).contains(section)) {
      Navigator.of(context).pop(); // bu kişide bu başlık yok
    }
  }
}

/// Listede görünen kişiler; gizli hesaplar Genel ayarlar'dadır.
List<BalanceAccount> balancePeople(BalanceList list) => [
  for (final a in list)
    if (!a.private || a.shared) a,
];

/// Kişi seçtirir; "Herkes" boş metin döner, vazgeçilirse null.
Future<String?> showPersonPicker(
  BuildContext context,
  BalanceHost host,
  BalanceList list,
  String now,
) {
  final l10n = balanceL10n(context);
  Widget row(String sid, IconData icon, String title, String hint) => Builder(
    builder: (context) => Semantics(
      selected: sid == now,
      child: Material(
        color: sid == now
            ? Theme.of(context).colorScheme.secondaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: NavRow(
          icon: icon,
          title: title,
          subtitle: hint,
          onTap: () => Navigator.of(context).pop(sid),
        ),
      ),
    ),
  );
  final device = host.name(context);
  return showBalanceSheet<String>(
    context,
    title: l10n.personPick,
    subtitle: device.isEmpty ? null : l10n.personPickHint(device),
    children: [
      row('', Icons.groups_outlined, l10n.personEveryone, l10n.personSummary),
      for (final a in balancePeople(list))
        row(
          a.sid,
          Icons.person_outline,
          a.shortName,
          personState(l10n, list, a),
        ),
    ],
  );
}

/// Bir kişinin bir başlığı.
class PersonBody extends ConsumerStatefulWidget {
  const PersonBody({
    super.key,
    required this.host,
    required this.account,
    required this.list,
    required this.section,
    required this.onGone,
    this.bar,
    required this.onOpen,
    required this.onPerson,
    this.tabs = false,
  });
  final BalanceHost host;
  final BalanceAccount account;
  final BalanceList list;
  final PersonSection section;
  final BalanceBar? bar;

  /// Kişi silindi.
  final VoidCallback onGone;

  final void Function(PersonSection s) onOpen;

  /// Başka kişinin sayfasını açar.
  final void Function(String sid) onPerson;

  /// Başlıklar sekmede durur; özette yalnız en çok gerekenler vardır.
  final bool tabs;

  @override
  ConsumerState<PersonBody> createState() => _PersonBodyState();
}

class _PersonBodyState extends ConsumerState<PersonBody>
    with BalanceChanges<PersonBody> {
  @override
  BalanceHost get host => widget.host;

  /// null: ortak hesabı bilmeyen bilgisayar.
  BalanceParent? get _parent => widget.list.parent;

  /// Bilgisayar günlere ayrı süre tutabiliyor.
  bool get _perDay => widget.list.holidays != null;
  List<BalanceAccount> get _kids => widget.list.kids ?? const [];

  /// Sınırdan sonra Yönetici Modu'nu açabilecek öteki hesaplar.
  List<String> get _admins => [
    for (final x in widget.list)
      if (x.sid != widget.account.sid && x.canAdmin) x.shortName,
  ];

  Future<bool> _change(
    Future<BalanceList> Function(BalanceApi api) f, {
    String? done,
  }) => change(f, person: widget.account.shortName, done: done);

  /// Tek yönetici hesabına sınır konabilmesi için önce ortak hesap olması gerekir; nedenini
  /// yazar ve yaptırır. Sınır konabiliyorsa true.
  Future<bool> _ready() async {
    final a = widget.account;
    if (a.shared || a.kid || a.limited || _admins.isNotEmpty) return true;
    final l10n = balanceL10n(context);
    final p = _parent;
    final ok = p == null
        ? await showBalanceDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.balanceNoLimit),
              content: Text(l10n.balanceNoOtherAdmin),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.filesOk),
                ),
              ],
            ),
          )
        : await confirmDialog(
            context,
            title: l10n.balanceShareFirst,
            body: l10n.balanceShareFirstBody(a.shortName),
            confirmLabel: l10n.balanceShareMake,
          );
    return ok == true && mounted && await _share();
  }

  Future<bool> _share() => showShareDialog(
    context,
    host: widget.host,
    account: widget.account,
    parent: _parent!,
    admin: widget.account.canAdmin
        ? widget.account.shortName
        : _admins.firstOrNull ?? '',
  );

  /// Hesabın son hâli; pencere açıkken değişmiş olabilir.
  BalanceAccount get _latest =>
      ref
          .read(balanceProvider(widget.host))
          .value
          ?.where((a) => a.sid == widget.account.sid)
          .firstOrNull ??
      widget.account;

  String _note(BalanceAccount a) => a.kid
      ? balanceL10n(context).balanceKidLimitNote
      : a.shared
      ? balanceSharedText(balanceL10n(context), _parent)
      : balanceL10n(context).balanceElevationNote(_admins.join(', '));

  /// [app] null: bilgisayarın tamamı.
  Future<void> _edit([
    BalanceApp? app,
    _LimitPart part = _LimitPart.all,
  ]) async {
    if (!await _ready() || !mounted) return;
    final a = _latest;
    final rule = app == null
        ? a.limit
        : a.appRules.where((r) => r.app!.id == app.id).firstOrNull;
    final picked = await showBalanceDialog<_LimitChoice>(
      context: context,
      builder: (_) => _LimitDialog(
        account: a,
        note: _note(a),
        rule: rule,
        app: app,
        part: rule == null ? _LimitPart.all : part,
        perDay: _perDay,
        canAsk: rule != null && _canAsk(rule),
        actions: a.shared || a.kid
            ? balanceSharedActions
            : balanceActions(ref, widget.host),
      ),
    );
    if (picked == null || !mounted) return;
    await _apply(picked, rule, app);
  }

  Future<void> _editHours() async {
    if (!await _ready() || !mounted) return;
    final a = _latest;
    final group = a.shared || a.kid;
    final before =
        a.hours?.action ?? (group ? BalanceAction.dim : BalanceAction.lock);
    var action = before;
    await Navigator.of(context).push(
      balanceRoute(
        (_) => WeekHoursPage(
          title: balanceL10n(context).balanceHoursTitle,
          note: balanceL10n(context).balanceHoursNote,
          host: host,
          bar: widget.bar,
          initial: WeekHours.of(
            a.hours?.windows ?? const [],
            closed: a.hours?.closed ?? const [],
          ),
          closes: widget.list.hoursMax != null,
          max: widget.list.hoursMax ?? 20,
          fresh: const HourSpan(9 * 60, 21 * 60),
          school: true,
          extraChanged: () => action != before,
          extra: (context, refresh) => _HoursExtra(
            host: host,
            account: a,
            note: _note(a),
            canAsk: _canAsk,
            onAsk: _ask,
            onSkip: (r) => _change((api) => api.skip(a.sid, r.id, !r.skipped)),
            action: action,
            onAction: (v) {
              action = v;
              refresh();
            },
          ),
          save: (hours) => switch (a.hours) {
            _ when !hours.isFree => _change(
              (api) => api.hours(
                a.sid,
                hours.windows,
                action,
                closed: widget.list.hoursMax == null ? null : hours.closed,
              ),
            ),
            final r? => _remove(r),
            null => Future.value(true),
          },
        ),
      ),
    );
  }

  Future<void> _editHomework() async {
    if (!await _ready() || !mounted) return;
    final a = _latest;
    await Navigator.of(context).push(
      balanceRoute(
        (_) => WeekHoursPage(
          title: balanceL10n(context).homeworkTitle,
          note: balanceL10n(context).homeworkNote,
          host: host,
          bar: widget.bar,
          initial: WeekHours.of(a.homework!.windows),
          max: widget.list.hoursMax ?? 20,
          fresh: const HourSpan(17 * 60, 18 * 60),
          homework: true,
          extra: (_, _) => _HomeworkExtra(
            host: host,
            sid: a.sid,
            onSkip: (on) => _change((api) => api.homeworkSkip(a.sid, on)),
          ),
          save: (hours) => _change((api) => api.homework(a.sid, hours.windows)),
        ),
      ),
    );
  }

  Future<void> _apply(
    _LimitChoice picked,
    BalanceRule? rule,
    BalanceApp? app,
  ) async {
    final a = widget.account;
    switch (picked) {
      case _SaveLimit(
        :final minutes,
        :final action,
        :final offDays,
        :final dayMinutes,
      ):
        final saved = await _change(
          (api) => api.save(
            a.sid,
            app: app?.id,
            minutes: minutes,
            action: action,
            offDays: offDays,
            dayMinutes: dayMinutes,
          ),
        );
        if (saved && app == null && mounted) await _copyLimit();
      case _AskMore():
        await _ask(rule!);
      case _SkipLimit(:final on):
        await _change((api) => api.skip(a.sid, rule!.id, on));
      case _RemoveLimit():
        await _remove(rule!);
    }
  }

  /// Günlük süre ortaksa öbür bilgisayarda da aynı olur.
  Future<void> _copyLimit() async {
    final missed = await copyLimitToShared(
      context,
      ref,
      host,
      widget.account.sid,
    );
    if (missed.isEmpty || !mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            balanceL10n(context).sharedLimitMissed(missed.join(', ')),
          ),
        ),
      );
  }

  /// Hesabı kullanan kişiyi seçtirir: listeden biri, yeni kişi ya da hiçbiri.
  Future<void> _profile() async {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final picked = await showKidPicker(
      context,
      _kids,
      title: l10n.balanceKidOf(a.shortName),
      add: a.hasProfile ? null : l10n.lendNew,
      none: a.hasProfile ? l10n.balanceKidNone : null,
    );
    if (picked == null || !mounted) return;
    if (picked.isEmpty) return _unlink();
    if (picked == a.profile || !await _ready() || !mounted) return;
    if (picked != pickNew) {
      if (_moves && !await _confirmMove(_kids, picked)) return;
      if (!mounted) return;
      await _change((api) => linkAccount(api, widget.list, _latest, picked));
      return;
    }
    final add = await showPersonDialog(
      context,
      list: widget.list,
      account: _latest,
    );
    if (add != null && mounted) {
      await change(add.call, person: add.name, done: l10n.personAdded);
    }
  }

  /// Hesabın sınırları kişiye geçecek.
  bool get _moves => widget.account.limited && balanceMoves(widget.account);

  Future<bool> _confirmMove(List<BalanceAccount> kids, String kid) {
    final l10n = balanceL10n(context);
    final name = kids.firstWhere((k) => k.sid == kid).shortName;
    return confirmDialog(
      context,
      title: l10n.personLinkTitle(widget.account.shortName, name),
      body: l10n.personLinkBody,
      confirmLabel: l10n.personLink,
      cancelLabel: l10n.back,
    );
  }

  Future<void> _unlink() async {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final ok = await confirmDialog(
      context,
      title: l10n.personUnlinkTitle(
        a.shortName,
        _kids.where((k) => k.sid == a.profile).firstOrNull?.shortName ?? '',
      ),
      body: l10n.personUnlinkBody,
      confirmLabel: l10n.personUnlink,
      cancelLabel: l10n.back,
    );
    if (ok && mounted) await _change((api) => api.profile(a.sid, ''));
  }

  /// Kişinin kendi Windows hesabını bağlar.
  Future<void> _link(List<BalanceAccount> accounts) async {
    final l10n = balanceL10n(context);
    final kid = widget.account;
    final sid = await showKidPicker(
      context,
      accounts,
      title: l10n.personAccountOf(kid.shortName),
    );
    if (sid == null || !mounted) return;
    final a = accounts.firstWhere((x) => x.sid == sid);
    if (a.limited &&
        !await confirmDialog(
          context,
          title: l10n.personLinkTitle(a.shortName, kid.shortName),
          body: l10n.personLinkBody,
          confirmLabel: l10n.personLink,
          cancelLabel: l10n.back,
        )) {
      return;
    }
    if (!mounted) return;
    await _change((api) => linkAccount(api, widget.list, a, kid.sid));
  }

  Future<void> _editKid() async {
    final v = await showKidDialog(context, widget.account);
    if (v != null && mounted) {
      await _change((api) => api.kid(widget.account.sid, v.name, v.age));
    }
  }

  Future<void> _removeKid() async {
    final l10n = balanceL10n(context);
    final ok = await confirmDialog(
      context,
      title: l10n.balanceKidRemoveConfirm(widget.account.name),
      body: l10n.balanceKidRemoveBody,
      confirmLabel: l10n.balanceKidRemove,
      cancelLabel: l10n.back,
    );
    if (ok &&
        mounted &&
        await _change(
          (api) => api.removeKid(widget.account.sid),
          done: l10n.doneRemoved,
        )) {
      widget.onGone();
    }
  }

  Future<void> _preset(KidPreset p) async {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final ok = await confirmDialog(
      context,
      title: l10n.balancePresetTitle(a.age),
      body: '${p.describe(l10n)}\n\n${l10n.balancePresetNote}',
      confirmLabel: l10n.balancePresetApply,
      cancelLabel: l10n.back,
    );
    if (ok && mounted) await _change((api) => p.apply(api, a.sid));
  }

  /// Ek süre istemek Yönetici Modu istemez.
  Future<void> _ask(BalanceRule r) async {
    if (busy) return;
    setState(() => busy = true);
    await saveSetting(
      context,
      widget.host,
      () => ref
          .read(balanceProvider(widget.host).notifier)
          .change((api) => api.ask(r.id)),
    );
    if (mounted) setState(() => busy = false);
  }

  /// Bu bilgisayarın ekrandaki hesabı bu sınır için ek süre isteyebilir.
  bool _canAsk(BalanceRule r) =>
      widget.host.local && widget.account.current && balanceCanAsk(r);

  Future<void> _pick(Future<void> Function(BalanceApp app) then) async {
    final app = await pickBalanceApp(context, ref, widget.host);
    if (app != null && mounted) await then(app);
  }

  Future<void> _exempt(BalanceApp app, bool on) =>
      _change((api) => api.exempt(widget.account.sid, app.id, on));

  Future<bool> _remove(BalanceRule r) async {
    final l10n = balanceL10n(context);
    final ok = await confirmDialog(
      context,
      title: r.isHours
          ? l10n.balanceHoursRemoveConfirm(widget.account.shortName)
          : r.app == null
          ? l10n.balanceRemoveConfirm(widget.account.shortName)
          : l10n.balanceAppRemoveConfirm(widget.account.shortName, r.app!.name),
      confirmLabel: l10n.balanceRemove,
      cancelLabel: l10n.back,
    );
    return ok &&
        mounted &&
        await _change(
          (api) => api.remove(widget.account.sid, r.id),
          done: l10n.doneRemoved,
        );
  }

  VoidCallback? _when(VoidCallback f) => busy ? null : f;

  /// Ortak hesabı bilen bilgisayarda düğme açıktır, dokununca yolu gösterilir.
  String? get _blocked => _parent == null && _admins.isEmpty
      ? balanceL10n(context).balanceNoOtherAdmin
      : null;

  @override
  Widget build(BuildContext context) => switch (widget.section) {
    PersonSection.summary => _summary(),
    PersonSection.time => _time(),
    PersonSection.apps => _apps(),
    PersonSection.tasks => TasksBody(host: host, account: widget.account),
    PersonSection.profile => _profilePage(),
    PersonSection.more => _more(),
  };

  Widget _summary() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final own = !a.private && !a.hasProfile;
    return BalanceColumns(
      left: [
        if (a.private)
          SettingsGroup(
            children: [
              SettingRow(
                title: l10n.personPrivate,
                subtitle: l10n.balancePrivateHint,
              ),
            ],
          )
        else
          _today(),
        if (lendReady(a)) LendCard(host: host, account: a, list: widget.list),
        PersonRequests(host: host, account: a),
        if (a.clockBehind && a.limited)
          SettingsGroup(
            children: [
              ActionRow(
                title: l10n.balanceClockBehind,
                subtitle: l10n.balanceClockBehindHint(a.day),
                label: l10n.balanceAlign,
                onPressed: _when(() => _change((api) => api.align(a.sid))),
              ),
            ],
          ),
        if (a.hasProfile)
          if (widget.list.where((k) => k.sid == a.profile).firstOrNull
              case final kid?)
            SettingsGroup(
              children: [
                NavRow(
                  icon: Icons.person_outline,
                  title: kid.shortName,
                  subtitle: l10n.personUsedByHint,
                  onTap: () => widget.onPerson(kid.sid),
                ),
              ],
            ),
        if (own && a.limited) _settings(),
        if (own && !a.limited && !lendReady(a))
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: _blocked == null ? _when(_edit) : null,
              icon: const Icon(Icons.hourglass_bottom_outlined),
              label: Text(l10n.personSetLimit),
            ),
          ),
        if (own && !a.limited)
          if (_blocked case final why?)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
              child: Text(why),
            ),
        if (_parent case final p? when !a.kid && !a.private)
          if (a.admin || a.shared)
            LendSetting(
              host: host,
              account: a,
              list: widget.list,
              parent: p,
              admin: a.canAdmin ? a.shortName : _admins.firstOrNull ?? '',
            ),
        if (!widget.tabs)
          SettingsGroup(
            children: [
              NavRow(
                icon: Icons.tune,
                title: l10n.personMore,
                subtitle: _waiting > 0
                    ? l10n.tabTasksWaiting(_waiting)
                    : l10n.personMoreHint,
                onTap: () => widget.onOpen(PersonSection.more),
              ),
            ],
          ),
      ],
      right: widget.tabs ? _report() : const [],
    );
  }

  /// Onay bekleyen görev sayısı.
  int get _waiting => (widget.account.tasks ?? const <BalanceTask>[])
      .where((t) => t.state == BalanceTaskState.waiting)
      .length;

  /// Sınırı olan kişinin en çok değişen dört ayarı.
  Widget _settings() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final r = a.limit, h = a.hours;
    return SettingsGroup(
      children: [
        NavRow(
          icon: Icons.schedule,
          title: l10n.timeGroup,
          subtitle: r == null
              ? null
              : [
                  ?balanceDaysText(l10n, r),
                  if (r.offDays.isNotEmpty)
                    l10n.balanceOffDaysValue(balanceDays(l10n, r.offDays)),
                ].join(' · ').nullIfEmpty,
          value: r == null ? l10n.personNone : _minutes(r),
          onTap: _when(() => _edit(null, _LimitPart.time)),
        ),
        if (h != null || a.now != null)
          NavRow(
            icon: Icons.nights_stay_outlined,
            title: l10n.balanceHoursTitle,
            subtitle: h == null
                ? null
                : balanceHoursLines(l10n, h.windows, h.closed).join('\n'),
            value: h == null ? l10n.personNone : null,
            onTap: _when(_editHours),
          ),
        if (r != null || h != null)
          NavRow(
            icon: Icons.lock_outline,
            title: l10n.balanceActionLabel,
            value: balanceActionText(l10n, (r ?? h)!.action),
            onTap: _when(
              r != null ? () => _edit(null, _LimitPart.action) : _editHours,
            ),
          ),
        if (a.apps != null)
          NavRow(
            icon: Icons.apps,
            title: l10n.tabApps,
            subtitle: a.appRules.isEmpty
                ? l10n.tabAppsHint
                : a.appRules.map((r) => r.app!.name).take(3).join(', '),
            onTap: () => widget.onOpen(PersonSection.apps),
          ),
      ],
    );
  }

  Widget _more() => BalanceColumns(left: [_tiles()], right: _report());

  /// Son yedi gün ve bugün en çok kullanılanlar.
  List<Widget> _report() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    if (a.private || a.hasProfile) return const [];
    final days = balanceWeekTotal(ref, host, [a]);
    final apps = (a.apps ?? const <BalanceApp>[]).take(5).toList();
    return [
      if (days != null)
        SettingsGroup(
          title: l10n.last7,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WeekChart(days),
                  const SizedBox(height: 8),
                  Text(
                    l10n.last7Unit,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _weekRow(),
          ],
        )
      else if (widget.list.hasWeek)
        SettingsGroup(children: [_weekRow()]),
      if (apps.isNotEmpty)
        SettingsGroup(
          title: l10n.topToday,
          children: [
            for (final x in apps)
              ValueRow(
                title: x.name,
                subtitle: switch (a.appRules
                    .where((r) => r.app!.id == x.id)
                    .firstOrNull) {
                  final r? => l10n.balanceLimitValue(_minutes(r)),
                  null => null,
                },
                value: _usedText(x.used),
              ),
          ],
        ),
    ];
  }

  Widget _weekRow() => NavRow(
    title: balanceL10n(context).last7Open,
    onTap: () => Navigator.of(context).push(
      balanceRoute(
        (_) => WeekPage(
          host: host,
          bar: widget.bar,
          sid: widget.account.sid,
          name: widget.account.shortName,
        ),
      ),
    ),
  );

  String _usedText(Duration d) => d.inMinutes == 0
      ? balanceL10n(context).balanceUnderMinute
      : balanceTime(balanceL10n(context), d);

  String _minutes(BalanceRule r) => balanceTime(
    balanceL10n(context),
    Duration(minutes: r.todayMinutes ?? r.minutes),
  );

  Widget _today() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final r = a.limit;
    final counting =
        !a.paused &&
        !a.hasProfile &&
        a.now?.reason != BalanceReason.parent &&
        r != null &&
        !r.skipped &&
        !r.off &&
        !r.over;
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(counting ? l10n.todayLeft : l10n.todayPlain, style: muted),
            Text(
              counting
                  ? balanceTime(l10n, r.remaining, roundUp: true)
                  : personState(l10n, widget.list, a),
              style: counting ? text.headlineMedium : text.titleLarge,
            ),
            if (personMeter(a) case final v?) ...[
              const SizedBox(height: 10),
              PersonMeter(v),
            ],
            const SizedBox(height: 8),
            Text(
              r == null || a.hasProfile
                  ? l10n.todayUsed(balanceTime(l10n, a.used))
                  : l10n.todayUsedOf(balanceTime(l10n, a.counted), _minutes(r)),
              style: muted,
            ),
            if (r != null && !a.hasProfile)
              for (final x in a.elsewhere)
                Text(
                  l10n.todayElsewhere(x.name, balanceTime(l10n, x.used)),
                  style: muted,
                ),
            if (counting && r.extra > Duration.zero)
              Text(l10n.balanceExtra(balanceTime(l10n, r.extra)), style: muted),
            if (a.current) Text(l10n.balanceCurrent, style: muted),
            if (a.now case final now?
                when a.limited || now.reason == BalanceReason.exempt) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.balanceNow}: ${balanceNowText(l10n, now, a.day)}',
                style: muted,
              ),
            ],
            if (!host.local &&
                QuickButtons.shows(widget.list, a) &&
                !a.hasProfile) ...[
              const SizedBox(height: 14),
              QuickButtons(
                host: host,
                account: a,
                list: widget.list,
                admin: a.canAdmin ? a.shortName : _admins.firstOrNull ?? '',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tiles() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final waiting = _waiting;
    final tiles = [
      for (final s in personSections(a).skip(1))
        // Sınırı olanda Uygulamalar kişinin sayfasındadır.
        if (s != PersonSection.apps || !a.limited)
          _Tile(
            icon: switch (s) {
              PersonSection.time => Icons.schedule,
              PersonSection.apps => Icons.apps,
              PersonSection.tasks => Icons.task_alt,
              _ => Icons.person_outline,
            },
            title: personSectionName(l10n, s),
            subtitle: switch (s) {
              PersonSection.time => l10n.tabTimeHint,
              PersonSection.apps => l10n.tabAppsHint,
              PersonSection.tasks =>
                waiting > 0
                    ? l10n.tabTasksWaiting(waiting)
                    : l10n.taskCount(a.tasks!.length),
              _ => a.kid ? kidAgeText(l10n, a.age) : l10n.tabProfileHint,
            },
            onTap: () => widget.onOpen(s),
          ),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[i]),
                  if (i + 1 < tiles.length) ...[
                    const SizedBox(width: 12),
                    Expanded(child: tiles[i + 1]),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _time() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    return BalanceColumns(
      left: [
        SettingsGroup(
          title: l10n.timeGroup,
          children: [
            if (a.limit case final r?) ...[
              ActionRow(
                title: l10n.balanceLimitValue(_minutes(r)),
                subtitle: balanceRuleState(l10n, r),
                label: l10n.balanceChange,
                onPressed: _when(_edit),
              ),
              NavRow(
                title: _perDay ? l10n.perDayTitle : l10n.balanceOffDays,
                subtitle: [
                  balanceDaysText(l10n, r) ?? l10n.balanceDaysSame,
                  if (r.offDays.isNotEmpty)
                    l10n.balanceOffDaysValue(balanceDays(l10n, r.offDays)),
                ].join(' · '),
                onTap: _when(_edit),
              ),
              NavRow(
                title: l10n.balanceActionLabel,
                subtitle: balanceActionText(l10n, r.action),
                onTap: _when(_edit),
              ),
              if (_canAsk(r))
                ActionRow(
                  title: l10n.balanceAskMore,
                  subtitle: l10n.balanceAskMoreHint,
                  label: l10n.balanceAskShort,
                  onPressed: _when(() => _ask(r)),
                ),
              SwitchRow(
                title: l10n.balanceSkipToday,
                subtitle: l10n.balanceSkipHint,
                value: r.skipped,
                onChanged: busy
                    ? null
                    : (v) => _change((api) => api.skip(a.sid, r.id, v)),
              ),
              ActionRow(
                title: l10n.balanceRemoveTitle,
                label: l10n.balanceRemove,
                danger: true,
                onPressed: _when(() => _remove(r)),
              ),
            ] else
              ActionRow(
                title: l10n.balanceNoLimit,
                subtitle: a.admin ? l10n.balanceAdminAccount : null,
                label: l10n.balanceAdd,
                disabledReason: _blocked,
                onPressed: _when(_edit),
              ),
          ],
        ),
        SharedTimeGroup(host: host, account: a, list: widget.list),
      ],
      right: [
        if (a.hours != null ||
            a.now != null ||
            a.homework != null ||
            a.breaks != null)
          SettingsGroup(
            title: l10n.hoursGroup,
            children: [
              if (a.hours case final r?)
                ActionRow(
                  title: l10n.balanceHoursTitle,
                  subtitle: [
                    ...balanceHoursLines(l10n, r.windows, r.closed),
                    '${balanceRuleState(l10n, r, a.day)} · ${balanceActionText(l10n, r.action)}',
                  ].join('\n'),
                  label: l10n.balanceChange,
                  onPressed: _when(_editHours),
                )
              else if (a.now != null)
                ActionRow(
                  title: l10n.balanceNoHours,
                  label: l10n.balanceAdd,
                  disabledReason: _blocked,
                  onPressed: _when(_editHours),
                ),
              if (a.homework case final h?)
                ActionRow(
                  title: l10n.homeworkTitle,
                  subtitle: h.windows.isEmpty
                      ? l10n.homeworkHint
                      : balanceHomeworkText(l10n, h, a.day),
                  label: h.windows.isEmpty
                      ? l10n.balanceAdd
                      : l10n.balanceChange,
                  disabledReason: _blocked,
                  onPressed: _when(_editHomework),
                ),
              if (a.breaks case final b?)
                ActionRow(
                  title: l10n.breaksTitle,
                  subtitle: balanceBreaksText(l10n, b),
                  label: b.isOff ? l10n.breaksSet : l10n.balanceChange,
                  onPressed: _when(() async {
                    if (!await _ready() || !mounted) return;
                    final v = await showBreaksDialog(context, a.shortName, b);
                    if (v != null && mounted) {
                      await _change((api) => api.breaks(a.sid, v));
                    }
                  }),
                ),
            ],
          ),
      ],
    );
  }

  Widget _apps() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final apps = a.apps ?? const <BalanceApp>[];
    final ruled = {for (final r in a.appRules) r.app!.id};
    final others = [
      for (final x in apps)
        if (!ruled.contains(x.id)) x,
    ];
    return BalanceColumns(
      left: [
        SettingsGroup(
          title: l10n.appsLimited,
          children: [
            for (final r in a.appRules)
              NavRow(
                icon: r.category == null
                    ? Icons.hourglass_bottom_outlined
                    : Icons.category_outlined,
                title: r.app!.name,
                subtitle: [
                  if (r.category != null) l10n.categoryShared,
                  l10n.balanceLimitValue(_minutes(r)),
                  balanceRuleState(l10n, r),
                  balanceActionText(l10n, r.action),
                  ?balanceDaysText(l10n, r),
                  if (r.offDays.isNotEmpty)
                    l10n.balanceOffDaysValue(balanceDays(l10n, r.offDays)),
                ].join(' · '),
                value: balanceTime(l10n, _usedOf(apps, r)),
                onTap: _when(() => _edit(r.app)),
              ),
            ActionRow(
              title: l10n.balanceAddApp,
              subtitle: l10n.balanceAppHint,
              label: l10n.balancePick,
              disabledReason: _blocked,
              onPressed: _when(() async {
                if (await _ready() && mounted) await _pick(_edit);
              }),
            ),
            if (widget.list.categorized != null)
              ActionRow(
                title: l10n.categoryLimit,
                subtitle: l10n.categoryLimitHint,
                label: l10n.balancePick,
                disabledReason: _blocked,
                onPressed: _when(() async {
                  if (!await _ready() || !mounted) return;
                  final c = await pickBalanceCategory(context);
                  if (c != null && mounted) await _edit(c);
                }),
              ),
          ],
        ),
        if (others.isNotEmpty)
          SettingsGroup(
            title: l10n.appsToday,
            children: [
              for (final x in _allApps ? others : others.take(_shownApps))
                NavRow(
                  title: x.name,
                  value: _usedText(x.used),
                  onTap: _when(() => _edit(x)),
                ),
              if (!_allApps && others.length > _shownApps)
                NavRow(
                  title: l10n.balanceMoreApps(others.length - _shownApps),
                  onTap: () => setState(() => _allApps = true),
                ),
            ],
          ),
        if (a.exempt.isNotEmpty || a.now != null)
          SettingsGroup(
            title: l10n.appsExempt,
            children: [
              for (final x in a.exempt)
                ActionRow(
                  title: x.name,
                  subtitle: l10n.balanceNotCounted,
                  label: l10n.balanceExemptRemove,
                  onPressed: _when(() => _exempt(x, false)),
                ),
              if (a.now != null)
                ActionRow(
                  title: l10n.balanceExemptAdd,
                  subtitle: l10n.balanceExemptHint,
                  label: l10n.balancePick,
                  onPressed: _when(() => _pick((x) => _exempt(x, true))),
                ),
            ],
          ),
      ],
      right: [
        if (a.gate case final g?)
          AppRulesBody(host: host, account: a, gate: g, ready: _ready),
      ],
    );
  }

  bool _allApps = false;
  static const _shownApps = 5;

  static Duration _usedOf(List<BalanceApp> apps, BalanceRule r) =>
      r.used ??
      apps.where((x) => x.id == r.app!.id).firstOrNull?.used ??
      Duration.zero;

  Widget _profilePage() {
    final l10n = balanceL10n(context);
    final a = widget.account;
    final linked = [
      for (final x in widget.list)
        if (a.kid && x.profile == a.sid) x.shortName,
    ];
    final free = a.kid ? balanceFree(widget.list) : const <BalanceAccount>[];
    // Eski motor sınırı olan hesabı kişiye geçiremez.
    final old = _moves && !widget.list.canAdopt;
    final account = <Widget>[
      if (a.kid)
        if (free.isEmpty)
          ValueRow(
            title: l10n.linkedAccounts,
            value: linked.isEmpty ? l10n.linkedNone : linked.join(', '),
          )
        else
          ActionRow(
            title: l10n.linkedAccounts,
            subtitle: linked.isEmpty ? l10n.linkedHint : linked.join(', '),
            label: l10n.personLink,
            onPressed: _when(() => _link(free)),
          )
      else ...[
        if (widget.list.kids != null)
          ActionRow(
            title: l10n.balanceKidUser,
            subtitle: a.hasProfile
                ? l10n.balanceKidUserHint(
                    _kids.where((k) => k.sid == a.profile).firstOrNull?.name ??
                        '',
                  )
                : l10n.balanceKidUserNone,
            label: a.hasProfile ? l10n.balanceChange : l10n.balancePick,
            disabledReason: old ? l10n.personAccountOld : null,
            onPressed: old ? null : _when(_profile),
          ),
        if (_parent case final p?)
          SwitchRow(
            title: l10n.balanceShared,
            subtitle: a.shared
                ? balanceSharedText(l10n, p)
                : l10n.balanceSharedHint,
            value: a.shared,
            onChanged: busy
                ? null
                : (on) =>
                      on ? _share() : _change((api) => api.share(a.sid, false)),
          ),
      ],
      if (a.child case final child?)
        SwitchRow(
          title: l10n.balanceChildOnly,
          subtitle: l10n.balanceChildOnlyHint,
          value: child != BalanceChild.always,
          onChanged: busy
              ? null
              : (on) => _change((api) => api.childOnly(a.sid, on)),
        ),
    ];
    return BalanceColumns(
      left: [
        SettingsGroup(
          title: l10n.profilePerson,
          children: [
            if (a.kid) ...[
              ActionRow(
                title: l10n.balanceKidEdit,
                subtitle: '${a.name}, ${kidAgeText(l10n, a.age)}',
                label: l10n.balanceChange,
                onPressed: _when(_editKid),
              ),
              if (KidPreset.byAge[a.age] case final p?)
                ActionRow(
                  title: l10n.balancePreset,
                  subtitle: l10n.balancePresetHint,
                  label: l10n.balancePresetShow,
                  onPressed: _when(() => _preset(p)),
                ),
            ] else
              SettingRow(
                title: a.name,
                subtitle: a.admin ? l10n.balanceAdminAccount : null,
              ),
          ],
        ),
      ],
      right: [
        if (account.isNotEmpty)
          SettingsGroup(title: l10n.profileAccount, children: account),
        if (a.kid)
          SettingsGroup(
            children: [
              ActionRow(
                title: l10n.balanceKidRemoveTitle,
                label: l10n.balanceKidRemove,
                danger: true,
                onPressed: _when(_removeKid),
              ),
            ],
          ),
      ],
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 118),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: c.onSecondaryContainer),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: text.bodySmall?.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
