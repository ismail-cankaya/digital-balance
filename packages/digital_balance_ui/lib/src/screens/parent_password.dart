import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../host.dart';
import '../l10n.dart';
import '../model.dart';
import '../motion.dart';
import '../state.dart';
import '../widgets.dart';

/// Kararan ekranı neyin açtığı; ortak hesabın satırında ve sınır koyarken yazar.
String balanceSharedText(BalanceLocalizations l10n, BalanceParent? p) =>
    switch (p) {
      BalanceParent(set: true) => l10n.balanceSharedParent,
      BalanceParent(:final account?) => l10n.balanceSharedAccount(
        account.split(r'\').last,
      ),
      _ => l10n.balanceSharedHint,
    };

/// Hesabı ortak yapar; ekranı açacak parola bir kez sorulur. Yapıldıysa true.
Future<bool> showShareDialog(
  BuildContext context, {
  required BalanceHost host,
  required BalanceAccount account,
  required BalanceParent parent,
  required String admin,
}) async {
  final l10n = balanceL10n(context);
  final n = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(balanceProvider(host).notifier);
  return await showBalanceDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _SecretDialog(
          host: host,
          title: l10n.balanceShareTitle(account.shortName),
          body: (_) => l10n.balanceShareBody,
          confirm: l10n.balanceShareTurnOn,
          windows: !parent.set,
          admin: admin,
          submit: (context, v) async {
            // Aynı parola Yönetici Modu'nu da açar; ikinci kez sorulmaz.
            await host.beginAdmin(
              context,
              password: v.proof,
              account: v.account,
            );
            if (!context.mounted) return;
            await host.admin(
              context,
              () => n.change(
                (api) => api.share(
                  account.sid,
                  true,
                  account: v.account,
                  password: v.proof,
                ),
              ),
            );
          },
        ),
      ) ??
      false;
}

/// Tek bir işlemin kanıtını sorar ([windows]: Windows yöneticisi, değilse ebeveyn parolası).
Future<void> showProofDialog(
  BuildContext context, {
  required BalanceHost host,
  required String title,
  required bool windows,
  required String admin,
  required Future<void> Function(String proof, String? account) submit,
  String? body,
  String? confirm,
}) => showBalanceDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _SecretDialog(
    host: host,
    title: title,
    body: (_) => body,
    confirm: confirm ?? balanceL10n(context).quickConfirm,
    windows: windows,
    admin: admin,
    submit: (_, v) => submit(v.proof, v.account),
  ),
);

enum _Task { set, change, remove, remote }

/// Ebeveyn parolası: koyma, değiştirme, kaldırma ve unutulunca sıfırlama.
class ParentPasswordGroup extends ConsumerWidget {
  const ParentPasswordGroup({
    super.key,
    required this.host,
    required this.parent,
    required this.admin,
    this.titled = true,
    this.shutdownLock,
  });
  final BalanceHost host;
  final BalanceParent parent;

  /// Kapatmadan önce şifre sorulması; null: motor bilmiyor, satır görünmez.
  final bool? shutdownLock;
  final bool titled;

  /// Hesap kutusuna önceden yazılan Windows yöneticisi; bilinmiyorsa boş.
  final String admin;

  Future<void> _open(BuildContext context, WidgetRef ref, _Task task) {
    final l10n = balanceL10n(context);
    final n = ref.read(balanceProvider(host).notifier);
    return showBalanceDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _SecretDialog(
        host: host,
        title: switch (task) {
          _Task.set => l10n.balanceParentSetTitle,
          _Task.change => l10n.balanceParentChangeTitle,
          _Task.remove => l10n.balanceParentRemove,
          _Task.remote =>
            parent.resetRemote
                ? l10n.balanceParentRemoteOff
                : l10n.balanceParentRemoteOn,
        },
        body: (forgot) => forgot
            ? l10n.balanceParentForgotBody
            : task == _Task.set
            ? l10n.balanceParentProof
            : host.local && parent.resetRemote
            ? l10n.balanceParentForgotRemote
            : null,
        confirm: task == _Task.remove ? l10n.balanceRemove : l10n.balanceSave,
        windows: task == _Task.set,
        canForget: task != _Task.set && !(host.local && parent.resetRemote),
        asksNew: task == _Task.set || task == _Task.change,
        admin: admin,
        submit: (context, v) async {
          Future<void> send() => n.change(
            (api) => api.password(
              password: switch (task) {
                _Task.set || _Task.change => v.fresh,
                _Task.remove => '',
                _Task.remote => null,
              },
              current: v.account == null ? v.proof : null,
              account: v.account,
              windowsPassword: v.account == null ? null : v.proof,
              resetRemote: task == _Task.remote ? !parent.resetRemote : null,
            ),
          );
          try {
            await send();
          } catch (e) {
            // Windows parolası olmayan bilgisayarda ilk parola Yönetici Modu'yla konur.
            if (host.reasonOf(e) != 'blank_password' || task != _Task.set) {
              rethrow;
            }
            if (!context.mounted || !await host.openAdmin(context)) rethrow;
            await send();
          }
        },
      ),
    );
  }

  Future<void> _shutdown(BuildContext context, WidgetRef ref, bool on) {
    final l10n = balanceL10n(context);
    final n = ref.read(balanceProvider(host).notifier);
    return showProofDialog(
      context,
      host: host,
      title: on ? l10n.balanceShutdownOnTitle : l10n.balanceShutdownOffTitle,
      body: on
          ? (parent.set
                ? l10n.balanceShutdownOnParent
                : l10n.balanceShutdownOnWindows)
          : null,
      confirm: on ? l10n.balanceShutdownTurnOn : l10n.balanceShutdownTurnOff,
      windows: !parent.set,
      admin: admin,
      submit: (proof, account) => n.change(
        (api) => api.shutdownLock(on, account: account, password: proof),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = balanceL10n(context);
    void open(_Task t) => _open(context, ref, t);
    return SettingsGroup(
      title: titled ? l10n.balanceParentTitle : null,
      children: [
        if (!parent.set)
          ActionRow(
            title: l10n.balanceParentNone,
            subtitle: switch (parent.account) {
              final account? => l10n.balanceParentNoneAccount(
                account.split(r'\').last,
              ),
              null => l10n.balanceParentNoneHint,
            },
            label: l10n.balanceParentSet,
            onPressed: () => open(_Task.set),
          )
        else ...[
          ActionRow(
            title: l10n.balanceParentIsSet,
            subtitle: l10n.balanceParentIsSetHint,
            label: l10n.balanceChange,
            onPressed: () => open(_Task.change),
          ),
          SwitchRow(
            title: l10n.balanceParentRemote,
            subtitle: l10n.balanceParentRemoteHint,
            value: parent.resetRemote,
            onChanged: (_) => open(_Task.remote),
          ),
          ActionRow(
            title: l10n.balanceParentRemove,
            subtitle: l10n.balanceParentRemoveHint,
            label: l10n.balanceRemove,
            danger: true,
            onPressed: () => open(_Task.remove),
          ),
        ],
        if (shutdownLock case final on?)
          SwitchRow(
            title: l10n.balanceShutdownLock,
            subtitle: l10n.balanceShutdownLockHint,
            value: on,
            onChanged: (v) => _shutdown(context, ref, v),
          ),
      ],
    );
  }
}

/// [account] null ise [proof] ebeveyn parolasıdır, değilse o hesabın Windows parolası.
typedef _Secret = ({String proof, String? account, String fresh});

/// Parola soran pencere; hata pencerede görünür ve yeniden denenir. Yapıldıysa true döner.
class _SecretDialog extends StatefulWidget {
  const _SecretDialog({
    required this.host,
    required this.title,
    required this.body,
    required this.confirm,
    required this.windows,
    required this.admin,
    required this.submit,
    this.canForget = false,
    this.asksNew = false,
  });
  final BalanceHost host;
  final String title;

  /// Açıklama; true: "Parolayı unuttum" seçili.
  final String? Function(bool forgot) body;
  final String confirm;

  /// Kanıt ebeveyn parolası değil, Windows yönetici hesabıdır.
  final bool windows;
  final bool canForget;
  final bool asksNew;
  final String admin;
  final Future<void> Function(BuildContext context, _Secret v) submit;

  @override
  State<_SecretDialog> createState() => _SecretDialogState();
}

class _SecretDialogState extends State<_SecretDialog> {
  late final _account = TextEditingController(text: widget.admin);
  final _proof = TextEditingController();
  final _fresh = TextEditingController();
  final _repeat = TextEditingController();
  String? _error, _freshError, _repeatError;
  bool _busy = false;
  bool _forgot = false;
  bool get _windows => widget.windows || _forgot;

  @override
  void dispose() {
    for (final c in [_account, _proof, _fresh, _repeat]) {
      c.clear(); // parola bellekte kalmasın
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = balanceL10n(context);
    final account = _account.text.trim();
    setState(() {
      _error = null;
      _freshError = widget.asksNew && _fresh.text.runes.length < 4
          ? l10n.balanceParentShort
          : null;
      _repeatError = widget.asksNew && _fresh.text != _repeat.text
          ? l10n.balanceParentDiffer
          : null;
    });
    if (_freshError != null || _repeatError != null) return;
    // Boş Windows parolası gönderilir: servis nedenini söyler.
    if (_windows ? account.isEmpty : _proof.text.isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.submit(context, (
        proof: _proof.text,
        account: _windows ? account : null,
        fresh: _fresh.text,
      ));
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      _proof.clear();
      setState(() {
        _busy = false;
        _error = widget.host.proofErrorText(l10n.localeName, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = balanceL10n(context);
    Widget secret(
      String key,
      TextEditingController c,
      String label, {
      String? error,
      bool first = false,
      bool last = false,
    }) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        key: Key(key),
        controller: c,
        obscureText: true,
        autofocus: first,
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 4,
        ),
        onSubmitted: last ? (_) => _submit() : null,
      ),
    );
    final body = widget.body(_forgot);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (body != null) Text(body),
            if (_windows)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  key: const Key('secretAccount'),
                  controller: _account,
                  enableSuggestions: false,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.elevationAccountLabel,
                  ),
                ),
              ),
            secret(
              'secretProof',
              _proof,
              _windows
                  ? l10n.elevationPasswordLabel
                  : l10n.balanceParentCurrent,
              error: _error,
              first: true,
              last: !widget.asksNew,
            ),
            if (widget.canForget && !_forgot)
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _forgot = true;
                        _proof.clear();
                        _error = null;
                      }),
                child: Text(l10n.balanceParentForgot),
              ),
            if (widget.asksNew) ...[
              secret(
                'secretNew',
                _fresh,
                l10n.balanceParentNew,
                error: _freshError,
              ),
              secret(
                'secretRepeat',
                _repeat,
                l10n.balanceParentRepeat,
                error: _repeatError,
                last: true,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(widget.confirm),
        ),
      ],
    );
  }
}
