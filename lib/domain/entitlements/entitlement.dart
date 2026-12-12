/// Where an entitlement came from. Kept in the model because "restored" and
/// "debug" need to be distinguishable in the UI and in logs.
enum EntitlementSource { none, debug, store, restored }

enum Plan { free, pro }

/// What the user is allowed to do right now. Deliberately separate from the
/// paywall UI and from RevenueCat: the store SDK will only ever write this.
class Entitlement {
  const Entitlement({
    this.plan = Plan.free,
    this.expiresAt,
    this.source = EntitlementSource.none,
  });

  final Plan plan;

  /// Null for lifetime / no-expiry. A past date means expired even if the plan
  /// still says pro (offline phone that missed a renewal).
  final DateTime? expiresAt;
  final EntitlementSource source;

  static const free = Entitlement();

  bool isActiveAt(DateTime now) {
    if (plan != Plan.pro) return false;
    final expiry = expiresAt;
    return expiry == null || expiry.isAfter(now);
  }

  bool get isPro => plan == Plan.pro;

  Entitlement copyWith({Plan? plan, DateTime? expiresAt, EntitlementSource? source}) =>
      Entitlement(
        plan: plan ?? this.plan,
        expiresAt: expiresAt ?? this.expiresAt,
        source: source ?? this.source,
      );

  @override
  String toString() => 'Entitlement(${plan.name}, expires: $expiresAt, ${source.name})';
}

/// The free tier, in one place so the copy, the gate and the tests cannot drift.
class FreeLimits {
  const FreeLimits._();

  /// Drives recorded per calendar month on the free plan.
  static const int tripsPerMonth = 40;
}

/// Every rule about what is allowed, as pure functions.
class EntitlementRules {
  const EntitlementRules._();

  /// A drive may start. A drive already in progress always finishes and saves —
  /// losing a drive the user actually made is worse than a soft paywall.
  static bool canStartTrip({
    required Entitlement entitlement,
    required int tripsThisMonth,
    required DateTime now,
  }) {
    if (entitlement.isActiveAt(now)) return true;
    return tripsThisMonth < FreeLimits.tripsPerMonth;
  }

  /// Exports are the paid feature: the data is always yours, the paperwork is not.
  static bool canExport(Entitlement entitlement, DateTime now) =>
      entitlement.isActiveAt(now);

  static bool canClassify(Entitlement entitlement, DateTime now) =>
      entitlement.isActiveAt(now);

  static int remaining({required Entitlement entitlement, required int tripsThisMonth}) {
    if (entitlement.isPro) return -1;
    final left = FreeLimits.tripsPerMonth - tripsThisMonth;
    return left < 0 ? 0 : left;
  }

  /// One line the UI can show verbatim.
  static String statusLine({
    required Entitlement entitlement,
    required int tripsThisMonth,
    required DateTime now,
  }) {
    if (entitlement.isActiveAt(now)) return 'Pro · unlimited drives and exports';
    final left = remaining(entitlement: entitlement, tripsThisMonth: tripsThisMonth);
    if (left == 0) {
      return 'Free limit reached · exports need Pro';
    }
    return 'Free plan · $left of ${FreeLimits.tripsPerMonth} drives left this month';
  }
}
