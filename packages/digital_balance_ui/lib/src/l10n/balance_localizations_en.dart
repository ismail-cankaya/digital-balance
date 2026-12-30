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
      'Time is counted while signed in and unlocked. The counter pauses after 5 minutes without input or sound.';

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
    return 'The counter is waiting on $day. If the clock is right, correct the day; counted time isn\'t lost.';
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
      'This person is a Windows administrator and can stop the counter. For the limit to work, change their account to a standard account.';

  @override
  String balanceElevationNote(String admins) {
    return 'While there is a limit, Admin Mode only opens with the password of a Windows administrator account: $admins. Make sure you know its password.';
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
  String get balanceNoApps => 'No apps found';

  @override
  String get balanceAppLockHint =>
      'The screen only locks while this app is in front. Whoever unlocks it has 60 seconds to close the app.';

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
      'All screens go black. Programs aren\'t closed; the computer can be shut down or the account switched from there.';

  @override
  String get balanceAppDimHint =>
      'The screen only goes black while this app is in front. It comes back when another app is opened.';

  @override
  String get balanceSleepHint =>
      'The computer goes to sleep. If woken, it sleeps again after 60 seconds.';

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
  String get balanceHoursHint =>
      'The computer can only be used during the hours you choose';

  @override
  String balanceHoursDialog(String name) {
    return '$name: allowed hours';
  }

  @override
  String get balanceHoursNote =>
      'On the chosen days the computer can only be used during these hours. Days you don\'t choose are unrestricted. The daily limit still applies within these hours.';

  @override
  String get balanceHoursActionLabel => 'When the hours end';

  @override
  String get balanceHoursRemove => 'Remove hours';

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
  String get balanceWindowNoDay => 'Choose at least one day.';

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
      'Others use this account too. When time runs out the screen goes black and opens with the password';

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
      'When time is up all screens go black and a password is asked. After entering it you choose how long to keep the computer open. Enter the password once so we know you remember it; it isn\'t stored.';

  @override
  String get balanceShareTurnOn => 'Turn on';

  @override
  String get balanceShareFirst => 'Make it a shared account first';

  @override
  String balanceShareFirstBody(String name) {
    return '$name is this computer\'s only administrator account. A limit can\'t be set because no other account could unlock it when time is up.\n\nIf you make the account shared, the screen goes black when time is up and asks for a password. You enter it and continue.';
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
    return 'The black screen opens with the Windows password of $account. You can set a separate password';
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
      'Someone who learns the Windows password can\'t change the parent password on this computer. If you lose the phone as well, the password can\'t be reset.';

  @override
  String get balanceParentRemoteOn => 'Limit resetting to the phone';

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
      'Reset with a Windows administrator account. Paired phones are notified.';

  @override
  String get balanceParentForgotRemote =>
      'If you forgot it, reset it from the paired phone.';

  @override
  String get balanceParentProof =>
      'Enter the name and password of a Windows administrator account. The password isn\'t stored.';

  @override
  String get balanceSharedAdminWarning =>
      'While using this account, the person you supervise counts as a Windows administrator and can stop the timer. Giving them their own standard account is the safest option.';

  @override
  String get balanceChildOnly => 'Don\'t count my time';

  @override
  String get balanceChildOnlyHint =>
      'Time only runs when you hand the computer to someone. If you forget to pick the person, no limits are applied';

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
  String get balanceSchoolNight => 'Fill in school night hours';

  @override
  String get balanceSchoolNightHint =>
      'Ends at 20:30 Sunday to Thursday and at 22:00 on Friday and Saturday. You can change the hours afterwards';

  @override
  String get balanceHolidays => 'Holidays';

  @override
  String get balanceHolidayAdd => 'Add holiday';

  @override
  String get balanceHolidayPick => 'First and last day of the holiday';

  @override
  String get balanceHolidayHint =>
      'On holidays, Saturday\'s time and hours apply. The day before a holiday counts as a Friday, the last day before school as a Sunday. Applied to all accounts';

  @override
  String balanceHolidayLong(int days) {
    return 'A holiday can be at most $days days long';
  }

  @override
  String get balanceHolidayOverlap => 'These days overlap with another holiday';

  @override
  String get balanceKidsHint =>
      'Your child, or anyone you want to supervise. Their time and limits are their own';

  @override
  String get balanceKidAdd => 'Add person';

  @override
  String get balanceKidEdit => 'Name and age';

  @override
  String get balanceKidName => 'Name';

  @override
  String get balanceKidAge => 'Age range (optional)';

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
    return '$name. Time is recorded to their profile and their limits are applied';
  }

  @override
  String get balanceKidUserNone =>
      'Not chosen. The account\'s own limits are applied';

  @override
  String get balanceKidLimitNote =>
      'The limit is applied in the account where this person is selected. In a shared account, or if a parent password is set, the black screen opens with the password';

  @override
  String get balanceKidRemoveTitle => 'Delete profile';

  @override
  String get balanceKidRemove => 'Delete';

  @override
  String balanceKidRemoveConfirm(String name) {
    return 'Delete the profile for $name?';
  }

  @override
  String get balanceKidRemoveBody =>
      'Their limits and usage records are deleted too. Their limits will no longer be applied in the linked account';

  @override
  String get balancePreset => 'Suggested settings';

  @override
  String get balancePresetHint =>
      'Time and hours by age; you can change them later';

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
      'This is a starting suggestion, not an official rule. It replaces the current daily time and allowed hours; app limits stay.';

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
      'It is outside the allowed hours. That\'s why the screen may go black or lock.';

  @override
  String get childWhyLimit =>
      'Today\'s time is over. That\'s why the screen may go black or lock. It starts again tomorrow.';

  @override
  String childWhyApp(String app) {
    return 'Today\'s time for $app is over. Other apps stay open.';
  }

  @override
  String get childSeen => 'What can be seen?';

  @override
  String get childSeenApps => 'Which app was open and for how long';

  @override
  String get childSeenAppsHint =>
      'App names and times are kept on this computer for 90 days. A parent can see them on their phone by day and as a weekly summary. They aren\'t sent to any server on the internet';

  @override
  String get childSeenLog => 'Time and rule changes';

  @override
  String get childSeenLogHint =>
      'Time running out, requests for more time and changed rules are kept for 180 days';

  @override
  String get childSeenPhone => 'What a paired phone can do';

  @override
  String get childSeenPhoneHint =>
      'It can open the computer\'s screen, open windows and files. A notice is shown at the top while the screen is being viewed; it may not appear if a parent allowed hiding it in settings. It can also record the screen to a video; the notice always appears while recording';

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
      'The time limit is strong enough that a child can\'t get past it without breaking the computer, but it isn\'t unbreakable. You carry out the steps below; the app doesn\'t change Windows settings.';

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
      'A child using this account can stop the service. Make the account standard';

  @override
  String get protectDoorUac =>
      'Windows permission prompts don\'t ask for a password';

  @override
  String get protectDoorUacHint =>
      'Answering \"Yes\" in the administrator window is enough. You can make it ask for a password with the step below';

  @override
  String protectDoorUnlimited(String account) {
    return '$account has no limit';
  }

  @override
  String get protectDoorUnlimitedHint =>
      'If a child can open this account, no limit is applied. Set a limit or don\'t share the account\'s password';

  @override
  String get protectSteps => 'To make it stronger';

  @override
  String get protectAccount =>
      'A separate standard account for the child (strongest)';

  @override
  String get protectAccountSteps =>
      '1. Windows Settings → Accounts → Other users → Add account.\n2. Leave the account type as \"Standard User\".\n3. Use a strong password on your own account and don\'t share it with the child.\n4. Come back to this page and set a limit on the new account or choose the child\'s profile.';

  @override
  String get protectUac => 'Make Windows permission prompts ask for a password';

  @override
  String get protectUacSteps =>
      'Important on a shared account. If your account has no password, set one first; otherwise this step has no effect.\n1. Type \"cmd\" in Start and choose \"Run as administrator\".\n2. Paste this line:\nreg add HKLM\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Policies\\System /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 1 /f\nTo undo it, use 5 instead of the 1 at the end.';

  @override
  String get protectPhone => 'Don\'t pair the child\'s phone';

  @override
  String get protectPhoneSteps =>
      'A paired phone sees everyone\'s usage on this computer and manages it remotely. If the child\'s phone is paired, remove it under Settings → Devices. Use a screen lock on your own phone.';

  @override
  String get protectSafe => 'Safe Mode and starting another system';

  @override
  String get protectSafeSteps =>
      'In Safe Mode, or in another system started from USB, the limit most likely won\'t work; this wasn\'t tested and sends no notification. A child can get there from Windows\' recovery menu.\n1. Turn on Windows Settings → Privacy & security → Device encryption (or BitLocker) and keep the recovery key to yourself.\n2. Setting a password in the computer\'s BIOS/UEFI makes starting from USB harder. Don\'t forget it; it is hard to recover.';

  @override
  String get protectAlerts =>
      'Your phone is notified if the service stays off for more than 3 minutes or a new Windows account is created. Time while the computer is off or asleep isn\'t counted.';

  @override
  String get quickTitle => 'Quick actions from the phone';

  @override
  String get quickFinger => 'Approve with fingerprint';

  @override
  String get quickFingerHint =>
      'For lock now, resume and give time, this phone\'s fingerprint or screen lock is asked for instead of the password. Don\'t turn this on if your child\'s fingerprint is registered on this phone';

  @override
  String get quickPauseShort => 'Lock now';

  @override
  String get quickPauseHint =>
      'The screen goes black immediately and time doesn\'t run. Ends when you resume or at midnight';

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
    return 'When a closed app comes to the front in $name, the screen goes black; it comes back when another app is opened. Websites aren\'t affected.';
  }

  @override
  String get gateAllowOnly => 'Only apps I allow can open';

  @override
  String get gateAllowOnlyHint =>
      'Apps not in the list don\'t open. The desktop, File Explorer, Settings and Windows\' own tools stay open';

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
      'Apps installed now can open. Apps added later open once you allow them; the child asks from the black screen and the request comes to your phone';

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
      'If you allow it, it opens; if not, it is added to the blocked apps';

  @override
  String get gateDeny => 'Block';

  @override
  String get childGateNew => 'A new app opens when a parent allows it';

  @override
  String get childGateAsked => 'Permission requested, waiting for an answer';

  @override
  String get categoryTitle => 'App categories';

  @override
  String get categoryNavHint => 'Games, video, chat, study';

  @override
  String get categoryHint =>
      'Time set on a category is shared by all apps in it. Categories are guessed; if one is wrong, tap the app to correct it. Applies to all accounts. Games and videos opened in a browser count toward the browser\'s time.';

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
  String homeworkDialog(String name) {
    return '$name: homework time';
  }

  @override
  String get homeworkNote =>
      'During these hours only apps in the Study category, File Explorer and Settings open; everything else goes black. If homework needs a browser, set the browser to Study on the App categories page.';

  @override
  String get homeworkRemove => 'Remove homework time';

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
      'The Digital balance service wasn\'t running while the computer was on. Usage during that time isn\'t in this summary';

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
  String get breaksHint =>
      'Reminder or mandatory break after a long time at the screen';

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
      'The screen is black during the break; it is announced one minute ahead. The parent password ends the break. When off, there is only a reminder';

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
      'Time earned by finishing tasks. The child says “I\'m done” on the computer; once you approve, the time is added to that day\'s limit.';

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
      'Set a daily time first; earned time is added to it';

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
      'Some computers couldn\'t be read; the total may be incomplete.';

  @override
  String get allBalanceSeparate =>
      'Accounts with the same name are added up. Each computer has its own limit: when time is up on one, it continues on the other. To limit the total, split the time between computers.';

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
      'Applies time limits on this computer. Install it only on the computer you want to limit.';

  @override
  String get setupWaiting =>
      'The earlier limits aren\'t applied right now. Installing moves the settings, profiles and times as they are.';

  @override
  String get setupStopped =>
      'Digital balance isn\'t running; limits aren\'t applied. Restart the computer.';

  @override
  String get setupMismatch =>
      'Digital balance and the app have incompatible versions; limits aren\'t applied. Update both.';

  @override
  String get setupInstallTitle => 'Install Digital balance?';

  @override
  String get setupUpdateTitle => 'Update Digital balance?';

  @override
  String setupInstallBody(String version) {
    return 'Version $version is downloaded from GitHub, verified and installed. Windows asks for administrator approval.';
  }

  @override
  String get setupInstallEffect =>
      'Installing doesn\'t add new limits; any earlier limits are applied again.';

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
      'Limits, profiles and usage times on this computer are deleted. The parent password stays.';

  @override
  String get setupRemoveYes => 'Remove';

  @override
  String get setupRemoveFailed => 'Couldn\'t remove Digital balance';

  @override
  String get setupCancelled => 'Not approved; nothing changed.';

  @override
  String get setupOffline =>
      'Couldn\'t download. Check the internet connection.';

  @override
  String get setupMissing => 'This version wasn\'t found on the download page.';

  @override
  String get setupUntrusted =>
      'The downloaded file isn\'t the expected one; it wasn\'t installed.';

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
      'Once on, only the apps you choose and the phone (calls, emergency calls) can be used. A password is needed to leave.';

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
  String get phoneChildTimeHint =>
      'Only runs while the screen is on; apps close when it ends';

  @override
  String get phoneChildNoLimit => 'Unlimited';

  @override
  String get phoneChildPassword => 'Child mode password';

  @override
  String get phoneChildPasswordSet => 'Set; tap to change';

  @override
  String get phoneChildPasswordNone => 'Not set';

  @override
  String get phoneChildPasswordRule =>
      '4–12 digits. Choose something different from the phone\'s screen lock.';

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
      'If you forget the password, start the phone in safe mode and turn off Remote Control\'s accessibility permission. A child who knows this can do it too; the mode isn\'t an unbreakable lock.';

  @override
  String get phoneChildGrant => 'Grant';

  @override
  String get phoneChildSearch => 'Search apps or windows';

  @override
  String get phoneChildError =>
      'Something went wrong. Try again; if it keeps happening, restart the app.';

  @override
  String get personEveryone => 'Everyone';

  @override
  String get personPick => 'Whose time?';

  @override
  String personPickHint(String device) {
    return 'People on $device';
  }

  @override
  String get personList => 'People';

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
  String get earnedHint => 'From approved tasks';

  @override
  String get profilePerson => 'Person';

  @override
  String get profileAccount => 'Windows account';

  @override
  String get linkedAccounts => 'Windows account in use';

  @override
  String get linkedNone => 'Not selected';

  @override
  String get linkedHint =>
      'Pick their own account if they have one; time on both counts as one total';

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
  String get supervised => 'People I supervise';

  @override
  String get windowsAccounts => 'Windows accounts';

  @override
  String get personAdded => 'added';

  @override
  String get personAccount => 'Their own Windows account (if any)';

  @override
  String get personAccountHint =>
      'Limits on that account move to this person. When you hand them this computer, time counts as one total.';

  @override
  String personAccountOf(String name) {
    return '$name: their own Windows account';
  }

  @override
  String get balanceKidAgeHint =>
      'The age stays on this computer and your paired devices and is never sent to the internet. It is used for suggested times.';

  @override
  String get lendWho => 'Who are you giving this computer to?';

  @override
  String get lendFirstHint =>
      'The person\'s time and rules apply, and your own time isn\'t counted. Your password is asked for once, the first time.';

  @override
  String get lendHint =>
      'You are using it now and your time isn\'t counted. If you forget to pick the person when handing it over, no limits apply.';

  @override
  String get lendAccountHint =>
      'The limits on their own account apply here too';

  @override
  String get lendConfirm => 'Continue';

  @override
  String lendOwnLimit(String account) {
    return '$account has its own limit';
  }

  @override
  String lendOwnLimitBody(String name) {
    return 'From now on, the rules of the person you hand it to apply on this account instead; now $name. No limits apply while you use it.';
  }

  @override
  String get lendUsing => 'Someone else has the computer';

  @override
  String lendUsingBy(String name) {
    return '$name is using it';
  }

  @override
  String get lendUsingHint =>
      'Their time is running and their rules apply. Taking it back needs a password';

  @override
  String get lendBack => 'Take it back';

  @override
  String get lendOn => 'is using it now';

  @override
  String get lendOff => 'taken back';

  @override
  String get lendStopTitle => 'I hand this account to others';

  @override
  String get lendStopHint => 'Turn this off and the account is only yours';

  @override
  String lendStop(String account) {
    return 'Stop handing over $account?';
  }

  @override
  String get lendStopBody =>
      'The rules of the people you supervise won\'t apply on this account. Their profiles, time and own accounts stay.';

  @override
  String get lendStopConfirm => 'Turn off';
}
