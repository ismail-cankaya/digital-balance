import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'model.dart';
import 'phone_limit.dart';

/// Uygulamanın hata metinleri.
abstract interface class ErrorTexts {
  /// Hatanın kullanıcı metni; [language] "tr" ya da "en".
  String errorText(String language, Object error);
}

/// Ekranların uygulamadan istedikleri. Bir bilgisayarı temsil eder; aynı bilgisayarın iki nesnesi
/// eşit olmalıdır (`==`), çünkü durum bununla saklanır.
abstract class BalanceHost implements ErrorTexts {
  const BalanceHost();

  /// Bu bilgisayarın kendisi.
  bool get local;

  /// Bilgisayarın kullanıcıya görünen adı; değişikliğin nereye gittiği bununla yazılır.
  String name(BuildContext context) => '';

  /// Motora giden yol; null: bilgisayar desteklemiyor. [ref] ile izlenenler değişince yeniden sorulur.
  Future<BalanceApi?> api(Ref ref);

  /// Cihaz bir telefonsa onun günlük süresi; null: desteklemiyor.
  Future<PhoneLimitApi?> phone(Ref ref) async => null;

  /// Süresi bununla birleşebilecek öteki bilgisayarlar.
  List<BalancePeer> peers(WidgetRef ref) => const [];

  /// Yönetici Modu açılınca ya da kapanınca [changed] çağrılır. Uzak bilgisayarda gerekmez.
  void listenAdmin(Ref ref, void Function() changed) {}

  /// Bilgisayar ekranı karartabiliyor ve uyuyabiliyor.
  bool canDim(WidgetRef ref) => true;

  /// [op] Yönetici Modu isterse onay penceresini açar ve bir kez yeniden dener.
  Future<T> admin<T>(BuildContext context, Future<T> Function() op);

  /// Yönetici Modu'nu açar; açıldıysa true.
  Future<bool> openAdmin(BuildContext context);

  /// Az önce yazılan parola Yönetici Modu'nu da açabiliyorsa açar; ikinci kez sorulmaz.
  Future<void> beginAdmin(
    BuildContext context, {
    required String password,
    String? account,
  });

  /// İçindeki her dokunuş Yönetici Modu süresini tazeler.
  Widget activity({required Widget child}) => child;

  /// Parola sorulurken çıkan hatanın kullanıcı metni.
  String proofErrorText(String language, Object error) =>
      errorText(language, error);

  /// Hatanın sözleşmedeki nedeni (`reason`); yoksa null.
  String? reasonOf(Object error);

  /// Bilgisayar bu isteği hiç bilmiyor.
  bool unsupported(Object error);

  /// Parmak izi ya da ekran kilidiyle onay; null: yok.
  BalanceApprover? approver(WidgetRef ref) => null;

  /// Ek süre isteği bildirimi kapalıyken gösterilecek öneri; [text] açıklaması.
  Widget askOffer(String text) => const SizedBox.shrink();
}

/// Başka bir bilgisayar ve görünen adı.
typedef BalancePeer = ({BalanceHost host, String name});

/// Hızlı işlemlerin onayı. Anahtar telefondan çıkmaz; her imza yeniden onay ister.
abstract interface class BalanceApprover {
  /// Cihazda parmak izi ya da ekran kilidi var.
  bool ready(WidgetRef ref);

  /// Bu bilgisayar için anahtar var.
  Future<bool> has();

  /// Yeni anahtarın açık yarısı (base64 SPKI).
  Future<String> create();
  Future<void> delete();

  /// [q] işleminin [nonce] ile imzası (base64); null: vazgeçildi. Anahtar geçersizse
  /// [BalanceApproverError].
  Future<String?> sign(
    BalanceQuick q,
    String nonce, {
    required String title,
    required String cancel,
  });
}

class BalanceApproverError implements Exception {
  const BalanceApproverError();
}

/// Bütün bilgisayarların özetindeki bir satır ([AllComputersPage]).
class BalanceComputer {
  const BalanceComputer({
    required this.host,
    required this.name,
    required this.open,
    required this.retry,
    this.error,
    this.known = true,
  });
  final BalanceHost host;
  final String name;

  /// Bu bilgisayarın Dijital denge sayfasını açar.
  final VoidCallback open;
  final VoidCallback retry;

  /// Bağlantı hatası.
  final Object? error;

  /// Bilgisayarın yapabildikleri öğrenildi.
  final bool known;
}
