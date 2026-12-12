import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme.dart';
import '../../../domain/permissions/permission_plan.dart';
import '../../permissions/permission_controller.dart';
import '../onboarding_copy.dart';

/// Step 4: the OS settings that decide whether a drive is ever recorded.
/// Each card reports live status and can trigger its own permission request.
class PermissionsStep extends ConsumerStatefulWidget {
  const PermissionsStep({super.key});

  @override
  ConsumerState<PermissionsStep> createState() => _PermissionsStepState();
}

class _PermissionsStepState extends ConsumerState<PermissionsStep>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Ask the OS what it already allows, after the first frame so the widget
    // tree is not touched during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(permissionSnapshotProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Background location is granted in system settings; when the user comes
    // back, the cards must reflect that.
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionSnapshotProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final snapshot = ref.watch(permissionSnapshotProvider);
    final permissions = ref.read(permissionSnapshotProvider.notifier);

    final locationGranted = snapshot.isGranted(PermissionKind.foregroundLocation);
    final alwaysGranted = snapshot.isGranted(PermissionKind.backgroundLocation);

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
          status: alwaysGranted
              ? 'Always · drives are recorded while the app is closed'
              : locationGranted
                  ? 'While using the app · closed-app drives will be missed'
                  : PermissionPlan.describe(snapshot, PermissionKind.foregroundLocation),
          granted: alwaysGranted,
          actionLabel: alwaysGranted
              ? null
              : locationGranted
                  ? OnboardingCopy.openSettings
                  : 'Allow location',
          onAction: () => permissions.request(
            locationGranted
                ? PermissionKind.backgroundLocation
                : PermissionKind.foregroundLocation,
          ),
        ),
        const SizedBox(height: 12),
        _PermissionCard(
          icon: Icons.directions_car_filled_rounded,
          title: 'Motion & activity',
          body: 'Lets the phone notice you are in a car without waking the GPS. '
              'This is the setting that saves the most battery.',
          status: PermissionPlan.describe(snapshot, PermissionKind.activityRecognition),
          granted: snapshot.isGranted(PermissionKind.activityRecognition),
          actionLabel: snapshot.isGranted(PermissionKind.activityRecognition)
              ? null
              : 'Allow motion',
          onAction: () => permissions.request(PermissionKind.activityRecognition),
        ),
        const SizedBox(height: 12),
        _PermissionCard(
          icon: Icons.notifications_active_rounded,
          title: OnboardingCopy.permissionNotificationsTitle,
          body: OnboardingCopy.permissionNotificationsBody,
          status: PermissionPlan.describe(snapshot, PermissionKind.notifications),
          granted: snapshot.isGranted(PermissionKind.notifications),
          actionLabel: snapshot.isGranted(PermissionKind.notifications)
              ? null
              : 'Allow notifications',
          onAction: () => permissions.request(PermissionKind.notifications),
        ),
        if (snapshot.missing.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'You can grant these later from the home screen. Without the '
            'location setting, drives are not recorded at all.',
            style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.status,
    required this.granted,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String status;
  final bool granted;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final accent = granted ? AppColors.accent : AppColors.warn;
    return AppCard(
      borderColor: granted ? AppColors.accent.withValues(alpha: 0.4) : AppColors.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Icon(
                granted ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                color: accent,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Text(
            status,
            style: t.bodySmall?.copyWith(color: accent, fontWeight: FontWeight.w700),
          ),
          if (actionLabel != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.settings_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ),
        ],
      ),
    );
  }
}
