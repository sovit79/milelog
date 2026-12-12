import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/features/paywall/free_tier.dart';

void main() {
  group('free tier gate', () {
    test('40 drives a month are free', () {
      expect(FreeTier.freeTripsPerMonth, 40);
      expect(FreeTier.canRecord(isPro: false, tripsThisMonth: 0), isTrue);
      expect(FreeTier.canRecord(isPro: false, tripsThisMonth: 39), isTrue);
      expect(FreeTier.canRecord(isPro: false, tripsThisMonth: 40), isFalse);
      expect(FreeTier.canRecord(isPro: false, tripsThisMonth: 120), isFalse);
    });

    test('pro is unlimited', () {
      expect(FreeTier.canRecord(isPro: true, tripsThisMonth: 9999), isTrue);
      expect(FreeTier.remaining(isPro: true, tripsThisMonth: 10), -1);
    });

    test('remaining never goes negative for free users', () {
      expect(FreeTier.remaining(isPro: false, tripsThisMonth: 12), 28);
      expect(FreeTier.remaining(isPro: false, tripsThisMonth: 60), 0);
    });
  });

  group('pricing claims', () {
    test('the advertised 50% saving is really at least 50%', () {
      expect(FreeTier.percentCheaper, greaterThanOrEqualTo(50));
    });

    test('annual per-month math matches the copy', () {
      expect(FreeTier.annualPerMonth, closeTo(2.50, 0.01));
    });

    test('"you keep" is 110 dollars a year', () {
      expect(FreeTier.savedVsCompetitor, closeTo(110.01, 0.02));
    });
  });
}
