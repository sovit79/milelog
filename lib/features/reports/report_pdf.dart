import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/reports/report_models.dart';

/// IRS-style mileage log. One page per ~40 rows, totals on the last page, rate
/// windows and the "not tax advice" line in the footer of every page.
class ReportPdfBuilder {
  const ReportPdfBuilder._();

  static final _dateFormat = DateFormat('MMM d, yyyy');
  static final _money = NumberFormat('#,##0.00');
  static final _moneyWhole = NumberFormat('#,##0');

  static Future<Uint8List> build(TripReport report, {String? ownerName}) async {
    final accent = PdfColor.fromInt(0xFF0E9F6E);
    final ink = PdfColor.fromInt(0xFF10232E);
    final grey = PdfColor.fromInt(0xFF6B7C88);
    final band = PdfColor.fromInt(0xFFEFF7F3);

    final doc = pw.Document(
      title: 'Mileage log ${report.year}',
      author: ownerName ?? 'MileLog',
      subject: 'Business mileage log, tax year ${report.year}',
      creator: 'MileLog',
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.fromLTRB(34, 34, 34, 44),
        maxPages: 120,
        theme: pw.ThemeData.withFont(
          base: pw.Font.helvetica(),
          bold: pw.Font.helveticaBold(),
        ),
        header: (context) {
          if (context.pageNumber == 1) return pw.SizedBox();
          return pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 6),
            decoration: pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: band, width: 1)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  _ascii('Mileage log ${report.year}'),
                  style: pw.TextStyle(fontSize: 9, color: grey),
                ),
                pw.Text(
                  _ascii('Business trips only'),
                  style: pw.TextStyle(fontSize: 9, color: grey),
                ),
              ],
            ),
          );
        },
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: band, width: 1)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Text(
                  _ascii(
                    'Not tax advice. Rates are the IRS standard mileage rates '
                    'for the periods listed; confirm your deduction with a '
                    'qualified tax professional.',
                  ),
                  style: pw.TextStyle(fontSize: 7.5, color: grey),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Text(
                _ascii('Page ${context.pageNumber} of ${context.pagesCount}'),
                style: pw.TextStyle(fontSize: 7.5, color: grey),
              ),
            ],
          ),
        ),
        build: (context) => [
          _title(report, ownerName: ownerName, accent: accent, ink: ink, grey: grey),
          pw.SizedBox(height: 14),
          _summary(report, accent: accent, ink: ink, grey: grey, band: band),
          pw.SizedBox(height: 12),
          // Rates before the rows: a preparer should see which windows apply
          // before reading numbers priced against them.
          if (report.rateNotes.isNotEmpty) ...[
            _rates(report, ink: ink, grey: grey),
            pw.SizedBox(height: 12),
          ],
          if (report.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: band),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Text(
                _ascii(
                  'No business trips were recorded for ${report.year}. '
                  'Personal and unclassified drives are not deductible and are '
                  'not listed here.',
                ),
                style: pw.TextStyle(fontSize: 10, color: grey),
              ),
            )
          else ...[
            _table(report, accent: accent, ink: ink, band: band),
            _totalRow(report, accent: accent, ink: ink, band: band),
          ],
          pw.SizedBox(height: 14),
          if (report.usedFallbackRate) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              _ascii(
                'One or more trips fell outside a published rate window and were '
                'priced with the nearest published rate. Check those rows before '
                'filing.',
              ),
              style: pw.TextStyle(fontSize: 8, color: PdfColor.fromInt(0xFFB45309)),
            ),
          ],
          if (report.unclassifiedTrips > 0) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              _ascii(
                '${report.unclassifiedTrips} trip(s) this year are still '
                'unclassified and are excluded from this report.',
              ),
              style: pw.TextStyle(fontSize: 8, color: grey),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _title(
    TripReport report, {
    String? ownerName,
    required PdfColor accent,
    required PdfColor ink,
    required PdfColor grey,
  }) =>
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _ascii('MILEAGE LOG'),
            style: pw.TextStyle(
              fontSize: 9,
              letterSpacing: 2,
              color: accent,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            _ascii('Tax year ${report.year}'),
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: ink),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            _ascii(
              '${ownerName ?? 'Prepared by MileLog'} · '
              'generated ${_dateFormat.format(report.generatedAt)} · '
              '${report.businessTrips} business trips',
            ),
            style: pw.TextStyle(fontSize: 9, color: grey),
          ),
        ],
      );

  static pw.Widget _summary(
    TripReport report, {
    required PdfColor accent,
    required PdfColor ink,
    required PdfColor grey,
    required PdfColor band,
  }) {
    pw.Widget box(String label, String value, {bool highlight = false}) => pw.Expanded(
          child: pw.Container(
            margin: const pw.EdgeInsets.only(right: 8),
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: pw.BoxDecoration(
              color: highlight ? band : PdfColors.white,
              border: pw.Border.all(color: band),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(_ascii(label), style: pw.TextStyle(fontSize: 7.5, color: grey)),
                pw.SizedBox(height: 3),
                pw.Text(
                  _ascii(value),
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: highlight ? accent : ink,
                  ),
                ),
              ],
            ),
          ),
        );

    return pw.Row(
      children: [
        box('BUSINESS MILES', _moneyWhole.format(report.businessMiles)),
        box('DEDUCTION', '\$${_money.format(report.businessDeductionUsd)}', highlight: true),
        box('PERSONAL MILES', _moneyWhole.format(report.personalMiles)),
        pw.Container(width: 0),
      ],
    );
  }

  static pw.Widget _table(
    TripReport report, {
    required PdfColor accent,
    required PdfColor ink,
    required PdfColor band,
  }) =>
      pw.TableHelper.fromTextArray(
        border: null,
        headers: [
          'Date',
          'From',
          'To',
          'Purpose',
          'Miles',
          'Rate',
          'Deduction',
        ],
        data: [
          for (final row in report.rows)
            [
              _dateFormat.format(row.date),
              _ascii(row.from),
              _ascii(row.to),
              _ascii(row.purpose),
              row.miles.toStringAsFixed(1),
              '\$${row.ratePerMile.toStringAsFixed(3)}',
              '\$${_money.format(row.deductionUsd)}',
            ],
        ],
        headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
        headerDecoration: pw.BoxDecoration(color: accent),
        cellStyle: pw.TextStyle(fontSize: 8, color: ink),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        cellAlignments: {
          0: pw.Alignment.centerLeft,
          1: pw.Alignment.centerLeft,
          2: pw.Alignment.centerLeft,
          3: pw.Alignment.centerLeft,
          4: pw.Alignment.centerRight,
          5: pw.Alignment.centerRight,
          6: pw.Alignment.centerRight,
        },
        columnWidths: {
          0: const pw.FlexColumnWidth(1.5),
          1: const pw.FlexColumnWidth(2.4),
          2: const pw.FlexColumnWidth(2.4),
          3: const pw.FlexColumnWidth(2.0),
          4: const pw.FlexColumnWidth(0.9),
          5: const pw.FlexColumnWidth(1.0),
          6: const pw.FlexColumnWidth(1.2),
        },
        oddRowDecoration: pw.BoxDecoration(color: band),
      );

  /// Totals strip that lines up with the table's Miles / Rate / Deduction
  /// columns (same flex ratios), because a preparer reading a log expects the
  /// column to add up on the page.
  static pw.Widget _totalRow(
    TripReport report, {
    required PdfColor accent,
    required PdfColor ink,
    required PdfColor band,
  }) {
    final averageRate = report.businessMiles <= 0
        ? 0.0
        : report.businessDeductionUsd / report.businessMiles;
    final style = pw.TextStyle(
      fontSize: 8.5,
      fontWeight: pw.FontWeight.bold,
      color: ink,
    );

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      decoration: pw.BoxDecoration(
        color: band,
        border: pw.Border(top: pw.BorderSide(color: accent, width: 1.2)),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            flex: 83,
            child: pw.Text(
              _ascii('TOTAL - ${report.rows.length} business trips'),
              style: style,
            ),
          ),
          pw.Expanded(
            flex: 9,
            child: pw.Text(
              _moneyWhole.format(report.businessMiles),
              textAlign: pw.TextAlign.right,
              style: style,
            ),
          ),
          pw.Expanded(
            flex: 10,
            child: pw.Text(
              '\$${averageRate.toStringAsFixed(3)}',
              textAlign: pw.TextAlign.right,
              style: style,
            ),
          ),
          pw.Expanded(
            flex: 12,
            child: pw.Text(
              '\$${_money.format(report.businessDeductionUsd)}',
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _rates(
    TripReport report, {
    required PdfColor ink,
    required PdfColor grey,
  }) =>
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            _ascii('RATES APPLIED'),
            style: pw.TextStyle(fontSize: 8, letterSpacing: 1.2, color: grey),
          ),
          pw.SizedBox(height: 3),
          for (final note in report.rateNotes)
            pw.Text(_ascii(note), style: pw.TextStyle(fontSize: 8.5, color: ink)),
        ],
      );

  /// The built-in PDF fonts are Latin-1. Anything else (a curly quote pasted
  /// into a purpose note, a CJK address) is transliterated instead of drawing a
  /// black box in the middle of a tax document.
  static String _ascii(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      switch (rune) {
        case 0x2018:
        case 0x2019:
        case 0x2032:
          buffer.write("'");
        case 0x201C:
        case 0x201D:
        case 0x2033:
          buffer.write('"');
        case 0x2013:
        case 0x2014:
        case 0x2212:
          buffer.write('-');
        case 0x2026:
          buffer.write('...');
        case 0x00A0:
          buffer.write(' ');
        case 0x00B7:
        case 0x2022:
          buffer.write('|');
        default:
          if (rune < 0x100) {
            buffer.writeCharCode(rune);
          } else {
            buffer.write('?');
          }
      }
    }
    return buffer.toString();
  }
}
