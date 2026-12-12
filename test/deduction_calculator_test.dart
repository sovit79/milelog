import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/tax/deduction_calculator.dart';
import 'package:milelog/domain/tax/irs_rates.dart';
import 'package:milelog/domain/tax/tax_rate.dart';

void main() {
  final calendar = IrsRates.defaultCalendar;
  final calc = DeductionCalculator(calendar);

  group('2026 split rate', () {
    test('H1 trip uses 72.5 cents', () {
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 3, 10, 9),
        endedAt: DateTime.utc(2026, 3, 10, 10),
        miles: 100,
      );
      expect(d.amountUsd, 72.50);
      expect(d.slices.length, 1);
      expect(d.usedFallbackRate, isFalse);
    });

    test('H2 trip uses 76 cents', () {
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 9, 1, 9),
        endedAt: DateTime.utc(2026, 9, 1, 10),
        miles: 100,
      );
      expect(d.amountUsd, 76.00);
    });

    test('a drive across midnight June 30 splits by time', () {
      // 23:00 Jun 30 -> 01:00 Jul 1 = 1h at 72.5c and 1h at 76c.
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 6, 30, 23),
        endedAt: DateTime.utc(2026, 7, 1, 1),
        miles: 100,
      );
      expect(d.slices.length, 2);
      expect(d.slices.first.rate, closeTo(0.725, 1e-9));
      expect(d.slices.last.rate, closeTo(0.76, 1e-9));
      expect(d.amountUsd, 74.25);
    });

    test('the boundary day is priced at the new rate from 00:00 Jul 1', () {
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 7, 1, 0, 0),
        endedAt: DateTime.utc(2026, 7, 1, 2, 0),
        miles: 40,
      );
      expect(d.amountUsd, 30.40);
      expect(d.effectiveRate, closeTo(0.76, 1e-9));
    });
  });

  group('robustness', () {
    test('zero miles is zero dollars', () {
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 5, 1),
        endedAt: DateTime.utc(2026, 5, 1),
        miles: 0,
      );
      expect(d.amountUsd, 0);
    });

    test('a date outside every window borrows the nearest rate and flags it', () {
      final d = calc.forTrip(
        startedAt: DateTime.utc(2028, 5, 1),
        endedAt: DateTime.utc(2028, 5, 1, 2),
        miles: 10,
      );
      expect(d.usedFallbackRate, isTrue);
      expect(d.amountUsd, 7.60);
    });

    test('money is rounded to whole cents', () {
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 2, 1),
        endedAt: DateTime.utc(2026, 2, 1, 1),
        miles: 0.333,
      );
      expect(d.amountUsd, (((0.333 * 0.725) * 100).round()).toDouble() / 100);
      expect((d.amountUsd * 100) % 1, 0);
    });

    test('sliding a 4.5 minute drive over the boundary keeps 2 slices', () {
      // Regression guard: slicing must never drop a segment.
      final d = calc.forTrip(
        startedAt: DateTime.utc(2026, 6, 30, 23, 58),
        endedAt: DateTime.utc(2026, 7, 1, 0, 3),
        miles: 5,
      );
      expect(d.slices.length, 2);
      final sum = d.slices.fold<double>(0, (a, s) => a + s.miles);
      expect(sum, closeTo(5, 1e-9));
    });
  });

  group('blended rate', () {
    test('2026 blended sits between the two half-year rates', () {
      final blended = calendar.blendedRateForYear(2026);
      expect(blended, greaterThan(IrsRates.business2026H1));
      expect(blended, lessThan(IrsRates.business2026H2));
      // 181 days at .725 + 184 days at .76
      expect(blended, closeTo((181 * 0.725 + 184 * 0.76) / 365, 1e-4));
    });

    test('no rates at all returns 0 instead of NaN', () {
      const empty = TaxRateCalendar([]);
      expect(empty.blendedRateForYear(2026), 0);
      expect(empty.resolveBusinessRate(DateTime.utc(2026)).rate, 0);
    });
  });
}
