import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/app_database.dart';
import '../../domain/reports/csv_report.dart';
import '../../domain/reports/rate_notes.dart';
import '../../domain/reports/report_models.dart';
import '../../domain/tracking/tracking_enums.dart';
import '../../platform/report_sharer.dart';
import 'report_pdf.dart';

/// The report for a tax year, built from the same rows the app shows.
final reportProvider = FutureProvider.family<TripReport, int>((ref, year) async {
  final dao = ref.watch(tripDaoProvider);
  final calendar = await ref.watch(taxCalendarProvider.future);
  final rows = await dao.forYear(year);

  ReportTrip map(TripRow row) => ReportTrip(
        startedAt: row.startedAt,
        endedAt: row.endedAt,
        distanceMiles: row.distanceMiles,
        isBusiness: row.category == TripCategory.business,
        ratePerMile: row.ratePerMile,
        deductionUsd: row.deductionUsd,
        startAddress: row.startAddress,
        endAddress: row.endAddress,
        purposeNote: row.purposeNote,
      );

  return TripReportBuilder.buildWithCounts(
    year: year,
    trips: rows.map(map),
    unclassified: rows
        .where((r) => r.category == TripCategory.unclassified)
        .map(map),
    generatedAt: DateTime.now(),
    rateNotes: rateNotesForYear(calendar, year),
    // A business trip priced with a borrowed rate is flagged so the PDF can say
    // so instead of quietly inventing a number.
    usedFallbackRate: rows.any(
      (r) =>
          r.category == TripCategory.business &&
          calendar.periodAt(r.startedAt) == null,
    ),
  );
});

final reportExporterProvider = Provider<ReportExporter>(
  (ref) => PlatformReportExporter(PlatformReportSharer()),
);

abstract class ReportExporter {
  Future<bool> exportPdf(TripReport report);
  Future<bool> exportCsv(TripReport report);
}

class PlatformReportExporter implements ReportExporter {
  PlatformReportExporter(
    this._sharer, {
    Future<List<int>> Function(TripReport)? pdf,
  }) : _pdf = pdf ?? ReportPdfBuilder.build;

  final ReportSharer _sharer;
  final Future<List<int>> Function(TripReport) _pdf;

  static String pdfNameFor(int year) => 'mileage-log-$year.pdf';
  static String csvNameFor(int year) => 'mileage-log-$year.csv';

  @override
  Future<bool> exportPdf(TripReport report) async {
    final bytes = await _pdf(report);
    return _sharer.shareFile(
      fileName: pdfNameFor(report.year),
      bytes: bytes,
      mimeType: 'application/pdf',
      subject: 'Mileage log ${report.year} (MileLog)',
      text: '${report.rows.length} business trips, '
          '${report.businessMiles.toStringAsFixed(0)} miles, '
          '\$${report.businessDeductionUsd.toStringAsFixed(2)} deduction.',
    );
  }

  @override
  Future<bool> exportCsv(TripReport report) async {
    final bytes = utf8.encode(CsvReportWriter.build(report));
    return _sharer.shareFile(
      fileName: csvNameFor(report.year),
      bytes: bytes,
      mimeType: 'text/csv',
      subject: 'Mileage log ${report.year} (MileLog CSV)',
    );
  }
}
