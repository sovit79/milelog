import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/reports/csv_report.dart';
import 'package:milelog/domain/reports/rate_notes.dart';
import 'package:milelog/domain/reports/report_models.dart';
import 'package:milelog/domain/tax/irs_rates.dart';
import 'package:milelog/features/reports/report_controller.dart';
import 'package:milelog/features/reports/report_pdf.dart';
import 'package:milelog/platform/report_sharer.dart';

ReportTrip _trip({
  required DateTime at,
  double miles = 10,
  bool business = true,
  double rate = 0.76,
  String? purpose,
  String? from,
  String? to,
}) =>
    ReportTrip(
      startedAt: at,
      endedAt: at.add(const Duration(minutes: 20)),
      distanceMiles: miles,
      isBusiness: business,
      ratePerMile: rate,
      deductionUsd: (miles * rate * 100).round() / 100,
      purposeNote: purpose,
      startAddress: from,
      endAddress: to,
    );

TripReport _report({int year = 2026}) => TripReportBuilder.build(
      year: year,
      generatedAt: DateTime.utc(2026, 12, 31),
      rateNotes: rateNotesForYear(IrsRates.defaultCalendar, year),
      trips: [
        _trip(at: DateTime.utc(2026, 3, 4, 9), miles: 12.5, rate: 0.725,
            purpose: 'Client visit', from: '123 Main St', to: '456 Oak Ave'),
        _trip(at: DateTime.utc(2026, 3, 5, 15), miles: 8.0, rate: 0.725,
            purpose: 'Airport, terminal 2', from: 'Office', to: 'SFO'),
        _trip(at: DateTime.utc(2026, 9, 9, 11), miles: 30.0, rate: 0.76,
            purpose: 'Job site "North"', from: 'Home', to: 'Site'),
        _trip(at: DateTime.utc(2026, 9, 10, 11), miles: 4.0, business: false, rate: 0.76),
        _trip(at: DateTime.utc(2025, 12, 31, 11), miles: 99.0, rate: 0.70),
      ],
    );

void main() {
  group('TripReportBuilder', () {
    test('keeps only business trips from the requested year', () {
      final report = _report();
      expect(report.rows, hasLength(3));
      expect(report.businessTrips, 3);
      expect(report.rows.every((r) => r.date.year == 2026), isTrue);
    });

    test('sums miles and money, in cents', () {
      final report = _report();
      expect(report.businessMiles, closeTo(50.5, 1e-9));
      // 12.5*.725 + 8*.725 + 30*.76 = 9.0625 + 5.8 + 22.8 = 37.66
      expect(report.businessDeductionUsd, closeTo(37.66, 0.005));
    });

    test('counts personal miles separately and never deducts them', () {
      final report = _report();
      expect(report.personalMiles, closeTo(4.0, 1e-9));
      expect(report.personalTrips, 1);
      expect(report.rows.every((r) => r.purpose != 'Personal'), isTrue);
    });

    test('rows are date ordered', () {
      final report = _report();
      final dates = report.rows.map((r) => r.date).toList();
      final sorted = [...dates]..sort();
      expect(dates, sorted);
    });

    test('missing purpose and address get honest placeholders', () {
      final report = TripReportBuilder.build(
        year: 2026,
        generatedAt: DateTime.utc(2026, 1, 1),
        trips: [_trip(at: DateTime.utc(2026, 2, 2, 8))],
      );
      expect(report.rows.single.purpose, 'Business travel');
      expect(report.rows.single.from, '(no address)');
      expect(report.rows.single.to, '(no address)');
    });

    test('an empty year produces an empty, non-null report', () {
      final report = TripReportBuilder.build(
        year: 2030,
        generatedAt: DateTime.utc(2030, 1, 1),
        trips: [_trip(at: DateTime.utc(2026, 1, 1))],
      );
      expect(report.isEmpty, isTrue);
      expect(report.businessMiles, 0);
      expect(report.businessDeductionUsd, 0);
    });

    test('unclassified trips are counted but not deducted', () {
      final report = TripReportBuilder.buildWithCounts(
        year: 2026,
        generatedAt: DateTime.utc(2026, 12, 31),
        trips: [_trip(at: DateTime.utc(2026, 4, 1, 9))],
        unclassified: [
          _trip(at: DateTime.utc(2026, 4, 2, 9), business: false),
          _trip(at: DateTime.utc(2025, 4, 2, 9), business: false),
        ],
      );
      expect(report.unclassifiedTrips, 1);
      expect(report.rows, hasLength(1));
    });
  });

  group('CsvReportWriter', () {
    test('header, one line per business trip, totals last', () {
      final csv = CsvReportWriter.build(_report());
      final lines = const LineSplitter().convert(csv.trim());
      expect(lines.first, CsvReportWriter.headers.join(','));
      expect(lines, hasLength(1 + 3 + 1));
      expect(lines.last, startsWith('TOTAL,'));
      expect(lines.last, contains('3 business trips'));
      expect(lines.last, endsWith('37.66'));
    });

    test('quotes fields that contain a comma, quote or newline', () {
      expect(CsvReportWriter.escape('Airport, terminal 2'),
          '"Airport, terminal 2"');
      expect(CsvReportWriter.escape('Job site "North"'),
          '"Job site ""North"""');
      expect(CsvReportWriter.escape('two\nlines'), '"two\nlines"');
      expect(CsvReportWriter.escape('Client visit'), 'Client visit');
    });

    test('escaped rows still split into the right column count', () {
      final csv = CsvReportWriter.build(_report());
      final lines = const LineSplitter().convert(csv.trim());
      for (final line in lines.skip(1)) {
        // Count commas outside quotes.
        var inQuotes = false;
        var commas = 0;
        for (final ch in line.split('')) {
          if (ch == '"') inQuotes = !inQuotes;
          if (ch == ',' && !inQuotes) commas++;
        }
        expect(commas, CsvReportWriter.headers.length - 1, reason: line);
      }
    });

    test('dates are ISO so no locale can misread them', () {
      final csv = CsvReportWriter.build(_report());
      expect(csv, contains('2026-03-04'));
    });
  });

  group('rate notes', () {
    test('2026 lists both half-year windows', () {
      final notes = rateNotesForYear(IrsRates.defaultCalendar, 2026);
      expect(notes, hasLength(2));
      expect(notes.first, contains('72.5 cents/mi'));
      expect(notes.first, contains('Jan 1, 2026'));
      expect(notes.last, contains('76.0 cents/mi'));
      expect(notes.last, contains('Dec 31, 2026'));
    });

    test('a year with no rates yields no notes, not garbage', () {
      expect(rateNotesForYear(IrsRates.defaultCalendar, 2019), isEmpty);
    });
  });

  group('PDF export', () {
    test('produces a real PDF byte stream', () async {
      final bytes = await ReportPdfBuilder.build(_report());
      expect(bytes.length, greaterThan(2000));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test('500 trips paginate instead of throwing', () async {
      final trips = [
        for (var i = 0; i < 500; i++)
          _trip(
            at: DateTime.utc(2026, 1, 1).add(Duration(hours: i * 6)),
            miles: 5 + i % 17,
            purpose: 'Stop $i',
          ),
      ];
      final report = TripReportBuilder.build(
        year: 2026,
        trips: trips,
        generatedAt: DateTime.utc(2026, 12, 31),
        rateNotes: rateNotesForYear(IrsRates.defaultCalendar, 2026),
      );
      final bytes = await ReportPdfBuilder.build(report);
      expect(bytes.length, greaterThan(10000));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test('an empty year still renders a usable document', () async {
      final bytes = await ReportPdfBuilder.build(TripReportBuilder.build(
        year: 2031,
        trips: const [],
        generatedAt: DateTime.utc(2031, 1, 1),
      ));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test('accented and non-Latin text does not break the fonts', () async {
      final report = TripReportBuilder.build(
        year: 2026,
        generatedAt: DateTime.utc(2026, 12, 31),
        trips: [
          _trip(
            at: DateTime.utc(2026, 5, 5, 9),
            purpose: 'Café — “North” job · 東京',
            from: 'Straße 5',
            to: 'Rue de l’Église',
          ),
        ],
      );
      final bytes = await ReportPdfBuilder.build(report, ownerName: 'Sövit');
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });

  group('exporter', () {
    test('csv share uses a sensible file name, mime type and encoding', () async {
      final sharer = _FakeSharer();
      final exporter = PlatformReportExporter(sharer);
      final ok = await exporter.exportCsv(_report());
      expect(ok, isTrue);
      expect(sharer.fileName, 'mileage-log-2026.csv');
      expect(sharer.mimeType, 'text/csv');
      final text = utf8.decode(sharer.bytes!);
      expect(text, startsWith('Date,Start,End,Purpose'));
    });

    test('pdf share goes through the injected builder', () async {
      final sharer = _FakeSharer();
      var built = 0;
      final exporter = PlatformReportExporter(
        sharer,
        pdf: (report) async {
          built++;
          return utf8.encode('fake-pdf');
        },
      );
      final ok = await exporter.exportPdf(_report());
      expect(ok, isTrue);
      expect(built, 1);
      expect(sharer.fileName, 'mileage-log-2026.pdf');
      expect(sharer.mimeType, 'application/pdf');
      expect(sharer.subject, contains('2026'));
      expect(sharer.text, contains('3 business trips'));
    });

    test('a dismissed share sheet is reported, not swallowed', () async {
      final sharer = _FakeSharer(result: false);
      final exporter = PlatformReportExporter(sharer, pdf: (_) async => [1, 2, 3]);
      expect(await exporter.exportPdf(_report()), isFalse);
    });
  });
}

class _FakeSharer implements ReportSharer {
  _FakeSharer({this.result = true});

  final bool result;
  String? fileName;
  String? mimeType;
  String? subject;
  String? text;
  List<int>? bytes;

  @override
  Future<bool> shareFile({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    this.fileName = fileName;
    this.bytes = bytes;
    this.mimeType = mimeType;
    this.subject = subject;
    this.text = text;
    return result;
  }
}
