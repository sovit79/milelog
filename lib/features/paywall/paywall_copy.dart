/// Paywall copy. Kept separate from layout so the offer can be rewritten
/// without touching widgets, and so every claim is reviewable in one screen.
class PaywallCopy {
  const PaywallCopy._();

  static const kicker = 'MILELOG PRO';
  static const headline = 'Stop paying \$140 a year\nto log your miles.';

  static const subtitle =
      'MileLog records every drive in the background, sorts business from '
      'personal in one swipe, and gives your accountant an IRS-ready report.';

  static const freeTierNote =
      '40 drives a month are free, forever. Pro removes the limit and unlocks '
      'exports.';

  static const plans = <PaywallPlan>[
    PaywallPlan(
      id: 'annual',
      title: 'Yearly',
      price: '\$29.99 / year',
      perMonth: 'about \$2.50 a month',
      badge: 'BEST VALUE · SAVE 50%',
      isDefault: true,
    ),
    PaywallPlan(
      id: 'monthly',
      title: 'Monthly',
      price: '\$4.99 / month',
      perMonth: 'cancel any time',
      badge: null,
      isDefault: false,
    ),
  ];

  static const cta = 'Start 7-day free trial';
  static const ctaNote =
      '7 days free, then \$29.99 a year. Cancel any time.';
  static const ctaNoTrial = 'Subscribe';

  static const finePrint =
      'Payment is charged to your store account at confirmation. The '
      'subscription renews automatically unless cancelled at least 24 hours '
      'before the period ends. Manage or cancel in your store account settings.';

  static const features = <PaywallFeature>[
    PaywallFeature(
      icon: 'background',
      title: 'Never misses a drive',
      body: 'Vehicle activity, car Bluetooth and speed are all watched, so a '
          'drive still gets recorded when one signal dies.',
    ),
    PaywallFeature(
      icon: 'swipe',
      title: 'Classify in one second',
      body: 'Swipe right for business, left for personal. Saved places and '
          'usual hours can classify themselves.',
    ),
    PaywallFeature(
      icon: 'report',
      title: 'CPA-ready reports',
      body: 'Date, route, miles and the exact IRS rate for each day — PDF and '
          'CSV, emailed straight from your phone.',
    ),
    PaywallFeature(
      icon: 'noads',
      title: 'No ads, no insurance upsells',
      body: 'You pay for the app. Nobody pays us to sell you anything else.',
    ),
  ];

  static const comparison = <(String, String)>[
    ('MileIQ yearly', '\$140'),
    ('MileLog yearly', '\$29.99'),
    ('You keep', '\$110 a year'),
  ];

  static const faq = <(String, String)>[
    (
      'What counts as a business drive?',
      'Anything driven for work: client visits, deliveries, showings, job '
          'sites, driving between two work locations. Commuting to a regular '
          'office usually does not count.',
    ),
    (
      'What happens if I cancel?',
      'You keep every trip already recorded and can export them for 30 days '
          'after cancelling. Nothing is held hostage.',
    ),
    (
      'Do you sell my location data?',
      'No. Routes stay on your phone and are only uploaded if you turn on '
          'backup. We never sell or share location data with advertisers.',
    ),
    (
      'Can I delete my account and data?',
      'Yes, from Settings in two taps. Everything is deleted within 30 days.',
    ),
  ];

  static const restore = 'Restore purchase';
  static const terms = 'Terms';
  static const privacy = 'Privacy';
  static const close = 'Not now';
}

class PaywallPlan {
  const PaywallPlan({
    required this.id,
    required this.title,
    required this.price,
    required this.perMonth,
    required this.badge,
    required this.isDefault,
  });

  final String id;
  final String title;
  final String price;
  final String perMonth;
  final String? badge;
  final bool isDefault;
}

class PaywallFeature {
  const PaywallFeature({
    required this.icon,
    required this.title,
    required this.body,
  });

  final String icon;
  final String title;
  final String body;
}
