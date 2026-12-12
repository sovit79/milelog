import 'tax_rate.dart';

/// The IRS numbers the app ships with. Every row is a plain value, not a
/// constant baked into logic, because `tax_rates` is refreshed remotely.
///
/// Only windows we can cite are seeded. Anything else stays absent and the
/// calculator marks the trip as "rate fallback" instead of inventing a number.
class IrsRates {
  const IrsRates._();

  /// 2026 standard mileage, per the IRS mid-year revision:
  /// H1 = 72.5 cents/mile, H2 = 76.0 cents/mile.
  /// Verify the notice number against irs.gov before store submission.
  static const double business2026H1 = 0.725;
  static const double business2026H2 = 0.76;

  static List<TaxRatePeriod> seed2026() => [
        TaxRatePeriod(
          effectiveFrom: DateTime.utc(2026, 1, 1),
          effectiveTo: DateTime.utc(2026, 7, 1),
          businessRate: business2026H1,
          source: 'IRS 2026 standard mileage — H1',
        ),
        TaxRatePeriod(
          effectiveFrom: DateTime.utc(2026, 7, 1),
          effectiveTo: DateTime.utc(2027, 1, 1),
          businessRate: business2026H2,
          source: 'IRS 2026 standard mileage — H2',
        ),
      ];

  static TaxRateCalendar get defaultCalendar => TaxRateCalendar(seed2026());
}
