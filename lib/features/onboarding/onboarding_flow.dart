import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import 'onboarding_copy.dart';
import 'onboarding_controller.dart';
import 'steps/estimate_step.dart';
import 'steps/permissions_step.dart';
import 'steps/profile_step.dart';
import 'steps/welcome_step.dart';

/// Four screens, one CTA. Each step owns its own scroll view; the footer owns
/// the only button in the flow so nothing can be double-tapped into a bad state.
class OnboardingFlow extends ConsumerWidget {
  const OnboardingFlow({super.key});

  static const _totalSteps = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: state.step == 0
                        ? null
                        : IconButton(
                            onPressed: controller.back,
                            icon: const Icon(Icons.arrow_back_rounded),
                            tooltip: 'Back',
                          ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _totalSteps; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 6,
                            width: i == state.step ? 26 : 10,
                            decoration: BoxDecoration(
                              color: i <= state.step
                                  ? AppColors.accent
                                  : AppColors.line,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                child: KeyedSubtree(
                  key: ValueKey(state.step),
                  child: _buildStep(context, ref, state.step),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: state.canContinue
                        ? () => _onContinue(context, ref, state.step)
                        : null,
                    child: Text(_ctaFor(state.step)),
                  ),
                  if (state.step == _totalSteps - 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: TextButton(
                        onPressed: () => _finish(context, ref),
                        child: const Text(OnboardingCopy.permissionSkip),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, WidgetRef ref, int step) => switch (step) {
        0 => const WelcomeStep(),
        1 => const ProfileStep(),
        2 => const EstimateStep(),
        _ => PermissionsStep(
            onOpenSettings: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(
                content: Text(OnboardingCopy.openSettingsHint),
                duration: Duration(seconds: 6),
              )),
          ),
      };

  static String _ctaFor(int step) => switch (step) {
        0 => OnboardingCopy.welcomeCta,
        1 => OnboardingCopy.profileCta,
        2 => OnboardingCopy.estimateCta,
        _ => OnboardingCopy.permissionCta,
      };

  Future<void> _onContinue(BuildContext context, WidgetRef ref, int step) async {
    if (step == _totalSteps - 1) {
      await _finish(context, ref);
      return;
    }
    ref.read(onboardingControllerProvider.notifier).next();
  }

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final state = ref.read(onboardingControllerProvider);
    final profile = state.profile;
    if (profile == null) {
      ref.read(onboardingControllerProvider.notifier).back();
      return;
    }
    await ref.read(onboardingCompletedProvider.notifier).complete(
          profile: profile,
          weeklyMiles: state.weeklyMiles ?? profile.defaultWeeklyMiles,
        );
  }
}
