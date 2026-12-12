import 'tax_rate.dart';

/// One priced trip.
class TripDeduction {
  const TripDeduction({
    required this.miles,
    required this.amountUsd,
    required this.slices,
    required this.usedFallbackRate,
  });

  final double miles;
  final double amountUsd;
  final List<RateSlice> slices;

  /// True when part of the trip had no published rate for its date and we had
  /// to borrow the nearest window.
  final bool usedFallbackRate;

  /// Effective cents-per-mile actually applied.
  double get effectiveRate => miles <= 0 ? 0 : amountUsd / miles;
}

/// Prices business miles. All money is rounded to whole cents at the end, not
/// per slice, so the sum of a split trip never drifts by a cent.
class DeductionCalculator {
  const DeductionCalculator(this.calendar);

  final TaxRateCalendar calendar;

  TripDeduction forTrip({
    required DateTime startedAt,
    required DateTime endedAt,
    required double miles,
  }) {
    final slices = calendar.slice(start: startedAt, end: endedAt, miles: miles);
    var total = 0.0;
    var fallback = false;
    for (final s in slices) {
      total += s.deduction;
      if (s.period == null) fallback = true;
    }
    return TripDeduction(
      miles: miles,
      amountUsd: _round2(total),
      slices: slices,
      usedFallbackRate: fallback,
    );
  }

  /// Deduction for a trip using a single instant (used by imports that only
  /// carry a date).
  TripDeduction forDate({required DateTime at, required double miles}) =>
      forTrip(startedAt: at, endedAt: at, miles: miles);

  /// Sum of already-priced trips, in cents-safe integer math.
  double totalUsd(Iterable<double> amounts) {
    var cents = 0;
    for (final a in amounts) {
      cents += (a * 100).round();
    }
    return cents / 100;
  }

  static double _round2(double v) => (v * 100).roundToDouble() / 100;
}
