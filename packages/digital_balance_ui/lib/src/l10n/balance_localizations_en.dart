// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'balance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BalanceLocalizationsEn extends BalanceLocalizations {
  BalanceLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get back => 'Cancel';

  @override
  String get filesOk => 'OK';

  @override
  String get elevationPasswordLabel => 'Windows password';

  @override
  String settingSaveFailed(String error) {
    return 'Couldn\'t save the setting: $error';
  }

  @override
  String get automationEveryDay => 'Every day';

  @override
  String get automationWeekdays => 'Weekdays';

  @override
  String get elevationAccountLabel => 'Administrator account name';

  @override
  String get balanceHint =>
      'Time runs while the computer is on and unlocked. It stops after 5 minutes without use or sound.';

  @override
  String get balanceUnsupported =>
      'Digital balance isn\'t available on this computer.';

  @override
  String balanceMinutes(int m) {
    return '$m min';
  }

  @override
  String balanceHours(int h) {
    return '$h h';
  }

  @override
  String balanceHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get balanceCurrent => 'On screen now';

  @override
  String balanceLimitValue(String time) {
    return 'Daily limit: $time';
  }

  @override
  String balanceLeft(String time) {
    return '$time left';
  }

  @override
  String get balanceOver => 'Time is up';

  @override
  String get balanceSkipped => 'Not applied today';

  @override
  String get balanceActionWarn => 'Only warn';

  @override
  String get balanceActionLock => 'Lock';

  @override
  String get balanceActionLabel => 'When time is up';

  @override
  String get balanceChange => 'Change';

  @override
  String get balanceAdd => 'Set a limit';

  @override
  String get balanceNoLimit => 'No daily limit';

  @override
  String get balanceAdminAccount => 'This is an administrator account';

  @override
  String get balanceNoOtherAdmin =>
      'Another Windows administrator account without a limit is needed first';

  @override
  String get balanceSkipToday => 'Don\'t apply today';

  @override
  String get balanceSkipHint => 'The limit returns by itself tomorrow';

  @override
  String get balanceRemoveTitle => 'Remove limit';

  @override
  String get balanceRemove => 'Remove';

  @override
  String balanceRemoveConfirm(String name) {
    return 'Remove the daily limit for $name?';
  }

  @override
  String get balanceClockBehind => 'The computer\'s clock was turned back';

  @override
  String balanceClockBehindHint(String day) {
    return 'The timer is waiting on $day. If the clock is right, correct the day, no time is lost.';
  }

  @override
  String get balanceAlign => 'Correct';

  @override
  String balanceDialogTitle(String name) {
    return '$name: daily limit';
  }

  @override
  String get balanceHoursLabel => 'Hours';

  @override
  String get balanceMinutesLabel => 'Minutes';

  @override
  String get balanceAdminWarning =>
      'This person is a Windows administrator and can stop the timer. Change the account to a standard one.';

  @override
  String balanceElevationNote(String admins) {
    return 'With a limit on, Admin Mode needs the Windows password of one of these accounts: $admins. Make sure you know it.';
  }

  @override
  String get balanceSave => 'Save';

  @override
  String balanceTrayLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get balanceTrayOver => 'Today\'s time is up';

  @override
  String get balanceTraySkipped => 'The time limit isn\'t applied today';

  @override
  String get balanceUnderMinute => 'less than 1 min';

  @override
  String balanceMoreApps(int n) {
    return '$n more apps';
  }

  @override
  String get balanceAddApp => 'Limit an app';

  @override
  String get balanceAppHint => 'Time is only counted while the app is in front';

  @override
  String get balancePickApp => 'Choose app';

  @override
  String get balancePick => 'Choose';

  @override
  String get balanceSearchApp => 'Search apps';

  @override
  String get balanceSearchAppOrSite => 'Search apps or a site';

  @override
  String get balanceSite => 'All of its pages';

  @override
  String get balanceNoApps => 'No apps found';

  @override
  String get balanceAppLockHint =>
      'The screen locks when this app comes to the front. Whoever unlocks it has 60 seconds to close the app.';

  @override
  String get balanceApplyAgain => 'Apply again today';

  @override
  String balanceAppRemoveConfirm(String name, String app) {
    return 'Remove the $app limit for $name?';
  }

  @override
  String get balanceActionDim => 'Black out';

  @override
  String get balanceActionSleep => 'Sleep';

  @override
  String get balanceDimHint =>
      'The screen goes black, open programs aren\'t closed.';

  @override
  String get balanceAppDimHint =>
      'The screen goes black while this app is in front and comes back in another app.';

  @override
  String get balanceSleepHint =>
      'The computer goes to sleep. If it\'s woken up, it sleeps again after 60 seconds.';

  @override
  String balanceAsking(String name) {
    return '$name is asking for more time';
  }

  @override
  String balanceAskingApp(String name, String app) {
    return '$name is asking for more time for $app';
  }

  @override
  String balanceGive(int n) {
    return 'Give $n minutes';
  }

  @override
  String get balanceDeny => 'Decline';

  @override
  String balanceExtra(String time) {
    return '$time extra time today';
  }

  @override
  String get balanceAskMore => 'Ask for more time';

  @override
  String get balanceAskShort => 'Ask';

  @override
  String get balanceAskMoreHint =>
      'The request goes to the administrator\'s phone';

  @override
  String get balanceAskSent => 'More time requested';

  @override
  String get balanceAskSentHint => 'The answer will appear on this computer.';

  @override
  String get balanceAskOffer =>
      'Notify this phone when more time is requested?';

  @override
  String get balanceNow => 'Applies now';

  @override
  String get balanceNowNone => 'The limit isn\'t applied';

  @override
  String balanceNowExempt(String name) {
    return '$name doesn\'t count toward the limit';
  }

  @override
  String get balanceNowDayOff => 'No limit is applied today';

  @override
  String get balanceNowSkipped => 'The limit was paused for today';

  @override
  String balanceNowLimit(String state) {
    return 'Daily limit: $state';
  }

  @override
  String balanceNowAppLimit(String name, String state) {
    return '$name limit: $state';
  }

  @override
  String balanceHoursClosed(String time) {
    return 'Outside allowed hours, starts at $time';
  }

  @override
  String balanceHoursOpen(String time) {
    return 'Allowed hours end at $time';
  }

  @override
  String get balanceNotCounted => 'Doesn\'t count toward the limit';

  @override
  String get balanceOffDays => 'Days without a limit';

  @override
  String balanceOffDaysValue(String days) {
    return 'Not applied: $days';
  }

  @override
  String get balanceHoursTitle => 'Allowed hours';

  @override
  String get balanceNoHours => 'No allowed hours set';

  @override
  String get balanceHoursNote =>
      'On the days you choose, the computer can be used only in these hours. The daily time still applies.';

  @override
  String get balanceHoursActionLabel => 'When the hours end';

  @override
  String balanceHoursRemoveConfirm(String name) {
    return 'Remove allowed hours for $name?';
  }

  @override
  String get balanceFrom => 'Start';

  @override
  String get balanceTo => 'End';

  @override
  String get balanceOvernight => 'Ends the next day.';

  @override
  String get balanceWindowSame => 'Start and end can\'t be the same.';

  @override
  String get balanceWindowAdd => 'Add time range';

  @override
  String get balanceWindowRemove => 'Delete time range';

  @override
  String get balanceExemptAdd => 'App that doesn\'t count toward the limit';

  @override
  String get balanceExemptHint =>
      'While this app is in front, time isn\'t counted and no limit is applied';

  @override
  String get balanceExemptRemove => 'Remove';

  @override
  String get balanceShared => 'Shared account';

  @override
  String get balanceSharedHint =>
      'Someone else uses this account too. When time is up the screen goes black and opens with a password.';

  @override
  String get balanceSharedParent =>
      'When time is up the screen goes black and opens with the parent password';

  @override
  String balanceSharedAccount(String account) {
    return 'When time is up the screen goes black and opens with the Windows password of $account';
  }

  @override
  String balanceShareTitle(String name) {
    return '$name: shared account';
  }

  @override
  String get balanceShareBody =>
      'When time is up the screen goes black and asks for your password. Enter it once to make sure you know it, it isn\'t saved.';

  @override
  String get balanceShareTurnOn => 'Turn on';

  @override
  String get balanceShareFirst => 'Make it a shared account first';

  @override
  String balanceShareFirstBody(String name) {
    return 'A limit can\'t be set because $name is the only administrator account.\n\nMake the account shared and you can set one. When time is up the screen goes black and you open it with your password.';
  }

  @override
  String get balanceShareMake => 'Make shared account';

  @override
  String get balanceNowParent => 'A parent is using it, time isn\'t counted';

  @override
  String get balanceParentTitle => 'Parent password';

  @override
  String get balanceParentNone => 'No parent password';

  @override
  String get balanceParentNoneHint =>
      'If you set one, the black screen opens with it instead of the Windows password';

  @override
  String balanceParentNoneAccount(String account) {
    return 'The Windows password of $account opens the black screen. You can set a separate password.';
  }

  @override
  String get balanceParentIsSet => 'Parent password is on';

  @override
  String get balanceParentIsSetHint =>
      'Only this password opens the black screen';

  @override
  String get balanceParentSet => 'Set';

  @override
  String get balanceParentRemove => 'Remove parent password';

  @override
  String get balanceParentRemoveHint =>
      'The Windows password opens the screen again';

  @override
  String get balanceParentRemote => 'If forgotten, reset only from the phone';

  @override
  String get balanceParentRemoteHint =>
      'Someone who knows your Windows password can\'t change the parent password. If you lose your phone too, you can\'t reset it.';

  @override
  String get balanceParentRemoteOn => 'Limit resetting to the phone';

  @override
  String get balanceShutdownLock => 'Ask for the password before shutdown';

  @override
  String get balanceShutdownLockHint =>
      'On the black screen, shutting down and switching accounts need the password';

  @override
  String get balanceShutdownOnTitle => 'Ask before shutdown';

  @override
  String get balanceShutdownOffTitle => 'Don\'t ask before shutdown';

  @override
  String get balanceShutdownOnParent =>
      'The screen will ask for your parent password. It only shuts down the computer and doesn\'t add time.';

  @override
  String get balanceShutdownOnWindows =>
      'The screen will ask for this account\'s Windows password. It only shuts down the computer and doesn\'t add time.';

  @override
  String get balanceShutdownTurnOn => 'Turn on';

  @override
  String get balanceShutdownTurnOff => 'Turn off';

  @override
  String get balanceParentRemoteOff => 'Allow resetting on the computer';

  @override
  String get balanceParentSetTitle => 'Set parent password';

  @override
  String get balanceParentChangeTitle => 'Change parent password';

  @override
  String get balanceParentCurrent => 'Current parent password';

  @override
  String get balanceParentNew => 'New parent password';

  @override
  String get balanceParentRepeat => 'New password again';

  @override
  String get balanceParentShort => 'Enter at least 4 characters';

  @override
  String get balanceParentDiffer => 'The two passwords don\'t match';

  @override
  String get balanceParentForgot => 'I forgot the password';

  @override
  String get balanceParentForgotBody =>
      'It\'s reset with a Windows administrator account. Paired phones are told.';

  @override
  String get balanceParentForgotRemote =>
      'If you forgot it, reset it from the paired phone.';

  @override
  String get balanceParentProof =>
      'Enter the name and password of a Windows administrator account. The password isn\'t stored.';

  @override
  String get balanceSharedAdminWarning =>
      'The person you supervise can stop the timer in this account. Create a separate standard account for them.';

  @override
  String get balanceChildOnly => 'Don\'t count my time';

  @override
  String get balanceChildOnlyHint =>
      'Time runs only after you tap \"Hand over\". If you forget, no limit applies.';

  @override
  String get balanceDaysSame => 'Same every day';

  @override
  String get balanceDaysWeek => 'Weekdays and weekend';

  @override
  String get balanceDaysEach => 'Each day separately';

  @override
  String get balanceDaysSchool => 'Weekdays';

  @override
  String get balanceDaysWeekend => 'Weekend';

  @override
  String get balanceDayFree => 'No limit';

  @override
  String get balanceDaysNone => 'Give time to at least one day';

  @override
  String get balanceSchoolNightHint =>
      'Ends at 20:30 on school nights and 22:00 on Friday and Saturday';

  @override
  String get balanceHolidays => 'Holidays';

  @override
  String get balanceHolidayAdd => 'Add holiday';

  @override
  String get balanceHolidayPick => 'First and last day of the holiday';

  @override
  String get balanceHolidayHint =>
      'On holidays Saturday\'s time and hours apply. This is for all accounts.';

  @override
  String balanceHolidayLong(int days) {
    return 'A holiday can be at most $days days long';
  }

  @override
  String get balanceHolidayOverlap => 'These days overlap with another holiday';

  @override
  String get balanceKidsHint => 'Each person has their own time and limits';

  @override
  String get balanceKidAdd => 'Add person';

  @override
  String get balanceKidEdit => 'Name and age';

  @override
  String get balanceKidName => 'Name';

  @override
  String get balanceKidAge => 'Age range, optional';

  @override
  String get balanceKidNoAge => 'No age range chosen';

  @override
  String balanceKidAgeValue(String age) {
    return 'Age $age';
  }

  @override
  String balanceKidOf(String account) {
    return 'Who uses $account?';
  }

  @override
  String get balanceKidNone => 'No one';

  @override
  String get balanceKidUser => 'Person using the account';

  @override
  String balanceKidUserHint(String name) {
    return '$name. Their time runs and their limits apply';
  }

  @override
  String get balanceKidUserNone =>
      'Not chosen. The account\'s own limits are applied';

  @override
  String get balanceKidLimitNote =>
      'The limit applies in the account where this person is chosen.';

  @override
  String get balanceKidRemoveTitle => 'Delete person';

  @override
  String get balanceKidRemove => 'Delete';

  @override
  String balanceKidRemoveConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get balanceKidRemoveBody =>
      'Their limits and usage history are deleted too, and you can\'t undo it. Their own Windows account will have no limits.';

  @override
  String get balancePreset => 'Suggested settings';

  @override
  String get balancePresetHint => 'Time and hours by age';

  @override
  String get balancePresetShow => 'Show';

  @override
  String get balancePresetApply => 'Apply';

  @override
  String balancePresetTitle(String age) {
    return 'Suggestion for age $age';
  }

  @override
  String balancePresetSchool(String time) {
    return 'Weekdays $time a day';
  }

  @override
  String balancePresetFree(String time) {
    return 'Weekend $time a day';
  }

  @override
  String get balancePresetNote =>
      'These replace the current daily time and allowed hours. You can change them later.';

  @override
  String get childTitle => 'My time and rules';

  @override
  String get childNobody => 'No one is signed in on the computer';

  @override
  String get childNoLimit => 'No time limit';

  @override
  String childUsed(String time) {
    return '$time used today';
  }

  @override
  String get childRules => 'Rules';

  @override
  String get childComputer => 'Computer time';

  @override
  String get childToday => 'Used today';

  @override
  String childThen(String what) {
    return 'When time is up: $what';
  }

  @override
  String get childThenWarn => 'only a warning is shown';

  @override
  String get childThenLock => 'the screen locks';

  @override
  String get childThenDim => 'the screen goes black';

  @override
  String get childThenSleep => 'the computer goes to sleep';

  @override
  String get childWhyHours =>
      'It\'s outside the allowed hours. The screen may go black or lock.';

  @override
  String get childWhyLimit =>
      'Today\'s time is up and starts again tomorrow. The screen may go black or lock.';

  @override
  String childWhyApp(String app) {
    return 'Today\'s time for $app is up. You can use other apps.';
  }

  @override
  String get childSeen => 'What can be seen?';

  @override
  String get childSeenApps => 'Which app was open and for how long';

  @override
  String get childSeenAppsHint =>
      'The app\'s name and time stay on this computer for 90 days. Your parent can see them on their phone, they aren\'t sent to the internet.';

  @override
  String get childSeenLog => 'Time and rule changes';

  @override
  String get childSeenLogHint =>
      'Time running out, requests for more time and changed rules are kept for 180 days';

  @override
  String get childSeenPhone => 'What a paired phone can do';

  @override
  String get childSeenPhoneHint =>
      'It can see and record the screen and open windows and files. A message always shows while recording, but your parent can hide it while only watching.';

  @override
  String get childUnseen => 'What digital balance doesn\'t record';

  @override
  String get childUnseenHint =>
      'Your messages, what you type, window titles and the pages you visit';

  @override
  String get balancePrivate => 'Other accounts';

  @override
  String get balancePrivateHint =>
      'Their usage and rules are only shown while Admin Mode is open';

  @override
  String get balancePrivateShow => 'Show';

  @override
  String get protectTitle => 'Protection';

  @override
  String protectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open gaps',
      one: '1 open gap',
    );
    return '$_temp0';
  }

  @override
  String get protectHint =>
      'Do these steps yourself. No limit is impossible to get around.';

  @override
  String get protectDoors => 'Open gaps';

  @override
  String get protectNoDoors => 'No known gaps';

  @override
  String get protectNoDoorsHint =>
      'Accounts and the Windows permission setting were checked';

  @override
  String protectDoorAdmin(String account) {
    return '$account is a Windows administrator';
  }

  @override
  String get protectDoorAdminHint =>
      'The person using this account can stop the service. Make the account standard';

  @override
  String get protectDoorUac =>
      'Windows permission prompts don\'t ask for a password';

  @override
  String get protectDoorUacHint =>
      'Answering \"Yes\" to the admin prompt is enough. Use the step below to ask for a password.';

  @override
  String protectDoorUnlimited(String account) {
    return '$account has no limit';
  }

  @override
  String get protectDoorUnlimitedHint =>
      'This account has no limit. Set one or don\'t share its password.';

  @override
  String get protectShutdown => 'Shutting down from the black screen';

  @override
  String get protectShutdownOn => 'Shutting down needs the password';

  @override
  String get protectShutdownOnHint =>
      'The shutdown options in Start and on the Ctrl+Alt+Del screen are removed too. They come back when there is time again.';

  @override
  String get protectShutdownOff => 'Shutting down doesn\'t need a password';

  @override
  String get protectShutdownOffHint =>
      'You can turn it on under Parent password';

  @override
  String get protectShutdownLeft => 'What can\'t be blocked';

  @override
  String get protectShutdownLeftHint =>
      'Holding the power button or pulling the plug still turns the computer off. A Windows administrator can also undo this.';

  @override
  String get protectSteps => 'To make it stronger';

  @override
  String get protectAccount =>
      'Create a separate standard account for the child';

  @override
  String get protectAccountSteps =>
      '1. Open Windows Settings → Accounts → Other users → Add account.\n2. Leave the account type as \"Standard User\".\n3. Don\'t share your own password with the child.\n4. Come back here and set a limit on the new account.';

  @override
  String get protectUac => 'Make Windows permission prompts ask for a password';

  @override
  String get protectUacSteps =>
      'If your account has no password, set one first.\n1. Type \"cmd\" in Start and choose \"Run as administrator\".\n2. Paste this line:\nreg add HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 1 /f\nTo undo it, use 5 instead of the 1 at the end.';

  @override
  String get protectPhone => 'Don\'t pair the child\'s phone';

  @override
  String get protectPhoneSteps =>
      'A paired phone can control this computer. If the child\'s phone is paired, remove it in Settings → Devices, and use a screen lock on your own phone.';

  @override
  String get protectSafe => 'Safe Mode and starting another system';

  @override
  String get protectSafeSteps =>
      'The limit may not work in Safe Mode or in a system started from USB, and you won\'t be told.\n1. Turn on Windows Settings → Privacy & security → Device encryption and keep the recovery key.\n2. Set a BIOS password. Don\'t forget it, it\'s hard to reset.';

  @override
  String get protectAlerts =>
      'Your phone gets a notification if the limit stops for more than 3 minutes or a new Windows account is created.';

  @override
  String get quickTitle => 'Quick actions from the phone';

  @override
  String get quickFinger => 'Approve with fingerprint';

  @override
  String get quickFingerHint =>
      'Asks for this phone\'s fingerprint or screen lock instead of the password. Don\'t turn it on if your child\'s fingerprint is saved on this phone.';

  @override
  String get quickPauseShort => 'Lock now';

  @override
  String get quickPauseHint =>
      'The screen goes black right away and time stops. It ends when you resume it or at midnight.';

  @override
  String get quickPaused => 'Locked';

  @override
  String get quickPausedHint => 'The screen is black, time isn\'t running';

  @override
  String get quickResume => 'Resume';

  @override
  String get quickGiveShort => 'Give time';

  @override
  String quickPauseTitle(String name) {
    return '$name: lock now';
  }

  @override
  String quickResumeTitle(String name) {
    return '$name: resume';
  }

  @override
  String quickGiveTitle(String name) {
    return '$name: give time';
  }

  @override
  String get quickConfirm => 'Approve';

  @override
  String get quickUsePassword => 'Use password';

  @override
  String get balanceNowPaused => 'Locked, time isn\'t counted';

  @override
  String gateHint(String name) {
    return 'The screen goes black when a closed app is opened in $name. Websites aren\'t affected.';
  }

  @override
  String get gateAllowOnly => 'Only apps I allow can open';

  @override
  String get gateAllowOnlyHint =>
      'Only the apps in the list open. The desktop, File Explorer and Settings are always open.';

  @override
  String get gateAllowed => 'Allowed';

  @override
  String get gateBlocked => 'Blocked';

  @override
  String get gateAddAllowed => 'Allow an app';

  @override
  String get gateAddAllowedHint => 'The time limit still applies';

  @override
  String get gateAddBlocked => 'Block an app';

  @override
  String get gateAddBlockedHint => 'Doesn\'t open even if time is left';

  @override
  String get gateToday => 'Used today and not in the list';

  @override
  String get gateAllow => 'Allow';

  @override
  String get gateBlock => 'Block';

  @override
  String balanceNowBlocked(String app) {
    return '$app is closed for this account';
  }

  @override
  String get childGateAllow => 'Only these apps can open';

  @override
  String get childGateNone => 'No apps have been allowed yet';

  @override
  String get childGateBlock => 'Closed apps';

  @override
  String get gateOpen => 'All apps can open';

  @override
  String get gateOpenHint => 'Only the ones you block are closed';

  @override
  String get gateNew => 'New apps ask for permission';

  @override
  String get gateNewHint =>
      'Installed apps open, and new ones need permission. The request comes to your phone.';

  @override
  String get gateSuggested => 'Suggested for this age';

  @override
  String get gateNewAsks => 'New app asks for permission';

  @override
  String gateAsking(String name, String app) {
    return '$name is asking to use $app';
  }

  @override
  String get gateAskingHint =>
      'If you don\'t allow it, it\'s added to the blocked apps';

  @override
  String get gateDeny => 'Block';

  @override
  String get childGateNew => 'A new app opens when a parent allows it';

  @override
  String get childGateAsked => 'Permission requested, waiting for an answer';

  @override
  String get categoryTitle => 'App categories';

  @override
  String get categoryHint =>
      'The apps in the category share this time. Tap an app in the wrong category to correct it.';

  @override
  String get categoryGame => 'Games';

  @override
  String get categoryVideo => 'Video';

  @override
  String get categoryChat => 'Chat';

  @override
  String get categoryStudy => 'Study';

  @override
  String get categoryNone => 'Uncategorized';

  @override
  String get categoryAuto => 'Choose automatically';

  @override
  String get categoryManual => 'Chosen manually';

  @override
  String get categoryAdd => 'Another app';

  @override
  String get categoryLimit => 'Limit a category';

  @override
  String get categoryLimitHint => 'For example, shared time for all games';

  @override
  String get categoryShared => 'Shared time';

  @override
  String get homeworkTitle => 'Homework time';

  @override
  String get homeworkHint => 'Only study apps open during the hours you choose';

  @override
  String get homeworkNote =>
      'Only apps in the Study category open in these hours. If the browser is needed too, set its category to Study.';

  @override
  String homeworkOn(String when) {
    return 'It\'s homework time, ends $when';
  }

  @override
  String get childHomework => 'Only study apps open during these hours';

  @override
  String balanceNowHomework(String app) {
    return 'Homework time: $app is closed';
  }

  @override
  String get weekNav => 'Weekly summary';

  @override
  String weekTitle(String name) {
    return '$name: weekly summary';
  }

  @override
  String get weekOlder => 'Previous week';

  @override
  String get weekNewer => 'Next week';

  @override
  String get weekTotal => 'Total';

  @override
  String get weekAverage => 'Daily average';

  @override
  String get weekPrevious => 'Previous seven days';

  @override
  String get weekExtra => 'Extra time given';

  @override
  String weekOff(String time) {
    return 'Records are incomplete: the service was off for $time';
  }

  @override
  String get weekOffHint =>
      'Digital balance wasn\'t running then, so usage wasn\'t recorded';

  @override
  String get weekDays => 'Days';

  @override
  String weekDayExtra(String time) {
    return '$time extra time';
  }

  @override
  String weekDayOff(String time) {
    return '$time without records';
  }

  @override
  String get weekCategories => 'Categories';

  @override
  String get weekApps => 'Most used';

  @override
  String get breaksTitle => 'Breaks and eye rest';

  @override
  String get breaksSet => 'Set up';

  @override
  String breaksDialog(String name) {
    return '$name: breaks';
  }

  @override
  String get breaksEyes => 'Eye rest reminder';

  @override
  String get breaksEyesHint =>
      'Every 20 minutes, reminds to look into the distance for 20 seconds';

  @override
  String get breaksEvery => 'A break every how many minutes?';

  @override
  String get breaksNone => 'No breaks';

  @override
  String breaksMinutes(int count) {
    return '$count min';
  }

  @override
  String get breaksLength => 'How long should a break last?';

  @override
  String get breaksForce => 'Mandatory break';

  @override
  String get breaksForceHint =>
      'The screen goes black during the break, with a notice one minute before';

  @override
  String breaksForced(int every, int length) {
    return '$length min mandatory break every $every minutes';
  }

  @override
  String breaksReminder(int every, int length) {
    return '$length min break reminder every $every minutes';
  }

  @override
  String get breaksEyesOn => 'eye rest';

  @override
  String get balanceNowRest => 'On a break';

  @override
  String get taskTitle => 'Tasks';

  @override
  String get taskHint =>
      'The child says \"Done\" and this time is added to the day when you approve.';

  @override
  String taskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get taskDaily => 'Every day';

  @override
  String get taskDailyHint => 'When off, the task is deleted once approved';

  @override
  String taskBonus(int count) {
    return 'Earns $count min';
  }

  @override
  String taskBonusFor(String app, int count) {
    return 'Earns $count min for $app';
  }

  @override
  String get taskWaiting => 'Waiting for approval';

  @override
  String get taskDone => 'Approved today';

  @override
  String get taskDenied => 'Not approved';

  @override
  String get taskAdd => 'Add task';

  @override
  String get taskAddShort => 'Add';

  @override
  String get taskEdit => 'Edit task';

  @override
  String get taskName => 'Task';

  @override
  String get taskMinutes => 'How much time should it earn?';

  @override
  String get taskWhere => 'Where should the time be added?';

  @override
  String get taskNoLimit =>
      'Set a daily time first, earned time is added to it';

  @override
  String get taskApproveTitle => 'Done';

  @override
  String get taskApprove => 'Approve';

  @override
  String get taskNotYet => 'Not done yet';

  @override
  String get taskRemove => 'Delete task';

  @override
  String taskRemoveConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String taskAsking(String account, String name) {
    return '$account finished the task: $name';
  }

  @override
  String taskApproveGive(int count) {
    return 'Approve, give $count min';
  }

  @override
  String get taskFinished => 'I\'m done';

  @override
  String get allBalanceTitle => 'Today on all computers';

  @override
  String get allBalanceTotal => 'Total today';

  @override
  String allBalanceOn(int count) {
    return 'on $count computers';
  }

  @override
  String get allBalanceMissing =>
      'Some computers couldn\'t be reached, so the total may be incomplete.';

  @override
  String get allBalanceSeparate =>
      'Each computer has its own time. When it\'s up on one, the other keeps going.';

  @override
  String get allBalanceNoReach => 'Unreachable';

  @override
  String get allBalanceLoading => 'Connecting…';

  @override
  String get allBalanceNone => 'No accounts with a limit';

  @override
  String get allBalanceNoneHint => 'Tap to set time';

  @override
  String get balanceSetupName => 'Digital balance';

  @override
  String get setupAbsent => 'Digital balance isn\'t installed on this computer';

  @override
  String get setupAbsentHint =>
      'Install it on the computer where you want time limits.';

  @override
  String get setupWaiting =>
      'Your earlier limits aren\'t working now. They all come back once you install it.';

  @override
  String get setupStopped =>
      'Digital balance isn\'t running, so limits aren\'t applied. Restart the computer.';

  @override
  String get setupMismatch =>
      'Limits aren\'t applied because the versions don\'t match. Update Digital balance and the app.';

  @override
  String get setupInstallTitle => 'Install Digital balance?';

  @override
  String get setupUpdateTitle => 'Update Digital balance?';

  @override
  String setupInstallBody(String version) {
    return 'Version $version is downloaded and installed. Windows asks for your approval.';
  }

  @override
  String get setupInstallEffect =>
      'If you set limits before, they start working again.';

  @override
  String get setupUpdateKeeps => 'Limits and times stay.';

  @override
  String get setupInstall => 'Install';

  @override
  String get setupUpdate => 'Update';

  @override
  String get setupInstalling => 'Installing…';

  @override
  String setupDownloading(int percent) {
    return 'Downloading: $percent%';
  }

  @override
  String setupNewVersion(String version) {
    return 'New version available: $version';
  }

  @override
  String setupOldVersion(String version) {
    return 'Installed version $version. Limits stay when you update.';
  }

  @override
  String get setupRemove => 'Remove Digital balance from this computer';

  @override
  String get setupRemoveHint => 'The app stays installed';

  @override
  String get setupRemoveTitle => 'Remove Digital balance?';

  @override
  String get setupRemoveBody =>
      'The limits, profiles and usage times on this computer are deleted and you can\'t undo it. The parent password stays.';

  @override
  String get setupRemoveYes => 'Remove';

  @override
  String get setupRemoveFailed => 'Couldn\'t remove Digital balance';

  @override
  String get setupCancelled => 'Not approved, nothing changed.';

  @override
  String get setupOffline =>
      'Couldn\'t download. Check your internet connection.';

  @override
  String get setupMissing => 'This version wasn\'t found on the download page.';

  @override
  String get setupUntrusted =>
      'The downloaded file didn\'t pass the security check, so it wasn\'t installed.';

  @override
  String get setupBusy => 'Another installation is in progress.';

  @override
  String get setupFailed => 'Couldn\'t install.';

  @override
  String get phoneChildTitle => 'Child mode';

  @override
  String get phoneChildHint =>
      'Only the apps you choose open when you hand the phone to a child';

  @override
  String get phoneChildIntro =>
      'Only the apps you choose and the phone can be used, emergency calls always work. Leaving needs the password.';

  @override
  String get phoneChildNeedAccess => 'Accessibility permission is needed';

  @override
  String get phoneChildAccessWhy =>
      'To see the name of the app in front and close it if it isn\'t allowed';

  @override
  String get phoneChildNeedPassword => 'Set a child mode password first';

  @override
  String get phoneChildNeedApps => 'Choose at least one app';

  @override
  String get phoneChildApps => 'Allowed apps';

  @override
  String phoneChildAppsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
      zero: 'None chosen',
    );
    return '$_temp0';
  }

  @override
  String get phoneChildTime => 'Time';

  @override
  String get phoneChildTimeHint => 'Apps close when time is up';

  @override
  String get phoneChildNoLimit => 'Unlimited';

  @override
  String get phoneChildPassword => 'Child mode password';

  @override
  String get phoneChildPasswordSet => 'Tap to change it';

  @override
  String get phoneChildPasswordNone => 'Not set';

  @override
  String get phoneChildPasswordRule =>
      'Enter 4 to 12 digits. Make it different from the phone\'s screen lock.';

  @override
  String get phoneChildPasswordAgain => 'Password again';

  @override
  String get phoneChildPasswordMismatch => 'The passwords don\'t match';

  @override
  String get phoneChildFinger => 'Allow leaving with a fingerprint too';

  @override
  String get phoneChildFingerHint =>
      'Don\'t turn this on if the child\'s fingerprint is registered on the phone';

  @override
  String get phoneChildStart => 'Start child mode';

  @override
  String get phoneChildLimits =>
      'If you forget the password, start the phone in safe mode and turn off Remote Control\'s accessibility permission. A child who knows this can get out too.';

  @override
  String get phoneChildGrant => 'Grant';

  @override
  String get phoneChildSearch => 'Search apps or windows';

  @override
  String get phoneChildError =>
      'Something went wrong. Try again, and restart the app if it keeps happening.';

  @override
  String get personEveryone => 'Everyone';

  @override
  String get personPick => 'Whose time?';

  @override
  String personPickHint(String device) {
    return 'People on $device';
  }

  @override
  String get personSummary => 'Summary of this computer';

  @override
  String get personGone => 'This person is no longer here';

  @override
  String personUsedBy(String name) {
    return '$name uses this account';
  }

  @override
  String get personUsedByHint => 'Time and rules are on their page';

  @override
  String get personPrivate => 'Admin Mode is off';

  @override
  String get tabSummary => 'Summary';

  @override
  String get tabTime => 'Time and hours';

  @override
  String get tabTimeHint => 'Daily limit, hours, breaks';

  @override
  String get tabApps => 'Apps';

  @override
  String get tabAppsHint => 'Limits and permissions';

  @override
  String tabTasksWaiting(int count) {
    return '$count waiting for approval';
  }

  @override
  String get tabProfile => 'Profile';

  @override
  String get tabProfileHint => 'Windows account, shared account';

  @override
  String get todayEveryone => 'Today, everyone';

  @override
  String get todayLeft => 'Time left today';

  @override
  String get todayPlain => 'Today';

  @override
  String todayUsed(String used) {
    return '$used used';
  }

  @override
  String todayUsedOf(String used, String limit) {
    return '$used used, daily limit $limit';
  }

  @override
  String get last7 => 'Last 7 days';

  @override
  String get last7Unit => 'In hours';

  @override
  String get last7Open => 'Weekly details';

  @override
  String get topToday => 'Most used today';

  @override
  String get generalTitle => 'General settings';

  @override
  String generalOf(String device) {
    return '$device: general settings';
  }

  @override
  String get timeGroup => 'Daily time';

  @override
  String get hoursGroup => 'Hours and breaks';

  @override
  String get perDayTitle => 'Time by day';

  @override
  String get appsLimited => 'Limited apps';

  @override
  String get appsToday => 'Used today: tap to set a limit';

  @override
  String get appsExempt => 'Not counted';

  @override
  String get appsGate => 'Which apps can open?';

  @override
  String get earnedToday => 'Time earned today';

  @override
  String get profilePerson => 'Person';

  @override
  String get profileAccount => 'Windows account';

  @override
  String get linkedAccounts => 'Their own Windows account';

  @override
  String get linkedNone => 'Not selected';

  @override
  String get linkedHint => 'Link it to count their time there too';

  @override
  String giveWhere(String device) {
    return 'On $device, for today only';
  }

  @override
  String get giveCustom => 'Custom time';

  @override
  String get giveCustomHint => 'Choose the hours and minutes';

  @override
  String giveTime(String time) {
    return 'Give $time';
  }

  @override
  String get giveNothing => 'Choose a time first';

  @override
  String giveDay(int n) {
    return '$n day';
  }

  @override
  String get askGive => 'Give';

  @override
  String doneAt(String where, String what) {
    return '$where: $what';
  }

  @override
  String get doneSaved => 'saved';

  @override
  String doneGiven(String time) {
    return '$time given';
  }

  @override
  String get donePaused => 'paused';

  @override
  String get doneResumed => 'resumed';

  @override
  String get doneDenied => 'request denied';

  @override
  String get doneAllowed => 'allowed';

  @override
  String get doneBlocked => 'blocked';

  @override
  String get doneRemoved => 'removed';

  @override
  String get balanceTimeLabel => 'Time';

  @override
  String get pickDay => 'Day';

  @override
  String get pickMonth => 'Month';

  @override
  String get pickYear => 'Year';

  @override
  String get holidayFirst => 'First day';

  @override
  String get holidayLast => 'Last day';

  @override
  String get personMore => 'Other settings';

  @override
  String get personMoreHint => 'Tasks, breaks, profile and report';

  @override
  String get personSetLimit => 'Set a time limit';

  @override
  String get personNone => 'None';

  @override
  String get quickGiveOther => 'Give another amount';

  @override
  String get lendTitle => 'Someone else uses this account too';

  @override
  String get lendHint =>
      'Tap when you hand it over, and their time and rules apply. Your time isn\'t counted.';

  @override
  String get lendAlone =>
      'Tap \"Hand over\" when you give it. If you forget, no limits apply';

  @override
  String lendTotal(String name, String accounts) {
    return 'Time in $accounts is counted together for $name';
  }

  @override
  String get lendWho => 'Who uses this account?';

  @override
  String get lendWhoHint =>
      'If they have their own account, choose it, and time on both accounts is counted together.';

  @override
  String get lendOwnAccount => 'Counted together with their own account';

  @override
  String get lendNew => 'New person';

  @override
  String get lendNewHint => 'They have no account on this computer';

  @override
  String get lendDone => 'set up';

  @override
  String get lendGive => 'Hand over';

  @override
  String get lendBack => 'Take back';

  @override
  String get lendOn => 'handed over';

  @override
  String get lendOff => 'taken back';

  @override
  String get lendTo => 'Who are you handing this computer to?';

  @override
  String get lendToHint => 'That person\'s time starts when you choose them.';

  @override
  String get lendOther => 'Hand to someone else';

  @override
  String get lendYou => 'You\'re using it';

  @override
  String get lendYouOff =>
      'Your time isn\'t counted. If you don\'t tap when you hand it over, no limit applies.';

  @override
  String get lendYouNew =>
      'The time and rules of the person you hand it to will apply.';

  @override
  String lendUsing(String name) {
    return '$name is using it';
  }

  @override
  String get lendUsingAny => 'Someone else is using it';

  @override
  String get lendNoLimit => 'No time limit, usage is counted.';

  @override
  String get lendStop => 'Are you the only one using this account now?';

  @override
  String get lendStopBody =>
      'Your time isn\'t counted and that person\'s rules don\'t apply in this account. The time and rules in their own account stay.';

  @override
  String get lendStopConfirm => 'Only me';

  @override
  String get supervised => 'People I supervise';

  @override
  String get windowsAccounts => 'Windows accounts';

  @override
  String get personAdded => 'added';

  @override
  String get personAccount => 'Their own Windows account, if any';

  @override
  String get personAccountMoves =>
      'This account\'s limits, today\'s time and history move to the person.';

  @override
  String get personAccountDims =>
      'When time is up the screen goes black instead of locking.';

  @override
  String get personAccountOld =>
      'To link an account with a limit, update Digital balance first.';

  @override
  String get personNoAgeHint =>
      'Choose an age to get a suggested daily time. Otherwise no limit is set.';

  @override
  String get personSchool => 'School day';

  @override
  String get personFree => 'Weekend';

  @override
  String get personLink => 'Link';

  @override
  String personLinkTitle(String account, String name) {
    return 'Link $account to $name?';
  }

  @override
  String get personLinkBody =>
      'This account\'s limits, today\'s time and history move to the person. If both have the same limit, the person\'s stays, and the screen goes black when time is up.';

  @override
  String get personUnlink => 'Unlink';

  @override
  String personUnlinkTitle(String account, String name) {
    return 'Unlink $account from $name?';
  }

  @override
  String get personUnlinkBody =>
      'The person\'s limits no longer apply in this account. Their time and history stay with them.';

  @override
  String personAccountOf(String name) {
    return '$name: their own Windows account';
  }

  @override
  String get phoneLimitDaily => 'Daily time';

  @override
  String get phoneLimitAllDay => 'All day';

  @override
  String get phoneLimitApps => 'Always allowed apps';

  @override
  String get phoneLimitAppsHint => 'Not counted, and open after time is up';

  @override
  String get phoneLimitFree => 'No limit today';

  @override
  String get phoneLimitGive => 'Give the phone more time';

  @override
  String get phoneLimitHoursNote =>
      'The phone can only be used between these times.';

  @override
  String get phoneLimitOff => 'Time limits are off on this phone';

  @override
  String get phoneLimitOffHow =>
      'Turn them on from Settings, This device, Child mode on the phone.';

  @override
  String get phoneLimitNoAccess => 'Time is not being counted';

  @override
  String get phoneLimitNoAccessHow =>
      'Turn on accessibility access for Remote Control on the phone.';

  @override
  String get phoneLimitRemote => 'Set the time from another device';

  @override
  String get phoneLimitRemoteHint =>
      'Your paired devices can set a daily limit on this phone';

  @override
  String get phoneChildOldPassword => 'Current password';

  @override
  String get phoneChildWrong => 'Wrong password';

  @override
  String get phoneChildWait => 'Too many attempts, try again later';

  @override
  String phoneLimitOutside(String time) {
    return 'Outside allowed hours, opens at $time';
  }

  @override
  String get sharedTitle => 'Shared time';

  @override
  String get sharedHint =>
      'Time on both computers counts toward one daily limit';

  @override
  String get sharedAdd => 'Add another computer';

  @override
  String get sharedPickComputer => 'Which computer?';

  @override
  String sharedPickPerson(String device) {
    return '$device: which person?';
  }

  @override
  String sharedConfirm(String name) {
    return 'Combine time for $name?';
  }

  @override
  String get sharedConfirmBody => 'Time on both computers is added together.';

  @override
  String sharedConfirmLimit(String time) {
    return 'The daily limit becomes $time on both.';
  }

  @override
  String get sharedJoin => 'Combine';

  @override
  String sharedRemove(String device) {
    return 'Stop sharing time with $device?';
  }

  @override
  String get sharedRemoveBody => 'Each computer then counts only its own time.';

  @override
  String get sharedNow => 'Connected';

  @override
  String get sharedNever => 'Not connected yet';

  @override
  String sharedSeen(String time) {
    return 'Last connected $time';
  }

  @override
  String sharedOff(String device) {
    return '$device can\'t be reached';
  }

  @override
  String sharedOld(String device) {
    return 'Update Digital balance on $device first';
  }

  @override
  String sharedLimitMissed(String device) {
    return 'The new limit wasn\'t changed on: $device. Save it again when it\'s on.';
  }

  @override
  String todayElsewhere(String device, String time) {
    return '$device: $time';
  }

  @override
  String get hoursFree => 'Free';

  @override
  String get hoursTimed => 'Set hours';

  @override
  String get hoursFreeNote => 'No hours are set for this day.';

  @override
  String get hoursSchool => 'School schedule';

  @override
  String get hoursSchoolDone => 'School schedule applied';

  @override
  String get hoursAllFree => 'All free';

  @override
  String get hoursAllFreeDone => 'Every day is free';

  @override
  String get hoursCopy => 'Copy to other days';

  @override
  String get hoursCopyTitle => 'Copy hours';

  @override
  String get hoursCopyAll => 'All';

  @override
  String get hoursCopyDo => 'Copy';

  @override
  String get hoursEdit => 'Time range';

  @override
  String get hoursUndo => 'Undo';

  @override
  String get hoursLeave => 'Leave without saving?';

  @override
  String get hoursLeaveDo => 'Leave';

  @override
  String hoursCopied(String days) {
    return 'Copied: $days';
  }

  @override
  String hoursRemoved(String time) {
    return '$time deleted';
  }

  @override
  String hoursTail(String time) {
    return 'until $time from the day before';
  }

  @override
  String hoursTailNote(String time) {
    return 'The hours of the day before end at $time.';
  }

  @override
  String hoursTooMany(int n) {
    return 'You can save up to $n different time ranges.';
  }

  @override
  String get hoursClosed => 'Closed';

  @override
  String get hoursClosedNote => 'No use at all on this day.';

  @override
  String get hoursClosedNow => 'Outside usage hours';

  @override
  String get hoursAllClosed => 'At least one day must be open.';

  @override
  String hoursClosedDays(String days) {
    return '$days closed';
  }

  @override
  String get homeworkNone => 'No homework';

  @override
  String get homeworkNoneNote => 'No homework time on this day.';

  @override
  String get homeworkRemoveAll => 'Remove all';

  @override
  String get homeworkRemoved => 'Homework times removed';

  @override
  String get phoneLimitHoursUpdate =>
      'Update the app on the phone to change these.';
}
