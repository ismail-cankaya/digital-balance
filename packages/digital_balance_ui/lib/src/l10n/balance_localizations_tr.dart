// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'balance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class BalanceLocalizationsTr extends BalanceLocalizations {
  BalanceLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get cancel => 'İptal';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get back => 'Vazgeç';

  @override
  String get filesOk => 'Tamam';

  @override
  String get elevationPasswordLabel => 'Windows parolası';

  @override
  String settingSaveFailed(String error) {
    return 'Ayar kaydedilemedi: $error';
  }

  @override
  String get automationEveryDay => 'Her gün';

  @override
  String get automationWeekdays => 'Hafta içi';

  @override
  String get elevationAccountLabel => 'Yönetici hesabının adı';

  @override
  String get balanceHint =>
      'Bilgisayar açık ve kilitsizken süre işler. 5 dakika dokunulmaz ve ses çalmazsa durur.';

  @override
  String get balanceUnsupported =>
      'Bu bilgisayarda dijital denge kullanılamıyor.';

  @override
  String balanceMinutes(int m) {
    return '$m dk';
  }

  @override
  String balanceHours(int h) {
    return '$h sa';
  }

  @override
  String balanceHoursMinutes(int h, int m) {
    return '$h sa $m dk';
  }

  @override
  String get balanceCurrent => 'Şu an ekranda';

  @override
  String balanceLimitValue(String time) {
    return 'Günlük sınır: $time';
  }

  @override
  String balanceLeft(String time) {
    return '$time kaldı';
  }

  @override
  String get balanceOver => 'Süre doldu';

  @override
  String get balanceSkipped => 'Bugün uygulanmıyor';

  @override
  String get balanceActionWarn => 'Yalnız uyar';

  @override
  String get balanceActionLock => 'Kilitle';

  @override
  String get balanceActionLabel => 'Süre dolunca';

  @override
  String get balanceChange => 'Değiştir';

  @override
  String get balanceAdd => 'Sınır koy';

  @override
  String get balanceNoLimit => 'Günlük sınır yok';

  @override
  String get balanceAdminAccount => 'Bu bir yönetici hesabı';

  @override
  String get balanceNoOtherAdmin =>
      'Önce sınır konmayacak başka bir Windows yönetici hesabı gerekir';

  @override
  String get balanceSkipToday => 'Bugün uygulama';

  @override
  String get balanceSkipHint => 'Sınır yarın kendiliğinden geri gelir';

  @override
  String get balanceRemoveTitle => 'Sınırı kaldır';

  @override
  String get balanceRemove => 'Kaldır';

  @override
  String balanceRemoveConfirm(String name) {
    return '$name hesabının günlük sınırı kaldırılsın mı?';
  }

  @override
  String get balanceClockBehind => 'Bilgisayarın saati geri alınmış';

  @override
  String balanceClockBehindHint(String day) {
    return 'Sayaç $day gününde bekliyor. Saat doğruysa günü düzeltin, süre kaybolmaz.';
  }

  @override
  String get balanceAlign => 'Düzelt';

  @override
  String balanceDialogTitle(String name) {
    return '$name: günlük sınır';
  }

  @override
  String get balanceHoursLabel => 'Saat';

  @override
  String get balanceMinutesLabel => 'Dakika';

  @override
  String get balanceAdminWarning =>
      'Bu kişi Windows yöneticisi olduğu için sayacı durdurabilir. Hesabını standart hesaba çevirin.';

  @override
  String balanceElevationNote(String admins) {
    return 'Sınır varken Yönetici Modu için şu hesaplardan birinin Windows parolası gerekir: $admins. Parolayı bildiğinizden emin olun.';
  }

  @override
  String get balanceSave => 'Kaydet';

  @override
  String balanceTrayLeft(String time) {
    return 'Kalan süre: $time';
  }

  @override
  String get balanceTrayOver => 'Bugünkü süre doldu';

  @override
  String get balanceTraySkipped => 'Süre sınırı bugün uygulanmıyor';

  @override
  String get balanceUnderMinute => '1 dk\'dan az';

  @override
  String balanceMoreApps(int n) {
    return '$n uygulama daha';
  }

  @override
  String get balanceAddApp => 'Uygulamaya sınır koy';

  @override
  String get balanceAppHint => 'Süre yalnız uygulama öndeyken sayılır';

  @override
  String get balancePickApp => 'Uygulama seç';

  @override
  String get balancePick => 'Seç';

  @override
  String get balanceSearchApp => 'Uygulama ara';

  @override
  String get balanceSearchAppOrSite => 'Uygulama ya da site ara';

  @override
  String get balanceSite => 'Bütün sayfaları';

  @override
  String get balanceNoApps => 'Uygulama bulunamadı';

  @override
  String get balanceAppLockHint =>
      'Bu uygulama öne gelince ekran kilitlenir. Kilidi açan kişinin kapatmak için 60 saniyesi olur.';

  @override
  String get balanceApplyAgain => 'Bugün yeniden uygula';

  @override
  String balanceAppRemoveConfirm(String name, String app) {
    return '$name hesabındaki $app sınırı kaldırılsın mı?';
  }

  @override
  String get balanceActionDim => 'Karart';

  @override
  String get balanceActionSleep => 'Uyut';

  @override
  String get balanceDimHint => 'Ekran kararır, açık programlar kapanmaz.';

  @override
  String get balanceAppDimHint =>
      'Bu uygulama öndeyken ekran kararır, başka uygulamaya geçince açılır.';

  @override
  String get balanceSleepHint =>
      'Bilgisayar uyur. Uyandırılırsa 60 saniye sonra yeniden uyur.';

  @override
  String balanceAsking(String name) {
    return '$name ek süre istiyor';
  }

  @override
  String balanceAskingApp(String name, String app) {
    return '$name, $app için ek süre istiyor';
  }

  @override
  String balanceGive(int n) {
    return '$n dakika ver';
  }

  @override
  String get balanceDeny => 'Reddet';

  @override
  String balanceExtra(String time) {
    return 'bugün $time ek süre';
  }

  @override
  String get balanceAskMore => 'Ek süre iste';

  @override
  String get balanceAskShort => 'İste';

  @override
  String get balanceAskMoreHint => 'İstek yöneticinin telefonuna gider';

  @override
  String get balanceAskSent => 'Ek süre istendi';

  @override
  String get balanceAskSentHint => 'Yanıt gelince bu bilgisayarda yazacak.';

  @override
  String get balanceAskOffer =>
      'Ek süre istenince bu telefona haber verilsin mi?';

  @override
  String get balanceNow => 'Şu an geçerli';

  @override
  String get balanceNowNone => 'Sınır uygulanmıyor';

  @override
  String balanceNowExempt(String name) {
    return '$name sınıra sayılmıyor';
  }

  @override
  String get balanceNowDayOff => 'Bugün sınır uygulanmıyor';

  @override
  String get balanceNowSkipped => 'Sınır bugünlük durduruldu';

  @override
  String balanceNowLimit(String state) {
    return 'Günlük sınır: $state';
  }

  @override
  String balanceNowAppLimit(String name, String state) {
    return '$name sınırı: $state';
  }

  @override
  String balanceHoursClosed(String time) {
    return 'Kullanım saati dışında, başlangıç $time';
  }

  @override
  String balanceHoursOpen(String time) {
    return 'Kullanım saati bitişi $time';
  }

  @override
  String get balanceNotCounted => 'Sınıra sayılmıyor';

  @override
  String get balanceOffDays => 'Sınırın uygulanmadığı günler';

  @override
  String balanceOffDaysValue(String days) {
    return '$days uygulanmaz';
  }

  @override
  String get balanceHoursTitle => 'Kullanım saatleri';

  @override
  String get balanceNoHours => 'Kullanım saati yok';

  @override
  String get balanceHoursNote =>
      'Bilgisayar seçtiğiniz günlerde yalnız bu saatlerde kullanılır. Günlük süre yine geçerlidir.';

  @override
  String get balanceHoursActionLabel => 'Saat dolunca';

  @override
  String balanceHoursRemoveConfirm(String name) {
    return '$name için kullanım saatleri kaldırılsın mı?';
  }

  @override
  String get balanceFrom => 'Başlangıç';

  @override
  String get balanceTo => 'Bitiş';

  @override
  String get balanceOvernight => 'Bitiş ertesi gündür.';

  @override
  String get balanceWindowSame => 'Başlangıç ve bitiş aynı olamaz.';

  @override
  String get balanceWindowAdd => 'Saat aralığı ekle';

  @override
  String get balanceWindowRemove => 'Saat aralığını sil';

  @override
  String get balanceExemptAdd => 'Sınıra sayılmayan uygulama';

  @override
  String get balanceExemptHint =>
      'Bu uygulama öndeyken süre sayılmaz, sınır uygulanmaz';

  @override
  String get balanceExemptRemove => 'Çıkar';

  @override
  String get balanceShared => 'Ortak hesap';

  @override
  String get balanceSharedHint =>
      'Bu hesabı başkası da kullanıyor. Süre dolunca ekran kararır, parolayla açılır.';

  @override
  String get balanceSharedParent =>
      'Süre dolunca ekran kararır, ebeveyn parolasıyla açılır';

  @override
  String balanceSharedAccount(String account) {
    return 'Süre dolunca ekran kararır, $account hesabının Windows parolasıyla açılır';
  }

  @override
  String balanceShareTitle(String name) {
    return '$name: ortak hesap';
  }

  @override
  String get balanceShareBody =>
      'Süre dolunca ekran kararır ve parolanız sorulur. Parolanızı bildiğinizden emin olmak için bir kez girin, saklanmaz.';

  @override
  String get balanceShareTurnOn => 'Aç';

  @override
  String get balanceShareFirst => 'Önce ortak hesap yapın';

  @override
  String balanceShareFirstBody(String name) {
    return '$name tek yönetici hesabı olduğu için sınır konamıyor.\n\nHesabı ortak yaparsanız sınır koyabilirsiniz. Süre dolunca ekran kararır, parolanızla açarsınız.';
  }

  @override
  String get balanceShareMake => 'Ortak hesap yap';

  @override
  String get balanceNowParent => 'Ebeveyn kullanıyor, süre sayılmıyor';

  @override
  String get balanceParentTitle => 'Ebeveyn parolası';

  @override
  String get balanceParentNone => 'Ebeveyn parolası yok';

  @override
  String get balanceParentNoneHint =>
      'Koyarsanız kararan ekran Windows parolası yerine bu parolayla açılır';

  @override
  String balanceParentNoneAccount(String account) {
    return 'Kararan ekranı $account hesabının Windows parolası açar. İsterseniz ayrı bir parola koyun.';
  }

  @override
  String get balanceParentIsSet => 'Ebeveyn parolası açık';

  @override
  String get balanceParentIsSetHint => 'Kararan ekranı yalnız bu parola açar';

  @override
  String get balanceParentSet => 'Koy';

  @override
  String get balanceParentRemove => 'Ebeveyn parolasını kaldır';

  @override
  String get balanceParentRemoveHint => 'Ekranı yeniden Windows parolası açar';

  @override
  String get balanceParentRemote => 'Unutulursa yalnız telefondan sıfırlansın';

  @override
  String get balanceParentRemoteHint =>
      'Windows parolanızı bilen biri ebeveyn parolasını değiştiremez. Telefonunuzu da kaybederseniz parolayı sıfırlayamazsınız.';

  @override
  String get balanceParentRemoteOn => 'Sıfırlamayı telefonla sınırla';

  @override
  String get balanceShutdownLock => 'Kapatmadan önce şifre sor';

  @override
  String get balanceShutdownLockHint =>
      'Ekran kararmışken kapatmak ve hesap değiştirmek şifre ister';

  @override
  String get balanceShutdownOnTitle => 'Kapatmadan önce şifre sorulsun';

  @override
  String get balanceShutdownOffTitle => 'Kapatmadan önce şifre sorulmasın';

  @override
  String get balanceShutdownOnParent =>
      'Ekranda ebeveyn parolanız sorulacak. Doğru parola yalnız bilgisayarı kapatır, süre eklemez.';

  @override
  String get balanceShutdownOnWindows =>
      'Ekranda bu hesabın Windows şifresi sorulacak. Doğru şifre yalnız bilgisayarı kapatır, süre eklemez.';

  @override
  String get balanceShutdownTurnOn => 'Aç';

  @override
  String get balanceShutdownTurnOff => 'Kapat';

  @override
  String get balanceParentRemoteOff => 'Bilgisayardan sıfırlamaya izin ver';

  @override
  String get balanceParentSetTitle => 'Ebeveyn parolası koy';

  @override
  String get balanceParentChangeTitle => 'Ebeveyn parolasını değiştir';

  @override
  String get balanceParentCurrent => 'Şu anki ebeveyn parolası';

  @override
  String get balanceParentNew => 'Yeni ebeveyn parolası';

  @override
  String get balanceParentRepeat => 'Yeni parola, yeniden';

  @override
  String get balanceParentShort => 'En az 4 karakter yazın';

  @override
  String get balanceParentDiffer => 'İki parola aynı değil';

  @override
  String get balanceParentForgot => 'Parolayı unuttum';

  @override
  String get balanceParentForgotBody =>
      'Bir Windows yönetici hesabıyla sıfırlanır. Eşleşmiş telefonlara haber verilir.';

  @override
  String get balanceParentForgotRemote =>
      'Unuttuysanız eşleşmiş telefondan sıfırlayın.';

  @override
  String get balanceParentProof =>
      'Bir Windows yönetici hesabının adını ve parolasını girin. Parola saklanmaz.';

  @override
  String get balanceSharedAdminWarning =>
      'Denetlediğiniz kişi bu hesapta sayacı durdurabilir. Ona ayrı bir standart hesap açın.';

  @override
  String get balanceChildOnly => 'Benim sürem sayılmasın';

  @override
  String get balanceChildOnlyHint =>
      'Süre yalnız \"Birine ver\"e dokununca işler. Dokunmayı unutursanız sınır uygulanmaz.';

  @override
  String get balanceDaysSame => 'Her gün aynı';

  @override
  String get balanceDaysWeek => 'Hafta içi ve hafta sonu';

  @override
  String get balanceDaysEach => 'Her güne ayrı';

  @override
  String get balanceDaysSchool => 'Hafta içi';

  @override
  String get balanceDaysWeekend => 'Hafta sonu';

  @override
  String get balanceDayFree => 'Sınır yok';

  @override
  String get balanceDaysNone => 'En az bir güne süre verin';

  @override
  String get balanceSchoolNightHint =>
      'Okul akşamı 20:30\'da, cuma ve cumartesi 22:00\'de biter';

  @override
  String get balanceHolidays => 'Tatiller';

  @override
  String get balanceHolidayAdd => 'Tatil ekle';

  @override
  String get balanceHolidayPick => 'Tatilin ilk ve son günü';

  @override
  String get balanceHolidayHint =>
      'Tatilde cumartesinin süresi ve saatleri geçer. Bütün hesaplara uygulanır.';

  @override
  String balanceHolidayLong(int days) {
    return 'Bir tatil en çok $days gün olabilir';
  }

  @override
  String get balanceHolidayOverlap => 'Bu günler başka bir tatille çakışıyor';

  @override
  String get balanceKidsHint => 'Her kişinin süresi ve sınırları ayrıdır';

  @override
  String get balanceKidAdd => 'Kişi ekle';

  @override
  String get balanceKidEdit => 'Adı ve yaşı';

  @override
  String get balanceKidName => 'Adı';

  @override
  String get balanceKidAge => 'Yaş aralığı, isteğe bağlı';

  @override
  String get balanceKidNoAge => 'Yaş aralığı seçilmedi';

  @override
  String balanceKidAgeValue(String age) {
    return '$age yaş';
  }

  @override
  String balanceKidOf(String account) {
    return '$account hesabını kim kullanıyor?';
  }

  @override
  String get balanceKidNone => 'Kimse';

  @override
  String get balanceKidUser => 'Hesabı kullanan kişi';

  @override
  String balanceKidUserHint(String name) {
    return '$name. Onun süresi işler ve onun sınırları uygulanır';
  }

  @override
  String get balanceKidUserNone =>
      'Seçilmedi. Hesabın kendi sınırları uygulanır';

  @override
  String get balanceKidLimitNote =>
      'Sınır, bu kişinin seçildiği hesapta uygulanır.';

  @override
  String get balanceKidRemoveTitle => 'Kişiyi sil';

  @override
  String get balanceKidRemove => 'Sil';

  @override
  String balanceKidRemoveConfirm(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get balanceKidRemoveBody =>
      'Sınırları ve kullanım kaydı da silinir, geri alamazsınız. Kendi Windows hesabında sınır kalmaz.';

  @override
  String get balancePreset => 'Önerilen ayarlar';

  @override
  String get balancePresetHint => 'Yaşına göre süre ve saat';

  @override
  String get balancePresetShow => 'Göster';

  @override
  String get balancePresetApply => 'Uygula';

  @override
  String balancePresetTitle(String age) {
    return '$age yaş için öneri';
  }

  @override
  String balancePresetSchool(String time) {
    return 'Hafta içi günde $time';
  }

  @override
  String balancePresetFree(String time) {
    return 'Hafta sonu günde $time';
  }

  @override
  String get balancePresetNote =>
      'Şimdiki günlük süre ve kullanım saatleri bunlarla değişir. Sonra istediğiniz gibi düzenleyebilirsiniz.';

  @override
  String get childTitle => 'Sürem ve kurallarım';

  @override
  String get childNobody => 'Bilgisayarda oturum açık değil';

  @override
  String get childNoLimit => 'Süre sınırı yok';

  @override
  String childUsed(String time) {
    return 'Bugün $time kullanıldı';
  }

  @override
  String get childRules => 'Kurallar';

  @override
  String get childComputer => 'Bilgisayarın süresi';

  @override
  String get childToday => 'Bugün kullanılanlar';

  @override
  String childThen(String what) {
    return 'Süre dolunca: $what';
  }

  @override
  String get childThenWarn => 'yalnız uyarı çıkar';

  @override
  String get childThenLock => 'ekran kilitlenir';

  @override
  String get childThenDim => 'ekran kararır';

  @override
  String get childThenSleep => 'bilgisayar uyur';

  @override
  String get childWhyHours =>
      'Şimdi kullanım saati değil. Ekran kararabilir ya da kilitlenebilir.';

  @override
  String get childWhyLimit =>
      'Bugünkü süre bitti, yarın yeniden başlar. Ekran kararabilir ya da kilitlenebilir.';

  @override
  String childWhyApp(String app) {
    return '$app için bugünkü süre bitti. Başka uygulamaları kullanabilirsin.';
  }

  @override
  String get childSeen => 'Ne görülüyor?';

  @override
  String get childSeenApps => 'Hangi uygulama ne kadar açık kaldı';

  @override
  String get childSeenAppsHint =>
      'Uygulamanın adı ve süresi bu bilgisayarda 90 gün kalır. Ebeveynin telefonundan görebilir, internete gönderilmez.';

  @override
  String get childSeenLog => 'Süre ve kural değişiklikleri';

  @override
  String get childSeenLogHint =>
      'Sürenin dolması, ek süre isteği ve değişen kurallar 180 gün tutulur';

  @override
  String get childSeenPhone => 'Eşleşmiş telefonun yapabildikleri';

  @override
  String get childSeenPhoneHint =>
      'Ekranı görüp kaydedebilir, pencereleri ve dosyaları açabilir. Kaydederken üstte hep bir yazı çıkar, izlerken ebeveynin yazıyı gizleyebilir.';

  @override
  String get childUnseen => 'Dijital dengenin kaydetmedikleri';

  @override
  String get childUnseenHint =>
      'Mesajların, yazdıkların, pencere başlıkları ve girdiğin sayfalar';

  @override
  String get balancePrivate => 'Öteki hesaplar';

  @override
  String get balancePrivateHint =>
      'Kullanımları ve kuralları yalnız Yönetici Modu açıkken görünür';

  @override
  String get balancePrivateShow => 'Göster';

  @override
  String get protectTitle => 'Koruma';

  @override
  String protectCount(int count) {
    return '$count açık kapı var';
  }

  @override
  String get protectHint =>
      'Bu adımları siz yapın. Hiçbir sınır yüzde yüz aşılmaz değildir.';

  @override
  String get protectDoors => 'Açık kapılar';

  @override
  String get protectNoDoors => 'Bilinen açık kapı yok';

  @override
  String get protectNoDoorsHint => 'Hesaplar ve Windows izin ayarı denetlendi';

  @override
  String protectDoorAdmin(String account) {
    return '$account hesabı Windows yöneticisi';
  }

  @override
  String get protectDoorAdminHint =>
      'Bu hesabı kullanan kişi hizmeti durdurabilir. Hesabı standart yapın';

  @override
  String get protectDoorUac => 'Windows izni şifre sormuyor';

  @override
  String get protectDoorUacHint =>
      'Yönetici sorusuna \"Evet\" demek yetiyor. Aşağıdaki adımla parola sordurun.';

  @override
  String protectDoorUnlimited(String account) {
    return '$account hesabında sınır yok';
  }

  @override
  String get protectDoorUnlimitedHint =>
      'Bu hesapta sınır yok. Sınır koyun ya da parolasını kimseyle paylaşmayın.';

  @override
  String get protectShutdown => 'Ekran kararmışken kapatma';

  @override
  String get protectShutdownOn => 'Kapatmak şifre istiyor';

  @override
  String get protectShutdownOnHint =>
      'Başlat menüsündeki ve Ctrl+Alt+Del ekranındaki kapatma seçenekleri de kalkar. Süre gelince geri döner.';

  @override
  String get protectShutdownOff => 'Kapatmak şifre istemiyor';

  @override
  String get protectShutdownOffHint =>
      'Ebeveyn parolası sayfasından açabilirsiniz';

  @override
  String get protectShutdownLeft => 'Engellenemeyenler';

  @override
  String get protectShutdownLeftHint =>
      'Güç düğmesine basılı tutmak ve fişi çekmek bilgisayarı yine kapatır. Windows yöneticisi olan biri de engeli kaldırabilir.';

  @override
  String get protectSteps => 'Daha sağlam yapmak için';

  @override
  String get protectAccount => 'Çocuğa ayrı standart hesap açın';

  @override
  String get protectAccountSteps =>
      '1. Windows Ayarlar → Hesaplar → Diğer kullanıcılar → Hesap ekle\'yi açın.\n2. Hesap türü \"Standart kullanıcı\" kalsın.\n3. Kendi parolanızı çocukla paylaşmayın.\n4. Bu sayfaya dönüp yeni hesaba sınır koyun.';

  @override
  String get protectUac => 'Windows izni şifre sorsun';

  @override
  String get protectUacSteps =>
      'Hesabınızın parolası yoksa önce parola koyun.\n1. Başlat\'a \"cmd\" yazın, \"Yönetici olarak çalıştır\"ı seçin.\n2. Şu satırı yapıştırın:\nreg add HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 1 /f\nGeri almak için sondaki 1 yerine 5 yazın.';

  @override
  String get protectPhone => 'Çocuğun telefonunu eşleştirmeyin';

  @override
  String get protectPhoneSteps =>
      'Eşleşmiş telefon bu bilgisayarı yönetebilir. Çocuğun telefonu eşleşmişse Ayarlar → Cihazlar\'dan kaldırın, kendi telefonunuza ekran kilidi koyun.';

  @override
  String get protectSafe => 'Güvenli Mod ve başka sistemle açma';

  @override
  String get protectSafeSteps =>
      'Güvenli Mod\'da ya da USB\'den açılan bir sistemde sınır çalışmayabilir, haber de gelmez.\n1. Windows Ayarlar → Gizlilik ve güvenlik → Cihaz şifrelemesi\'ni açın, kurtarma anahtarını saklayın.\n2. BIOS\'a parola koyun. Bu parolayı unutmayın, sıfırlaması zordur.';

  @override
  String get protectAlerts =>
      'Sınır 3 dakikadan uzun çalışmazsa ya da yeni bir Windows hesabı açılırsa telefonunuza bildirim gelir.';

  @override
  String get quickTitle => 'Telefondan hızlı işlemler';

  @override
  String get quickFinger => 'Parmak iziyle onayla';

  @override
  String get quickFingerHint =>
      'Parola yerine bu telefonun parmak izi ya da ekran kilidi sorulur. Çocuğunuzun parmak izi bu telefonda kayıtlıysa açmayın.';

  @override
  String get quickPauseShort => 'Şimdi kilitle';

  @override
  String get quickPauseHint =>
      'Ekran hemen kararır, süre işlemez. Siz devam ettirince ya da gece yarısı biter.';

  @override
  String get quickPaused => 'Kilitli';

  @override
  String get quickPausedHint => 'Ekran kararık, süre işlemiyor';

  @override
  String get quickResume => 'Devam et';

  @override
  String get quickGiveShort => 'Süre ver';

  @override
  String quickPauseTitle(String name) {
    return '$name: şimdi kilitle';
  }

  @override
  String quickResumeTitle(String name) {
    return '$name: devam et';
  }

  @override
  String quickGiveTitle(String name) {
    return '$name: süre ver';
  }

  @override
  String get quickConfirm => 'Onayla';

  @override
  String get quickUsePassword => 'Şifre kullan';

  @override
  String get balanceNowPaused => 'Kilitli, süre sayılmıyor';

  @override
  String gateHint(String name) {
    return '$name hesabında kapalı bir uygulama açılınca ekran kararır. Web siteleri bundan etkilenmez.';
  }

  @override
  String get gateAllowOnly => 'Yalnız izin verdiklerim açılır';

  @override
  String get gateAllowOnlyHint =>
      'Yalnız listedeki uygulamalar açılır. Masaüstü, Dosya Gezgini ve Ayarlar hep açıktır.';

  @override
  String get gateAllowed => 'İzinli';

  @override
  String get gateBlocked => 'Engelli';

  @override
  String get gateAddAllowed => 'Uygulamaya izin ver';

  @override
  String get gateAddAllowedHint => 'Süre sınırı yine geçerlidir';

  @override
  String get gateAddBlocked => 'Uygulama engelle';

  @override
  String get gateAddBlockedHint => 'Süre kalsa da açılmaz';

  @override
  String get gateToday => 'Bugün kullanılan, listede olmayanlar';

  @override
  String get gateAllow => 'İzin ver';

  @override
  String get gateBlock => 'Engelle';

  @override
  String balanceNowBlocked(String app) {
    return '$app bu hesapta kapalı';
  }

  @override
  String get childGateAllow => 'Yalnız bu uygulamalar açılır';

  @override
  String get childGateNone => 'Henüz izin verilen uygulama yok';

  @override
  String get childGateBlock => 'Kapalı uygulamalar';

  @override
  String get gateOpen => 'Bütün uygulamalar açılır';

  @override
  String get gateOpenHint => 'Yalnız engelledikleriniz kapalıdır';

  @override
  String get gateNew => 'Yeni uygulama izin ister';

  @override
  String get gateNewHint =>
      'Yüklü uygulamalar açılır, yenileri için izin istenir. İstek telefonunuza gelir.';

  @override
  String get gateSuggested => 'Bu yaş için önerilir';

  @override
  String get gateNewAsks => 'Yeni uygulama izin ister';

  @override
  String gateAsking(String name, String app) {
    return '$name, $app için izin istiyor';
  }

  @override
  String get gateAskingHint => 'İzin vermezseniz engellilere girer';

  @override
  String get gateDeny => 'Engelle';

  @override
  String get childGateNew => 'Yeni bir uygulama ebeveynin izin verince açılır';

  @override
  String get childGateAsked => 'İzin istendi, yanıt bekleniyor';

  @override
  String get categoryTitle => 'Uygulama kategorileri';

  @override
  String get categoryHint =>
      'Bu süreyi kategorideki uygulamalar birlikte kullanır. Yanlış kategorideki uygulamaya dokunup düzeltebilirsiniz.';

  @override
  String get categoryGame => 'Oyunlar';

  @override
  String get categoryVideo => 'Video';

  @override
  String get categoryChat => 'Sohbet';

  @override
  String get categoryStudy => 'Ders';

  @override
  String get categoryNone => 'Kategorisiz';

  @override
  String get categoryAuto => 'Kendiliğinden seçilsin';

  @override
  String get categoryManual => 'Elle seçildi';

  @override
  String get categoryAdd => 'Başka bir uygulama';

  @override
  String get categoryLimit => 'Kategoriye sınır koy';

  @override
  String get categoryLimitHint => 'Örneğin bütün oyunlara ortak süre';

  @override
  String get categoryShared => 'Ortak süre';

  @override
  String get homeworkTitle => 'Ödev saati';

  @override
  String get homeworkHint =>
      'Seçtiğiniz saatlerde yalnız ders uygulamaları açılır';

  @override
  String get homeworkNote =>
      'Bu saatlerde yalnız Ders kategorisindeki uygulamalar açılır. Tarayıcı da gerekiyorsa kategorisini Ders yapın.';

  @override
  String homeworkOn(String when) {
    return 'Şu an ödev saati, bitiş $when';
  }

  @override
  String get childHomework => 'Bu saatlerde yalnız ders uygulamaları açılır';

  @override
  String balanceNowHomework(String app) {
    return 'Ödev saati: $app kapalı';
  }

  @override
  String get weekNav => 'Haftalık özet';

  @override
  String weekTitle(String name) {
    return '$name: haftalık özet';
  }

  @override
  String get weekOlder => 'Önceki hafta';

  @override
  String get weekNewer => 'Sonraki hafta';

  @override
  String get weekTotal => 'Toplam';

  @override
  String get weekAverage => 'Günde ortalama';

  @override
  String get weekPrevious => 'Önceki yedi gün';

  @override
  String get weekExtra => 'Verilen ek süre';

  @override
  String weekOff(String time) {
    return 'Kayıt eksik: hizmet $time kapalıydı';
  }

  @override
  String get weekOffHint =>
      'Bu sırada Dijital denge çalışmadı, kullanım kaydedilmedi';

  @override
  String get weekDays => 'Günler';

  @override
  String weekDayExtra(String time) {
    return '$time ek süre';
  }

  @override
  String weekDayOff(String time) {
    return '$time kayıt yok';
  }

  @override
  String get weekCategories => 'Kategoriler';

  @override
  String get weekApps => 'En çok kullanılanlar';

  @override
  String get breaksTitle => 'Mola ve göz dinlendirme';

  @override
  String get breaksSet => 'Ayarla';

  @override
  String breaksDialog(String name) {
    return '$name: mola';
  }

  @override
  String get breaksEyes => 'Göz dinlendirme hatırlatması';

  @override
  String get breaksEyesHint =>
      '20 dakikada bir, 20 saniye uzağa bakmayı hatırlatır';

  @override
  String get breaksEvery => 'Kaç dakikada bir mola?';

  @override
  String get breaksNone => 'Mola yok';

  @override
  String breaksMinutes(int count) {
    return '$count dk';
  }

  @override
  String get breaksLength => 'Mola ne kadar sürsün?';

  @override
  String get breaksForce => 'Zorunlu mola';

  @override
  String get breaksForceHint =>
      'Mola boyunca ekran kararır, bir dakika önce haber verilir';

  @override
  String breaksForced(int every, int length) {
    return '$every dakikada bir $length dk zorunlu mola';
  }

  @override
  String breaksReminder(int every, int length) {
    return '$every dakikada bir $length dk mola hatırlatması';
  }

  @override
  String get breaksEyesOn => 'göz dinlendirme';

  @override
  String get balanceNowRest => 'Mola sürüyor';

  @override
  String get taskTitle => 'Görevler';

  @override
  String get taskHint =>
      'Çocuk \"Bitirdim\" der, siz onaylayınca bu süre o güne eklenir.';

  @override
  String taskCount(int count) {
    return '$count görev';
  }

  @override
  String get taskDaily => 'Her gün';

  @override
  String get taskDailyHint => 'Kapalıysa görev onaylanınca silinir';

  @override
  String taskBonus(int count) {
    return '$count dk kazandırır';
  }

  @override
  String taskBonusFor(String app, int count) {
    return '$app için $count dk kazandırır';
  }

  @override
  String get taskWaiting => 'Onay bekliyor';

  @override
  String get taskDone => 'Bugün onaylandı';

  @override
  String get taskDenied => 'Onaylanmadı';

  @override
  String get taskAdd => 'Görev ekle';

  @override
  String get taskAddShort => 'Ekle';

  @override
  String get taskEdit => 'Görevi değiştir';

  @override
  String get taskName => 'Görev';

  @override
  String get taskMinutes => 'Ne kadar süre kazandırsın?';

  @override
  String get taskWhere => 'Süre nereye eklensin?';

  @override
  String get taskNoLimit =>
      'Önce günlük süre koyun, kazanılan süre ona eklenir';

  @override
  String get taskApproveTitle => 'Yapıldı';

  @override
  String get taskApprove => 'Onayla';

  @override
  String get taskNotYet => 'Henüz yapılmadı';

  @override
  String get taskRemove => 'Görevi sil';

  @override
  String taskRemoveConfirm(String name) {
    return '$name silinsin mi?';
  }

  @override
  String taskAsking(String account, String name) {
    return '$account görevini bitirdi: $name';
  }

  @override
  String taskApproveGive(int count) {
    return 'Onayla, $count dk ver';
  }

  @override
  String get taskFinished => 'Bitirdim';

  @override
  String get allBalanceTitle => 'Bütün bilgisayarlarda bugün';

  @override
  String get allBalanceTotal => 'Bugün toplam';

  @override
  String allBalanceOn(int count) {
    return '$count bilgisayarda';
  }

  @override
  String get allBalanceMissing =>
      'Bazı bilgisayarlardan bilgi alınamadı, toplam eksik olabilir.';

  @override
  String get allBalanceSeparate =>
      'Her bilgisayarın süresi ayrıdır. Birinde süre dolunca ötekinde işlemeye devam eder.';

  @override
  String get allBalanceNoReach => 'Ulaşılamadı';

  @override
  String get allBalanceLoading => 'Bağlanılıyor…';

  @override
  String get allBalanceNone => 'Sınırı olan hesap yok';

  @override
  String get allBalanceNoneHint => 'Süre koymak için dokunun';

  @override
  String get balanceSetupName => 'Dijital denge';

  @override
  String get setupAbsent => 'Dijital denge bu bilgisayarda kurulu değil';

  @override
  String get setupAbsentHint => 'Süre sınırı koyacağınız bilgisayara kurun.';

  @override
  String get setupWaiting =>
      'Önceki sınırlar şu an çalışmıyor. Kurunca hepsi geri gelir.';

  @override
  String get setupStopped =>
      'Dijital denge çalışmıyor, sınırlar uygulanmıyor. Bilgisayarı yeniden başlatın.';

  @override
  String get setupMismatch =>
      'Sürümler uyuşmadığı için sınırlar uygulanmıyor. Dijital dengeyi ve uygulamayı güncelleyin.';

  @override
  String get setupInstallTitle => 'Dijital denge kurulsun mu?';

  @override
  String get setupUpdateTitle => 'Dijital denge güncellensin mi?';

  @override
  String setupInstallBody(String version) {
    return 'Sürüm $version indirilip kurulur. Windows onayınızı ister.';
  }

  @override
  String get setupInstallEffect =>
      'Önceden koyduğunuz sınırlar varsa yeniden çalışır.';

  @override
  String get setupUpdateKeeps => 'Sınırlar ve süreler kalır.';

  @override
  String get setupInstall => 'Kur';

  @override
  String get setupUpdate => 'Güncelle';

  @override
  String get setupInstalling => 'Kuruluyor…';

  @override
  String setupDownloading(int percent) {
    return 'İndiriliyor: %$percent';
  }

  @override
  String setupNewVersion(String version) {
    return 'Yeni sürüm var: $version';
  }

  @override
  String setupOldVersion(String version) {
    return 'Kurulu sürüm $version. Güncellerken sınırlar kalır.';
  }

  @override
  String get setupRemove => 'Dijital dengeyi bu bilgisayardan kaldır';

  @override
  String get setupRemoveHint => 'Uygulama kurulu kalır';

  @override
  String get setupRemoveTitle => 'Dijital denge kaldırılsın mı?';

  @override
  String get setupRemoveBody =>
      'Bu bilgisayardaki sınırlar, profiller ve kullanım süreleri silinir, geri alamazsınız. Ebeveyn parolası kalır.';

  @override
  String get setupRemoveYes => 'Kaldır';

  @override
  String get setupRemoveFailed => 'Dijital denge kaldırılamadı';

  @override
  String get setupCancelled => 'Onay verilmedi, bir şey değişmedi.';

  @override
  String get setupOffline => 'İndirilemedi. İnternet bağlantınıza bakın.';

  @override
  String get setupMissing => 'Bu sürüm indirme sayfasında bulunamadı.';

  @override
  String get setupUntrusted =>
      'İndirilen dosya güvenlik kontrolünden geçmedi, kurulmadı.';

  @override
  String get setupBusy => 'Başka bir kurulum sürüyor.';

  @override
  String get setupFailed => 'Kurulamadı.';

  @override
  String get phoneChildTitle => 'Çocuk modu';

  @override
  String get phoneChildHint =>
      'Telefonu çocuğa verirken yalnız seçtiğiniz uygulamalar açılır';

  @override
  String get phoneChildIntro =>
      'Yalnız seçtiğiniz uygulamalar ve telefon kullanılabilir, acil arama hep açıktır. Çıkmak için parola gerekir.';

  @override
  String get phoneChildNeedAccess => 'Erişilebilirlik izni gerekiyor';

  @override
  String get phoneChildAccessWhy =>
      'Öndeki uygulamanın adını görüp izinli olmayanı kapatmak için';

  @override
  String get phoneChildNeedPassword => 'Önce çocuk modu parolası belirleyin';

  @override
  String get phoneChildNeedApps => 'En az bir uygulama seçin';

  @override
  String get phoneChildApps => 'İzinli uygulamalar';

  @override
  String phoneChildAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uygulama',
      zero: 'Seçilmedi',
    );
    return '$_temp0';
  }

  @override
  String get phoneChildTime => 'Süre';

  @override
  String get phoneChildTimeHint => 'Süre bitince uygulamalar kapanır';

  @override
  String get phoneChildNoLimit => 'Sınırsız';

  @override
  String get phoneChildPassword => 'Çocuk modu parolası';

  @override
  String get phoneChildPasswordSet => 'Değiştirmek için dokunun';

  @override
  String get phoneChildPasswordNone => 'Belirlenmedi';

  @override
  String get phoneChildPasswordRule =>
      '4 ile 12 arası rakam girin. Telefonun ekran kilidinden farklı olsun.';

  @override
  String get phoneChildPasswordAgain => 'Parola yeniden';

  @override
  String get phoneChildPasswordMismatch => 'Parolalar aynı değil';

  @override
  String get phoneChildFinger => 'Parmak iziyle de çıkılsın';

  @override
  String get phoneChildFingerHint =>
      'Telefonda çocuğun parmak izi kayıtlıysa açmayın';

  @override
  String get phoneChildStart => 'Çocuk modunu başlat';

  @override
  String get phoneChildLimits =>
      'Parolayı unutursanız telefonu güvenli modda açıp Uzaktan Kontrol\'ün erişilebilirlik iznini kapatın. Bunu bilen bir çocuk da çıkabilir.';

  @override
  String get phoneChildGrant => 'Ver';

  @override
  String get phoneChildSearch => 'Uygulama veya pencere ara';

  @override
  String get phoneChildError =>
      'Bir hata oluştu. Yeniden deneyin, düzelmezse uygulamayı yeniden başlatın.';

  @override
  String get personEveryone => 'Herkes';

  @override
  String get personPick => 'Kimin süresi?';

  @override
  String personPickHint(String device) {
    return '$device üzerindeki kişiler';
  }

  @override
  String get personSummary => 'Bu bilgisayarın özeti';

  @override
  String get personGone => 'Bu kişi artık yok';

  @override
  String personUsedBy(String name) {
    return 'Bu hesabı $name kullanıyor';
  }

  @override
  String get personUsedByHint => 'Süre ve kurallar onun sayfasında';

  @override
  String get personPrivate => 'Yönetici Modu kapalı';

  @override
  String get tabSummary => 'Özet';

  @override
  String get tabTime => 'Süre ve saatler';

  @override
  String get tabTimeHint => 'Günlük sınır, saatler, molalar';

  @override
  String get tabApps => 'Uygulamalar';

  @override
  String get tabAppsHint => 'Sınırlar ve izinler';

  @override
  String tabTasksWaiting(int count) {
    return '$count onay bekliyor';
  }

  @override
  String get tabProfile => 'Profil';

  @override
  String get tabProfileHint => 'Windows hesabı, ortak hesap';

  @override
  String get todayEveryone => 'Bugün, herkes';

  @override
  String get todayLeft => 'Bugün kalan süre';

  @override
  String get todayPlain => 'Bugün';

  @override
  String todayUsed(String used) {
    return '$used kullanıldı';
  }

  @override
  String todayUsedOf(String used, String limit) {
    return '$used kullanıldı, günlük sınır $limit';
  }

  @override
  String get last7 => 'Son 7 gün';

  @override
  String get last7Unit => 'Saat olarak';

  @override
  String get last7Open => 'Haftalık ayrıntılar';

  @override
  String get topToday => 'Bugün en çok kullanılanlar';

  @override
  String get generalTitle => 'Genel ayarlar';

  @override
  String generalOf(String device) {
    return '$device: genel ayarlar';
  }

  @override
  String get timeGroup => 'Günlük süre';

  @override
  String get hoursGroup => 'Saatler ve molalar';

  @override
  String get perDayTitle => 'Günlere göre süre';

  @override
  String get appsLimited => 'Süresi sınırlı olanlar';

  @override
  String get appsToday => 'Bugün kullanılanlar: sınır koymak için dokunun';

  @override
  String get appsExempt => 'Süreye sayılmayanlar';

  @override
  String get appsGate => 'Hangi uygulamalar açılır?';

  @override
  String get earnedToday => 'Bugün kazanılan süre';

  @override
  String get profilePerson => 'Kişi';

  @override
  String get profileAccount => 'Windows hesabı';

  @override
  String get linkedAccounts => 'Kendi Windows hesabı';

  @override
  String get linkedNone => 'Seçilmedi';

  @override
  String get linkedHint => 'Bağlarsanız o hesaptaki süresi de sayılır';

  @override
  String giveWhere(String device) {
    return '$device üzerinde, yalnız bugün için';
  }

  @override
  String get giveCustom => 'Özel süre';

  @override
  String get giveCustomHint => 'Saat ve dakikayı siz seçin';

  @override
  String giveTime(String time) {
    return '$time ver';
  }

  @override
  String get giveNothing => 'Önce süre seçin';

  @override
  String giveDay(int n) {
    return '$n gün';
  }

  @override
  String get askGive => 'Ver';

  @override
  String doneAt(String where, String what) {
    return '$where: $what';
  }

  @override
  String get doneSaved => 'kaydedildi';

  @override
  String doneGiven(String time) {
    return '$time verildi';
  }

  @override
  String get donePaused => 'ara verildi';

  @override
  String get doneResumed => 'devam ediyor';

  @override
  String get doneDenied => 'istek reddedildi';

  @override
  String get doneAllowed => 'izin verildi';

  @override
  String get doneBlocked => 'engellendi';

  @override
  String get doneRemoved => 'kaldırıldı';

  @override
  String get balanceTimeLabel => 'Süre';

  @override
  String get pickDay => 'Gün';

  @override
  String get pickMonth => 'Ay';

  @override
  String get pickYear => 'Yıl';

  @override
  String get holidayFirst => 'İlk gün';

  @override
  String get holidayLast => 'Son gün';

  @override
  String get personMore => 'Diğer ayarlar';

  @override
  String get personMoreHint => 'Görevler, molalar, profil ve rapor';

  @override
  String get personSetLimit => 'Süre koy';

  @override
  String get personNone => 'Yok';

  @override
  String get quickGiveOther => 'Başka süre ver';

  @override
  String get lendTitle => 'Bu hesabı başkası da kullanıyor';

  @override
  String get lendHint =>
      'Verirken dokunun, onun süresi ve kuralları geçer. Sizin süreniz sayılmaz.';

  @override
  String get lendAlone =>
      'Verirken \"Birine ver\"e dokunun. Unutursanız sınır uygulanmaz';

  @override
  String lendTotal(String name, String accounts) {
    return '$accounts hesaplarındaki süre $name için birlikte sayılır';
  }

  @override
  String get lendWho => 'Bu hesabı kim kullanıyor?';

  @override
  String get lendWhoHint =>
      'Kendi hesabı da varsa onu seçin, süresi iki hesapta birlikte sayılır.';

  @override
  String get lendOwnAccount => 'Kendi hesabıyla birlikte sayılır';

  @override
  String get lendNew => 'Yeni kişi';

  @override
  String get lendNewHint => 'Bu bilgisayarda kendi hesabı yok';

  @override
  String get lendDone => 'kuruldu';

  @override
  String get lendGive => 'Birine ver';

  @override
  String get lendBack => 'Geri al';

  @override
  String get lendOn => 'verildi';

  @override
  String get lendOff => 'geri alındı';

  @override
  String get lendTo => 'Bu bilgisayarı kime veriyorsunuz?';

  @override
  String get lendToHint => 'Seçince o kişinin süresi başlar.';

  @override
  String get lendOther => 'Başkasına ver';

  @override
  String get lendYou => 'Siz kullanıyorsunuz';

  @override
  String get lendYouOff =>
      'Süreniz sayılmıyor. Birine verirken dokunmazsanız sınır uygulanmaz.';

  @override
  String get lendYouNew =>
      'Verdiğiniz kişinin süresi ve kuralları geçerli olur.';

  @override
  String lendUsing(String name) {
    return '$name kullanıyor';
  }

  @override
  String get lendUsingAny => 'Başkası kullanıyor';

  @override
  String get lendNoLimit => 'Süre sınırı yok, kullanımı sayılıyor.';

  @override
  String get lendStop => 'Hesabı artık yalnız siz mi kullanıyorsunuz?';

  @override
  String get lendStopBody =>
      'Süreniz sayılmaz ve bu hesapta o kişinin kuralları uygulanmaz. Kendi hesabındaki süresi ve kuralları kalır.';

  @override
  String get lendStopConfirm => 'Yalnız ben';

  @override
  String get supervised => 'Denetlediklerim';

  @override
  String get windowsAccounts => 'Windows hesapları';

  @override
  String get personAdded => 'eklendi';

  @override
  String get personAccount => 'Kendi Windows hesabı, varsa';

  @override
  String get personAccountMoves =>
      'Bu hesabın sınırları, bugünkü süresi ve kaydı kişiye geçer.';

  @override
  String get personAccountDims => 'Süre dolunca ekran kilitlenmez, kararır.';

  @override
  String get personAccountOld =>
      'Sınırı olan hesabı bağlamak için önce Dijital dengeyi güncelleyin.';

  @override
  String get personNoAgeHint =>
      'Yaş seçerseniz günlük süre önerilir. Seçmezseniz sınır konmaz.';

  @override
  String get personSchool => 'Okul günü';

  @override
  String get personFree => 'Hafta sonu';

  @override
  String get personLink => 'Bağla';

  @override
  String personLinkTitle(String account, String name) {
    return '$account hesabı $name için bağlansın mı?';
  }

  @override
  String get personLinkBody =>
      'Bu hesabın sınırları, bugünkü süresi ve kaydı kişiye geçer. Aynı sınır ikisinde de varsa kişininki kalır, süre dolunca ekran kararır.';

  @override
  String get personUnlink => 'Ayır';

  @override
  String personUnlinkTitle(String account, String name) {
    return '$account hesabı $name kişisinden ayrılsın mı?';
  }

  @override
  String get personUnlinkBody =>
      'Kişinin sınırları bu hesapta artık uygulanmaz. Süresi ve kaydı kişide kalır.';

  @override
  String personAccountOf(String name) {
    return '$name: kendi Windows hesabı';
  }

  @override
  String get phoneLimitDaily => 'Günlük süre';

  @override
  String get phoneLimitAllDay => 'Bütün gün';

  @override
  String get phoneLimitApps => 'Her zaman açık uygulamalar';

  @override
  String get phoneLimitAppsHint => 'Süreye sayılmaz, süre dolunca da açılır';

  @override
  String get phoneLimitFree => 'Bugün sınır yok';

  @override
  String get phoneLimitGive => 'Telefona süre ver';

  @override
  String get phoneLimitHoursNote => 'Telefon yalnız bu saatlerde kullanılır.';

  @override
  String get phoneLimitOff => 'Bu telefona süre koyma kapalı';

  @override
  String get phoneLimitOffHow =>
      'Telefonda Ayarlar, Bu cihaz, Çocuk modu sayfasından açın.';

  @override
  String get phoneLimitNoAccess => 'Süre şu an işlemiyor';

  @override
  String get phoneLimitNoAccessHow =>
      'Telefonda Uzaktan Kontrol\'ün erişilebilirlik iznini açın.';

  @override
  String get phoneLimitRemote => 'Süreyi başka cihazdan ayarla';

  @override
  String get phoneLimitRemoteHint =>
      'Eşli cihazlarınız bu telefona günlük süre koyabilir';

  @override
  String get phoneChildOldPassword => 'Şimdiki parola';

  @override
  String get phoneChildWrong => 'Parola yanlış';

  @override
  String get phoneChildWait =>
      'Çok fazla deneme oldu, biraz sonra yeniden deneyin';

  @override
  String phoneLimitOutside(String time) {
    return 'Kullanım saati dışında, $time açılır';
  }

  @override
  String get sharedTitle => 'Ortak süre';

  @override
  String get sharedHint =>
      'İki bilgisayarda geçen süre tek günlük süreden düşer';

  @override
  String get sharedAdd => 'Başka bilgisayar ekle';

  @override
  String get sharedPickComputer => 'Hangi bilgisayarla?';

  @override
  String sharedPickPerson(String device) {
    return '$device: hangi kişi?';
  }

  @override
  String sharedConfirm(String name) {
    return '$name için süreler birleşsin mi?';
  }

  @override
  String get sharedConfirmBody => 'İki bilgisayarda geçen süre toplanır.';

  @override
  String sharedConfirmLimit(String time) {
    return 'Günlük süre ikisinde de $time olur.';
  }

  @override
  String get sharedJoin => 'Birleştir';

  @override
  String sharedRemove(String device) {
    return '$device ile ortak süre bitsin mi?';
  }

  @override
  String get sharedRemoveBody => 'Her bilgisayar yalnız kendi süresini sayar.';

  @override
  String get sharedNow => 'Bağlı';

  @override
  String get sharedNever => 'Henüz bağlanmadı';

  @override
  String sharedSeen(String time) {
    return 'Son bağlantı $time';
  }

  @override
  String sharedOff(String device) {
    return '$device bilgisayarına ulaşılamıyor';
  }

  @override
  String sharedOld(String device) {
    return 'Önce $device bilgisayarında Dijital dengeyi güncelleyin';
  }

  @override
  String sharedLimitMissed(String device) {
    return 'Yeni süre şu bilgisayarda değişmedi: $device. Açıkken yeniden kaydedin.';
  }

  @override
  String todayElsewhere(String device, String time) {
    return '$device: $time';
  }

  @override
  String get hoursFree => 'Serbest';

  @override
  String get hoursTimed => 'Saatli';

  @override
  String get hoursFreeNote => 'Bu gün saat sınırı yok.';

  @override
  String get hoursSchool => 'Okul düzeni';

  @override
  String get hoursSchoolDone => 'Okul düzeni kondu';

  @override
  String get hoursAllFree => 'Hepsi serbest';

  @override
  String get hoursAllFreeDone => 'Bütün günler serbest';

  @override
  String get hoursCopy => 'Başka günlere kopyala';

  @override
  String get hoursCopyTitle => 'Saatleri kopyala';

  @override
  String get hoursCopyAll => 'Hepsi';

  @override
  String get hoursCopyDo => 'Kopyala';

  @override
  String get hoursEdit => 'Saat aralığı';

  @override
  String get hoursUndo => 'Geri al';

  @override
  String get hoursLeave => 'Kaydetmeden çıkılsın mı?';

  @override
  String get hoursLeaveDo => 'Çık';

  @override
  String hoursCopied(String days) {
    return 'Kopyalandı: $days';
  }

  @override
  String hoursRemoved(String time) {
    return '$time silindi';
  }

  @override
  String hoursTail(String time) {
    return 'önceki günden $time\'a kadar';
  }

  @override
  String hoursTailNote(String time) {
    return 'Önceki günün saati $time bitiyor.';
  }

  @override
  String hoursTooMany(int n) {
    return 'En çok $n farklı saat aralığı kaydedilebilir.';
  }

  @override
  String get hoursClosed => 'Kapalı';

  @override
  String get hoursClosedNote => 'Bu gün hiç kullanılamaz.';

  @override
  String get hoursClosedNow => 'Kullanım saati dışında';

  @override
  String get hoursAllClosed => 'En az bir gün açık olmalı.';

  @override
  String hoursClosedDays(String days) {
    return '$days kapalı';
  }

  @override
  String get homeworkNone => 'Ödev yok';

  @override
  String get homeworkNoneNote => 'Bu gün ödev saati yok.';

  @override
  String get homeworkRemoveAll => 'Hepsini kaldır';

  @override
  String get homeworkRemoved => 'Ödev saatleri kaldırıldı';

  @override
  String get phoneLimitHoursUpdate =>
      'Değiştirmek için telefondaki uygulamayı güncelleyin.';
}
