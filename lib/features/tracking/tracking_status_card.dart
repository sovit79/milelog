import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../paywall/entitlement_controller.dart';
import '../paywall/paywall_screen.dart';
import 'tracking_controller.dart';
import 'tracking_engine.dart';

/// Recorder state banner. Mirrors what the ongoing notification will show once
/// the foreground service lands, so the promise is visible even before then.
class TrackingStatusCard extends ConsumerWidget {
  const TrackingStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(trackingSnapshotProvider);
    final controller = ref.read(trackingSnapshotProvider.notifier);
    return TrackingStatusView(
      snapshot: snapshot,
      onStop: controller.stopTracking,
      onEnable: () async {
        // Free plan: once the month's drives are used, the paywall is the next
        // screen. The current drive is never cut off mid-trip.
        final used = ref.read(monthTripCountProvider).valueOrNull ?? 0;
        final entitlement = ref.read(entitlementProvider.notifier);
        if (!entitlement.canStartTrip(used)) {
          await PaywallScreen.open(context);
          return;
        }
        final started = await controller.startPlatformTracking();
        if (!started && context.mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(
              content: Text(
                'Location permission is required to record drives. '
                'Turn it on in system settings.',
              ),
            ));
        }
      },
    );
  }
}

/// Stateless half, so the three states can be rendered in a golden without a
/// database or a recorder.
class TrackingStatusView extends StatelessWidget {
  const TrackingStatusView({
    super.key,
    required this.snapshot,
    this.onStop,
    this.onEnable,
  });

  final TrackingSnapshot snapshot;
  final VoidCallback? onStop;
  final VoidCallback? onEnable;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    // Four states, matching the ongoing notification word for word. Only the
    // dot carries color — recording/watching mint, armed amber, off neutral —
    // and the label stays white so state reads at a glance without shouting.
    final (dot, label) = switch (snapshot) {
      _ when snapshot.isRecording => (
          AppColors.accent,
          'Recording \u00B7 ${snapshot.liveMiles.toStringAsFixed(1)} mi',
        ),
      _ when snapshot.isArmed => (AppColors.warn, 'Armed \u00B7 waiting for speed'),
      _ when snapshot.enabled => (AppColors.accent, 'Watching for drives'),
      _ => (AppColors.textMuted, 'Auto-tracking off'),
    };
    final running = snapshot.enabled || snapshot.isRecording;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: t.bodyMedium?.copyWith(
                color: running
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filled pill: this is the one action on the home screen.
          FilledButton(
            onPressed: running ? onStop : onEnable,
            style: FilledButton.styleFrom(
              minimumSize: const Size(84, 40),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              backgroundColor: running
                  ? AppColors.surfaceHigh
                  : AppColors.accent,
              foregroundColor: running
                  ? AppColors.textPrimary
                  : const Color(0xFF04150E),
              side: running ? const BorderSide(color: AppColors.line) : null,
              textStyle: t.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(running ? 'Stop' : 'Enable'),
          ),
        ],
      ),
    );
  }
}
