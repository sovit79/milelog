import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../onboarding_copy.dart';

class PermissionsStep extends StatelessWidget {
  const PermissionsStep({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      children: [
        Text(
          OnboardingCopy.permissionKicker,
          style: t.labelMedium?.copyWith(
            color: AppColors.accent,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Text(OnboardingCopy.permissionTitle, style: t.headlineMedium),
        const SizedBox(height: 8),
        Text(OnboardingCopy.permissionSubtitle,
            style: t.bodyLarge?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        _PermissionCard(
          icon: Icons.my_location_rounded,
          title: OnboardingCopy.permissionLocationTitle,
          body: OnboardingCopy.permissionLocationBody,
          actionLabel: OnboardingCopy.openSettings,
          onAction: onOpenSettings,
        ),
        const SizedBox(height: 12),
        _PermissionCard(
          icon: Icons.battery_charging_full_rounded,
          title: OnboardingCopy.permissionBatteryTitle,
          body: OnboardingCopy.permissionBatteryBody,
          actionLabel: OnboardingCopy.openSettings,
          onAction: onOpenSettings,
        ),
        const SizedBox(height: 12),
        _PermissionCard(
          icon: Icons.notifications_active_rounded,
          title: OnboardingCopy.permissionNotificationsTitle,
          body: OnboardingCopy.permissionNotificationsBody,
        ),
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accent, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body,
              style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.settings_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
