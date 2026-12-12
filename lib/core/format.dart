import 'package:intl/intl.dart';

final NumberFormat _money2 = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
final NumberFormat _money0 = NumberFormat.currency(symbol: r'$', decimalDigits: 0);
final NumberFormat _int = NumberFormat('#,##0');
final DateFormat _shortDate = DateFormat('EEE, MMM d');
final DateFormat _time = DateFormat('h:mm a');

String money(double v, {bool showCents = true}) =>
    showCents ? _money2.format(v) : _money0.format(v);

/// 24000 -> "24,000"
String milesInt(num v) => _int.format(v);

String miles(double v) => '${v.toStringAsFixed(v < 10 ? 1 : 0)} mi';

String shortDate(DateTime d) => _shortDate.format(d.toLocal());
String timeOfDay(DateTime d) => _time.format(d.toLocal());

/// `/100 mi` style effective rate, e.g. 74.3¢.
String centsPerMile(double ratePerMile) =>
    '${(ratePerMile * 100).toStringAsFixed(1)}¢';

String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';
