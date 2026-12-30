import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../setup.dart';
import '../state.dart';
import '../text.dart';
import '../widgets.dart';
import 'child_page.dart';
import 'frame.dart';
import 'general_page.dart';
import 'kids.dart';
import 'lend.dart';
import 'parent_password.dart';
import 'person_page.dart';
import 'requests.dart';
import 'week_chart.dart';

/// Dijital denge: önce cihaz ([bar]), sonra kişi, sonra ayar. Dar yerde kişi ve başlıkları ayrı
/// sayfalardır; geniş yerde solda kişiler, sağda sekmeler. Kaydırma bu ekranındır: sınırlı yükseklik
/// ister.
class BalanceView extends ConsumerStatefulWidget {
  const BalanceView({
    super.key,
    required this.host,
    this.installer,
    this.bar,
    this.top,
    this.absent,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });
  final BalanceHost host;

  /// Motoru bu bilgisayara kuran taraf; null: kurma satırları görünmez.
  final BalanceInstaller? installer;
  final BalanceBar? bar;

  /// İlk sayfanın üstünde [bar] yerine durur (cihaz seçimi); kendi kenar boşluğunu verir.
  final Widget? top;

  /// Motor kurulu değilken ve buradan kurulamıyorken görünür: nasıl kurulacağı.
  final Widget Function(BuildContext context, BalanceEngine engine)? absent;
  final EdgeInsets padding;

  @override
  ConsumerState<BalanceView> createState() => _BalanceViewState();
}

class _BalanceViewState extends ConsumerState<BalanceView> {
  /// Telefondaki açık sayfaların kişisi.
  final _who = ValueNotifier('');

  /// Geniş görünümde seçilen kişi; boş: herkes.
  String _sid = '';
  bool _general = false;
  PersonSection _section = PersonSection.summary;

  BalanceHost get host => widget.host;

  @override
  void dispose() {
    _who.dispose();
    super.dispose();
  }

  void _openPerson(String sid) {
    _who.value = sid;
    Navigator.of(context).push(
      balanceRoute(
        (_) => BalancePersonPage(host: host, bar: widget.bar, who: _who),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final state = ref.watch(balanceProvider(host));
    final list = state.value;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth - widget.padding.horizontal >= 720;
        final people = list != null && list.engine == null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.top case final top?)
              top
            else if (widget.bar case final bar?)
              Padding(
                padding: widget.padding.copyWith(top: 4, bottom: 12),
                child: bar(
                  context,
                  wide || !people
                      ? null
                      : (
                          name: l10n.personEveryone,
                          onTap: () => _pickPerson(list),
                        ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                key: PageStorageKey((_sid, _general, _section)),
                padding: widget.padding.copyWith(bottom: 24),
                child: list == null
                    ? _unavailable(l10n, state)
                    : !people
                    ? _stopped(l10n, list)
                    : wide
                    ? _wide(l10n, list)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ..._everyone(l10n, list),
                          _people(l10n, list),
                          _generalOf(list),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickPerson(BalanceList list) async {
    final sid = await showPersonPicker(context, host, list, '');
    if (sid != null && sid.isNotEmpty && mounted) _openPerson(sid);
  }

  Widget _unavailable(
    BalanceLocalizations l10n,
    AsyncValue<BalanceList?> state,
  ) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: state.isLoading
          ? const CircularProgressIndicator()
          : Text(
              state.hasError
                  ? host.errorText(l10n.localeName, state.error!)
                  : l10n.balanceUnsupported,
              textAlign: TextAlign.center,
            ),
    ),
  );

  /// Motor kurulu değil ya da çalışmıyor: kurma ve ebeveyn parolası.
  Widget _stopped(BalanceLocalizations l10n, BalanceList list) {
    final engine = list.engine!;
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (switch (engine.state) {
                  'stopped' => l10n.setupStopped,
                  'update' => l10n.setupMismatch,
                  _ => null,
                }
                case final text?)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  text,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (engine.state == 'absent')
              if (widget.absent case final build?) build(context, engine),
            if (widget.installer case final i?)
              BalanceSetupGroup(
                installer: i,
                engine: engine,
                onDone: () => ref.invalidate(balanceProvider(host)),
              ),
            if (list.parent case final p?)
              ParentPasswordGroup(
                host: host,
                parent: p,
                admin: parentAdmin(list),
              ),
          ],
        ),
      ),
    );
  }

  Widget _generalOf(BalanceList list) => BalanceGeneral(
    host: host,
    list: list,
    bar: widget.bar,
    installer: widget.installer,
  );

  /// Herkesin bugünü, son yedi gün ve bekleyen istekler.
  List<Widget> _everyone(BalanceLocalizations l10n, BalanceList list) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    // Çocuğun Windows hesabı ayrıca toplanmaz: süre çocuğundur.
    final counted = [
      for (final a in list)
        if (!a.private && !a.hasProfile) a,
    ];
    final days = balanceWeekTotal(ref, host, counted);
    return [
      if (balanceLender(list) case final a?)
        LendCard(
          key: ValueKey(('lend', a.sid)),
          host: host,
          account: a,
          list: list,
        ),
      if (!host.local && list.any((a) => a.limited))
        host.askOffer(l10n.balanceAskOffer),
      if (counted.isNotEmpty)
        Card(
          margin: const EdgeInsets.only(bottom: 20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.todayEveryone, style: muted),
                Text(
                  balanceTime(
                    l10n,
                    counted.fold(Duration.zero, (sum, a) => sum + a.used),
                  ),
                  style: text.headlineMedium,
                ),
                if (days != null) ...[
                  const SizedBox(height: 16),
                  WeekChart(days),
                  const SizedBox(height: 8),
                  Text('${l10n.last7}. ${l10n.last7Unit}', style: muted),
                ],
              ],
            ),
          ),
        ),
      for (final a in balancePeople(list))
        PersonRequests(key: ValueKey(a.sid), host: host, account: a),
      if (balanceOnScreen(list) case final a? when host.local)
        SettingsGroup(
          children: [
            NavRow(
              icon: Icons.person_outline,
              title: l10n.childTitle,
              subtitle: a.shortName,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => ChildPage(host: host)),
              ),
            ),
          ],
        ),
    ];
  }

  /// Denetlenenler, sonra öteki Windows hesapları.
  Widget _people(BalanceLocalizations l10n, BalanceList list) {
    final g = balanceGroups(balancePeople(list));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (g.people.isNotEmpty || list.kids != null)
          _group(l10n, list, l10n.supervised, g.people, [
            if (list.kids != null) KidAddRow(host: host),
          ]),
        if (g.accounts.isNotEmpty)
          _group(l10n, list, l10n.windowsAccounts, g.accounts),
      ],
    );
  }

  Widget _group(
    BalanceLocalizations l10n,
    BalanceList list,
    String title,
    List<BalanceAccount> people, [
    List<Widget> end = const [],
  ]) => SettingsGroup(
    title: title,
    children: [
      for (final a in people)
        MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => _openPerson(a.sid),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingRow(
                    leading: _Avatar(a),
                    title: a.shortName,
                    subtitle: [
                      personState(l10n, list, a),
                      if (a.current) l10n.balanceCurrent,
                    ].join(' · '),
                    end: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!a.private) ValueText(balanceTime(l10n, a.used)),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                  if (personMeter(a) case final v?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(70, 0, 16, 12),
                      child: PersonMeter(v),
                    ),
                ],
              ),
            ),
          ),
        ),
      ...end,
    ],
  );

  Widget _wide(BalanceLocalizations l10n, BalanceList list) {
    final a = list.where((a) => a.sid == _sid).firstOrNull;
    final sections = a == null ? const <PersonSection>[] : personSections(a);
    final section = sections.contains(_section)
        ? _section
        : PersonSection.summary;
    void pick(String sid, {bool general = false}) => setState(() {
      _sid = sid;
      _general = general;
    });
    final g = balanceGroups(balancePeople(list));
    Widget side(BalanceAccount x) => _SideRow(
      leading: _Avatar(x),
      title: x.shortName,
      subtitle: personState(l10n, list, x),
      selected: x.sid == a?.sid,
      onTap: () => pick(x.sid),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 220,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SideRow(
                leading: const Icon(Icons.groups_outlined),
                title: l10n.personEveryone,
                subtitle: l10n.tabSummary,
                selected: a == null && !_general,
                onTap: () => pick(''),
              ),
              const SizedBox(height: 16),
              if (g.people.isNotEmpty || list.kids != null)
                GroupTitle(l10n.supervised),
              ...g.people.map(side),
              if (list.kids != null) KidAddRow(host: host, narrow: true),
              if (g.accounts.isNotEmpty) ...[
                const SizedBox(height: 16),
                GroupTitle(l10n.windowsAccounts),
                ...g.accounts.map(side),
              ],
              const SizedBox(height: 16),
              _SideRow(
                leading: const Icon(Icons.tune),
                title: l10n.generalTitle,
                selected: _general,
                onTap: () => pick('', general: true),
              ),
            ],
          ),
        ),
        const SizedBox(width: 22),
        Expanded(
          child: _general
              ? _generalOf(list)
              : a == null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _everyone(l10n, list),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Tabs(
                      labels: {
                        for (final s in sections) s: personSectionName(l10n, s),
                      },
                      value: section,
                      onChanged: (s) => setState(() => _section = s),
                    ),
                    const SizedBox(height: 16),
                    PersonBody(
                      key: ValueKey((a.sid, section)),
                      host: host,
                      account: a,
                      list: list,
                      bar: widget.bar,
                      section: section,
                      onGone: () => pick(''),
                      tabs: true,
                      onOpen: (s) => setState(() => _section = s),
                      onPerson: (sid) {
                        _section = PersonSection.summary;
                        pick(sid);
                      },
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Kişinin baş harfi.
class _Avatar extends StatelessWidget {
  const _Avatar(this.account);
  final BalanceAccount account;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final name = account.shortName;
    final first = name.isEmpty ? '?' : name.characters.first;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 20,
        backgroundColor: c.secondaryContainer,
        foregroundColor: c.onSecondaryContainer,
        child: Text(first == 'i' ? 'İ' : first.toUpperCase()),
      ),
    );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow({
    required this.leading,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });
  final Widget leading;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? c.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    SizedBox(width: 40, child: Center(child: leading)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: text.titleSmall),
                          if (subtitle case final s?)
                            Text(
                              s,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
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

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.labels,
    required this.value,
    required this.onChanged,
  });
  final Map<PersonSection, String> labels;
  final PersonSection value;
  final ValueChanged<PersonSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final MapEntry(key: s, value: label) in labels.entries)
              Semantics(
                button: true,
                selected: s == value,
                child: InkWell(
                  onTap: () => onChanged(s),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2.5,
                          color: s == value ? c.primary : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: s == value ? c.onSurface : c.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
