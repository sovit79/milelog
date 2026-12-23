/// Every string the onboarding flow shows, in one file so copy can be reviewed
/// and translated without touching layout code.
class OnboardingCopy {
  const OnboardingCopy._();

  // Step 1 — welcome
  static const welcomeKicker = 'AUTOMATIC MILEAGE LOG';
  static const welcomeTitle = 'Every business mile\nis money back.';
  static const welcomeSubtitle =
      'MileLog records your drives in the background, sorts business from '
      'personal in one swipe, and hands your accountant an IRS-ready report.';
  static const welcomeBullets = <String>[
    'No start or stop buttons — it just knows',
    'One swipe: business or personal',
    'Export PDF + CSV for your tax return',
  ];
  static const welcomeCta = 'See what I would save';

  // Step 2 — who's driving
  static const profileKicker = 'ABOUT YOUR DRIVING';
  static const profileTitle = 'What do you drive for?';
  static const profileSubtitle =
      'This only sets your starting estimate. You can change it any time.';
  static const weeklyMilesLabel = 'About how many business miles in a typical week?';
  static const profileCta = 'Continue';

  // Step 3 — the estimate
  static const estimateKicker = 'YOUR 2026 ESTIMATE';
  static const estimateTitle = 'What your business miles\nare worth this year.';
  static const estimateCta = 'Start tracking my miles';
  static const estimateDisclaimer =
      'An estimate, not tax advice. Your real deduction depends on the miles '
      'you actually drive for work and on your filing situation.';

  // Step 4 — permissions
  static const permissionKicker = 'ONE LAST THING';
  static const permissionTitle = 'Three settings stand between you and never '
      'missing a drive.';
  static const permissionSubtitle =
      'Background tracking only works if the phone is allowed to keep the app '
      'alive. All of these live in the system settings app.';
  static const permissionLocationTitle = 'Location: always';
  static const permissionLocationBody =
      'Choose "Allow all the time". If you pick "While using the app", drives '
      'that start while the app is closed are never recorded.';
  static const permissionBatteryTitle = 'Battery: unrestricted';
  static const permissionBatteryBody =
      'Samsung, Xiaomi, Oppo and Huawei kill background apps after a few hours. '
      'Set the app to "Unrestricted" / "Don\'t optimize" so it survives.';
  static const permissionNotificationsTitle = 'Notifications: on';
  static const permissionNotificationsBody =
      'Shows live miles in the status bar while a drive is recording. It is '
      'the only way to know tracking is alive.';
  static const permissionCta = 'I am ready to drive';
  static const permissionSkip = 'Do this later';

  static const openSettings = 'Open system settings';
  static const openSettingsHint =
      'Open system settings, then set Location to "Allow all the time" for '
      'MileLog. This screen cannot be changed from inside the app.';
}
