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
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        const SectionLabel(OnboardingCopy.estimateKicker),
        const SizedBox(height: 12),
        Text(OnboardingCopy.estimateTitle, style: t.headlineMedium),
        const SizedBox(height: 20),
        // One figure, white, with its two readings underneath: what comes off
        // taxable income, and what that is worth at this bracket. The old card
        // showed only the big number, so the tax saving was easy to mistake
        // for the deduction (audit #15).
        AppCard(
          color: AppColors.surfaceHigh,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('ESTIMATED 2026 DEDUCTION'),
              const SizedBox(height: 12),
              Text(money(est.deductionUsd, showCents: false), style: AppType.display),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel('ESTIMATED TAX SAVED'),
                        const SizedBox(height: 4),
                        Text(
                          money(est.estimatedTaxSavedUsd, showCents: false),
                          style: t.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('BRACKET'),
                      const SizedBox(height: 4),
                      Text(
                        '${(est.marginalRate * 100).toStringAsFixed(0)}%',
                        style: t.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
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
                // The assumptions live one step back; this is the entry point
                // that was missing (audit #16).
                action: TextButton(
                  onPressed: () =>
                      ref.read(onboardingControllerProvider.notifier).back(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: AppColors.accent,
                  ),
                  child: const Text('Edit'),
                ),
              ),
              const Divider(height: 26),
              _Row(
                label: 'Business miles a year',
                value: '${milesInt(est.annualBusinessMiles)} mi',
                hint: '${milesInt(weekly)} a week \u00D7 ${est.workingWeeks} weeks',
              ),
              const Divider(height: 26),
              _Row(
                label: 'Blended 2026 IRS rate',
                value: '${(est.blendedRate * 100).toStringAsFixed(2)}\u00A2 / mi',
              ),
              const Divider(height: 26),
              _Row(
                label: 'MileLog after the trial',
                value: '${money(FreeTier.annualPriceUsd)} / yr',
                hint:
                    'vs ${money(FreeTier.competitorAnnualUsd, showCents: false)}/yr elsewhere',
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
    this.action,
  });

  final String label;
  final String value;
  final String? hint;
  final Widget? action;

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
              Row(
                children: [
                  Flexible(child: Text(label, style: t.bodyLarge)),
                  if (action != null) ...[const SizedBox(width: 4), action!],
                ],
              ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(hint!, style: AppType.caption),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
