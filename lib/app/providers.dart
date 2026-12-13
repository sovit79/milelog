import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_database.dart';
import '../data/saved_place_dao.dart';
import '../data/tax_rate_dao.dart';
import '../data/trip_dao.dart';
import '../data/trip_repository.dart';
import '../domain/onboarding/savings_estimate.dart';
import '../platform/foreground_tracking_service.dart';
import '../platform/permission_gateway.dart';
import '../domain/tax/deduction_calculator.dart';
import '../domain/tax/irs_rates.dart';
import '../domain/tax/tax_rate.dart';
import '../domain/tracking/tracking_enums.dart';

// ---------------------------------------------------------------- platform

/// Hacky-looking tools that must never appear in a release or a store
/// screenshot. Overridable, so screenshot tests can hide them.
final debugToolsProvider = Provider<bool>((ref) => kDebugMode);

/// Injected in `main()` after `SharedPreferences.getInstance()`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// Created lazily: screens that never touch the database (onboarding, paywall)
/// must not pay for opening SQLite on cold start.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final tripDaoProvider = Provider<TripDao>((ref) => ref.watch(databaseProvider).tripDao);
final savedPlaceDaoProvider =
    Provider<SavedPlaceDao>((ref) => ref.watch(databaseProvider).savedPlaceDao);
final taxRateDaoProvider =
    Provider<TaxRateDao>((ref) => ref.watch(databaseProvider).taxRateDao);

// ---------------------------------------------------------------- platform

/// Overridden in tests with a fake, so the onboarding flow never calls into the
/// OS during a widget test.
final permissionGatewayProvider =
    Provider<PermissionGateway>((ref) => PlatformPermissionGateway());

final liveRecordingServiceProvider =
    Provider<LiveRecordingService>((ref) => ForegroundRecordingService());

// ---------------------------------------------------------------- tax rates

/// Published IRS windows. Remote-updatable; falls back to the bundled seed when
/// the table hasn't loaded yet so the UI never shows a blank deduction.
final taxCalendarProvider = FutureProvider<TaxRateCalendar>((ref) async {
  final dao = ref.watch(taxRateDaoProvider);
  final rows = await dao.all();
  if (rows.isEmpty) return IrsRates.defaultCalendar;
  return TaxRateCalendar(rows
      .map((r) => TaxRatePeriod(
            effectiveFrom: r.effectiveFrom,
            effectiveTo: r.effectiveTo,
            businessRate: r.businessRate,
            medicalRate: r.medicalRate,
            charityRate: r.charityRate,
            source: r.source,
          ))
      .toList());
});

final deductionCalculatorProvider = Provider<DeductionCalculator>((ref) {
  final calendar =
      ref.watch(taxCalendarProvider).valueOrNull ?? IrsRates.defaultCalendar;
  return DeductionCalculator(calendar);
});

final tripRepositoryProvider = Provider<TripRepository>((ref) => TripRepository(
      dao: ref.watch(tripDaoProvider),
      places: ref.watch(savedPlaceDaoProvider),
      calculator: ref.watch(deductionCalculatorProvider),
    ));

// ---------------------------------------------------------------- trips

final recentTripsProvider = StreamProvider<List<TripRow>>(
  (ref) => ref.watch(tripDaoProvider).watchRecent(limit: 400),
);

/// Free-tier meter: how many drives this calendar month.
final monthTripCountProvider = StreamProvider<int>((ref) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month);
  final end = DateTime(now.year, now.month + 1);
  return ref.watch(tripDaoProvider).watchCountInRange(start, end);
});

/// Everything the home screen needs, computed once per emission.
class YearSummary {
  const YearSummary({
    required this.year,
    required this.businessMiles,
    required this.deductionUsd,
    required this.businessTrips,
    required this.unclassifiedCount,
  });

  final int year;
  final double businessMiles;
  final double deductionUsd;
  final int businessTrips;
  final int unclassifiedCount;

  static const empty = YearSummary(
    year: 2026,
    businessMiles: 0,
    deductionUsd: 0,
    businessTrips: 0,
    unclassifiedCount: 0,
  );
}

final yearSummaryProvider = Provider<YearSummary>((ref) {
  final trips = ref.watch(recentTripsProvider).valueOrNull ?? const <TripRow>[];
  final year = DateTime.now().year;
  var miles = 0.0;
  var money = 0.0;
  var biz = 0;
  var unclassified = 0;
  for (final t in trips) {
    if (t.startedAt.year != year) continue;
    if (t.category == TripCategory.unclassified) unclassified++;
    if (t.category == TripCategory.business) {
      biz++;
      miles += t.distanceMiles;
      money += t.deductionUsd;
    }
  }
  return YearSummary(
    year: year,
    businessMiles: miles,
    deductionUsd: money,
    businessTrips: biz,
    unclassifiedCount: unclassified,
  );
});

// ---------------------------------------------------------------- onboarding

const onboardingCompletedKey = 'onboarding.completed_at';
const onboardingProfileKey = 'onboarding.profile';
const onboardingWeeklyMilesKey = 'onboarding.weekly_miles';

final onboardingCompletedProvider =
    NotifierProvider<OnboardingCompletedNotifier, bool>(OnboardingCompletedNotifier.new);

class OnboardingCompletedNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getString(onboardingCompletedKey) != null;

  Future<void> complete({required DriverProfile profile, required int weeklyMiles}) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(onboardingCompletedKey, DateTime.now().toIso8601String());
    await prefs.setString(onboardingProfileKey, profile.name);
    await prefs.setInt(onboardingWeeklyMilesKey, weeklyMiles);
    state = true;
  }

  Future<void> reset() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(onboardingCompletedKey);
    state = false;
  }
}

/// Saved answers, so a later "improve my estimate" screen can reuse them.
({DriverProfile? profile, int? weeklyMiles}) readOnboardingAnswers(SharedPreferences prefs) {
  final profileName = prefs.getString(onboardingProfileKey);
  DriverProfile? profile;
  for (final p in DriverProfile.values) {
    if (p.name == profileName) profile = p;
  }
  return (profile: profile, weeklyMiles: prefs.getInt(onboardingWeeklyMilesKey));
}

/// Debug helper for a fresh DB: writes a handful of plausible drives so the
/// home screen can be reviewed without a real car.
Future<void> seedSampleTrips(WidgetRef ref) async {
  final repo = ref.read(tripRepositoryProvider);
  final now = DateTime.now();
  const samples = [
    (daysAgo: 0, miles: 18.4, from: 'Home', to: 'Client visit', business: true),
    (daysAgo: 0, miles: 6.2, from: 'Client visit', to: 'Home', business: false),
    (daysAgo: 1, miles: 42.7, from: 'Office', to: 'Airport', business: true),
    (daysAgo: 2, miles: 11.9, from: 'Home', to: 'Grocery store', business: false),
    (daysAgo: 3, miles: 27.3, from: 'Home', to: 'Job site', business: true),
  ];
  for (final s in samples) {
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: s.daysAgo, hours: 3));
    await repo.addManualTrip(
      startedAt: start,
      endedAt: start.add(Duration(minutes: (s.miles * 2).round())),
      distanceMiles: s.miles,
      category: s.business ? TripCategory.business : TripCategory.personal,
      purposeNote: '${s.from} → ${s.to}',
    );
  }
}

/// Delete every trip (account-deletion path / testing).
Future<void> wipeTrips(WidgetRef ref) async {
  final db = ref.read(databaseProvider);
  await db.delete(db.trips).go();
}
