// Renders a realistic sample report to build/sample-mileage-log-2026.pdf so the
// layout can be eyeballed without a device.
//
//   dart run tool/sample_pdf.dart
//
// Pure Dart on purpose: no Flutter imports, because the PDF builder only needs
// `pdf` + `intl`.
import 'dart:io';

import 'package:milelog/domain/reports/rate_notes.dart';
import 'package:milelog/domain/reports/report_models.dart';
import 'package:milelog/domain/tax/irs_rates.dart';
import 'package:milelog/features/reports/report_pdf.dart';

const _places = <(String, String)>[
  ('4210 Marina Blvd, San Jose, CA', '1 Almaden Blvd, San Jose, CA'),
  ('1 Almaden Blvd, San Jose, CA', '900 Cherry Ave, San Bruno, CA'),
  ('Home', 'Client site - 88 Kearny St, San Francisco, CA'),
  ('88 Kearny St, San Francisco, CA', 'Home'),
  ('Office', 'SFO Terminal 2, San Francisco, CA'),
  ('SFO Terminal 2, San Francisco, CA', 'Office'),
  ('Home', 'Fremont Depot, 4700 Auto Mall Pkwy'),
  ('Fremont Depot, 4700 Auto Mall Pkwy', 'Home'),
  ('Office', 'Palo Alto - 228 Hamilton Ave'),
  ('228 Hamilton Ave, Palo Alto, CA', 'Office'),
];

const _purposes = <String>[
  'Client visit',
  'Property showing',
  'Job site walkthrough',
  'Delivery route',
  'Airport pickup',
  'Supply pickup',
  'Client visit, quarterly review',
  'Site inspection',
];

void main() {
  final trips = <ReportTrip>[];
  final start = DateTime.utc(2026, 1, 6, 8);

  // ~46 business trips spread across both halves of 2026, mixed distances.
  for (var i = 0; i < 46; i++) {
    final at = start.add(Duration(days: i * 7, hours: i % 5));
    final miles = 4.5 + (i * 7 % 43) + (i % 3) * 1.7;
    final rate = at.month >= 7 ? 0.76 : 0.725;
    final place = _places[i % _places.length];
    trips.add(ReportTrip(
      startedAt: at,
      endedAt: at.add(Duration(minutes: (miles * 1.8).round())),
      distanceMiles: miles,
      isBusiness: true,
      ratePerMile: rate,
      deductionUsd: (miles * rate * 100).round() / 100,
      startAddress: place.$1,
      endAddress: place.$2,
      purposeNote: _purposes[i % _purposes.length],
    ));
  }

  // A few personal drives that must not appear in the report.
  for (var i = 0; i < 5; i++) {
    final at = start.add(Duration(days: i * 11 + 2));
    trips.add(ReportTrip(
      startedAt: at,
      endedAt: at.add(const Duration(minutes: 25)),
      distanceMiles: 6.0 + i,
      isBusiness: false,
      ratePerMile: 0.76,
      deductionUsd: 0,
      startAddress: 'Home',
      endAddress: 'Grocery store',
    ));
  }

  final report = TripReportBuilder.buildWithCounts(
    year: 2026,
    trips: trips,
    unclassified: const [],
    generatedAt: DateTime.utc(2026, 12, 14, 15, 30),
    rateNotes: rateNotesForYear(IrsRates.defaultCalendar, 2026),
  );

  ReportPdfBuilder.build(report, ownerName: 'Sovit Kim').then((bytes) {
    final file = File('build/sample-mileage-log-2026.pdf')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    stdout.writeln('wrote ${file.path} (${bytes.length} bytes, '
        '${report.rows.length} rows, '
        '\$${report.businessDeductionUsd.toStringAsFixed(2)})');
  });
}
