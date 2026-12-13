import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/brand.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/app_database.dart';
import '../../domain/entitlements/entitlement.dart';
import '../../domain/tracking/tracking_enums.dart';
import '../paywall/entitlement_controller.dart';
import '../paywall/free_tier.dart';
import '../paywall/paywall_screen.dart';
import '../reports/report_screen.dart';
import '../tracking/tracking_controller.dart';
import '../tracking/tracking_status_card.dart';
import '../trips/trip_geocoding.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(yearSummaryProvider);
    final tripsAsync = ref.watch(recentTripsProvider);
    final monthCount = ref.watch(monthTripCountProvider).valueOrNull ?? 0;
    final t = Theme.of(context).textTheme;

    // Fill missing start/end addresses in the background. Idempotent: rows that
    // already have an address are skipped inside the service.
    final trips = tripsAsync.valueOrNull;
    if (trips != null && trips.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(tripGeocodingProvider).prime(trips);
      });
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [
            Row(
              children: [
                const MileLogMark(size: 30),
                const SizedBox(width: 10),
                Text(
                  'MileLog',
                  style: t.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const Spacer(),
                // Trailing controls scale down on narrow screens instead of
                // overflowing the row (the debug trio made the header too wide).
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (kDebugMode && ref.watch(debugToolsProvider)) ...[
                          IconButton(
                            tooltip: 'Simulate a drive',
                            onPressed: () async {
                              await ref
                                  .read(trackingSnapshotProvider.notifier)
                                  .replayDemoDrive();
                            },
                            icon: const Icon(
                              Icons.play_circle_outline_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Seed demo trips',
                            onPressed: () async {
                              await seedSampleTrips(ref);
                            },
                            icon: const Icon(
                              Icons.science_outlined,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Wipe trips',
                            onPressed: () async {
                              await wipeTrips(ref);
                            },
                            icon: const Icon(
                              Icons.delete_sweep_outlined,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        TextButton(
                          onPressed: () => ReportScreen.open(context),
                          child: const Text('Report'),
                        ),
                        TextButton(
                          onPressed: () => PaywallScreen.open(context),
                          child: const Text('Pro'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const TrackingStatusCard(),
            const SizedBox(height: 18),
            _HeroCard(summary: summary),
            const SizedBox(height: 14),
            _FreeTierMeter(used: monthCount),
            const SizedBox(height: 22),
            Row(
              children: [
                Text('Recent drives', style: t.titleLarge),
                const Spacer(),
                if (summary.unclassifiedCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warn.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.warn.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      '${summary.unclassifiedCount} to classify',
                      style: const TextStyle(
                        color: AppColors.warn,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            tripsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => AppCard(
                child: Text(
                  'Could not read trips: $e',
                  style: t.bodyMedium?.copyWith(color: AppColors.warn),
                ),
              ),
              data: (trips) {
                if (trips.isEmpty) return const _EmptyState();
                return Column(
                  children: [
                    for (final trip in trips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TripTile(trip: trip),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.summary});

  final YearSummary summary;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      color: AppColors.surfaceHigh,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // A route drawn faintly behind the number: depth without a bitmap.
            const Positioned.fill(child: RouteWatermark(opacity: 0.14)),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${summary.year} BUSINESS DEDUCTION',
                        style: t.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'IRS 76¢/mi',
                          style: t.labelSmall?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    money(summary.deductionUsd),
                    style: t.displayMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -2.4,
                      fontSize: 56,
                      height: 1.0,
                      color: AppColors.accent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Stat(
                        label: 'Business miles',
                        value: miles(summary.businessMiles),
                      ),
                      const SizedBox(width: 26),
                      _Stat(
                        label: 'Deductible drives',
                        value: '${summary.businessTrips}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _FreeTierMeter extends ConsumerWidget {
  const _FreeTierMeter({required this.used});

  final int used;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final entitlement = ref.watch(entitlementProvider);
    final isPro = entitlement.isActiveAt(DateTime.now());
    final free = FreeTier.freeTripsPerMonth;
    final ratio = isPro ? 0.0 : (used / free).clamp(0.0, 1.0);
    final atLimit = !isPro && used >= free;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isPro) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.accent,
                  size: 18,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                isPro
                    ? 'Pro active · unlimited drives and exports'
                    : 'Free drives this month',
                style: t.bodyMedium?.copyWith(
                  color: isPro ? AppColors.accent : AppColors.textSecondary,
                  fontWeight: isPro ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              const Spacer(),
              if (!isPro)
                Text(
                  '$used / $free',
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
            ],
          ),
          // No bar on Pro: a full progress bar next to "unlimited" reads as a
          // limit that has been hit.
          if (!isPro) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: AppColors.line,
                valueColor: AlwaysStoppedAnimation(
                  atLimit ? AppColors.warn : AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              EntitlementRules.statusLine(
                entitlement: entitlement,
                tripsThisMonth: used,
                now: DateTime.now(),
              ),
              style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            Icons.directions_car_rounded,
            size: 38,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text('No drives yet', style: t.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Drive somewhere. If the app is armed, the trip shows up here a few '
            'minutes after you park.',
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _TripTile extends ConsumerWidget {
  const _TripTile({required this.trip});

  final TripRow trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final isBusiness = trip.category == TripCategory.business;
    final isPersonal = trip.category == TripCategory.personal;

    return Dismissible(
      key: ValueKey(trip.id),
      // Swipe right = business, left = personal; the row stays put so the list
      // does not jump under the thumb.
      background: _swipeBg(
        Alignment.centerLeft,
        'Business',
        Icons.work_rounded,
      ),
      secondaryBackground: _swipeBg(
        Alignment.centerRight,
        'Personal',
        Icons.person_rounded,
      ),
      confirmDismiss: (direction) async {
        // Resolved here, not in build: rendering a row must not open the
        // database.
        await ref
            .read(tripRepositoryProvider)
            .setCategory(
              trip,
              direction == DismissDirection.startToEnd
                  ? TripCategory.business
                  : TripCategory.personal,
            );
        return false;
      },
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isBusiness ? AppColors.accentDim : AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: isBusiness ? AppColors.accent : AppColors.line,
                ),
              ),
              child: Icon(
                isBusiness
                    ? Icons.work_rounded
                    : isPersonal
                    ? Icons.person_rounded
                    : Icons.help_outline_rounded,
                size: 20,
                color: isBusiness ? AppColors.accent : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.purposeNote ??
                        (isBusiness
                            ? 'Business drive'
                            : isPersonal
                            ? 'Personal drive'
                            : 'Needs a category'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${shortDate(trip.startedAt)} · ${timeOfDay(trip.startedAt)} · '
                    '${miles(trip.distanceMiles)}',
                    style: t.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money(trip.deductionUsd),
                  style: t.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isBusiness
                        ? AppColors.accent
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  centsPerMile(trip.ratePerMile),
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _swipeBg(Alignment align, String label, IconData icon) => Container(
    alignment: align,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    decoration: BoxDecoration(
      color: AppColors.accentDim,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
