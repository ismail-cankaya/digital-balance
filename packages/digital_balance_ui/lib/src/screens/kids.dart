import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../motion.dart';
import '../state.dart';
import '../text.dart';
import '../wheel.dart';
import '../widgets.dart';
import 'frame.dart';

/// Yaş aralığına göre önerilen süre ve saatler; başlangıç içindir, ebeveyn değiştirir.
class KidPreset {
  const KidPreset(this.school, this.free, this.from, this.to, this.freeTo);

  /// Okul günü ve hafta sonu, dakika.
  final int school, free;

  /// Kullanım saatleri; [freeTo]: cuma ve cumartesi bitişi.
  final String from, to, freeTo;

  static const byAge = {
    '2-4': KidPreset(30, 60, '09:00', '18:30', '18:30'),
    '5-7': KidPreset(60, 90, '08:00', '19:30', '20:00'),
    '8-12': KidPreset(90, 120, '08:00', '20:30', '21:30'),
    '13-17': KidPreset(120, 180, '08:00', '21:30', '22:30'),
  };

  List<BalanceWindow> get windows => [
    if (to == freeTo)
      BalanceWindow(days: const [1, 2, 3, 4, 5, 6, 7], from: from, to: to)
    else ...[
      BalanceWindow(days: const [1, 2, 3, 4, 7], from: from, to: to),
      BalanceWindow(days: const [5, 6], from: from, to: freeTo),
    ],
  ];

  Future<BalanceList> apply(BalanceApi api, String sid) async {
    await api.save(
      sid,
      minutes: school,
      action: BalanceAction.dim,
      offDays: const [],
      dayMinutes: [for (var d = 1; d <= 7; d++) d < 6 ? school : free],
    );
    return api.hours(sid, windows, BalanceAction.dim);
  }

  String describe(BalanceLocalizations l10n) => [
    l10n.balancePresetSchool(balanceTime(l10n, Duration(minutes: school))),
    l10n.balancePresetFree(balanceTime(l10n, Duration(minutes: free))),
    for (final w in windows) balanceWindowText(l10n, w),
  ].join('\n');
}

String kidAgeText(BalanceLocalizations l10n, String age) =>
    age.isEmpty ? l10n.balanceKidNoAge : l10n.balanceKidAgeValue(age);

/// Kişinin adını ve yaş aralığını değiştirtir; vazgeçilirse null.
Future<({String name, String age})?> showKidDialog(
  BuildContext context,
  BalanceAccount kid,
) async {
  final v = await showBalanceDialog<PersonAdd>(
    context: context,
    builder: (_) => _KidDialog(kid: kid),
  );
  return v == null ? null : (name: v.name, age: v.age);
}

/// Yeni kişi; [list] verilirse onun Windows hesabı da seçilir, [account] seçili gelir. [without]:
/// bilgisayarı verenin hesabı, seçilemez.
Future<PersonAdd?> showPersonDialog(
  BuildContext context, {
  required BalanceList? list,
  BalanceAccount? account,
  String? without,
}) => showBalanceDialog(
  context: context,
  builder: (_) => _KidDialog(list: list, account: account, without: without),
);

class _KidDialog extends StatefulWidget {
  const _KidDialog({this.kid, this.list, this.account, this.without});
  final String? without;
  final BalanceAccount? kid, account;
  final BalanceList? list;

  @override
  State<_KidDialog> createState() => _KidDialogState();
}

class _KidDialogState extends State<_KidDialog> {
  late final _name = TextEditingController(
    text: widget.kid?.name ?? widget.account?.shortName,
  );
  late String _age = widget.kid?.age ?? '';
  late BalanceAccount? _account = widget.account;
  int _school = 0, _free = 0;

  late final List<BalanceAccount> _accounts = {
    ?widget.account,
    if (widget.list case final list?)
      ...balanceFree(list).where((a) => a.sid != widget.without),
  }.toList();

  /// Sınırı olduğu hâlde eski motorda bağlanamayan hesap var.
  bool get _old =>
      widget.list != null &&
      !widget.list!.canAdopt &&
      widget.list!.any(
        (a) => !a.kid && a.limited && !a.hasProfile && a.sid != widget.without,
      );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setAge(String age) => setState(() {
    _age = age;
    final p = KidPreset.byAge[age];
    _school = p?.school ?? 0;
    _free = p?.free ?? 0;
  });

  void _save() {
    final timed = _age.isNotEmpty && !(_account?.limited ?? false);
    Navigator.of(context).pop(
      PersonAdd(
        name: _name.text.trim(),
        age: _age,
        account: _account?.sid,
        school: timed ? _school : null,
        free: timed ? _free : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final limited = _account?.limited ?? false;
    final locks =
        limited &&
        [
          ..._account!.rules,
          ?_account!.hours,
        ].any((r) => !balanceSharedActions.contains(r.action));
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.kid == null ? l10n.balanceKidAdd : l10n.balanceKidEdit,
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              decoration: InputDecoration(labelText: l10n.balanceKidName),
              onChanged: (_) => setState(() {}),
            ),
            if (_accounts.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l10n.personAccount),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in _accounts)
                    ChoiceChip(
                      label: Text(a.shortName),
                      selected: _account?.sid == a.sid,
                      onSelected: (on) => setState(() {
                        _account = on ? a : null;
                        if (on && _name.text.trim().isEmpty) {
                          _name.text = a.shortName;
                        }
                      }),
                    ),
                ],
              ),
            ],
            if (limited) ...[
              const SizedBox(height: 8),
              Text(l10n.personAccountMoves, style: small),
              if (locks) Text(l10n.personAccountDims, style: small),
            ] else if (_old) ...[
              const SizedBox(height: 8),
              Text(l10n.personAccountOld, style: small),
            ],
            const SizedBox(height: 16),
            Text(l10n.balanceKidAge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in KidPreset.byAge.keys)
                  ChoiceChip(
                    label: Text(a),
                    selected: _age == a,
                    onSelected: (on) => _setAge(on ? a : ''),
                  ),
              ],
            ),
            if (widget.kid == null && !limited) ...[
              const SizedBox(height: 16),
              if (_age.isEmpty)
                Text(l10n.personNoAgeHint, style: small)
              else ...[
                DurationField(
                  label: l10n.personSchool,
                  minutes: _school,
                  onChanged: (m) => setState(() => _school = m),
                ),
                const SizedBox(height: 12),
                DurationField(
                  label: l10n.personFree,
                  minutes: _free,
                  onChanged: (m) => setState(() => _free = m),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.back),
        ),
        FilledButton(
          onPressed: _name.text.trim().isEmpty ? null : _save,
          child: Text(l10n.balanceSave),
        ),
      ],
    );
  }
}

/// Kişilerden ya da hesaplardan biri; [none] verilirse "hiçbiri" seçeneği boş, [add] verilirse
/// "yeni kişi" seçeneği [pickNew] döner.
Future<String?> showKidPicker(
  BuildContext context,
  List<BalanceAccount> kids, {
  required String title,
  String? none,
  String? add,
}) => showBalanceDialog(
  context: context,
  builder: (context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final k in kids)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(k.sid),
          child: Text(k.shortName),
        ),
      if (add != null)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(pickNew),
          child: Text(add),
        ),
      if (none != null)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(''),
          child: Text(none),
        ),
    ],
  ),
);

const pickNew = '+';

/// Kişi ekler; eklenen listede görünür.
class KidAddRow extends ConsumerStatefulWidget {
  const KidAddRow({super.key, required this.host, this.narrow = false});
  final BalanceHost host;

  /// Bilgisayardaki dar kişi listesinde açıklama yazılmaz.
  final bool narrow;

  @override
  ConsumerState<KidAddRow> createState() => _KidAddRowState();
}

class _KidAddRowState extends ConsumerState<KidAddRow>
    with BalanceChanges<KidAddRow> {
  @override
  BalanceHost get host => widget.host;

  Future<void> _add() async {
    final add = await showPersonDialog(
      context,
      list: ref.read(balanceProvider(host)).value,
    );
    if (add == null || !mounted) return;
    await change(
      add.call,
      person: add.name,
      done: balanceL10n(context).personAdded,
    );
  }

  @override
  Widget build(BuildContext context) => NavRow(
    icon: Icons.person_add_alt,
    title: balanceL10n(context).balanceKidAdd,
    subtitle: widget.narrow ? null : balanceL10n(context).balanceKidsHint,
    onTap: busy ? null : _add,
  );
}
