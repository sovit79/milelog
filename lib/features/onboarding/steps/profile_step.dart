import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../domain/onboarding/savings_estimate.dart';
import '../onboarding_copy.dart';
import '../onboarding_controller.dart';

class ProfileStep extends ConsumerWidget {
  const ProfileStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      children: [
        Text(
          OnboardingCopy.profileKicker,
          style: t.labelMedium?.copyWith(
            color: AppColors.accent,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Text(OnboardingCopy.profileTitle, style: t.headlineMedium),
        const SizedBox(height: 8),
        Text(OnboardingCopy.profileSubtitle,
            style: t.bodyLarge?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        for (final p in DriverProfile.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ProfileTile(
              profile: p,
              selected: state.profile == p,
              onTap: () => controller.selectProfile(p),
            ),
          ),
        const SizedBox(height: 18),
        Text(OnboardingCopy.weeklyMilesLabel, style: t.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final miles in const [150, 250, 350, 450, 600, 800])
              _MileChip(
                miles: miles,
                selected: state.weeklyMiles == miles,
                onTap: () => controller.setWeeklyMiles(miles),
              ),
          ],
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final DriverProfile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      color: selected ? AppColors.accentDim : AppColors.surface,
      borderColor: selected ? AppColors.accent : AppColors.line,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.label,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(profile.subtitle,
                    style: t.bodySmall?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.accent : AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _MileChip extends StatelessWidget {
  const _MileChip({
    required this.miles,
    required this.selected,
    required this.onTap,
  });

  final int miles;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: selected ? AppColors.accent : AppColors.line),
        ),
        child: Text(
          '$miles mi',
          style: t.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF04150E) : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
