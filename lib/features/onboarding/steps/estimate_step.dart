import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../../paywall/free_tier.dart';
import '../onboarding_copy.dart';
import '../onboarding_controller.dart';

class EstimateStep extends ConsumerWidget {
  const EstimateStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final state = ref.watch(onboardingControllerProvider);
    final weekly = state.weeklyMiles ?? state.profile?.defaultWeeklyMiles ?? 350;
    final est = ref.watch(savingsEstimateProvider(weekly));

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      children: [
        Text(
          OnboardingCopy.estimateKicker,
          style: t.labelMedium?.copyWith(
            color: AppColors.accent,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Text(OnboardingCopy.estimateTitle, style: t.headlineMedium),
        const SizedBox(height: 20),
        AppCard(
          color: AppColors.surfaceHigh,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ESTIMATED 2026 DEDUCTION',
                  style: t.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 6),
              Text(
                money(est.deductionUsd, showCents: false),
                style: t.displayMedium?.copyWith(
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2,
                  height: 1.0,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${milesInt(est.annualBusinessMiles)} business miles a year',
                style: t.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              _Row(
                label: 'Weekly business miles',
                value: '${milesInt(weekly)} mi',
              ),
              const Divider(height: 26),
              _Row(
                label: 'Business miles a year',
                value: '${milesInt(est.annualBusinessMiles)} mi',
                hint: '${milesInt(weekly)} a week × ${est.workingWeeks} weeks',
              ),
              const Divider(height: 26),
              _Row(
                label: 'Blended 2026 IRS rate',
                value: '${(est.blendedRate * 100).toStringAsFixed(2)}¢/mi',
              ),
              const Divider(height: 26),
              _Row(
                label: 'Estimated tax saved',
                value: money(est.estimatedTaxSavedUsd, showCents: false),
                hint: 'at a ${(est.marginalRate * 100).toStringAsFixed(0)}% bracket',
              ),
              const Divider(height: 26),
              _Row(
                label: 'MileLog 1 year',
                value: money(FreeTier.annualPriceUsd),
                hint: 'vs ${money(FreeTier.competitorAnnualUsd, showCents: false)}/yr elsewhere',
                highlight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          OnboardingCopy.estimateDisclaimer,
          style: t.bodySmall?.copyWith(color: AppColors.textSecondary, height: 1.4),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.hint,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String? hint;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: t.bodyLarge),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(hint!,
                      style: t.bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: highlight ? AppColors.accent : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
