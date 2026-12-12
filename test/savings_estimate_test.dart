import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/onboarding/savings_estimate.dart';
import 'package:milelog/domain/tax/irs_rates.dart';

void main() {
  final calendar = IrsRates.defaultCalendar;

  test('500 miles a week for 48 weeks is 24,000 business miles', () {
    final est = estimateSavings(weeklyMiles: 500, calendar: calendar);
    expect(est.annualBusinessMiles, 24000);
    expect(est.workingWeeks, 48);
  });

  test('deduction uses the blended 2026 rate, not one half-year rate', () {
    final est = estimateSavings(weeklyMiles: 500, calendar: calendar);
    expect(est.blendedRate, closeTo(calendar.blendedRateForYear(2026), 1e-9));
    expect(est.deductionUsd,
        closeTo((24000 * calendar.blendedRateForYear(2026) * 100).round() / 100, 0.02));
    // 24,000 mi at ~74.3c should land near $17.8k.
    expect(est.deductionUsd, inInclusiveRange(17000, 18500));
  });

  test('tax saved is deduction x assumed bracket', () {
    final est = estimateSavings(weeklyMiles: 250, calendar: calendar, marginalRate: 0.22);
    expect(est.estimatedTaxSavedUsd, closeTo(est.deductionUsd * 0.22, 0.02));
  });

  test('zero miles is zero dollars, never NaN', () {
    final est = estimateSavings(weeklyMiles: 0, calendar: calendar);
    expect(est.annualBusinessMiles, 0);
    expect(est.deductionUsd, 0);
  });
}
