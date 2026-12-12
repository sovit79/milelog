import 'report_models.dart';

/// RFC 4180 CSV. Quoted properly so a customer name with a comma cannot shift
/// every column after it in Excel.
class CsvReportWriter {
  const CsvReportWriter._();

  static const List<String> headers = [
    'Date',
    'Start',
    'End',
    'Purpose',
    'Miles',
    'Rate per mile (USD)',
    'Deduction (USD)',
  ];

  static String build(TripReport report) {
    final buffer = StringBuffer()..writeln(headers.map(escape).join(','));

    for (final row in report.rows) {
      buffer.writeln([
        _date(row.date),
        row.from,
        row.to,
        row.purpose,
        row.miles.toStringAsFixed(1),
        row.ratePerMile.toStringAsFixed(4),
        row.deductionUsd.toStringAsFixed(2),
      ].map(escape).join(','));
    }

    final averageRate = report.businessMiles <= 0
        ? 0.0
        : report.businessDeductionUsd / report.businessMiles;
    buffer.writeln([
      'TOTAL',
      '',
      '',
      '${report.rows.length} business trips',
      report.businessMiles.toStringAsFixed(1),
      averageRate.toStringAsFixed(4),
      report.businessDeductionUsd.toStringAsFixed(2),
    ].map(escape).join(','));

    return buffer.toString();
  }

  /// RFC 4180: wrap in quotes when the value contains a comma, quote, CR or LF.
  static String escape(String value) {
    if (!value.contains(RegExp(r'[",\r\n]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  /// ISO date: unambiguous in every spreadsheet locale.
  static String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
