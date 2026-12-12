import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../../domain/tracking/tracking_state_machine.dart';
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
    final (color, label) = switch (snapshot.state) {
      TrackingState.tracking => (
          AppColors.accent,
          'Recording · ${snapshot.liveMiles.toStringAsFixed(1)} mi',
        ),
      TrackingState.armed => (AppColors.warn, 'Armed · waiting for speed'),
      _ => (AppColors.textSecondary, 'Auto-tracking off'),
    };

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: t.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (snapshot.isRecording)
            TextButton(onPressed: onStop, child: const Text('Stop'))
          else
            TextButton(onPressed: onEnable, child: const Text('Enable')),
        ],
      ),
    );
  }
}
