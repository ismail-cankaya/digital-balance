import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'balance_localizations_en.dart';
import 'balance_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of BalanceLocalizations
/// returned by `BalanceLocalizations.of(context)`.
///
/// Applications need to include `BalanceLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/balance_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: BalanceLocalizations.localizationsDelegates,
///   supportedLocales: BalanceLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the BalanceLocalizations.supportedLocales
/// property.
abstract class BalanceLocalizations {
  BalanceLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static BalanceLocalizations of(BuildContext context) {
    return Localizations.of<BalanceLocalizations>(
      context,
      BalanceLocalizations,
    )!;
  }

  static const LocalizationsDelegate<BalanceLocalizations> delegate =
      _BalanceLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get back;

  /// No description provided for @filesOk.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get filesOk;

  /// No description provided for @elevationPasswordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Windows parolası'**
  String get elevationPasswordLabel;

  /// No description provided for @settingSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ayar kaydedilemedi: {error}'**
  String settingSaveFailed(String error);

  /// No description provided for @automationEveryDay.
  ///
  /// In tr, this message translates to:
  /// **'Her gün'**
  String get automationEveryDay;

  /// No description provided for @automationWeekdays.
  ///
  /// In tr, this message translates to:
  /// **'Hafta içi'**
  String get automationWeekdays;

  /// No description provided for @elevationAccountLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici hesabının adı'**
  String get elevationAccountLabel;

  /// No description provided for @balanceHint.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayar açık ve kilitsizken süre işler. 5 dakika dokunulmaz ve ses çalmazsa durur.'**
  String get balanceHint;

  /// No description provided for @balanceUnsupported.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgisayarda dijital denge kullanılamıyor.'**
  String get balanceUnsupported;

  /// No description provided for @balanceMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{m} dk'**
  String balanceMinutes(int m);

  /// No description provided for @balanceHours.
  ///
  /// In tr, this message translates to:
  /// **'{h} sa'**
  String balanceHours(int h);

  /// No description provided for @balanceHoursMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{h} sa {m} dk'**
  String balanceHoursMinutes(int h, int m);

  /// No description provided for @balanceCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Şu an ekranda'**
  String get balanceCurrent;

  /// No description provided for @balanceLimitValue.
  ///
  /// In tr, this message translates to:
  /// **'Günlük sınır: {time}'**
  String balanceLimitValue(String time);

  /// No description provided for @balanceLeft.
  ///
  /// In tr, this message translates to:
  /// **'{time} kaldı'**
  String balanceLeft(String time);

  /// No description provided for @balanceOver.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu'**
  String get balanceOver;

  /// No description provided for @balanceSkipped.
  ///
  /// In tr, this message translates to:
  /// **'Bugün uygulanmıyor'**
  String get balanceSkipped;

  /// No description provided for @balanceActionWarn.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız uyar'**
  String get balanceActionWarn;

  /// No description provided for @balanceActionLock.
  ///
  /// In tr, this message translates to:
  /// **'Kilitle'**
  String get balanceActionLock;

  /// No description provided for @balanceActionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca'**
  String get balanceActionLabel;

  /// No description provided for @balanceChange.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get balanceChange;

  /// No description provided for @balanceAdd.
  ///
  /// In tr, this message translates to:
  /// **'Sınır koy'**
  String get balanceAdd;

  /// No description provided for @balanceNoLimit.
  ///
  /// In tr, this message translates to:
  /// **'Günlük sınır yok'**
  String get balanceNoLimit;

  /// No description provided for @balanceAdminAccount.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir yönetici hesabı'**
  String get balanceAdminAccount;

  /// No description provided for @balanceNoOtherAdmin.
  ///
  /// In tr, this message translates to:
  /// **'Önce sınır konmayacak başka bir Windows yönetici hesabı gerekir'**
  String get balanceNoOtherAdmin;

  /// No description provided for @balanceSkipToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün uygulama'**
  String get balanceSkipToday;

  /// No description provided for @balanceSkipHint.
  ///
  /// In tr, this message translates to:
  /// **'Sınır yarın kendiliğinden geri gelir'**
  String get balanceSkipHint;

  /// No description provided for @balanceRemoveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sınırı kaldır'**
  String get balanceRemoveTitle;

  /// No description provided for @balanceRemove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get balanceRemove;

  /// No description provided for @balanceRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} hesabının günlük sınırı kaldırılsın mı?'**
  String balanceRemoveConfirm(String name);

  /// No description provided for @balanceClockBehind.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayarın saati geri alınmış'**
  String get balanceClockBehind;

  /// No description provided for @balanceClockBehindHint.
  ///
  /// In tr, this message translates to:
  /// **'Sayaç {day} gününde bekliyor. Saat doğruysa günü düzeltin, süre kaybolmaz.'**
  String balanceClockBehindHint(String day);

  /// No description provided for @balanceAlign.
  ///
  /// In tr, this message translates to:
  /// **'Düzelt'**
  String get balanceAlign;

  /// No description provided for @balanceDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}: günlük sınır'**
  String balanceDialogTitle(String name);

  /// No description provided for @balanceHoursLabel.
  ///
  /// In tr, this message translates to:
  /// **'Saat'**
  String get balanceHoursLabel;

  /// No description provided for @balanceMinutesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Dakika'**
  String get balanceMinutesLabel;

  /// No description provided for @balanceAdminWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişi Windows yöneticisi olduğu için sayacı durdurabilir. Hesabını standart hesaba çevirin.'**
  String get balanceAdminWarning;

  /// No description provided for @balanceElevationNote.
  ///
  /// In tr, this message translates to:
  /// **'Sınır varken Yönetici Modu için şu hesaplardan birinin Windows parolası gerekir: {admins}. Parolayı bildiğinizden emin olun.'**
  String balanceElevationNote(String admins);

  /// No description provided for @balanceSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get balanceSave;

  /// No description provided for @balanceTrayLeft.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre: {time}'**
  String balanceTrayLeft(String time);

  /// No description provided for @balanceTrayOver.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü süre doldu'**
  String get balanceTrayOver;

  /// No description provided for @balanceTraySkipped.
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı bugün uygulanmıyor'**
  String get balanceTraySkipped;

  /// No description provided for @balanceUnderMinute.
  ///
  /// In tr, this message translates to:
  /// **'1 dk\'dan az'**
  String get balanceUnderMinute;

  /// No description provided for @balanceMoreApps.
  ///
  /// In tr, this message translates to:
  /// **'{n} uygulama daha'**
  String balanceMoreApps(int n);

  /// No description provided for @balanceAddApp.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamaya sınır koy'**
  String get balanceAddApp;

  /// No description provided for @balanceAppHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre yalnız uygulama öndeyken sayılır'**
  String get balanceAppHint;

  /// No description provided for @balancePickApp.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama seç'**
  String get balancePickApp;

  /// No description provided for @balancePick.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get balancePick;

  /// No description provided for @balanceSearchApp.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama ara'**
  String get balanceSearchApp;

  /// No description provided for @balanceSearchAppOrSite.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama ya da site ara'**
  String get balanceSearchAppOrSite;

  /// No description provided for @balanceSite.
  ///
  /// In tr, this message translates to:
  /// **'Bütün sayfaları'**
  String get balanceSite;

  /// No description provided for @balanceNoApps.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama bulunamadı'**
  String get balanceNoApps;

  /// No description provided for @balanceAppLockHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu uygulama öne gelince ekran kilitlenir. Kilidi açan kişinin kapatmak için 60 saniyesi olur.'**
  String get balanceAppLockHint;

  /// No description provided for @balanceApplyAgain.
  ///
  /// In tr, this message translates to:
  /// **'Bugün yeniden uygula'**
  String get balanceApplyAgain;

  /// No description provided for @balanceAppRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} hesabındaki {app} sınırı kaldırılsın mı?'**
  String balanceAppRemoveConfirm(String name, String app);

  /// No description provided for @balanceActionDim.
  ///
  /// In tr, this message translates to:
  /// **'Karart'**
  String get balanceActionDim;

  /// No description provided for @balanceActionSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyut'**
  String get balanceActionSleep;

  /// No description provided for @balanceDimHint.
  ///
  /// In tr, this message translates to:
  /// **'Ekran kararır, açık programlar kapanmaz.'**
  String get balanceDimHint;

  /// No description provided for @balanceAppDimHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu uygulama öndeyken ekran kararır, başka uygulamaya geçince açılır.'**
  String get balanceAppDimHint;

  /// No description provided for @balanceSleepHint.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayar uyur. Uyandırılırsa 60 saniye sonra yeniden uyur.'**
  String get balanceSleepHint;

  /// No description provided for @balanceAsking.
  ///
  /// In tr, this message translates to:
  /// **'{name} ek süre istiyor'**
  String balanceAsking(String name);

  /// No description provided for @balanceAskingApp.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {app} için ek süre istiyor'**
  String balanceAskingApp(String name, String app);

  /// No description provided for @balanceGive.
  ///
  /// In tr, this message translates to:
  /// **'{n} dakika ver'**
  String balanceGive(int n);

  /// No description provided for @balanceDeny.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get balanceDeny;

  /// No description provided for @balanceExtra.
  ///
  /// In tr, this message translates to:
  /// **'bugün {time} ek süre'**
  String balanceExtra(String time);

  /// No description provided for @balanceAskMore.
  ///
  /// In tr, this message translates to:
  /// **'Ek süre iste'**
  String get balanceAskMore;

  /// No description provided for @balanceAskShort.
  ///
  /// In tr, this message translates to:
  /// **'İste'**
  String get balanceAskShort;

  /// No description provided for @balanceAskMoreHint.
  ///
  /// In tr, this message translates to:
  /// **'İstek yöneticinin telefonuna gider'**
  String get balanceAskMoreHint;

  /// No description provided for @balanceAskSent.
  ///
  /// In tr, this message translates to:
  /// **'Ek süre istendi'**
  String get balanceAskSent;

  /// No description provided for @balanceAskSentHint.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt gelince bu bilgisayarda yazacak.'**
  String get balanceAskSentHint;

  /// No description provided for @balanceAskOffer.
  ///
  /// In tr, this message translates to:
  /// **'Ek süre istenince bu telefona haber verilsin mi?'**
  String get balanceAskOffer;

  /// No description provided for @balanceNow.
  ///
  /// In tr, this message translates to:
  /// **'Şu an geçerli'**
  String get balanceNow;

  /// No description provided for @balanceNowNone.
  ///
  /// In tr, this message translates to:
  /// **'Sınır uygulanmıyor'**
  String get balanceNowNone;

  /// No description provided for @balanceNowExempt.
  ///
  /// In tr, this message translates to:
  /// **'{name} sınıra sayılmıyor'**
  String balanceNowExempt(String name);

  /// No description provided for @balanceNowDayOff.
  ///
  /// In tr, this message translates to:
  /// **'Bugün sınır uygulanmıyor'**
  String get balanceNowDayOff;

  /// No description provided for @balanceNowSkipped.
  ///
  /// In tr, this message translates to:
  /// **'Sınır bugünlük durduruldu'**
  String get balanceNowSkipped;

  /// No description provided for @balanceNowLimit.
  ///
  /// In tr, this message translates to:
  /// **'Günlük sınır: {state}'**
  String balanceNowLimit(String state);

  /// No description provided for @balanceNowAppLimit.
  ///
  /// In tr, this message translates to:
  /// **'{name} sınırı: {state}'**
  String balanceNowAppLimit(String name, String state);

  /// No description provided for @balanceHoursClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saati dışında, başlangıç {time}'**
  String balanceHoursClosed(String time);

  /// No description provided for @balanceHoursOpen.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saati bitişi {time}'**
  String balanceHoursOpen(String time);

  /// No description provided for @balanceNotCounted.
  ///
  /// In tr, this message translates to:
  /// **'Sınıra sayılmıyor'**
  String get balanceNotCounted;

  /// No description provided for @balanceOffDays.
  ///
  /// In tr, this message translates to:
  /// **'Sınırın uygulanmadığı günler'**
  String get balanceOffDays;

  /// No description provided for @balanceOffDaysValue.
  ///
  /// In tr, this message translates to:
  /// **'{days} uygulanmaz'**
  String balanceOffDaysValue(String days);

  /// No description provided for @balanceHoursTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saatleri'**
  String get balanceHoursTitle;

  /// No description provided for @balanceNoHours.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saati yok'**
  String get balanceNoHours;

  /// No description provided for @balanceHoursNote.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayar seçtiğiniz günlerde yalnız bu saatlerde kullanılır. Günlük süre yine geçerlidir.'**
  String get balanceHoursNote;

  /// No description provided for @balanceHoursActionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Saat dolunca'**
  String get balanceHoursActionLabel;

  /// No description provided for @balanceHoursRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} için kullanım saatleri kaldırılsın mı?'**
  String balanceHoursRemoveConfirm(String name);

  /// No description provided for @balanceFrom.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get balanceFrom;

  /// No description provided for @balanceTo.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get balanceTo;

  /// No description provided for @balanceOvernight.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş ertesi gündür.'**
  String get balanceOvernight;

  /// No description provided for @balanceWindowSame.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç ve bitiş aynı olamaz.'**
  String get balanceWindowSame;

  /// No description provided for @balanceWindowAdd.
  ///
  /// In tr, this message translates to:
  /// **'Saat aralığı ekle'**
  String get balanceWindowAdd;

  /// No description provided for @balanceWindowRemove.
  ///
  /// In tr, this message translates to:
  /// **'Saat aralığını sil'**
  String get balanceWindowRemove;

  /// No description provided for @balanceExemptAdd.
  ///
  /// In tr, this message translates to:
  /// **'Sınıra sayılmayan uygulama'**
  String get balanceExemptAdd;

  /// No description provided for @balanceExemptHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu uygulama öndeyken süre sayılmaz, sınır uygulanmaz'**
  String get balanceExemptHint;

  /// No description provided for @balanceExemptRemove.
  ///
  /// In tr, this message translates to:
  /// **'Çıkar'**
  String get balanceExemptRemove;

  /// No description provided for @balanceShared.
  ///
  /// In tr, this message translates to:
  /// **'Ortak hesap'**
  String get balanceShared;

  /// No description provided for @balanceSharedHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabı başkası da kullanıyor. Süre dolunca ekran kararır, parolayla açılır.'**
  String get balanceSharedHint;

  /// No description provided for @balanceSharedParent.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca ekran kararır, ebeveyn parolasıyla açılır'**
  String get balanceSharedParent;

  /// No description provided for @balanceSharedAccount.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca ekran kararır, {account} hesabının Windows parolasıyla açılır'**
  String balanceSharedAccount(String account);

  /// No description provided for @balanceShareTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}: ortak hesap'**
  String balanceShareTitle(String name);

  /// No description provided for @balanceShareBody.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca ekran kararır ve parolanız sorulur. Parolanızı bildiğinizden emin olmak için bir kez girin, saklanmaz.'**
  String get balanceShareBody;

  /// No description provided for @balanceShareTurnOn.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get balanceShareTurnOn;

  /// No description provided for @balanceShareFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce ortak hesap yapın'**
  String get balanceShareFirst;

  /// No description provided for @balanceShareFirstBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} tek yönetici hesabı olduğu için sınır konamıyor.\n\nHesabı ortak yaparsanız sınır koyabilirsiniz. Süre dolunca ekran kararır, parolanızla açarsınız.'**
  String balanceShareFirstBody(String name);

  /// No description provided for @balanceShareMake.
  ///
  /// In tr, this message translates to:
  /// **'Ortak hesap yap'**
  String get balanceShareMake;

  /// No description provided for @balanceNowParent.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn kullanıyor, süre sayılmıyor'**
  String get balanceNowParent;

  /// No description provided for @balanceParentTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolası'**
  String get balanceParentTitle;

  /// No description provided for @balanceParentNone.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolası yok'**
  String get balanceParentNone;

  /// No description provided for @balanceParentNoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Koyarsanız kararan ekran Windows parolası yerine bu parolayla açılır'**
  String get balanceParentNoneHint;

  /// No description provided for @balanceParentNoneAccount.
  ///
  /// In tr, this message translates to:
  /// **'Kararan ekranı {account} hesabının Windows parolası açar. İsterseniz ayrı bir parola koyun.'**
  String balanceParentNoneAccount(String account);

  /// No description provided for @balanceParentIsSet.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolası açık'**
  String get balanceParentIsSet;

  /// No description provided for @balanceParentIsSetHint.
  ///
  /// In tr, this message translates to:
  /// **'Kararan ekranı yalnız bu parola açar'**
  String get balanceParentIsSetHint;

  /// No description provided for @balanceParentSet.
  ///
  /// In tr, this message translates to:
  /// **'Koy'**
  String get balanceParentSet;

  /// No description provided for @balanceParentRemove.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolasını kaldır'**
  String get balanceParentRemove;

  /// No description provided for @balanceParentRemoveHint.
  ///
  /// In tr, this message translates to:
  /// **'Ekranı yeniden Windows parolası açar'**
  String get balanceParentRemoveHint;

  /// No description provided for @balanceParentRemote.
  ///
  /// In tr, this message translates to:
  /// **'Unutulursa yalnız telefondan sıfırlansın'**
  String get balanceParentRemote;

  /// No description provided for @balanceParentRemoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Windows parolanızı bilen biri ebeveyn parolasını değiştiremez. Telefonunuzu da kaybederseniz parolayı sıfırlayamazsınız.'**
  String get balanceParentRemoteHint;

  /// No description provided for @balanceParentRemoteOn.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlamayı telefonla sınırla'**
  String get balanceParentRemoteOn;

  /// Ayar: karartılmış ekranda kapatma ve hesap değiştirme şifre ister
  ///
  /// In tr, this message translates to:
  /// **'Kapatmadan önce şifre sor'**
  String get balanceShutdownLock;

  /// Ayarın açıklaması
  ///
  /// In tr, this message translates to:
  /// **'Ekran kararmışken kapatmak ve hesap değiştirmek şifre ister'**
  String get balanceShutdownLockHint;

  /// Ayarı açan pencerenin başlığı
  ///
  /// In tr, this message translates to:
  /// **'Kapatmadan önce şifre sorulsun'**
  String get balanceShutdownOnTitle;

  /// Ayarı kapatan pencerenin başlığı
  ///
  /// In tr, this message translates to:
  /// **'Kapatmadan önce şifre sorulmasın'**
  String get balanceShutdownOffTitle;

  /// Ebeveyn parolası varken pencerenin yazısı
  ///
  /// In tr, this message translates to:
  /// **'Ekranda ebeveyn parolanız sorulacak. Doğru parola yalnız bilgisayarı kapatır, süre eklemez.'**
  String get balanceShutdownOnParent;

  /// Ebeveyn parolası yokken pencerenin yazısı
  ///
  /// In tr, this message translates to:
  /// **'Ekranda bu hesabın Windows şifresi sorulacak. Doğru şifre yalnız bilgisayarı kapatır, süre eklemez.'**
  String get balanceShutdownOnWindows;

  /// Ayarı açan düğme
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get balanceShutdownTurnOn;

  /// Ayarı kapatan düğme
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get balanceShutdownTurnOff;

  /// No description provided for @balanceParentRemoteOff.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayardan sıfırlamaya izin ver'**
  String get balanceParentRemoteOff;

  /// No description provided for @balanceParentSetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolası koy'**
  String get balanceParentSetTitle;

  /// No description provided for @balanceParentChangeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolasını değiştir'**
  String get balanceParentChangeTitle;

  /// No description provided for @balanceParentCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Şu anki ebeveyn parolası'**
  String get balanceParentCurrent;

  /// No description provided for @balanceParentNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ebeveyn parolası'**
  String get balanceParentNew;

  /// No description provided for @balanceParentRepeat.
  ///
  /// In tr, this message translates to:
  /// **'Yeni parola, yeniden'**
  String get balanceParentRepeat;

  /// No description provided for @balanceParentShort.
  ///
  /// In tr, this message translates to:
  /// **'En az 4 karakter yazın'**
  String get balanceParentShort;

  /// No description provided for @balanceParentDiffer.
  ///
  /// In tr, this message translates to:
  /// **'İki parola aynı değil'**
  String get balanceParentDiffer;

  /// No description provided for @balanceParentForgot.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı unuttum'**
  String get balanceParentForgot;

  /// No description provided for @balanceParentForgotBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir Windows yönetici hesabıyla sıfırlanır. Eşleşmiş telefonlara haber verilir.'**
  String get balanceParentForgotBody;

  /// No description provided for @balanceParentForgotRemote.
  ///
  /// In tr, this message translates to:
  /// **'Unuttuysanız eşleşmiş telefondan sıfırlayın.'**
  String get balanceParentForgotRemote;

  /// No description provided for @balanceParentProof.
  ///
  /// In tr, this message translates to:
  /// **'Bir Windows yönetici hesabının adını ve parolasını girin. Parola saklanmaz.'**
  String get balanceParentProof;

  /// No description provided for @balanceSharedAdminWarning.
  ///
  /// In tr, this message translates to:
  /// **'Denetlediğiniz kişi bu hesapta sayacı durdurabilir. Ona ayrı bir standart hesap açın.'**
  String get balanceSharedAdminWarning;

  /// No description provided for @balanceChildOnly.
  ///
  /// In tr, this message translates to:
  /// **'Benim sürem sayılmasın'**
  String get balanceChildOnly;

  /// No description provided for @balanceChildOnlyHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre yalnız \"Birine ver\"e dokununca işler. Dokunmayı unutursanız sınır uygulanmaz.'**
  String get balanceChildOnlyHint;

  /// No description provided for @balanceDaysSame.
  ///
  /// In tr, this message translates to:
  /// **'Her gün aynı'**
  String get balanceDaysSame;

  /// No description provided for @balanceDaysWeek.
  ///
  /// In tr, this message translates to:
  /// **'Hafta içi ve hafta sonu'**
  String get balanceDaysWeek;

  /// No description provided for @balanceDaysEach.
  ///
  /// In tr, this message translates to:
  /// **'Her güne ayrı'**
  String get balanceDaysEach;

  /// No description provided for @balanceDaysSchool.
  ///
  /// In tr, this message translates to:
  /// **'Hafta içi'**
  String get balanceDaysSchool;

  /// No description provided for @balanceDaysWeekend.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu'**
  String get balanceDaysWeekend;

  /// No description provided for @balanceDayFree.
  ///
  /// In tr, this message translates to:
  /// **'Sınır yok'**
  String get balanceDayFree;

  /// No description provided for @balanceDaysNone.
  ///
  /// In tr, this message translates to:
  /// **'En az bir güne süre verin'**
  String get balanceDaysNone;

  /// No description provided for @balanceSchoolNightHint.
  ///
  /// In tr, this message translates to:
  /// **'Okul akşamı 20:30\'da, cuma ve cumartesi 22:00\'de biter'**
  String get balanceSchoolNightHint;

  /// No description provided for @balanceHolidays.
  ///
  /// In tr, this message translates to:
  /// **'Tatiller'**
  String get balanceHolidays;

  /// No description provided for @balanceHolidayAdd.
  ///
  /// In tr, this message translates to:
  /// **'Tatil ekle'**
  String get balanceHolidayAdd;

  /// No description provided for @balanceHolidayPick.
  ///
  /// In tr, this message translates to:
  /// **'Tatilin ilk ve son günü'**
  String get balanceHolidayPick;

  /// No description provided for @balanceHolidayHint.
  ///
  /// In tr, this message translates to:
  /// **'Tatilde cumartesinin süresi ve saatleri geçer. Bütün hesaplara uygulanır.'**
  String get balanceHolidayHint;

  /// No description provided for @balanceHolidayLong.
  ///
  /// In tr, this message translates to:
  /// **'Bir tatil en çok {days} gün olabilir'**
  String balanceHolidayLong(int days);

  /// No description provided for @balanceHolidayOverlap.
  ///
  /// In tr, this message translates to:
  /// **'Bu günler başka bir tatille çakışıyor'**
  String get balanceHolidayOverlap;

  /// No description provided for @balanceKidsHint.
  ///
  /// In tr, this message translates to:
  /// **'Her kişinin süresi ve sınırları ayrıdır'**
  String get balanceKidsHint;

  /// No description provided for @balanceKidAdd.
  ///
  /// In tr, this message translates to:
  /// **'Kişi ekle'**
  String get balanceKidAdd;

  /// No description provided for @balanceKidEdit.
  ///
  /// In tr, this message translates to:
  /// **'Adı ve yaşı'**
  String get balanceKidEdit;

  /// No description provided for @balanceKidName.
  ///
  /// In tr, this message translates to:
  /// **'Adı'**
  String get balanceKidName;

  /// No description provided for @balanceKidAge.
  ///
  /// In tr, this message translates to:
  /// **'Yaş aralığı, isteğe bağlı'**
  String get balanceKidAge;

  /// No description provided for @balanceKidNoAge.
  ///
  /// In tr, this message translates to:
  /// **'Yaş aralığı seçilmedi'**
  String get balanceKidNoAge;

  /// No description provided for @balanceKidAgeValue.
  ///
  /// In tr, this message translates to:
  /// **'{age} yaş'**
  String balanceKidAgeValue(String age);

  /// No description provided for @balanceKidOf.
  ///
  /// In tr, this message translates to:
  /// **'{account} hesabını kim kullanıyor?'**
  String balanceKidOf(String account);

  /// No description provided for @balanceKidNone.
  ///
  /// In tr, this message translates to:
  /// **'Kimse'**
  String get balanceKidNone;

  /// No description provided for @balanceKidUser.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı kullanan kişi'**
  String get balanceKidUser;

  /// No description provided for @balanceKidUserHint.
  ///
  /// In tr, this message translates to:
  /// **'{name}. Onun süresi işler ve onun sınırları uygulanır'**
  String balanceKidUserHint(String name);

  /// No description provided for @balanceKidUserNone.
  ///
  /// In tr, this message translates to:
  /// **'Seçilmedi. Hesabın kendi sınırları uygulanır'**
  String get balanceKidUserNone;

  /// No description provided for @balanceKidLimitNote.
  ///
  /// In tr, this message translates to:
  /// **'Sınır, bu kişinin seçildiği hesapta uygulanır.'**
  String get balanceKidLimitNote;

  /// No description provided for @balanceKidRemoveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kişiyi sil'**
  String get balanceKidRemoveTitle;

  /// No description provided for @balanceKidRemove.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get balanceKidRemove;

  /// No description provided for @balanceKidRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} silinsin mi?'**
  String balanceKidRemoveConfirm(String name);

  /// No description provided for @balanceKidRemoveBody.
  ///
  /// In tr, this message translates to:
  /// **'Sınırları ve kullanım kaydı da silinir, geri alamazsınız. Kendi Windows hesabında sınır kalmaz.'**
  String get balanceKidRemoveBody;

  /// No description provided for @balancePreset.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen ayarlar'**
  String get balancePreset;

  /// No description provided for @balancePresetHint.
  ///
  /// In tr, this message translates to:
  /// **'Yaşına göre süre ve saat'**
  String get balancePresetHint;

  /// No description provided for @balancePresetShow.
  ///
  /// In tr, this message translates to:
  /// **'Göster'**
  String get balancePresetShow;

  /// No description provided for @balancePresetApply.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get balancePresetApply;

  /// No description provided for @balancePresetTitle.
  ///
  /// In tr, this message translates to:
  /// **'{age} yaş için öneri'**
  String balancePresetTitle(String age);

  /// No description provided for @balancePresetSchool.
  ///
  /// In tr, this message translates to:
  /// **'Hafta içi günde {time}'**
  String balancePresetSchool(String time);

  /// No description provided for @balancePresetFree.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu günde {time}'**
  String balancePresetFree(String time);

  /// No description provided for @balancePresetNote.
  ///
  /// In tr, this message translates to:
  /// **'Şimdiki günlük süre ve kullanım saatleri bunlarla değişir. Sonra istediğiniz gibi düzenleyebilirsiniz.'**
  String get balancePresetNote;

  /// No description provided for @childTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sürem ve kurallarım'**
  String get childTitle;

  /// No description provided for @childNobody.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayarda oturum açık değil'**
  String get childNobody;

  /// No description provided for @childNoLimit.
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı yok'**
  String get childNoLimit;

  /// No description provided for @childUsed.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {time} kullanıldı'**
  String childUsed(String time);

  /// No description provided for @childRules.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar'**
  String get childRules;

  /// No description provided for @childComputer.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayarın süresi'**
  String get childComputer;

  /// No description provided for @childToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün kullanılanlar'**
  String get childToday;

  /// No description provided for @childThen.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca: {what}'**
  String childThen(String what);

  /// No description provided for @childThenWarn.
  ///
  /// In tr, this message translates to:
  /// **'yalnız uyarı çıkar'**
  String get childThenWarn;

  /// No description provided for @childThenLock.
  ///
  /// In tr, this message translates to:
  /// **'ekran kilitlenir'**
  String get childThenLock;

  /// No description provided for @childThenDim.
  ///
  /// In tr, this message translates to:
  /// **'ekran kararır'**
  String get childThenDim;

  /// No description provided for @childThenSleep.
  ///
  /// In tr, this message translates to:
  /// **'bilgisayar uyur'**
  String get childThenSleep;

  /// No description provided for @childWhyHours.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi kullanım saati değil. Ekran kararabilir ya da kilitlenebilir.'**
  String get childWhyHours;

  /// No description provided for @childWhyLimit.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü süre bitti, yarın yeniden başlar. Ekran kararabilir ya da kilitlenebilir.'**
  String get childWhyLimit;

  /// No description provided for @childWhyApp.
  ///
  /// In tr, this message translates to:
  /// **'{app} için bugünkü süre bitti. Başka uygulamaları kullanabilirsin.'**
  String childWhyApp(String app);

  /// No description provided for @childSeen.
  ///
  /// In tr, this message translates to:
  /// **'Ne görülüyor?'**
  String get childSeen;

  /// No description provided for @childSeenApps.
  ///
  /// In tr, this message translates to:
  /// **'Hangi uygulama ne kadar açık kaldı'**
  String get childSeenApps;

  /// No description provided for @childSeenAppsHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamanın adı ve süresi bu bilgisayarda 90 gün kalır. Ebeveynin telefonundan görebilir, internete gönderilmez.'**
  String get childSeenAppsHint;

  /// No description provided for @childSeenLog.
  ///
  /// In tr, this message translates to:
  /// **'Süre ve kural değişiklikleri'**
  String get childSeenLog;

  /// No description provided for @childSeenLogHint.
  ///
  /// In tr, this message translates to:
  /// **'Sürenin dolması, ek süre isteği ve değişen kurallar 180 gün tutulur'**
  String get childSeenLogHint;

  /// No description provided for @childSeenPhone.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmiş telefonun yapabildikleri'**
  String get childSeenPhone;

  /// No description provided for @childSeenPhoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Ekranı görüp kaydedebilir, pencereleri ve dosyaları açabilir. Kaydederken üstte hep bir yazı çıkar, izlerken ebeveynin yazıyı gizleyebilir.'**
  String get childSeenPhoneHint;

  /// No description provided for @childUnseen.
  ///
  /// In tr, this message translates to:
  /// **'Dijital dengenin kaydetmedikleri'**
  String get childUnseen;

  /// No description provided for @childUnseenHint.
  ///
  /// In tr, this message translates to:
  /// **'Mesajların, yazdıkların, pencere başlıkları ve girdiğin sayfalar'**
  String get childUnseenHint;

  /// No description provided for @balancePrivate.
  ///
  /// In tr, this message translates to:
  /// **'Öteki hesaplar'**
  String get balancePrivate;

  /// No description provided for @balancePrivateHint.
  ///
  /// In tr, this message translates to:
  /// **'Kullanımları ve kuralları yalnız Yönetici Modu açıkken görünür'**
  String get balancePrivateHint;

  /// No description provided for @balancePrivateShow.
  ///
  /// In tr, this message translates to:
  /// **'Göster'**
  String get balancePrivateShow;

  /// No description provided for @protectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Koruma'**
  String get protectTitle;

  /// No description provided for @protectCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} açık kapı var'**
  String protectCount(int count);

  /// No description provided for @protectHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu adımları siz yapın. Hiçbir sınır yüzde yüz aşılmaz değildir.'**
  String get protectHint;

  /// No description provided for @protectDoors.
  ///
  /// In tr, this message translates to:
  /// **'Açık kapılar'**
  String get protectDoors;

  /// No description provided for @protectNoDoors.
  ///
  /// In tr, this message translates to:
  /// **'Bilinen açık kapı yok'**
  String get protectNoDoors;

  /// No description provided for @protectNoDoorsHint.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplar ve Windows izin ayarı denetlendi'**
  String get protectNoDoorsHint;

  /// No description provided for @protectDoorAdmin.
  ///
  /// In tr, this message translates to:
  /// **'{account} hesabı Windows yöneticisi'**
  String protectDoorAdmin(String account);

  /// No description provided for @protectDoorAdminHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabı kullanan kişi hizmeti durdurabilir. Hesabı standart yapın'**
  String get protectDoorAdminHint;

  /// No description provided for @protectDoorUac.
  ///
  /// In tr, this message translates to:
  /// **'Windows izni şifre sormuyor'**
  String get protectDoorUac;

  /// No description provided for @protectDoorUacHint.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici sorusuna \"Evet\" demek yetiyor. Aşağıdaki adımla parola sordurun.'**
  String get protectDoorUacHint;

  /// No description provided for @protectDoorUnlimited.
  ///
  /// In tr, this message translates to:
  /// **'{account} hesabında sınır yok'**
  String protectDoorUnlimited(String account);

  /// No description provided for @protectDoorUnlimitedHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesapta sınır yok. Sınır koyun ya da parolasını kimseyle paylaşmayın.'**
  String get protectDoorUnlimitedHint;

  /// Koruma sayfasında başlık
  ///
  /// In tr, this message translates to:
  /// **'Ekran kararmışken kapatma'**
  String get protectShutdown;

  /// Kapatma şifresi açık
  ///
  /// In tr, this message translates to:
  /// **'Kapatmak şifre istiyor'**
  String get protectShutdownOn;

  /// Kapatma şifresi açıkken açıklama
  ///
  /// In tr, this message translates to:
  /// **'Başlat menüsündeki ve Ctrl+Alt+Del ekranındaki kapatma seçenekleri de kalkar. Süre gelince geri döner.'**
  String get protectShutdownOnHint;

  /// Kapatma şifresi kapalı
  ///
  /// In tr, this message translates to:
  /// **'Kapatmak şifre istemiyor'**
  String get protectShutdownOff;

  /// Kapatma şifresi kapalıyken açıklama
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn parolası sayfasından açabilirsiniz'**
  String get protectShutdownOffHint;

  /// Kalan yolların başlığı
  ///
  /// In tr, this message translates to:
  /// **'Engellenemeyenler'**
  String get protectShutdownLeft;

  /// Kalan yollar
  ///
  /// In tr, this message translates to:
  /// **'Güç düğmesine basılı tutmak ve fişi çekmek bilgisayarı yine kapatır. Windows yöneticisi olan biri de engeli kaldırabilir.'**
  String get protectShutdownLeftHint;

  /// No description provided for @protectSteps.
  ///
  /// In tr, this message translates to:
  /// **'Daha sağlam yapmak için'**
  String get protectSteps;

  /// No description provided for @protectAccount.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğa ayrı standart hesap açın'**
  String get protectAccount;

  /// No description provided for @protectAccountSteps.
  ///
  /// In tr, this message translates to:
  /// **'1. Windows Ayarlar → Hesaplar → Diğer kullanıcılar → Hesap ekle\'yi açın.\n2. Hesap türü \"Standart kullanıcı\" kalsın.\n3. Kendi parolanızı çocukla paylaşmayın.\n4. Bu sayfaya dönüp yeni hesaba sınır koyun.'**
  String get protectAccountSteps;

  /// No description provided for @protectUac.
  ///
  /// In tr, this message translates to:
  /// **'Windows izni şifre sorsun'**
  String get protectUac;

  /// No description provided for @protectUacSteps.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınızın parolası yoksa önce parola koyun.\n1. Başlat\'a \"cmd\" yazın, \"Yönetici olarak çalıştır\"ı seçin.\n2. Şu satırı yapıştırın:\nreg add HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 1 /f\nGeri almak için sondaki 1 yerine 5 yazın.'**
  String get protectUacSteps;

  /// No description provided for @protectPhone.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun telefonunu eşleştirmeyin'**
  String get protectPhone;

  /// No description provided for @protectPhoneSteps.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmiş telefon bu bilgisayarı yönetebilir. Çocuğun telefonu eşleşmişse Ayarlar → Cihazlar\'dan kaldırın, kendi telefonunuza ekran kilidi koyun.'**
  String get protectPhoneSteps;

  /// No description provided for @protectSafe.
  ///
  /// In tr, this message translates to:
  /// **'Güvenli Mod ve başka sistemle açma'**
  String get protectSafe;

  /// No description provided for @protectSafeSteps.
  ///
  /// In tr, this message translates to:
  /// **'Güvenli Mod\'da ya da USB\'den açılan bir sistemde sınır çalışmayabilir, haber de gelmez.\n1. Windows Ayarlar → Gizlilik ve güvenlik → Cihaz şifrelemesi\'ni açın, kurtarma anahtarını saklayın.\n2. BIOS\'a parola koyun. Bu parolayı unutmayın, sıfırlaması zordur.'**
  String get protectSafeSteps;

  /// No description provided for @protectAlerts.
  ///
  /// In tr, this message translates to:
  /// **'Sınır 3 dakikadan uzun çalışmazsa ya da yeni bir Windows hesabı açılırsa telefonunuza bildirim gelir.'**
  String get protectAlerts;

  /// No description provided for @quickTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefondan hızlı işlemler'**
  String get quickTitle;

  /// No description provided for @quickFinger.
  ///
  /// In tr, this message translates to:
  /// **'Parmak iziyle onayla'**
  String get quickFinger;

  /// No description provided for @quickFingerHint.
  ///
  /// In tr, this message translates to:
  /// **'Parola yerine bu telefonun parmak izi ya da ekran kilidi sorulur. Çocuğunuzun parmak izi bu telefonda kayıtlıysa açmayın.'**
  String get quickFingerHint;

  /// No description provided for @quickPauseShort.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi kilitle'**
  String get quickPauseShort;

  /// No description provided for @quickPauseHint.
  ///
  /// In tr, this message translates to:
  /// **'Ekran hemen kararır, süre işlemez. Siz devam ettirince ya da gece yarısı biter.'**
  String get quickPauseHint;

  /// No description provided for @quickPaused.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get quickPaused;

  /// No description provided for @quickPausedHint.
  ///
  /// In tr, this message translates to:
  /// **'Ekran kararık, süre işlemiyor'**
  String get quickPausedHint;

  /// No description provided for @quickResume.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get quickResume;

  /// No description provided for @quickGiveShort.
  ///
  /// In tr, this message translates to:
  /// **'Süre ver'**
  String get quickGiveShort;

  /// No description provided for @quickPauseTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}: şimdi kilitle'**
  String quickPauseTitle(String name);

  /// No description provided for @quickResumeTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}: devam et'**
  String quickResumeTitle(String name);

  /// No description provided for @quickGiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}: süre ver'**
  String quickGiveTitle(String name);

  /// No description provided for @quickConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get quickConfirm;

  /// No description provided for @quickUsePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre kullan'**
  String get quickUsePassword;

  /// No description provided for @balanceNowPaused.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli, süre sayılmıyor'**
  String get balanceNowPaused;

  /// No description provided for @gateHint.
  ///
  /// In tr, this message translates to:
  /// **'{name} hesabında kapalı bir uygulama açılınca ekran kararır. Web siteleri bundan etkilenmez.'**
  String gateHint(String name);

  /// No description provided for @gateAllowOnly.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız izin verdiklerim açılır'**
  String get gateAllowOnly;

  /// No description provided for @gateAllowOnlyHint.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız listedeki uygulamalar açılır. Masaüstü, Dosya Gezgini ve Ayarlar hep açıktır.'**
  String get gateAllowOnlyHint;

  /// No description provided for @gateAllowed.
  ///
  /// In tr, this message translates to:
  /// **'İzinli'**
  String get gateAllowed;

  /// No description provided for @gateBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Engelli'**
  String get gateBlocked;

  /// No description provided for @gateAddAllowed.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamaya izin ver'**
  String get gateAddAllowed;

  /// No description provided for @gateAddAllowedHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı yine geçerlidir'**
  String get gateAddAllowedHint;

  /// No description provided for @gateAddBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama engelle'**
  String get gateAddBlocked;

  /// No description provided for @gateAddBlockedHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre kalsa da açılmaz'**
  String get gateAddBlockedHint;

  /// No description provided for @gateToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün kullanılan, listede olmayanlar'**
  String get gateToday;

  /// No description provided for @gateAllow.
  ///
  /// In tr, this message translates to:
  /// **'İzin ver'**
  String get gateAllow;

  /// No description provided for @gateBlock.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get gateBlock;

  /// No description provided for @balanceNowBlocked.
  ///
  /// In tr, this message translates to:
  /// **'{app} bu hesapta kapalı'**
  String balanceNowBlocked(String app);

  /// No description provided for @childGateAllow.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız bu uygulamalar açılır'**
  String get childGateAllow;

  /// No description provided for @childGateNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz izin verilen uygulama yok'**
  String get childGateNone;

  /// No description provided for @childGateBlock.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı uygulamalar'**
  String get childGateBlock;

  /// No description provided for @gateOpen.
  ///
  /// In tr, this message translates to:
  /// **'Bütün uygulamalar açılır'**
  String get gateOpen;

  /// No description provided for @gateOpenHint.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız engelledikleriniz kapalıdır'**
  String get gateOpenHint;

  /// No description provided for @gateNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni uygulama izin ister'**
  String get gateNew;

  /// No description provided for @gateNewHint.
  ///
  /// In tr, this message translates to:
  /// **'Yüklü uygulamalar açılır, yenileri için izin istenir. İstek telefonunuza gelir.'**
  String get gateNewHint;

  /// No description provided for @gateSuggested.
  ///
  /// In tr, this message translates to:
  /// **'Bu yaş için önerilir'**
  String get gateSuggested;

  /// No description provided for @gateNewAsks.
  ///
  /// In tr, this message translates to:
  /// **'Yeni uygulama izin ister'**
  String get gateNewAsks;

  /// No description provided for @gateAsking.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {app} için izin istiyor'**
  String gateAsking(String name, String app);

  /// No description provided for @gateAskingHint.
  ///
  /// In tr, this message translates to:
  /// **'İzin vermezseniz engellilere girer'**
  String get gateAskingHint;

  /// No description provided for @gateDeny.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get gateDeny;

  /// No description provided for @childGateNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir uygulama ebeveynin izin verince açılır'**
  String get childGateNew;

  /// No description provided for @childGateAsked.
  ///
  /// In tr, this message translates to:
  /// **'İzin istendi, yanıt bekleniyor'**
  String get childGateAsked;

  /// No description provided for @categoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama kategorileri'**
  String get categoryTitle;

  /// No description provided for @categoryHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu süreyi kategorideki uygulamalar birlikte kullanır. Yanlış kategorideki uygulamaya dokunup düzeltebilirsiniz.'**
  String get categoryHint;

  /// No description provided for @categoryGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get categoryGame;

  /// No description provided for @categoryVideo.
  ///
  /// In tr, this message translates to:
  /// **'Video'**
  String get categoryVideo;

  /// No description provided for @categoryChat.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet'**
  String get categoryChat;

  /// No description provided for @categoryStudy.
  ///
  /// In tr, this message translates to:
  /// **'Ders'**
  String get categoryStudy;

  /// No description provided for @categoryNone.
  ///
  /// In tr, this message translates to:
  /// **'Kategorisiz'**
  String get categoryNone;

  /// No description provided for @categoryAuto.
  ///
  /// In tr, this message translates to:
  /// **'Kendiliğinden seçilsin'**
  String get categoryAuto;

  /// No description provided for @categoryManual.
  ///
  /// In tr, this message translates to:
  /// **'Elle seçildi'**
  String get categoryManual;

  /// No description provided for @categoryAdd.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir uygulama'**
  String get categoryAdd;

  /// No description provided for @categoryLimit.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriye sınır koy'**
  String get categoryLimit;

  /// No description provided for @categoryLimitHint.
  ///
  /// In tr, this message translates to:
  /// **'Örneğin bütün oyunlara ortak süre'**
  String get categoryLimitHint;

  /// No description provided for @categoryShared.
  ///
  /// In tr, this message translates to:
  /// **'Ortak süre'**
  String get categoryShared;

  /// No description provided for @homeworkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ödev saati'**
  String get homeworkTitle;

  /// No description provided for @homeworkHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğiniz saatlerde yalnız ders uygulamaları açılır'**
  String get homeworkHint;

  /// No description provided for @homeworkNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu saatlerde yalnız Ders kategorisindeki uygulamalar açılır. Tarayıcı da gerekiyorsa kategorisini Ders yapın.'**
  String get homeworkNote;

  /// No description provided for @homeworkOn.
  ///
  /// In tr, this message translates to:
  /// **'Şu an ödev saati, bitiş {when}'**
  String homeworkOn(String when);

  /// No description provided for @childHomework.
  ///
  /// In tr, this message translates to:
  /// **'Bu saatlerde yalnız ders uygulamaları açılır'**
  String get childHomework;

  /// No description provided for @balanceNowHomework.
  ///
  /// In tr, this message translates to:
  /// **'Ödev saati: {app} kapalı'**
  String balanceNowHomework(String app);

  /// No description provided for @weekNav.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık özet'**
  String get weekNav;

  /// No description provided for @weekTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}: haftalık özet'**
  String weekTitle(String name);

  /// No description provided for @weekOlder.
  ///
  /// In tr, this message translates to:
  /// **'Önceki hafta'**
  String get weekOlder;

  /// No description provided for @weekNewer.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hafta'**
  String get weekNewer;

  /// No description provided for @weekTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get weekTotal;

  /// No description provided for @weekAverage.
  ///
  /// In tr, this message translates to:
  /// **'Günde ortalama'**
  String get weekAverage;

  /// No description provided for @weekPrevious.
  ///
  /// In tr, this message translates to:
  /// **'Önceki yedi gün'**
  String get weekPrevious;

  /// No description provided for @weekExtra.
  ///
  /// In tr, this message translates to:
  /// **'Verilen ek süre'**
  String get weekExtra;

  /// No description provided for @weekOff.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt eksik: hizmet {time} kapalıydı'**
  String weekOff(String time);

  /// No description provided for @weekOffHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu sırada Dijital denge çalışmadı, kullanım kaydedilmedi'**
  String get weekOffHint;

  /// No description provided for @weekDays.
  ///
  /// In tr, this message translates to:
  /// **'Günler'**
  String get weekDays;

  /// No description provided for @weekDayExtra.
  ///
  /// In tr, this message translates to:
  /// **'{time} ek süre'**
  String weekDayExtra(String time);

  /// No description provided for @weekDayOff.
  ///
  /// In tr, this message translates to:
  /// **'{time} kayıt yok'**
  String weekDayOff(String time);

  /// No description provided for @weekCategories.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get weekCategories;

  /// No description provided for @weekApps.
  ///
  /// In tr, this message translates to:
  /// **'En çok kullanılanlar'**
  String get weekApps;

  /// No description provided for @breaksTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mola ve göz dinlendirme'**
  String get breaksTitle;

  /// No description provided for @breaksSet.
  ///
  /// In tr, this message translates to:
  /// **'Ayarla'**
  String get breaksSet;

  /// No description provided for @breaksDialog.
  ///
  /// In tr, this message translates to:
  /// **'{name}: mola'**
  String breaksDialog(String name);

  /// No description provided for @breaksEyes.
  ///
  /// In tr, this message translates to:
  /// **'Göz dinlendirme hatırlatması'**
  String get breaksEyes;

  /// No description provided for @breaksEyesHint.
  ///
  /// In tr, this message translates to:
  /// **'20 dakikada bir, 20 saniye uzağa bakmayı hatırlatır'**
  String get breaksEyesHint;

  /// No description provided for @breaksEvery.
  ///
  /// In tr, this message translates to:
  /// **'Kaç dakikada bir mola?'**
  String get breaksEvery;

  /// No description provided for @breaksNone.
  ///
  /// In tr, this message translates to:
  /// **'Mola yok'**
  String get breaksNone;

  /// No description provided for @breaksMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String breaksMinutes(int count);

  /// No description provided for @breaksLength.
  ///
  /// In tr, this message translates to:
  /// **'Mola ne kadar sürsün?'**
  String get breaksLength;

  /// No description provided for @breaksForce.
  ///
  /// In tr, this message translates to:
  /// **'Zorunlu mola'**
  String get breaksForce;

  /// No description provided for @breaksForceHint.
  ///
  /// In tr, this message translates to:
  /// **'Mola boyunca ekran kararır, bir dakika önce haber verilir'**
  String get breaksForceHint;

  /// No description provided for @breaksForced.
  ///
  /// In tr, this message translates to:
  /// **'{every} dakikada bir {length} dk zorunlu mola'**
  String breaksForced(int every, int length);

  /// No description provided for @breaksReminder.
  ///
  /// In tr, this message translates to:
  /// **'{every} dakikada bir {length} dk mola hatırlatması'**
  String breaksReminder(int every, int length);

  /// No description provided for @breaksEyesOn.
  ///
  /// In tr, this message translates to:
  /// **'göz dinlendirme'**
  String get breaksEyesOn;

  /// No description provided for @balanceNowRest.
  ///
  /// In tr, this message translates to:
  /// **'Mola sürüyor'**
  String get balanceNowRest;

  /// No description provided for @taskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevler'**
  String get taskTitle;

  /// No description provided for @taskHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk \"Bitirdim\" der, siz onaylayınca bu süre o güne eklenir.'**
  String get taskHint;

  /// No description provided for @taskCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} görev'**
  String taskCount(int count);

  /// No description provided for @taskDaily.
  ///
  /// In tr, this message translates to:
  /// **'Her gün'**
  String get taskDaily;

  /// No description provided for @taskDailyHint.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıysa görev onaylanınca silinir'**
  String get taskDailyHint;

  /// No description provided for @taskBonus.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk kazandırır'**
  String taskBonus(int count);

  /// No description provided for @taskBonusFor.
  ///
  /// In tr, this message translates to:
  /// **'{app} için {count} dk kazandırır'**
  String taskBonusFor(String app, int count);

  /// No description provided for @taskWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Onay bekliyor'**
  String get taskWaiting;

  /// No description provided for @taskDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün onaylandı'**
  String get taskDone;

  /// No description provided for @taskDenied.
  ///
  /// In tr, this message translates to:
  /// **'Onaylanmadı'**
  String get taskDenied;

  /// No description provided for @taskAdd.
  ///
  /// In tr, this message translates to:
  /// **'Görev ekle'**
  String get taskAdd;

  /// No description provided for @taskAddShort.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get taskAddShort;

  /// No description provided for @taskEdit.
  ///
  /// In tr, this message translates to:
  /// **'Görevi değiştir'**
  String get taskEdit;

  /// No description provided for @taskName.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get taskName;

  /// No description provided for @taskMinutes.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar süre kazandırsın?'**
  String get taskMinutes;

  /// No description provided for @taskWhere.
  ///
  /// In tr, this message translates to:
  /// **'Süre nereye eklensin?'**
  String get taskWhere;

  /// No description provided for @taskNoLimit.
  ///
  /// In tr, this message translates to:
  /// **'Önce günlük süre koyun, kazanılan süre ona eklenir'**
  String get taskNoLimit;

  /// No description provided for @taskApproveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yapıldı'**
  String get taskApproveTitle;

  /// No description provided for @taskApprove.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get taskApprove;

  /// No description provided for @taskNotYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yapılmadı'**
  String get taskNotYet;

  /// No description provided for @taskRemove.
  ///
  /// In tr, this message translates to:
  /// **'Görevi sil'**
  String get taskRemove;

  /// No description provided for @taskRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} silinsin mi?'**
  String taskRemoveConfirm(String name);

  /// No description provided for @taskAsking.
  ///
  /// In tr, this message translates to:
  /// **'{account} görevini bitirdi: {name}'**
  String taskAsking(String account, String name);

  /// No description provided for @taskApproveGive.
  ///
  /// In tr, this message translates to:
  /// **'Onayla, {count} dk ver'**
  String taskApproveGive(int count);

  /// No description provided for @taskFinished.
  ///
  /// In tr, this message translates to:
  /// **'Bitirdim'**
  String get taskFinished;

  /// No description provided for @allBalanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bütün bilgisayarlarda bugün'**
  String get allBalanceTitle;

  /// No description provided for @allBalanceTotal.
  ///
  /// In tr, this message translates to:
  /// **'Bugün toplam'**
  String get allBalanceTotal;

  /// No description provided for @allBalanceOn.
  ///
  /// In tr, this message translates to:
  /// **'{count} bilgisayarda'**
  String allBalanceOn(int count);

  /// No description provided for @allBalanceMissing.
  ///
  /// In tr, this message translates to:
  /// **'Bazı bilgisayarlardan bilgi alınamadı, toplam eksik olabilir.'**
  String get allBalanceMissing;

  /// No description provided for @allBalanceSeparate.
  ///
  /// In tr, this message translates to:
  /// **'Her bilgisayarın süresi ayrıdır. Birinde süre dolunca ötekinde işlemeye devam eder.'**
  String get allBalanceSeparate;

  /// No description provided for @allBalanceNoReach.
  ///
  /// In tr, this message translates to:
  /// **'Ulaşılamadı'**
  String get allBalanceNoReach;

  /// No description provided for @allBalanceLoading.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanılıyor…'**
  String get allBalanceLoading;

  /// No description provided for @allBalanceNone.
  ///
  /// In tr, this message translates to:
  /// **'Sınırı olan hesap yok'**
  String get allBalanceNone;

  /// No description provided for @allBalanceNoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre koymak için dokunun'**
  String get allBalanceNoneHint;

  /// No description provided for @balanceSetupName.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge'**
  String get balanceSetupName;

  /// No description provided for @setupAbsent.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge bu bilgisayarda kurulu değil'**
  String get setupAbsent;

  /// No description provided for @setupAbsentHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı koyacağınız bilgisayara kurun.'**
  String get setupAbsentHint;

  /// No description provided for @setupWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Önceki sınırlar şu an çalışmıyor. Kurunca hepsi geri gelir.'**
  String get setupWaiting;

  /// No description provided for @setupStopped.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge çalışmıyor, sınırlar uygulanmıyor. Bilgisayarı yeniden başlatın.'**
  String get setupStopped;

  /// No description provided for @setupMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Sürümler uyuşmadığı için sınırlar uygulanmıyor. Dijital dengeyi ve uygulamayı güncelleyin.'**
  String get setupMismatch;

  /// No description provided for @setupInstallTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge kurulsun mu?'**
  String get setupInstallTitle;

  /// No description provided for @setupUpdateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge güncellensin mi?'**
  String get setupUpdateTitle;

  /// No description provided for @setupInstallBody.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version} indirilip kurulur. Windows onayınızı ister.'**
  String setupInstallBody(String version);

  /// No description provided for @setupInstallEffect.
  ///
  /// In tr, this message translates to:
  /// **'Önceden koyduğunuz sınırlar varsa yeniden çalışır.'**
  String get setupInstallEffect;

  /// No description provided for @setupUpdateKeeps.
  ///
  /// In tr, this message translates to:
  /// **'Sınırlar ve süreler kalır.'**
  String get setupUpdateKeeps;

  /// No description provided for @setupInstall.
  ///
  /// In tr, this message translates to:
  /// **'Kur'**
  String get setupInstall;

  /// No description provided for @setupUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get setupUpdate;

  /// No description provided for @setupInstalling.
  ///
  /// In tr, this message translates to:
  /// **'Kuruluyor…'**
  String get setupInstalling;

  /// No description provided for @setupDownloading.
  ///
  /// In tr, this message translates to:
  /// **'İndiriliyor: %{percent}'**
  String setupDownloading(int percent);

  /// No description provided for @setupNewVersion.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sürüm var: {version}'**
  String setupNewVersion(String version);

  /// No description provided for @setupOldVersion.
  ///
  /// In tr, this message translates to:
  /// **'Kurulu sürüm {version}. Güncellerken sınırlar kalır.'**
  String setupOldVersion(String version);

  /// No description provided for @setupRemove.
  ///
  /// In tr, this message translates to:
  /// **'Dijital dengeyi bu bilgisayardan kaldır'**
  String get setupRemove;

  /// No description provided for @setupRemoveHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama kurulu kalır'**
  String get setupRemoveHint;

  /// No description provided for @setupRemoveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge kaldırılsın mı?'**
  String get setupRemoveTitle;

  /// No description provided for @setupRemoveBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgisayardaki sınırlar, profiller ve kullanım süreleri silinir, geri alamazsınız. Ebeveyn parolası kalır.'**
  String get setupRemoveBody;

  /// No description provided for @setupRemoveYes.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get setupRemoveYes;

  /// No description provided for @setupRemoveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dijital denge kaldırılamadı'**
  String get setupRemoveFailed;

  /// No description provided for @setupCancelled.
  ///
  /// In tr, this message translates to:
  /// **'Onay verilmedi, bir şey değişmedi.'**
  String get setupCancelled;

  /// No description provided for @setupOffline.
  ///
  /// In tr, this message translates to:
  /// **'İndirilemedi. İnternet bağlantınıza bakın.'**
  String get setupOffline;

  /// No description provided for @setupMissing.
  ///
  /// In tr, this message translates to:
  /// **'Bu sürüm indirme sayfasında bulunamadı.'**
  String get setupMissing;

  /// No description provided for @setupUntrusted.
  ///
  /// In tr, this message translates to:
  /// **'İndirilen dosya güvenlik kontrolünden geçmedi, kurulmadı.'**
  String get setupUntrusted;

  /// No description provided for @setupBusy.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir kurulum sürüyor.'**
  String get setupBusy;

  /// No description provided for @setupFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kurulamadı.'**
  String get setupFailed;

  /// No description provided for @phoneChildTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modu'**
  String get phoneChildTitle;

  /// No description provided for @phoneChildHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu çocuğa verirken yalnız seçtiğiniz uygulamalar açılır'**
  String get phoneChildHint;

  /// No description provided for @phoneChildIntro.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız seçtiğiniz uygulamalar ve telefon kullanılabilir, acil arama hep açıktır. Çıkmak için parola gerekir.'**
  String get phoneChildIntro;

  /// No description provided for @phoneChildNeedAccess.
  ///
  /// In tr, this message translates to:
  /// **'Erişilebilirlik izni gerekiyor'**
  String get phoneChildNeedAccess;

  /// No description provided for @phoneChildAccessWhy.
  ///
  /// In tr, this message translates to:
  /// **'Öndeki uygulamanın adını görüp izinli olmayanı kapatmak için'**
  String get phoneChildAccessWhy;

  /// No description provided for @phoneChildNeedPassword.
  ///
  /// In tr, this message translates to:
  /// **'Önce çocuk modu parolası belirleyin'**
  String get phoneChildNeedPassword;

  /// No description provided for @phoneChildNeedApps.
  ///
  /// In tr, this message translates to:
  /// **'En az bir uygulama seçin'**
  String get phoneChildNeedApps;

  /// No description provided for @phoneChildApps.
  ///
  /// In tr, this message translates to:
  /// **'İzinli uygulamalar'**
  String get phoneChildApps;

  /// No description provided for @phoneChildAppsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Seçilmedi} other{{count} uygulama}}'**
  String phoneChildAppsCount(int count);

  /// No description provided for @phoneChildTime.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get phoneChildTime;

  /// No description provided for @phoneChildTimeHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre bitince uygulamalar kapanır'**
  String get phoneChildTimeHint;

  /// No description provided for @phoneChildNoLimit.
  ///
  /// In tr, this message translates to:
  /// **'Sınırsız'**
  String get phoneChildNoLimit;

  /// No description provided for @phoneChildPassword.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modu parolası'**
  String get phoneChildPassword;

  /// No description provided for @phoneChildPasswordSet.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirmek için dokunun'**
  String get phoneChildPasswordSet;

  /// No description provided for @phoneChildPasswordNone.
  ///
  /// In tr, this message translates to:
  /// **'Belirlenmedi'**
  String get phoneChildPasswordNone;

  /// No description provided for @phoneChildPasswordRule.
  ///
  /// In tr, this message translates to:
  /// **'4 ile 12 arası rakam girin. Telefonun ekran kilidinden farklı olsun.'**
  String get phoneChildPasswordRule;

  /// No description provided for @phoneChildPasswordAgain.
  ///
  /// In tr, this message translates to:
  /// **'Parola yeniden'**
  String get phoneChildPasswordAgain;

  /// No description provided for @phoneChildPasswordMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Parolalar aynı değil'**
  String get phoneChildPasswordMismatch;

  /// No description provided for @phoneChildFinger.
  ///
  /// In tr, this message translates to:
  /// **'Parmak iziyle de çıkılsın'**
  String get phoneChildFinger;

  /// No description provided for @phoneChildFingerHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefonda çocuğun parmak izi kayıtlıysa açmayın'**
  String get phoneChildFingerHint;

  /// No description provided for @phoneChildStart.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modunu başlat'**
  String get phoneChildStart;

  /// No description provided for @phoneChildLimits.
  ///
  /// In tr, this message translates to:
  /// **'Parolayı unutursanız telefonu güvenli modda açıp Uzaktan Kontrol\'ün erişilebilirlik iznini kapatın. Bunu bilen bir çocuk da çıkabilir.'**
  String get phoneChildLimits;

  /// No description provided for @phoneChildGrant.
  ///
  /// In tr, this message translates to:
  /// **'Ver'**
  String get phoneChildGrant;

  /// No description provided for @phoneChildSearch.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama veya pencere ara'**
  String get phoneChildSearch;

  /// No description provided for @phoneChildError.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu. Yeniden deneyin, düzelmezse uygulamayı yeniden başlatın.'**
  String get phoneChildError;

  /// No description provided for @personEveryone.
  ///
  /// In tr, this message translates to:
  /// **'Herkes'**
  String get personEveryone;

  /// No description provided for @personPick.
  ///
  /// In tr, this message translates to:
  /// **'Kimin süresi?'**
  String get personPick;

  /// No description provided for @personPickHint.
  ///
  /// In tr, this message translates to:
  /// **'{device} üzerindeki kişiler'**
  String personPickHint(String device);

  /// No description provided for @personSummary.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgisayarın özeti'**
  String get personSummary;

  /// No description provided for @personGone.
  ///
  /// In tr, this message translates to:
  /// **'Bu kişi artık yok'**
  String get personGone;

  /// No description provided for @personUsedBy.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabı {name} kullanıyor'**
  String personUsedBy(String name);

  /// No description provided for @personUsedByHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre ve kurallar onun sayfasında'**
  String get personUsedByHint;

  /// No description provided for @personPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici Modu kapalı'**
  String get personPrivate;

  /// No description provided for @tabSummary.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get tabSummary;

  /// No description provided for @tabTime.
  ///
  /// In tr, this message translates to:
  /// **'Süre ve saatler'**
  String get tabTime;

  /// No description provided for @tabTimeHint.
  ///
  /// In tr, this message translates to:
  /// **'Günlük sınır, saatler, molalar'**
  String get tabTimeHint;

  /// No description provided for @tabApps.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamalar'**
  String get tabApps;

  /// No description provided for @tabAppsHint.
  ///
  /// In tr, this message translates to:
  /// **'Sınırlar ve izinler'**
  String get tabAppsHint;

  /// No description provided for @tabTasksWaiting.
  ///
  /// In tr, this message translates to:
  /// **'{count} onay bekliyor'**
  String tabTasksWaiting(int count);

  /// No description provided for @tabProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get tabProfile;

  /// No description provided for @tabProfileHint.
  ///
  /// In tr, this message translates to:
  /// **'Windows hesabı, ortak hesap'**
  String get tabProfileHint;

  /// No description provided for @todayEveryone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün, herkes'**
  String get todayEveryone;

  /// No description provided for @todayLeft.
  ///
  /// In tr, this message translates to:
  /// **'Bugün kalan süre'**
  String get todayLeft;

  /// No description provided for @todayPlain.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get todayPlain;

  /// No description provided for @todayUsed.
  ///
  /// In tr, this message translates to:
  /// **'{used} kullanıldı'**
  String todayUsed(String used);

  /// No description provided for @todayUsedOf.
  ///
  /// In tr, this message translates to:
  /// **'{used} kullanıldı, günlük sınır {limit}'**
  String todayUsedOf(String used, String limit);

  /// No description provided for @last7.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 gün'**
  String get last7;

  /// No description provided for @last7Unit.
  ///
  /// In tr, this message translates to:
  /// **'Saat olarak'**
  String get last7Unit;

  /// No description provided for @last7Open.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık ayrıntılar'**
  String get last7Open;

  /// No description provided for @topToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün en çok kullanılanlar'**
  String get topToday;

  /// No description provided for @generalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Genel ayarlar'**
  String get generalTitle;

  /// No description provided for @generalOf.
  ///
  /// In tr, this message translates to:
  /// **'{device}: genel ayarlar'**
  String generalOf(String device);

  /// No description provided for @timeGroup.
  ///
  /// In tr, this message translates to:
  /// **'Günlük süre'**
  String get timeGroup;

  /// No description provided for @hoursGroup.
  ///
  /// In tr, this message translates to:
  /// **'Saatler ve molalar'**
  String get hoursGroup;

  /// No description provided for @perDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlere göre süre'**
  String get perDayTitle;

  /// No description provided for @appsLimited.
  ///
  /// In tr, this message translates to:
  /// **'Süresi sınırlı olanlar'**
  String get appsLimited;

  /// No description provided for @appsToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün kullanılanlar: sınır koymak için dokunun'**
  String get appsToday;

  /// No description provided for @appsExempt.
  ///
  /// In tr, this message translates to:
  /// **'Süreye sayılmayanlar'**
  String get appsExempt;

  /// No description provided for @appsGate.
  ///
  /// In tr, this message translates to:
  /// **'Hangi uygulamalar açılır?'**
  String get appsGate;

  /// No description provided for @earnedToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün kazanılan süre'**
  String get earnedToday;

  /// No description provided for @profilePerson.
  ///
  /// In tr, this message translates to:
  /// **'Kişi'**
  String get profilePerson;

  /// No description provided for @profileAccount.
  ///
  /// In tr, this message translates to:
  /// **'Windows hesabı'**
  String get profileAccount;

  /// No description provided for @linkedAccounts.
  ///
  /// In tr, this message translates to:
  /// **'Kendi Windows hesabı'**
  String get linkedAccounts;

  /// No description provided for @linkedNone.
  ///
  /// In tr, this message translates to:
  /// **'Seçilmedi'**
  String get linkedNone;

  /// No description provided for @linkedHint.
  ///
  /// In tr, this message translates to:
  /// **'Bağlarsanız o hesaptaki süresi de sayılır'**
  String get linkedHint;

  /// No description provided for @giveWhere.
  ///
  /// In tr, this message translates to:
  /// **'{device} üzerinde, yalnız bugün için'**
  String giveWhere(String device);

  /// No description provided for @giveCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel süre'**
  String get giveCustom;

  /// No description provided for @giveCustomHint.
  ///
  /// In tr, this message translates to:
  /// **'Saat ve dakikayı siz seçin'**
  String get giveCustomHint;

  /// No description provided for @giveTime.
  ///
  /// In tr, this message translates to:
  /// **'{time} ver'**
  String giveTime(String time);

  /// No description provided for @giveNothing.
  ///
  /// In tr, this message translates to:
  /// **'Önce süre seçin'**
  String get giveNothing;

  /// No description provided for @giveDay.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün'**
  String giveDay(int n);

  /// No description provided for @askGive.
  ///
  /// In tr, this message translates to:
  /// **'Ver'**
  String get askGive;

  /// No description provided for @doneAt.
  ///
  /// In tr, this message translates to:
  /// **'{where}: {what}'**
  String doneAt(String where, String what);

  /// No description provided for @doneSaved.
  ///
  /// In tr, this message translates to:
  /// **'kaydedildi'**
  String get doneSaved;

  /// No description provided for @doneGiven.
  ///
  /// In tr, this message translates to:
  /// **'{time} verildi'**
  String doneGiven(String time);

  /// No description provided for @donePaused.
  ///
  /// In tr, this message translates to:
  /// **'ara verildi'**
  String get donePaused;

  /// No description provided for @doneResumed.
  ///
  /// In tr, this message translates to:
  /// **'devam ediyor'**
  String get doneResumed;

  /// No description provided for @doneDenied.
  ///
  /// In tr, this message translates to:
  /// **'istek reddedildi'**
  String get doneDenied;

  /// No description provided for @doneAllowed.
  ///
  /// In tr, this message translates to:
  /// **'izin verildi'**
  String get doneAllowed;

  /// No description provided for @doneBlocked.
  ///
  /// In tr, this message translates to:
  /// **'engellendi'**
  String get doneBlocked;

  /// No description provided for @doneRemoved.
  ///
  /// In tr, this message translates to:
  /// **'kaldırıldı'**
  String get doneRemoved;

  /// No description provided for @balanceTimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get balanceTimeLabel;

  /// No description provided for @pickDay.
  ///
  /// In tr, this message translates to:
  /// **'Gün'**
  String get pickDay;

  /// No description provided for @pickMonth.
  ///
  /// In tr, this message translates to:
  /// **'Ay'**
  String get pickMonth;

  /// No description provided for @pickYear.
  ///
  /// In tr, this message translates to:
  /// **'Yıl'**
  String get pickYear;

  /// No description provided for @holidayFirst.
  ///
  /// In tr, this message translates to:
  /// **'İlk gün'**
  String get holidayFirst;

  /// No description provided for @holidayLast.
  ///
  /// In tr, this message translates to:
  /// **'Son gün'**
  String get holidayLast;

  /// No description provided for @personMore.
  ///
  /// In tr, this message translates to:
  /// **'Diğer ayarlar'**
  String get personMore;

  /// No description provided for @personMoreHint.
  ///
  /// In tr, this message translates to:
  /// **'Görevler, molalar, profil ve rapor'**
  String get personMoreHint;

  /// No description provided for @personSetLimit.
  ///
  /// In tr, this message translates to:
  /// **'Süre koy'**
  String get personSetLimit;

  /// No description provided for @personNone.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get personNone;

  /// No description provided for @quickGiveOther.
  ///
  /// In tr, this message translates to:
  /// **'Başka süre ver'**
  String get quickGiveOther;

  /// No description provided for @lendTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabı başkası da kullanıyor'**
  String get lendTitle;

  /// No description provided for @lendHint.
  ///
  /// In tr, this message translates to:
  /// **'Verirken dokunun, onun süresi ve kuralları geçer. Sizin süreniz sayılmaz.'**
  String get lendHint;

  /// No description provided for @lendAlone.
  ///
  /// In tr, this message translates to:
  /// **'Verirken \"Birine ver\"e dokunun. Unutursanız sınır uygulanmaz'**
  String get lendAlone;

  /// No description provided for @lendTotal.
  ///
  /// In tr, this message translates to:
  /// **'{accounts} hesaplarındaki süre {name} için birlikte sayılır'**
  String lendTotal(String name, String accounts);

  /// No description provided for @lendWho.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabı kim kullanıyor?'**
  String get lendWho;

  /// No description provided for @lendWhoHint.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hesabı da varsa onu seçin, süresi iki hesapta birlikte sayılır.'**
  String get lendWhoHint;

  /// No description provided for @lendOwnAccount.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hesabıyla birlikte sayılır'**
  String get lendOwnAccount;

  /// No description provided for @lendNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kişi'**
  String get lendNew;

  /// No description provided for @lendNewHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgisayarda kendi hesabı yok'**
  String get lendNewHint;

  /// No description provided for @lendDone.
  ///
  /// In tr, this message translates to:
  /// **'kuruldu'**
  String get lendDone;

  /// No description provided for @lendGive.
  ///
  /// In tr, this message translates to:
  /// **'Birine ver'**
  String get lendGive;

  /// No description provided for @lendBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get lendBack;

  /// No description provided for @lendOn.
  ///
  /// In tr, this message translates to:
  /// **'verildi'**
  String get lendOn;

  /// No description provided for @lendOff.
  ///
  /// In tr, this message translates to:
  /// **'geri alındı'**
  String get lendOff;

  /// No description provided for @lendTo.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgisayarı kime veriyorsunuz?'**
  String get lendTo;

  /// No description provided for @lendToHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçince o kişinin süresi başlar.'**
  String get lendToHint;

  /// No description provided for @lendOther.
  ///
  /// In tr, this message translates to:
  /// **'Başkasına ver'**
  String get lendOther;

  /// No description provided for @lendYou.
  ///
  /// In tr, this message translates to:
  /// **'Siz kullanıyorsunuz'**
  String get lendYou;

  /// No description provided for @lendYouOff.
  ///
  /// In tr, this message translates to:
  /// **'Süreniz sayılmıyor. Birine verirken dokunmazsanız sınır uygulanmaz.'**
  String get lendYouOff;

  /// No description provided for @lendYouNew.
  ///
  /// In tr, this message translates to:
  /// **'Verdiğiniz kişinin süresi ve kuralları geçerli olur.'**
  String get lendYouNew;

  /// No description provided for @lendUsing.
  ///
  /// In tr, this message translates to:
  /// **'{name} kullanıyor'**
  String lendUsing(String name);

  /// No description provided for @lendUsingAny.
  ///
  /// In tr, this message translates to:
  /// **'Başkası kullanıyor'**
  String get lendUsingAny;

  /// No description provided for @lendNoLimit.
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı yok, kullanımı sayılıyor.'**
  String get lendNoLimit;

  /// No description provided for @lendStop.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı artık yalnız siz mi kullanıyorsunuz?'**
  String get lendStop;

  /// No description provided for @lendStopBody.
  ///
  /// In tr, this message translates to:
  /// **'Süreniz sayılmaz ve bu hesapta o kişinin kuralları uygulanmaz. Kendi hesabındaki süresi ve kuralları kalır.'**
  String get lendStopBody;

  /// No description provided for @lendStopConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız ben'**
  String get lendStopConfirm;

  /// No description provided for @supervised.
  ///
  /// In tr, this message translates to:
  /// **'Denetlediklerim'**
  String get supervised;

  /// No description provided for @windowsAccounts.
  ///
  /// In tr, this message translates to:
  /// **'Windows hesapları'**
  String get windowsAccounts;

  /// No description provided for @personAdded.
  ///
  /// In tr, this message translates to:
  /// **'eklendi'**
  String get personAdded;

  /// No description provided for @personAccount.
  ///
  /// In tr, this message translates to:
  /// **'Kendi Windows hesabı, varsa'**
  String get personAccount;

  /// No description provided for @personAccountMoves.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabın sınırları, bugünkü süresi ve kaydı kişiye geçer.'**
  String get personAccountMoves;

  /// No description provided for @personAccountDims.
  ///
  /// In tr, this message translates to:
  /// **'Süre dolunca ekran kilitlenmez, kararır.'**
  String get personAccountDims;

  /// No description provided for @personAccountOld.
  ///
  /// In tr, this message translates to:
  /// **'Sınırı olan hesabı bağlamak için önce Dijital dengeyi güncelleyin.'**
  String get personAccountOld;

  /// No description provided for @personNoAgeHint.
  ///
  /// In tr, this message translates to:
  /// **'Yaş seçerseniz günlük süre önerilir. Seçmezseniz sınır konmaz.'**
  String get personNoAgeHint;

  /// No description provided for @personSchool.
  ///
  /// In tr, this message translates to:
  /// **'Okul günü'**
  String get personSchool;

  /// No description provided for @personFree.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu'**
  String get personFree;

  /// No description provided for @personLink.
  ///
  /// In tr, this message translates to:
  /// **'Bağla'**
  String get personLink;

  /// No description provided for @personLinkTitle.
  ///
  /// In tr, this message translates to:
  /// **'{account} hesabı {name} için bağlansın mı?'**
  String personLinkTitle(String account, String name);

  /// No description provided for @personLinkBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesabın sınırları, bugünkü süresi ve kaydı kişiye geçer. Aynı sınır ikisinde de varsa kişininki kalır, süre dolunca ekran kararır.'**
  String get personLinkBody;

  /// No description provided for @personUnlink.
  ///
  /// In tr, this message translates to:
  /// **'Ayır'**
  String get personUnlink;

  /// No description provided for @personUnlinkTitle.
  ///
  /// In tr, this message translates to:
  /// **'{account} hesabı {name} kişisinden ayrılsın mı?'**
  String personUnlinkTitle(String account, String name);

  /// No description provided for @personUnlinkBody.
  ///
  /// In tr, this message translates to:
  /// **'Kişinin sınırları bu hesapta artık uygulanmaz. Süresi ve kaydı kişide kalır.'**
  String get personUnlinkBody;

  /// No description provided for @personAccountOf.
  ///
  /// In tr, this message translates to:
  /// **'{name}: kendi Windows hesabı'**
  String personAccountOf(String name);

  /// No description provided for @phoneLimitDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük süre'**
  String get phoneLimitDaily;

  /// No description provided for @phoneLimitAllDay.
  ///
  /// In tr, this message translates to:
  /// **'Bütün gün'**
  String get phoneLimitAllDay;

  /// No description provided for @phoneLimitApps.
  ///
  /// In tr, this message translates to:
  /// **'Her zaman açık uygulamalar'**
  String get phoneLimitApps;

  /// No description provided for @phoneLimitAppsHint.
  ///
  /// In tr, this message translates to:
  /// **'Süreye sayılmaz, süre dolunca da açılır'**
  String get phoneLimitAppsHint;

  /// No description provided for @phoneLimitFree.
  ///
  /// In tr, this message translates to:
  /// **'Bugün sınır yok'**
  String get phoneLimitFree;

  /// No description provided for @phoneLimitGive.
  ///
  /// In tr, this message translates to:
  /// **'Telefona süre ver'**
  String get phoneLimitGive;

  /// No description provided for @phoneLimitHoursNote.
  ///
  /// In tr, this message translates to:
  /// **'Telefon yalnız bu saatlerde kullanılır.'**
  String get phoneLimitHoursNote;

  /// No description provided for @phoneLimitOff.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefona süre koyma kapalı'**
  String get phoneLimitOff;

  /// No description provided for @phoneLimitOffHow.
  ///
  /// In tr, this message translates to:
  /// **'Telefonda Ayarlar, Bu cihaz, Çocuk modu sayfasından açın.'**
  String get phoneLimitOffHow;

  /// No description provided for @phoneLimitNoAccess.
  ///
  /// In tr, this message translates to:
  /// **'Süre şu an işlemiyor'**
  String get phoneLimitNoAccess;

  /// No description provided for @phoneLimitNoAccessHow.
  ///
  /// In tr, this message translates to:
  /// **'Telefonda Uzaktan Kontrol\'ün erişilebilirlik iznini açın.'**
  String get phoneLimitNoAccessHow;

  /// No description provided for @phoneLimitRemote.
  ///
  /// In tr, this message translates to:
  /// **'Süreyi başka cihazdan ayarla'**
  String get phoneLimitRemote;

  /// No description provided for @phoneLimitRemoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Eşli cihazlarınız bu telefona günlük süre koyabilir'**
  String get phoneLimitRemoteHint;

  /// No description provided for @phoneChildOldPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şimdiki parola'**
  String get phoneChildOldPassword;

  /// No description provided for @phoneChildWrong.
  ///
  /// In tr, this message translates to:
  /// **'Parola yanlış'**
  String get phoneChildWrong;

  /// No description provided for @phoneChildWait.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme oldu, biraz sonra yeniden deneyin'**
  String get phoneChildWait;

  /// No description provided for @phoneLimitOutside.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saati dışında, {time} açılır'**
  String phoneLimitOutside(String time);

  /// No description provided for @sharedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortak süre'**
  String get sharedTitle;

  /// No description provided for @sharedHint.
  ///
  /// In tr, this message translates to:
  /// **'İki bilgisayarda geçen süre tek günlük süreden düşer'**
  String get sharedHint;

  /// No description provided for @sharedAdd.
  ///
  /// In tr, this message translates to:
  /// **'Başka bilgisayar ekle'**
  String get sharedAdd;

  /// No description provided for @sharedPickComputer.
  ///
  /// In tr, this message translates to:
  /// **'Hangi bilgisayarla?'**
  String get sharedPickComputer;

  /// No description provided for @sharedPickPerson.
  ///
  /// In tr, this message translates to:
  /// **'{device}: hangi kişi?'**
  String sharedPickPerson(String device);

  /// No description provided for @sharedConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} için süreler birleşsin mi?'**
  String sharedConfirm(String name);

  /// No description provided for @sharedConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'İki bilgisayarda geçen süre toplanır.'**
  String get sharedConfirmBody;

  /// No description provided for @sharedConfirmLimit.
  ///
  /// In tr, this message translates to:
  /// **'Günlük süre ikisinde de {time} olur.'**
  String sharedConfirmLimit(String time);

  /// No description provided for @sharedJoin.
  ///
  /// In tr, this message translates to:
  /// **'Birleştir'**
  String get sharedJoin;

  /// No description provided for @sharedRemove.
  ///
  /// In tr, this message translates to:
  /// **'{device} ile ortak süre bitsin mi?'**
  String sharedRemove(String device);

  /// No description provided for @sharedRemoveBody.
  ///
  /// In tr, this message translates to:
  /// **'Her bilgisayar yalnız kendi süresini sayar.'**
  String get sharedRemoveBody;

  /// No description provided for @sharedNow.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı'**
  String get sharedNow;

  /// No description provided for @sharedNever.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bağlanmadı'**
  String get sharedNever;

  /// No description provided for @sharedSeen.
  ///
  /// In tr, this message translates to:
  /// **'Son bağlantı {time}'**
  String sharedSeen(String time);

  /// No description provided for @sharedOff.
  ///
  /// In tr, this message translates to:
  /// **'{device} bilgisayarına ulaşılamıyor'**
  String sharedOff(String device);

  /// No description provided for @sharedOld.
  ///
  /// In tr, this message translates to:
  /// **'Önce {device} bilgisayarında Dijital dengeyi güncelleyin'**
  String sharedOld(String device);

  /// No description provided for @sharedLimitMissed.
  ///
  /// In tr, this message translates to:
  /// **'Yeni süre şu bilgisayarda değişmedi: {device}. Açıkken yeniden kaydedin.'**
  String sharedLimitMissed(String device);

  /// No description provided for @todayElsewhere.
  ///
  /// In tr, this message translates to:
  /// **'{device}: {time}'**
  String todayElsewhere(String device, String time);

  /// No description provided for @hoursFree.
  ///
  /// In tr, this message translates to:
  /// **'Serbest'**
  String get hoursFree;

  /// No description provided for @hoursTimed.
  ///
  /// In tr, this message translates to:
  /// **'Saatli'**
  String get hoursTimed;

  /// No description provided for @hoursFreeNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün saat sınırı yok.'**
  String get hoursFreeNote;

  /// No description provided for @hoursSchool.
  ///
  /// In tr, this message translates to:
  /// **'Okul düzeni'**
  String get hoursSchool;

  /// No description provided for @hoursSchoolDone.
  ///
  /// In tr, this message translates to:
  /// **'Okul düzeni kondu'**
  String get hoursSchoolDone;

  /// No description provided for @hoursAllFree.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi serbest'**
  String get hoursAllFree;

  /// No description provided for @hoursAllFreeDone.
  ///
  /// In tr, this message translates to:
  /// **'Bütün günler serbest'**
  String get hoursAllFreeDone;

  /// No description provided for @hoursCopy.
  ///
  /// In tr, this message translates to:
  /// **'Başka günlere kopyala'**
  String get hoursCopy;

  /// No description provided for @hoursCopyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Saatleri kopyala'**
  String get hoursCopyTitle;

  /// No description provided for @hoursCopyAll.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi'**
  String get hoursCopyAll;

  /// No description provided for @hoursCopyDo.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get hoursCopyDo;

  /// No description provided for @hoursEdit.
  ///
  /// In tr, this message translates to:
  /// **'Saat aralığı'**
  String get hoursEdit;

  /// No description provided for @hoursUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get hoursUndo;

  /// No description provided for @hoursLeave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmeden çıkılsın mı?'**
  String get hoursLeave;

  /// No description provided for @hoursLeaveDo.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get hoursLeaveDo;

  /// No description provided for @hoursCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı: {days}'**
  String hoursCopied(String days);

  /// No description provided for @hoursRemoved.
  ///
  /// In tr, this message translates to:
  /// **'{time} silindi'**
  String hoursRemoved(String time);

  /// No description provided for @hoursTail.
  ///
  /// In tr, this message translates to:
  /// **'önceki günden {time}\'a kadar'**
  String hoursTail(String time);

  /// No description provided for @hoursTailNote.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günün saati {time} bitiyor.'**
  String hoursTailNote(String time);

  /// No description provided for @hoursTooMany.
  ///
  /// In tr, this message translates to:
  /// **'En çok {n} farklı saat aralığı kaydedilebilir.'**
  String hoursTooMany(int n);

  /// No description provided for @hoursClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get hoursClosed;

  /// No description provided for @hoursClosedNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün hiç kullanılamaz.'**
  String get hoursClosedNote;

  /// No description provided for @hoursClosedNow.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saati dışında'**
  String get hoursClosedNow;

  /// No description provided for @hoursAllClosed.
  ///
  /// In tr, this message translates to:
  /// **'En az bir gün açık olmalı.'**
  String get hoursAllClosed;

  /// No description provided for @hoursClosedDays.
  ///
  /// In tr, this message translates to:
  /// **'{days} kapalı'**
  String hoursClosedDays(String days);

  /// No description provided for @homeworkNone.
  ///
  /// In tr, this message translates to:
  /// **'Ödev yok'**
  String get homeworkNone;

  /// No description provided for @homeworkNoneNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün ödev saati yok.'**
  String get homeworkNoneNote;

  /// No description provided for @homeworkRemoveAll.
  ///
  /// In tr, this message translates to:
  /// **'Hepsini kaldır'**
  String get homeworkRemoveAll;

  /// No description provided for @homeworkRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Ödev saatleri kaldırıldı'**
  String get homeworkRemoved;

  /// No description provided for @phoneLimitHoursUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Değiştirmek için telefondaki uygulamayı güncelleyin.'**
  String get phoneLimitHoursUpdate;
}

class _BalanceLocalizationsDelegate
    extends LocalizationsDelegate<BalanceLocalizations> {
  const _BalanceLocalizationsDelegate();

  @override
  Future<BalanceLocalizations> load(Locale locale) {
    return SynchronousFuture<BalanceLocalizations>(
      lookupBalanceLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_BalanceLocalizationsDelegate old) => false;
}

BalanceLocalizations lookupBalanceLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return BalanceLocalizationsEn();
    case 'tr':
      return BalanceLocalizationsTr();
  }

  throw FlutterError(
    'BalanceLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
