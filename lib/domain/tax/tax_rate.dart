import 'dart:math' as math;

/// One IRS standard-mileage rate window.
class TaxRatePeriod {
  const TaxRatePeriod({
    required this.effectiveFrom,
    required this.effectiveTo,
    required this.businessRate,
    this.medicalRate,
    this.charityRate,
    this.source,
  });

  /// Inclusive start of the window.
  final DateTime effectiveFrom;

  /// Exclusive end. Null = open-ended (the newest published window).
  final DateTime? effectiveTo;

  /// Dollars per mile for business use.
  final double businessRate;
  final double? medicalRate;
  final double? charityRate;

  /// Where the number came from, e.g. "IRS Notice 2025-XX". Shown in the
  /// exported report footer so a CPA can check it.
  final String? source;

  bool contains(DateTime t) {
    if (t.isBefore(effectiveFrom)) return false;
    final to = effectiveTo;
    return to == null || t.isBefore(to);
  }

  int get days => effectiveTo == null
      ? 0
      : effectiveTo!.difference(effectiveFrom).inDays;
}

/// A slice of a trip that falls in one rate window.
class RateSlice {
  const RateSlice({
    required this.from,
    required this.to,
    required this.miles,
    required this.rate,
    required this.period,
  });

  final DateTime from;
  final DateTime to;
  final double miles;
  final double rate;
  final TaxRatePeriod? period;

  double get deduction => miles * rate;
}

/// Resolves "what is a business mile worth at instant t?".
///
/// The calendar is seeded from the `tax_rates` table, which is refreshed at
/// runtime (Supabase remote config), so a new IRS announcement never requires
/// an app release.
class TaxRateCalendar {
  const TaxRateCalendar(this.periods);

  final List<TaxRatePeriod> periods;

  TaxRatePeriod? periodAt(DateTime t) {
    for (final p in periods) {
      if (p.contains(t)) return p;
    }
    return null;
  }

  /// Rate at [t], falling back to the nearest published window when [t] is
  /// outside every window (clock skew, or a trip logged before the first seed).
  /// [exact] tells the caller whether a fallback was used.
  ({double rate, bool exact}) resolveBusinessRate(DateTime t) {
    final exact = periodAt(t);
    if (exact != null) return (rate: exact.businessRate, exact: true);
    if (periods.isEmpty) return (rate: 0, exact: false);
    final sorted = [...periods]..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    if (t.isBefore(sorted.first.effectiveFrom)) {
      return (rate: sorted.first.businessRate, exact: false);
    }
    return (rate: sorted.last.businessRate, exact: false);
  }

  /// Split [start, end) into one [RateSlice] per rate window, apportioning
  /// [miles] by time spent. A July 1 drive across the 2026 mid-year increase
  /// therefore gets priced at both rates instead of blowing up the deduction.
  List<RateSlice> slice({
    required DateTime start,
    required DateTime end,
    required double miles,
  }) {
    if (!end.isAfter(start) || miles <= 0) {
      final r = resolveBusinessRate(start);
      return [
        RateSlice(
          from: start,
          to: end.isAfter(start) ? end : start,
          miles: miles <= 0 ? 0 : miles,
          rate: r.rate,
          period: periodAt(start),
        ),
      ];
    }

    final totalSeconds = end.difference(start).inSeconds;
    // Window boundaries clipped to the trip, plus the trip ends.
    final cuts = <DateTime>{start, end};
    for (final p in periods) {
      if (p.effectiveFrom.isAfter(start) && p.effectiveFrom.isBefore(end)) {
        cuts.add(p.effectiveFrom);
      }
      final to = p.effectiveTo;
      if (to != null && to.isAfter(start) && to.isBefore(end)) cuts.add(to);
    }
    final ordered = cuts.toList()..sort();

    final slices = <RateSlice>[];
    for (var i = 0; i < ordered.length - 1; i++) {
      final from = ordered[i];
      final to = ordered[i + 1];
      final seconds = to.difference(from).inSeconds;
      if (seconds <= 0) continue;
      final share = totalSeconds == 0 ? 0.0 : seconds / totalSeconds;
      final r = resolveBusinessRate(from);
      slices.add(RateSlice(
        from: from,
        to: to,
        miles: miles * share,
        rate: r.rate,
        period: periodAt(from),
      ));
    }
    return slices;
  }

  /// Day-count-weighted average business rate for a calendar year — used by the
  /// onboarding savings estimate.
  double blendedRateForYear(int year) {
    final yearStart = DateTime.utc(year);
    final yearEnd = DateTime.utc(year + 1);
    final totalDays = yearEnd.difference(yearStart).inDays;
    var weighted = 0.0;
    var covered = 0;
    for (final p in periods) {
      final from = p.effectiveFrom.isAfter(yearStart) ? p.effectiveFrom : yearStart;
      final toRaw = p.effectiveTo;
      final to = toRaw == null || toRaw.isAfter(yearEnd) ? yearEnd : toRaw;
      final days = to.difference(from).inDays;
      if (days <= 0) continue;
      weighted += p.businessRate * days;
      covered += days;
    }
    if (covered == 0) return 0;
    // Assume the uncovered rest of the year runs at the newest known rate.
    final newest = ([...periods]..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)))
        .last
        .businessRate;
    weighted += newest * math.max(0, totalDays - covered);
    return weighted / totalDays;
  }
}
