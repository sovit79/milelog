import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/theme.dart';
import '../onboarding_copy.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      children: [
        const SizedBox(height: 8),
        Text(
          OnboardingCopy.welcomeKicker,
          style: t.labelMedium?.copyWith(
            color: AppColors.accent,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Text(OnboardingCopy.welcomeTitle, style: t.displaySmall),
        const SizedBox(height: 14),
        Text(
          OnboardingCopy.welcomeSubtitle,
          style: t.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        const _LiveDrivePreview(),
        const SizedBox(height: 24),
        for (final bullet in OnboardingCopy.welcomeBullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.accent, size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(bullet, style: t.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Shows what the ongoing notification looks like, so the promise is concrete
/// before the user grants anything.
class _LiveDrivePreview extends StatelessWidget {
  const _LiveDrivePreview();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.accentDim,
      borderColor: AppColors.accent.withValues(alpha: 0.35),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.navigation_rounded,
                color: Color(0xFF04150E), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recording drive',
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('16.7 mi · 22 min · 1:04 PM',
                    style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          Text(money(12.4),
              style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
