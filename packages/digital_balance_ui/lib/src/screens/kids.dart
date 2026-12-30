import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../state.dart';
import '../text.dart';
import '../widgets.dart';
import 'frame.dart';
import 'lend.dart';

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

/// Kişinin adı, yaş aralığı ve [accounts]'tan seçilen kendi Windows hesabı; vazgeçilirse null.
Future<({String name, String age, String? account})?> showKidDialog(
  BuildContext context, {
  BalanceAccount? kid,
  List<BalanceAccount> accounts = const [],
}) => showDialog(context: context, builder: (_) => _KidDialog(kid, accounts));

class _KidDialog extends StatefulWidget {
  const _KidDialog(this.kid, this.accounts);
  final BalanceAccount? kid;
  final List<BalanceAccount> accounts;

  @override
  State<_KidDialog> createState() => _KidDialogState();
}

class _KidDialogState extends State<_KidDialog> {
  late final _name = TextEditingController(text: widget.kid?.name);
  late String _age = widget.kid?.age ?? '';
  String? _account;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final name = _name.text.trim();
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
            const SizedBox(height: 8),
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
                    onSelected: (on) => setState(() => _age = on ? a : ''),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.balanceKidAgeHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (widget.accounts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.personAccount),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in widget.accounts)
                    ChoiceChip(
                      label: Text(a.shortName),
                      selected: _account == a.sid,
                      onSelected: (on) => setState(() {
                        _account = on ? a.sid : null;
                        if (on && _name.text.trim().isEmpty) {
                          _name.text = a.shortName;
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.personAccountHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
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
          onPressed: name.isEmpty
              ? null
              : () =>
                    Navigator.of(context)
                        .pop((name: name, age: _age, account: _account)),
          child: Text(l10n.balanceSave),
        ),
      ],
    );
  }
}

/// Hesaplardan ya da kişilerden biri; [none] verilirse "hiçbiri" seçeneği boş metin döner.
Future<String?> showKidPicker(
  BuildContext context,
  List<BalanceAccount> kids, {
  required String title,
  String? none,
}) => showDialog(
  context: context,
  builder: (context) => SimpleDialog(
    title: Text(title),
    children: [
      for (final k in kids)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(k.sid),
          child: Text(k.shortName),
        ),
      if (none != null)
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(''),
          child: Text(none),
        ),
    ],
  ),
);

/// Kişi ekler; eklenen profil listede görünür.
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
    final v = await showKidDialog(
      context,
      accounts: [
        for (final a in ref.read(balanceProvider(host)).value ?? const [])
          if (canLink(a) && !a.admin) a,
      ],
    );
    if (v == null || !mounted) return;
    String? made;
    await change(
      person: v.name,
      done: balanceL10n(context).personAdded,
      (api) => addPerson(
        api,
        name: v.name,
        age: v.age,
        account: v.account,
        made: made,
        onMade: (sid) => made = sid,
      ),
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
