import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../motion.dart';
import '../text.dart';
import '../wheel.dart';
import '../widgets.dart';

/// Telefonun çocuk modunun ayarları.
class ChildModeSettings {
  const ChildModeSettings({
    required this.apps,
    required this.minutes,
    required this.biometric,
    required this.password,
    required this.finger,
    required this.access,
    this.remote = false,
    this.limited = false,
  });

  /// İzinli paketler.
  final Set<String> apps;

  /// 0: süre yok.
  final int minutes;

  /// Telefonun kabul ettiği en uzun süre (`ChildMode.MAX_MINUTES`).
  static const maxMinutes = 12 * 60;

  /// Parmak iziyle de çıkılır.
  final bool biometric;

  /// Parola konmuş.
  final bool password;

  /// Telefonda kayıtlı parmak izi var.
  final bool finger;

  /// Erişilebilirlik hizmeti açık.
  final bool access;

  /// Eşli cihazlar bu telefona günlük süre koyabilir.
  final bool remote;

  /// Günlük süre konmuş: kapatmak ve parolayı değiştirmek parola ister.
  final bool limited;
}

/// Android tarafı (`digital_balance_phone`).
abstract interface class ChildModeControl {
  Future<ChildModeSettings> get();
  Future<void> set({
    required Set<String> apps,
    required int minutes,
    required bool biometric,
  });

  /// null: değişti; yoksa neden (`wrong`, `wait`). [old] yalnız günlük süre konmuşken gerekir.
  Future<String?> setPassword(String p, {String? old});

  /// Eşli cihazların günlük süre koyması. null: oldu; yoksa neden (`password`: parola yok, `wrong`,
  /// `wait`). [password] yalnız konmuş süreyi kapatırken gerekir.
  Future<String?> setRemote(bool on, {String? password});

  /// null: başladı; yoksa eksik olan (`access`, `password`, `apps`).
  Future<String?> start();
}

/// Telefondaki bir uygulama.
typedef ChildModeApp = ({String package, String label});

/// Çocuk modu sayfasının uygulamadan istedikleri.
abstract class ChildModePhone implements ErrorTexts {
  const ChildModePhone();
  ChildModeControl get control;

  /// Uygulama izin ekranından dönünce.
  Stream<void> get permissionsChanged;

  /// Seçilebilecek uygulamalar.
  Future<List<ChildModeApp>> apps();

  /// Erişilebilirlik izninin ekranını açar.
  Future<void> openAccess();

  /// Uygulamanın sayfa çerçevesi: başlık, geri düğmesi ve altında [child].
  Widget page(
    BuildContext context, {
    required String title,
    required Widget child,
  });

  /// Sayfanın yan boşluğu.
  double padding(BuildContext context) => 16;
}

/// Uygulama override eder.
final childModePhoneProvider = Provider<ChildModePhone>(
  (_) => throw UnimplementedError('childModePhoneProvider'),
);

final childModeProvider = FutureProvider.autoDispose<ChildModeSettings>((ref) {
  final phone = ref.watch(childModePhoneProvider);
  final sub = phone.permissionsChanged.listen((_) => ref.invalidateSelf());
  ref.onDispose(sub.cancel);
  return phone.control.get();
}, retry: (_, _) => null);

/// Uygulama listesi, ada göre sıralı.
final _appsProvider = FutureProvider.autoDispose<List<ChildModeApp>>((
  ref,
) async {
  final apps = await ref.watch(childModePhoneProvider).apps();
  return [...apps]..sort((a, b) => compareTurkish(a.label, b.label));
}, retry: (_, _) => null);

/// "Bu cihaz" sayfasındaki giriş.
class ChildModeRow extends StatelessWidget {
  const ChildModeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return NavRow(
      icon: Icons.child_care,
      title: l10n.phoneChildTitle,
      subtitle: l10n.phoneChildHint,
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const ChildModePage())),
    );
  }
}

class ChildModePage extends ConsumerWidget {
  const ChildModePage({super.key});

  Future<void> _save(
    BuildContext context,
    ChildModeSettings s, {
    int? minutes,
    bool? biometric,
  }) async {
    final container = ProviderScope.containerOf(context);
    await saveSetting(
      context,
      container.read(childModePhoneProvider),
      () => container
          .read(childModePhoneProvider)
          .control
          .set(
            apps: s.apps,
            minutes: minutes ?? s.minutes,
            biometric: biometric ?? s.biometric,
          ),
    );
    container.invalidate(childModeProvider);
  }

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final l10n = balanceL10n(context);
    final messenger = ScaffoldMessenger.of(context);
    String? missing;
    try {
      missing = await ref.read(childModePhoneProvider).control.start();
    } on PlatformException {
      missing = '';
    }
    if (missing == null) return; // Android'in ekranı öne geldi
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (missing) {
          'access' => l10n.phoneChildNeedAccess,
          'password' => l10n.phoneChildNeedPassword,
          'apps' => l10n.phoneChildNeedApps,
          _ => l10n.phoneChildError,
        }),
      ),
    );
  }

  Future<void> _remote(
    BuildContext context,
    WidgetRef ref,
    ChildModeSettings s,
    bool on,
  ) async {
    final l10n = balanceL10n(context);
    final phone = ref.read(childModePhoneProvider);
    final messenger = ScaffoldMessenger.of(context);
    String? password;
    if (!on && s.limited) {
      password = await showBalanceDialog<String>(
        context: context,
        builder: (_) => const _AskPassword(),
      );
      if (password == null || !context.mounted) return;
    }
    String? why;
    await saveSetting(context, phone, () async {
      why = await phone.control.setRemote(on, password: password);
    });
    if (why case final w?) {
      messenger.showSnackBar(SnackBar(content: Text(_why(l10n, w))));
    }
    if (context.mounted) ref.invalidate(childModeProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    final p = ref.watch(childModePhoneProvider).padding(context);
    final s = ref.watch(childModeProvider).value;
    return ref
        .watch(childModePhoneProvider)
        .page(
          context,
          title: l10n.phoneChildTitle,
          child: s == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.fromLTRB(p, 0, p, 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
                      child: Text(l10n.phoneChildIntro),
                    ),
                    if (!s.access)
                      SettingsGroup(
                        children: [
                          SettingRow(
                            leading: const IconTileBox(
                              Icons.warning_amber,
                              active: false,
                            ),
                            title: l10n.phoneChildNeedAccess,
                            subtitle: l10n.phoneChildAccessWhy,
                            end: SoftButton(
                              label: l10n.phoneChildGrant,
                              onPressed: () =>
                                  ref.read(childModePhoneProvider).openAccess(),
                            ),
                          ),
                        ],
                      ),
                    SettingsGroup(
                      children: [
                        NavRow(
                          title: l10n.phoneChildApps,
                          subtitle: l10n.phoneChildAppsCount(s.apps.length),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ChildAppsPage(),
                            ),
                          ),
                        ),
                        NavRow(
                          title: l10n.phoneChildTime,
                          subtitle: l10n.phoneChildTimeHint,
                          value: s.minutes == 0
                              ? l10n.phoneChildNoLimit
                              : balanceTime(l10n, Duration(minutes: s.minutes)),
                          onTap: () async {
                            final m = await pickDuration(
                              context,
                              title: l10n.phoneChildTime,
                              minutes: s.minutes == 0 ? 60 : s.minutes,
                              max: ChildModeSettings.maxMinutes,
                              none: l10n.phoneChildNoLimit,
                            );
                            if (m != null && context.mounted) {
                              await _save(context, s, minutes: m);
                            }
                          },
                        ),
                        NavRow(
                          title: l10n.phoneChildPassword,
                          subtitle: s.password
                              ? l10n.phoneChildPasswordSet
                              : l10n.phoneChildPasswordNone,
                          onTap: () async {
                            await showBalanceDialog<void>(
                              context: context,
                              builder: (_) => _PasswordDialog(old: s.limited),
                            );
                            ref.invalidate(childModeProvider);
                          },
                        ),
                        if (s.finger)
                          SwitchRow(
                            title: l10n.phoneChildFinger,
                            subtitle: l10n.phoneChildFingerHint,
                            value: s.biometric,
                            onChanged: (v) => _save(context, s, biometric: v),
                          ),
                      ],
                    ),
                    FilledButton.icon(
                      onPressed: () => _start(context, ref),
                      icon: const Icon(Icons.child_care),
                      label: Text(l10n.phoneChildStart),
                    ),
                    const SizedBox(height: 20),
                    SettingsGroup(
                      children: [
                        SwitchRow(
                          title: l10n.phoneLimitRemote,
                          subtitle: l10n.phoneLimitRemoteHint,
                          value: s.remote,
                          onChanged: (on) => _remote(context, ref, s, on),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
                      child: Text(
                        l10n.phoneChildLimits,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
        );
  }
}

/// İzinli uygulamaların seçimi.
class ChildAppsPage extends ConsumerStatefulWidget {
  const ChildAppsPage({super.key});
  @override
  ConsumerState<ChildAppsPage> createState() => _ChildAppsPageState();
}

class _ChildAppsPageState extends ConsumerState<ChildAppsPage> {
  var _query = '';

  Future<void> _set(ChildModeSettings s, String package, bool on) async {
    final container = ProviderScope.containerOf(context);
    await saveSetting(
      context,
      container.read(childModePhoneProvider),
      () => container
          .read(childModePhoneProvider)
          .control
          .set(
            apps: on ? {...s.apps, package} : ({...s.apps}..remove(package)),
            minutes: s.minutes,
            biometric: s.biometric,
          ),
    );
    container.invalidate(childModeProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    final p = ref.watch(childModePhoneProvider).padding(context);
    final state = ref.watch(childModeProvider);
    final s = state.value;
    final q = foldForSearch(_query.trim());
    final apps = ref.watch(_appsProvider).value;
    final shown = [
      for (final a in apps ?? const <ChildModeApp>[])
        // Ayarlar açılırsa modun kendisi kapatılabilir.
        if (a.package != 'com.android.settings' &&
            foldForSearch(a.label).contains(q))
          a,
    ];
    return ref
        .watch(childModePhoneProvider)
        .page(
          context,
          title: l10n.phoneChildApps,
          child: apps == null || s == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(p, 0, p, 12),
                      child: TextField(
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: l10n.phoneChildSearch,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.fromLTRB(p, 0, p, 24),
                        itemCount: shown.length,
                        itemBuilder: (_, i) => SwitchRow(
                          key: ValueKey(shown[i].package),
                          title: shown[i].label,
                          value: s.apps.contains(shown[i].package),
                          // Önceki kayıt okunmadan yenisi onu ezmesin.
                          onChanged: state.isLoading
                              ? null
                              : (v) => _set(s, shown[i].package, v),
                        ),
                      ),
                    ),
                  ],
                ),
        );
  }
}

String _why(BalanceLocalizations l10n, String why) => switch (why) {
  'password' => l10n.phoneChildNeedPassword,
  'wrong' => l10n.phoneChildWrong,
  'wait' => l10n.phoneChildWait,
  _ => l10n.phoneChildError,
};

/// Rakamlardan oluşan parola alanı.
class _Digits extends StatelessWidget {
  const _Digits(this.controller, this.label, {this.autofocus = false});
  final TextEditingController controller;
  final String label;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    obscureText: true,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(12),
    ],
    decoration: InputDecoration(labelText: label),
  );
}

/// Çocuk modu parolasını sorar.
class _AskPassword extends StatefulWidget {
  const _AskPassword();
  @override
  State<_AskPassword> createState() => _AskPasswordState();
}

class _AskPasswordState extends State<_AskPassword> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return AlertDialog(
      title: Text(l10n.phoneChildPassword),
      content: _Digits(_c, l10n.phoneChildPassword, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _c.text),
          child: Text(l10n.filesOk),
        ),
      ],
    );
  }
}

class _PasswordDialog extends ConsumerStatefulWidget {
  const _PasswordDialog({required this.old});

  /// Şimdiki parola da sorulur.
  final bool old;
  @override
  ConsumerState<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends ConsumerState<_PasswordDialog> {
  final _old = TextEditingController();
  final _a = TextEditingController(), _b = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _old.dispose();
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = balanceL10n(context);
    if (!RegExp(r'^[0-9]{4,12}$').hasMatch(_a.text)) {
      return setState(() => _error = l10n.phoneChildPasswordRule);
    }
    if (_a.text != _b.text) {
      return setState(() => _error = l10n.phoneChildPasswordMismatch);
    }
    final nav = Navigator.of(context);
    try {
      final why = await ref
          .read(childModePhoneProvider)
          .control
          .setPassword(_a.text, old: widget.old ? _old.text : null);
      if (why == null) {
        nav.pop();
      } else if (mounted) {
        setState(() => _error = _why(l10n, why));
      }
    } on PlatformException {
      if (mounted) setState(() => _error = l10n.phoneChildError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    return AlertDialog(
      title: Text(l10n.phoneChildPassword),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.phoneChildPasswordRule),
            if (widget.old) _Digits(_old, l10n.phoneChildOldPassword),
            _Digits(_a, l10n.phoneChildPassword),
            _Digits(_b, l10n.phoneChildPasswordAgain),
            if (_error case final e?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    e,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.balanceSave)),
      ],
    );
  }
}
