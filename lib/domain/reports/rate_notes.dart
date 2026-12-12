import 'report_models.dart';
import '../tax/tax_rate.dart';

/// Human-readable description of every rate window that touches [year], for the
/// report footer. A preparer must be able to check the numbers against the IRS
/// notice without opening the app.
List<String> rateNotesForYear(TaxRateCalendar calendar, int year) {
  final yearStart = DateTime.utc(year);
  final yearEnd = DateTime.utc(year + 1);
  final notes = <String>[];

  for (final period in calendar.periods) {
    final from = period.effectiveFrom;
    final to = period.effectiveTo;
    final overlaps = (to == null || to.isAfter(yearStart)) && from.isBefore(yearEnd);
    if (!overlaps) continue;

    final effectiveTo = to ?? yearEnd;
    notes.add(
      '${(period.businessRate * 100).toStringAsFixed(1)} cents/mi '
      '(${_short(from)} - ${_short(effectiveTo.subtract(const Duration(days: 1)))}'
      '${period.source == null ? '' : ' · ${period.source}'})',
    );
  }
  return notes;
}

String _short(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

/// Maps a stored trip onto the plain report input.
ReportTrip reportTripFromRow({
  required DateTime startedAt,
  required DateTime endedAt,
  required double distanceMiles,
  required bool isBusiness,
  required double ratePerMile,
  required double deductionUsd,
  String? startAddress,
  String? endAddress,
  String? purposeNote,
}) =>
    ReportTrip(
      startedAt: startedAt,
      endedAt: endedAt,
      distanceMiles: distanceMiles,
      isBusiness: isBusiness,
      ratePerMile: ratePerMile,
      deductionUsd: deductionUsd,
      startAddress: startAddress,
      endAddress: endAddress,
      purposeNote: purposeNote,
    );
