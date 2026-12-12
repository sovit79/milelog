import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/onboarding/savings_estimate.dart';
import '../../domain/tax/irs_rates.dart';
import '../../domain/tax/tax_rate.dart';

/// Pricing + limits that the paywall and the recorder both read.
///
/// The $140 figure is the competitor's published annual price at the time of
/// writing; the paywall labels it "as of Jan 2026" so it stays honest if they
/// raise it again.
class FreeTier {
  const FreeTier._();

  static const int freeTripsPerMonth = 40;
  static const double annualPriceUsd = 29.99;
  static const double monthlyPriceUsd = 4.99;
  static const int trialDays = 7;
  static const double competitorAnnualUsd = 140;

  static double get annualPerMonth => annualPriceUsd / 12;
  static double get savedVsCompetitor => competitorAnnualUsd - annualPriceUsd;
  static int get percentCheaper =>
      (((competitorAnnualUsd - annualPriceUsd) / competitorAnnualUsd) * 100).round();

  static bool canRecord({required bool isPro, required int tripsThisMonth}) =>
      isPro || tripsThisMonth < freeTripsPerMonth;

  static int remaining({required bool isPro, required int tripsThisMonth}) =>
      isPro ? -1 : (freeTripsPerMonth - tripsThisMonth).clamp(0, freeTripsPerMonth);
}

/// Live estimate for the onboarding "you are leaving money on the road" screen.
///
/// Uses the bundled seed rates on purpose: onboarding runs before the remote
/// rate refresh exists, and the estimate must render without touching SQLite.
final savingsEstimateProvider = Provider.family<SavingsEstimate, int>((ref, weeklyMiles) {
  return estimateSavings(
    weeklyMiles: weeklyMiles,
    calendar: IrsRates.defaultCalendar,
  );
});

/// Convenience for widgets that only need "does this year have a rate yet".
bool yearHasRate(TaxRateCalendar calendar, int year) =>
    calendar.blendedRateForYear(year) > 0;
