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
      'Oturum açık ve kilitsizken geçen süre sayılır. 5 dakika dokunulmaz ve ses çalmazsa sayaç durur.';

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
    return 'Sayaç $day gününde bekliyor. Saat doğruysa günü düzeltin; sayılan süre kaybolmaz.';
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
      'Bu kişi Windows yöneticisi olduğu için sayacı durdurabilir. Sınırın işe yaraması için hesabını standart hesaba çevirin.';

  @override
  String balanceElevationNote(String admins) {
    return 'Sınır varken Yönetici Modu yalnız bir Windows yönetici hesabının parolasıyla açılır: $admins. Parolasını bildiğinizden emin olun.';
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
  String get balanceNoApps => 'Uygulama bulunamadı';

  @override
  String get balanceAppLockHint =>
      'Ekran yalnız bu uygulama öndeyken kilitlenir. Kilidi açan kişinin uygulamayı kapatmak için 60 saniyesi olur.';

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
  String get balanceDimHint =>
      'Bütün ekranlar kararır. Programlar kapanmaz; bilgisayar oradan kapatılabilir ya da hesap değiştirilebilir.';

  @override
  String get balanceAppDimHint =>
      'Ekran yalnız bu uygulama öndeyken kararır. Başka uygulamaya geçilince açılır.';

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
  String get balanceHoursHint =>
      'Bilgisayar yalnız seçtiğiniz saatlerde kullanılır';

  @override
  String balanceHoursDialog(String name) {
    return '$name: kullanım saatleri';
  }

  @override
  String get balanceHoursNote =>
      'Seçilen günlerde bilgisayar yalnız bu saatlerde kullanılır. Seçilmeyen gün serbesttir. Günlük sınır bu saatlerin içinde de geçerlidir.';

  @override
  String get balanceHoursActionLabel => 'Saat dolunca';

  @override
  String get balanceHoursRemove => 'Saatleri kaldır';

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
  String get balanceWindowNoDay => 'En az bir gün seçin.';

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
      'Bu hesabı başkaları da kullanıyor. Süre dolunca ekran kararır, parolayla açılır';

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
      'Süre dolunca bütün ekranlar kararır ve parola sorulur. Parolayı yazınca ne kadar açık kalacağını seçersiniz. Parolayı bildiğinizden emin olmak için bir kez girin; saklanmaz.';

  @override
  String get balanceShareTurnOn => 'Aç';

  @override
  String get balanceShareFirst => 'Önce ortak hesap yapın';

  @override
  String balanceShareFirstBody(String name) {
    return '$name bu bilgisayarın tek yönetici hesabı. Sınır dolunca kilidi açacak başka hesap olmadığından sınır konamıyor.\n\nHesabı ortak yaparsanız süre dolunca ekran kararır ve parola sorar. Parolayı siz yazar, devam edersiniz.';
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
    return 'Kararan ekranı $account hesabının Windows parolası açar. Ayrı bir parola koyabilirsiniz';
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
      'Windows parolasını öğrenen biri bu bilgisayardan ebeveyn parolasını değiştiremez. Telefonu da kaybederseniz parola sıfırlanamaz.';

  @override
  String get balanceParentRemoteOn => 'Sıfırlamayı telefonla sınırla';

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
      'Denetlenen kişi bu hesaptayken Windows yöneticisi sayılır ve sayacı durdurabilir. En sağlamı ona ayrı bir standart hesap açmaktır.';

  @override
  String get balanceChildOnly => 'Benim sürem sayılmasın';

  @override
  String get balanceChildOnlyHint =>
      'Süre yalnız bilgisayarı birine verdiğinizde işler. Verirken kişiyi seçmeyi unutursanız sınırlar uygulanmaz';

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
  String get balanceSchoolNight => 'Okul gecesi düzenini doldur';

  @override
  String get balanceSchoolNightHint =>
      'Pazardan perşembeye 20:30\'da, cuma ve cumartesi 22:00\'de biter. Saatleri sonra değiştirebilirsiniz';

  @override
  String get balanceHolidays => 'Tatiller';

  @override
  String get balanceHolidayAdd => 'Tatil ekle';

  @override
  String get balanceHolidayPick => 'Tatilin ilk ve son günü';

  @override
  String get balanceHolidayHint =>
      'Tatil günlerinde cumartesinin süresi ve saatleri geçer. Tatilden önceki gün cuma, okuldan önceki son gün pazar gibi sayılır. Bütün hesaplara uygulanır';

  @override
  String balanceHolidayLong(int days) {
    return 'Bir tatil en çok $days gün olabilir';
  }

  @override
  String get balanceHolidayOverlap => 'Bu günler başka bir tatille çakışıyor';

  @override
  String get balanceKidsHint =>
      'Çocuğunuz ya da denetlemek istediğiniz biri. Süresi ve sınırları kendine aittir';

  @override
  String get balanceKidAdd => 'Kişi ekle';

  @override
  String get balanceKidEdit => 'Adı ve yaşı';

  @override
  String get balanceKidName => 'Adı';

  @override
  String get balanceKidAge => 'Yaş aralığı (isteğe bağlı)';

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
  String get balanceKidNone => 'Hiçbiri';

  @override
  String get balanceKidUser => 'Hesabı kullanan kişi';

  @override
  String balanceKidUserHint(String name) {
    return '$name. Süre onun profiline yazılır ve onun sınırları uygulanır';
  }

  @override
  String get balanceKidUserNone =>
      'Seçilmedi. Hesabın kendi sınırları uygulanır';

  @override
  String get balanceKidLimitNote =>
      'Sınır, bu kişinin seçildiği hesapta uygulanır. Ortak hesapta ya da ebeveyn şifresi konduysa kararan ekran şifreyle açılır';

  @override
  String get balanceKidRemoveTitle => 'Profili sil';

  @override
  String get balanceKidRemove => 'Sil';

  @override
  String balanceKidRemoveConfirm(String name) {
    return '$name profili silinsin mi?';
  }

  @override
  String get balanceKidRemoveBody =>
      'Sınırları ve kullanım kaydı da silinir. Bağlı hesapta bu kişinin sınırları artık uygulanmaz';

  @override
  String get balancePreset => 'Önerilen ayarlar';

  @override
  String get balancePresetHint =>
      'Yaşına göre süre ve saat; sonra değiştirebilirsiniz';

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
      'Bu bir başlangıç önerisidir, resmî kural değildir. Şimdiki günlük süre ve kullanım saatleri bunlarla değişir; uygulama sınırları kalır.';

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
      'Şimdi kullanım saati değil. Ekran bu yüzden kararabilir ya da kilitlenebilir.';

  @override
  String get childWhyLimit =>
      'Bugünkü süre bitti. Ekran bu yüzden kararabilir ya da kilitlenebilir. Yarın yeniden başlar.';

  @override
  String childWhyApp(String app) {
    return '$app için bugünkü süre bitti. Başka uygulamalar açık kalır.';
  }

  @override
  String get childSeen => 'Ne görülüyor?';

  @override
  String get childSeenApps => 'Hangi uygulama ne kadar açık kaldı';

  @override
  String get childSeenAppsHint =>
      'Uygulamanın adı ve süresi bu bilgisayarda 90 gün tutulur. Ebeveyn telefonundan gün gün ve haftalık özet olarak görebilir. İnternetteki bir sunucuya gönderilmez';

  @override
  String get childSeenLog => 'Süre ve kural değişiklikleri';

  @override
  String get childSeenLogHint =>
      'Sürenin dolması, ek süre isteği ve değişen kurallar 180 gün tutulur';

  @override
  String get childSeenPhone => 'Eşleşmiş telefonun yapabildikleri';

  @override
  String get childSeenPhoneHint =>
      'Bilgisayarın ekranını, açık pencerelerini ve dosyalarını açabilir. Ekran izlenirken üstte bir yazı çıkar; ebeveyn ayardan gizlemeye izin verdiyse çıkmayabilir. Ekranı videoya da kaydedebilir; kaydederken yazı her zaman çıkar';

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
      'Süre sınırı çocuğun bilgisayarı bozmadan aşamayacağı kadar sağlamdır, kırılmaz değildir. Aşağıdaki adımları siz uygularsınız; uygulama Windows ayarlarını değiştirmez.';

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
      'Bu hesabı kullanan çocuk hizmeti durdurabilir. Hesabı standart yapın';

  @override
  String get protectDoorUac => 'Windows izni şifre sormuyor';

  @override
  String get protectDoorUacHint =>
      'Yönetici penceresinde \"Evet\" demek yetiyor. Aşağıdaki adımla şifre sordurabilirsiniz';

  @override
  String protectDoorUnlimited(String account) {
    return '$account hesabında sınır yok';
  }

  @override
  String get protectDoorUnlimitedHint =>
      'Çocuk bu hesabı açabiliyorsa sınır uygulanmaz. Sınır koyun ya da hesabın parolasını paylaşmayın';

  @override
  String get protectSteps => 'Daha sağlam yapmak için';

  @override
  String get protectAccount => 'Çocuğa ayrı standart hesap (en sağlamı)';

  @override
  String get protectAccountSteps =>
      '1. Windows Ayarlar → Hesaplar → Diğer kullanıcılar → Hesap ekle.\n2. Hesap türü \"Standart kullanıcı\" kalsın.\n3. Kendi hesabınızda güçlü bir parola olsun; çocukla paylaşmayın.\n4. Bu sayfaya dönüp yeni hesaba sınır koyun ya da çocuğun profilini seçin.';

  @override
  String get protectUac => 'Windows izni şifre sorsun';

  @override
  String get protectUacSteps =>
      'Ortak hesapta önemlidir. Hesabınızın parolası yoksa önce parola koyun; yoksa bu adım işe yaramaz.\n1. Başlat\'a \"cmd\" yazın, \"Yönetici olarak çalıştır\"ı seçin.\n2. Şu satırı yapıştırın:\nreg add HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 1 /f\nGeri almak için sondaki 1 yerine 5 yazın.';

  @override
  String get protectPhone => 'Çocuğun telefonunu eşleştirmeyin';

  @override
  String get protectPhoneSteps =>
      'Eşleşmiş telefon bu bilgisayarın herkesin kullanımını görür ve uzaktan yönetir. Çocuğun telefonu eşleşmişse Ayarlar → Cihazlar\'dan kaldırın. Kendi telefonunuzda ekran kilidi olsun.';

  @override
  String get protectSafe => 'Güvenli Mod ve başka sistemle açma';

  @override
  String get protectSafeSteps =>
      'Güvenli Mod\'da ya da USB\'den açılan başka bir sistemde sınır büyük olasılıkla çalışmaz; denenmedi ve bildirimi de gelmez. Çocuk buraya Windows\'un kurtarma menüsünden ulaşabilir.\n1. Windows Ayarlar → Gizlilik ve güvenlik → Cihaz şifrelemesi (ya da BitLocker) açık olsun ve kurtarma anahtarını kendinize saklayın.\n2. Bilgisayarın BIOS/UEFI ayarına parola koymak USB\'den açmayı zorlaştırır. Parolayı unutmayın; kurtarması zordur.';

  @override
  String get protectAlerts =>
      'Hizmet 3 dakikadan uzun kapalı kalırsa ya da yeni bir Windows hesabı açılırsa telefonunuza bildirim gelir. Bilgisayarın kapalı ya da uykuda olduğu süre sayılmaz.';

  @override
  String get quickTitle => 'Telefondan hızlı işlemler';

  @override
  String get quickFinger => 'Parmak iziyle onayla';

  @override
  String get quickFingerHint =>
      'Şimdi kilitle, devam et ve süre ver için şifre yerine bu telefonun parmak izi ya da ekran kilidi sorulur. Çocuğunuzun parmak izi bu telefonda kayıtlıysa açmayın';

  @override
  String get quickPauseShort => 'Şimdi kilitle';

  @override
  String get quickPauseHint =>
      'Ekran hemen kararır, süre işlemez. Siz devam ettirince ya da gece yarısı biter';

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
    return '$name hesabında kapalı bir uygulama öne gelince ekran kararır; öteki uygulamaya geçince açılır. Web siteleri bundan etkilenmez.';
  }

  @override
  String get gateAllowOnly => 'Yalnız izin verdiklerim açılır';

  @override
  String get gateAllowOnlyHint =>
      'Listede olmayan uygulama açılmaz. Masaüstü, Dosya Gezgini, Ayarlar ve Windows\'un kendi araçları açık kalır';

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
      'Şu an yüklü olanlar açılır. Sonradan gelen uygulama siz izin verince açılır; çocuk kararan ekrandan izin ister, istek telefonunuza gelir';

  @override
  String get gateSuggested => 'Bu yaş için önerilir';

  @override
  String get gateNewAsks => 'Yeni uygulama izin ister';

  @override
  String gateAsking(String name, String app) {
    return '$name, $app için izin istiyor';
  }

  @override
  String get gateAskingHint =>
      'İzin verirseniz açılır, vermezseniz engellilere girer';

  @override
  String get gateDeny => 'Engelle';

  @override
  String get childGateNew => 'Yeni bir uygulama ebeveynin izin verince açılır';

  @override
  String get childGateAsked => 'İzin istendi, yanıt bekleniyor';

  @override
  String get categoryTitle => 'Uygulama kategorileri';

  @override
  String get categoryNavHint => 'Oyun, video, sohbet, ders';

  @override
  String get categoryHint =>
      'Kategoriye konan süre, o kategorideki bütün uygulamalarda ortaktır. Kategoriler tahmin edilir; yanlışsa uygulamaya dokunup düzeltin. Bütün hesaplar için geçerlidir. Tarayıcıda açılan oyun ve videolar tarayıcının süresine sayılır.';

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
  String homeworkDialog(String name) {
    return '$name: ödev saati';
  }

  @override
  String get homeworkNote =>
      'Bu saatlerde yalnız kategorisi Ders olan uygulamalar, Dosya Gezgini ve Ayarlar açılır; kalanı kararır. Ödev için tarayıcı gerekiyorsa Uygulama kategorileri sayfasında tarayıcıyı Ders yapın.';

  @override
  String get homeworkRemove => 'Ödev saatini kaldır';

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
      'Bilgisayar açıkken Dijital denge hizmeti çalışmadı. O sıradaki kullanım bu özette yok';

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
  String get breaksHint =>
      'Uzun süre ekran başında kalınca hatırlatma ya da zorunlu mola';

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
      'Mola boyunca ekran kararır; bir dakika önce haber verilir. Ebeveyn şifresi molayı bitirir. Kapalıysa yalnız hatırlatılır';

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
      'Görev bitince kazanılan süre. Çocuk bilgisayarda “Bitirdim” der; süre siz onaylayınca o günün sınırına eklenir.';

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
      'Önce günlük süre koyun; kazanılan süre ona eklenir';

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
      'Bilgisayarların bazılarından bilgi alınamadı; toplam eksik olabilir.';

  @override
  String get allBalanceSeparate =>
      'Aynı adlı hesaplar toplanır. Her bilgisayarın sınırı ayrıdır: birinde süre dolunca ötekinde işlemeye devam eder. Toplamı sınırlamak için süreyi bilgisayarlar arasında bölün.';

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
  String get setupAbsentHint =>
      'Süre sınırlarını bu bilgisayarda uygular. Yalnız sınır konacak bilgisayara kurun.';

  @override
  String get setupWaiting =>
      'Önceki sınırlar şu anda uygulanmıyor. Kurunca ayarlar, profiller ve süreler olduğu gibi taşınır.';

  @override
  String get setupStopped =>
      'Dijital denge çalışmıyor; sınırlar uygulanmıyor. Bilgisayarı yeniden başlatın.';

  @override
  String get setupMismatch =>
      'Dijital denge ile uygulamanın sürümleri uyuşmuyor; sınırlar uygulanmıyor. İkisini de güncelleyin.';

  @override
  String get setupInstallTitle => 'Dijital denge kurulsun mu?';

  @override
  String get setupUpdateTitle => 'Dijital denge güncellensin mi?';

  @override
  String setupInstallBody(String version) {
    return 'Sürüm $version GitHub\'dan indirilir, doğrulanır ve kurulur. Windows yönetici onayı sorar.';
  }

  @override
  String get setupInstallEffect =>
      'Kurmak yeni sınır koymaz; önceden konmuş sınırlar varsa yeniden uygulanır.';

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
      'Bu bilgisayardaki sınırlar, profiller ve kullanım süreleri silinir. Ebeveyn parolası kalır.';

  @override
  String get setupRemoveYes => 'Kaldır';

  @override
  String get setupRemoveFailed => 'Dijital denge kaldırılamadı';

  @override
  String get setupCancelled => 'Onay verilmedi; bir şey değişmedi.';

  @override
  String get setupOffline => 'İndirilemedi. İnternet bağlantısını denetleyin.';

  @override
  String get setupMissing => 'Bu sürüm indirme sayfasında bulunamadı.';

  @override
  String get setupUntrusted => 'İnen dosya beklenen dosya değil; kurulmadı.';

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
      'Açınca yalnız seçtiğiniz uygulamalar ve telefon (aramalar, acil arama) kullanılabilir. Çıkmak için parola gerekir.';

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
  String get phoneChildTimeHint =>
      'Yalnız ekran açıkken işler; bitince uygulamalar kapanır';

  @override
  String get phoneChildNoLimit => 'Sınırsız';

  @override
  String get phoneChildPassword => 'Çocuk modu parolası';

  @override
  String get phoneChildPasswordSet => 'Belirlendi; değiştirmek için dokunun';

  @override
  String get phoneChildPasswordNone => 'Belirlenmedi';

  @override
  String get phoneChildPasswordRule =>
      '4–12 rakam. Telefonun ekran kilidinden farklı seçin.';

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
      'Parolayı unutursanız telefonu güvenli modda açıp Uzaktan Kontrol\'ün erişilebilirlik iznini kapatın. Bu yolu bilen bir çocuk da kullanabilir; mod kesin bir kilit değildir.';

  @override
  String get phoneChildGrant => 'Ver';

  @override
  String get phoneChildSearch => 'Uygulama veya pencere ara';

  @override
  String get phoneChildError =>
      'Beklenmeyen bir hata oluştu. Yeniden deneyin; sürerse uygulamayı yeniden başlatın.';

  @override
  String get personEveryone => 'Herkes';

  @override
  String get personPick => 'Kimin süresi?';

  @override
  String personPickHint(String device) {
    return '$device üzerindeki kişiler';
  }

  @override
  String get personList => 'Kişiler';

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
  String get earnedHint => 'Onaylanan görevlerden';

  @override
  String get profilePerson => 'Kişi';

  @override
  String get profileAccount => 'Windows hesabı';

  @override
  String get linkedAccounts => 'Kullandığı Windows hesabı';

  @override
  String get linkedNone => 'Seçilmedi';

  @override
  String get linkedHint =>
      'Kendi hesabı varsa seçin; iki hesapta geçen süre tek toplam olur';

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
  String get supervised => 'Denetlediklerim';

  @override
  String get windowsAccounts => 'Windows hesapları';

  @override
  String get personAdded => 'eklendi';

  @override
  String get personAccount => 'Kendi Windows hesabı (varsa)';

  @override
  String get personAccountHint =>
      'O hesaptaki sınırları bu kişiye taşınır. Bu bilgisayarı ona verdiğinizde de süre tek toplam olur.';

  @override
  String personAccountOf(String name) {
    return '$name: kendi Windows hesabı';
  }

  @override
  String get balanceKidAgeHint =>
      'Yaş yalnız bu bilgisayarda ve eşleşmiş cihazlarınızda durur, internete gönderilmez. Önerilen süreler için kullanılır.';

  @override
  String get lendWho => 'Bu bilgisayarı kime veriyorsun?';

  @override
  String get lendFirstHint =>
      'Seçtiğiniz kişinin süresi ve kuralları geçer, sizin süreniz sayılmaz. İlk seferde parolanız bir kez sorulur.';

  @override
  String get lendHint =>
      'Şu an siz kullanıyorsunuz, süreniz sayılmıyor. Verirken kişiyi seçmeyi unutursanız sınır uygulanmaz.';

  @override
  String get lendAccountHint =>
      'Kendi hesabındaki sınırlar bu hesapta da geçer';

  @override
  String get lendConfirm => 'Devam et';

  @override
  String lendOwnLimit(String account) {
    return '$account hesabının kendi sınırı var';
  }

  @override
  String lendOwnLimitBody(String name) {
    return 'Bundan sonra bu hesapta onun yerine verdiğiniz kişinin kuralları geçer; şimdi $name. Siz kullanırken sınır uygulanmaz.';
  }

  @override
  String get lendUsing => 'Bilgisayar başkasında';

  @override
  String lendUsingBy(String name) {
    return '$name kullanıyor';
  }

  @override
  String get lendUsingHint =>
      'Süresi işliyor, kuralları geçerli. Geri almak parola ister';

  @override
  String get lendBack => 'Geri al';

  @override
  String get lendOn => 'artık kullanıyor';

  @override
  String get lendOff => 'geri alındı';

  @override
  String get lendStopTitle => 'Bu hesabı başkasına veriyorum';

  @override
  String get lendStopHint => 'Kapatırsanız hesap yalnız sizin olur';

  @override
  String lendStop(String account) {
    return '$account hesabı artık verilmesin mi?';
  }

  @override
  String get lendStopBody =>
      'Denetlediğiniz kişilerin kuralları bu hesapta uygulanmaz. Profilleri, süreleri ve kendi hesapları kalır.';

  @override
  String get lendStopConfirm => 'Kapat';
}
