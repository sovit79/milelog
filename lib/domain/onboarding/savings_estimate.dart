import '../tax/tax_rate.dart';

/// Who is driving, and therefore what the savings screen guesses.
enum DriverProfile {
  rideshare('Rideshare', 'Uber, Lyft, private rides', 500),
  delivery('Delivery', 'DoorDash, Instacart, Amazon Flex', 450),
  realEstate('Real estate', 'Showings, listings, closings', 350),
  sales('Outside sales', 'Client visits, site work', 400),
  trades('Trades & service', 'Plumbing, HVAC, cleaning, repairs', 500),
  other('Something else', 'Freelance, side gig, mixed use', 250);

  const DriverProfile(this.label, this.subtitle, this.defaultWeeklyMiles);

  final String label;
  final String subtitle;
  final int defaultWeeklyMiles;
}

class SavingsEstimate {
  const SavingsEstimate({
    required this.annualBusinessMiles,
    required this.blendedRate,
    required this.deductionUsd,
    required this.marginalRate,
    required this.estimatedTaxSavedUsd,
    required this.workingWeeks,
  });

  final int annualBusinessMiles;
  final double blendedRate;
  final double deductionUsd;
  final double marginalRate;
  final double estimatedTaxSavedUsd;
  final int workingWeeks;
}

/// Onboarding math. Deliberately conservative and fully shown to the user:
/// miles x blended published rate = deduction; deduction x assumed marginal
/// bracket = "money back". Never presented as tax advice.
SavingsEstimate estimateSavings({
  required int weeklyMiles,
  required TaxRateCalendar calendar,
  int year = 2026,
  int workingWeeks = 48,
  double marginalRate = 0.22,
}) {
  final annual = weeklyMiles * workingWeeks;
  final blended = calendar.blendedRateForYear(year);
  final deduction = _round2(annual * blended);
  return SavingsEstimate(
    annualBusinessMiles: annual,
    blendedRate: blended,
    deductionUsd: deduction,
    marginalRate: marginalRate,
    estimatedTaxSavedUsd: _round2(deduction * marginalRate),
    workingWeeks: workingWeeks,
  );
}

double _round2(double v) => (v * 100).roundToDouble() / 100;
