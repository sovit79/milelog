/// Plain report inputs. Kept free of drift so the builder, the CSV writer and
/// the PDF builder can all be unit tested without a database.
class ReportTrip {
  const ReportTrip({
    required this.startedAt,
    required this.endedAt,
    required this.distanceMiles,
    required this.isBusiness,
    required this.ratePerMile,
    required this.deductionUsd,
    this.startAddress,
    this.endAddress,
    this.purposeNote,
  });

  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceMiles;
  final bool isBusiness;
  final double ratePerMile;
  final double deductionUsd;
  final String? startAddress;
  final String? endAddress;
  final String? purposeNote;
}

class ReportRow {
  const ReportRow({
    required this.date,
    required this.from,
    required this.to,
    required this.purpose,
    required this.miles,
    required this.ratePerMile,
    required this.deductionUsd,
  });

  final DateTime date;
  final String from;
  final String to;
  final String purpose;
  final double miles;
  final double ratePerMile;
  final double deductionUsd;
}

/// Everything a tax preparer needs, already totalled.
class TripReport {
  const TripReport({
    required this.year,
    required this.rows,
    required this.businessMiles,
    required this.businessDeductionUsd,
    required this.personalMiles,
    required this.personalTrips,
    required this.unclassifiedTrips,
    required this.generatedAt,
    required this.rateNotes,
    required this.usedFallbackRate,
  });

  final int year;
  final List<ReportRow> rows;
  final double businessMiles;
  final double businessDeductionUsd;
  final double personalMiles;
  final int personalTrips;
  final int unclassifiedTrips;
  final DateTime generatedAt;

  /// Human-readable rate windows used by at least one row, e.g.
  /// "72.5¢/mi · Jan 1 – Jun 30, 2026".
  final List<String> rateNotes;

  /// True when a trip fell outside every published rate window and borrowed the
  /// nearest one. The export says so instead of pretending.
  final bool usedFallbackRate;

  int get businessTrips => rows.length;
  bool get isEmpty => rows.isEmpty;
}

class TripReportBuilder {
  const TripReportBuilder._();

  /// Business trips only, in date order. Personal and unclassified trips are
  /// counted for the summary but never appear as deductions.
  static TripReport build({
    required int year,
    required Iterable<ReportTrip> trips,
    required DateTime generatedAt,
    List<String> rateNotes = const [],
  }) {
    final inYear = trips.where((t) => t.startedAt.year == year).toList();
    final business = inYear.where((t) => t.isBusiness).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final personal = inYear.where((t) => !t.isBusiness).toList();

    // Money is summed in cents so 300 rows never drift by a cent.
    var deductionCents = 0;
    var businessMiles = 0.0;
    for (final t in business) {
      deductionCents += (t.deductionUsd * 100).round();
      businessMiles += t.distanceMiles;
    }

    var personalMiles = 0.0;
    for (final t in personal) {
      personalMiles += t.distanceMiles;
    }

    return TripReport(
      year: year,
      rows: business.map(_row).toList(growable: false),
      businessMiles: businessMiles,
      businessDeductionUsd: deductionCents / 100,
      personalMiles: personalMiles,
      personalTrips: personal.length,
      unclassifiedTrips: 0,
      generatedAt: generatedAt,
      rateNotes: rateNotes,
      usedFallbackRate: false,
    );
  }

  /// Same as [build] but keeps the unclassified count for the UI banner.
  static TripReport buildWithCounts({
    required int year,
    required Iterable<ReportTrip> trips,
    required Iterable<ReportTrip> unclassified,
    required DateTime generatedAt,
    List<String> rateNotes = const [],
    bool usedFallbackRate = false,
  }) {
    final base = build(
      year: year,
      trips: trips,
      generatedAt: generatedAt,
      rateNotes: rateNotes,
    );
    return TripReport(
      year: base.year,
      rows: base.rows,
      businessMiles: base.businessMiles,
      businessDeductionUsd: base.businessDeductionUsd,
      personalMiles: base.personalMiles,
      personalTrips: base.personalTrips,
      unclassifiedTrips: unclassified.where((t) => t.startedAt.year == year).length,
      generatedAt: base.generatedAt,
      rateNotes: base.rateNotes,
      usedFallbackRate: usedFallbackRate,
    );
  }

  static ReportRow _row(ReportTrip t) => ReportRow(
        date: t.startedAt.toLocal(),
        from: _label(t.startAddress),
        to: _label(t.endAddress),
        purpose: t.purposeNote?.trim().isNotEmpty == true
            ? t.purposeNote!.trim()
            : 'Business travel',
        miles: t.distanceMiles,
        ratePerMile: t.ratePerMile,
        deductionUsd: t.deductionUsd,
      );

  static String _label(String? address) {
    final value = address?.trim() ?? '';
    return value.isEmpty ? '(no address)' : value;
  }
}
