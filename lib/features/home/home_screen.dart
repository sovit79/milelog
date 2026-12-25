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
import '../trips/manual_trip_sheet.dart';
import '../trips/trip_geocoding.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(yearSummaryProvider);
    final tripsAsync = ref.watch(recentTripsProvider);
    final monthCount = ref.watch(monthTripCountProvider).valueOrNull ?? 0;
    final isPro = ref
        .watch(entitlementProvider)
        .isActiveAt(DateTime.now());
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
                    fontWeight: FontWeight.w800,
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
                        AppChip(
                          label: 'Report',
                          icon: Icons.description_outlined,
                          onTap: () => ReportScreen.open(context),
                        ),
                        const SizedBox(width: 8),
                        // Neutral outline: subscription never competes with the
                        // single mint action on the screen.
                        AppChip(
                          label: isPro ? 'Pro' : 'Go Pro',
                          icon: isPro
                              ? Icons.verified_rounded
                              : Icons.auto_awesome_outlined,
                          color: isPro
                              ? AppColors.textSecondary
                              : AppColors.proOutline,
                          onTap: () => PaywallScreen.open(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const TrackingStatusCard(),
            const SizedBox(height: 18),
            _HeroCard(summary: summary),
            if (!isPro) ...[
              const SizedBox(height: 14),
              _FreeTierMeter(used: monthCount),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                const SectionLabel('RECENT DRIVES'),
                const Spacer(),
                if (summary.unclassifiedCount > 0)
                  AppChip(
                    label: '${summary.unclassifiedCount} to classify',
                    icon: Icons.error_outline_rounded,
                    color: AppColors.warn,
                    filled: true,
                  ),
              ],
            ),
            const SizedBox(height: 12),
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
    final hasAmount = summary.deductionUsd > 0;
    return AppCard(
      color: AppColors.surfaceHigh,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SectionLabel('${summary.year} BUSINESS DEDUCTION'),
                      ),
                      // Static reference text, not a chip: chips on this screen
                      // are things you can tap.
                      Text(
                        'IRS ${centsPerMile(hasAmount && summary.businessMiles > 0 ? summary.deductionUsd / summary.businessMiles : 0.76)}/mi',
                        style: AppType.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Money is white; when there is nothing yet it dims so a zero
                  // does not shout like a result.
                  Text(
                    money(summary.deductionUsd),
                    style: AppType.display.copyWith(
                      color: hasAmount
                          ? AppColors.money
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          label: 'Business miles',
                          value: miles(summary.businessMiles),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: AppColors.line,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      Expanded(
                        child: _Stat(
                          label: 'Deductible drives',
                          value: '${summary.businessTrips}',
                        ),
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
        Text(label, style: AppType.caption.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 3),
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
    final free = FreeTier.freeTripsPerMonth;
    final ratio = (used / free).clamp(0.0, 1.0);
    final atLimit = used >= free;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Free drives this month',
                style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const Spacer(),
              Text(
                '$used / $free',
                style: t.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: atLimit ? AppColors.warn : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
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
            style: AppType.caption,
          ),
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
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.directions_car_rounded,
              size: 26,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Text('No drives yet', style: AppType.title),
          const SizedBox(height: 6),
          Text(
            'Turn on auto-tracking above and your first trip shows up here a '
            'few minutes after you park.',
            textAlign: TextAlign.center,
            style: t.bodyMedium,
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => ManualTripSheet.open(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add a drive manually'),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isBusiness ? AppColors.accentDim : AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isBusiness
                    ? Icons.work_rounded
                    : isPersonal
                    ? Icons.person_rounded
                    : Icons.help_outline_rounded,
                size: 19,
                color: isBusiness
                    ? AppColors.accent
                    : isPersonal
                    ? AppColors.textSecondary
                    : AppColors.warn,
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
                            ? (trip.autoClassified
                                ? 'Business drive · auto'
                                : 'Business drive')
                            : isPersonal
                            ? (trip.autoClassified
                                ? 'Personal drive · auto'
                                : 'Personal drive')
                            : 'Needs a category'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${shortDate(trip.startedAt)} \u00B7 ${timeOfDay(trip.startedAt)} \u00B7 '
                    '${miles(trip.distanceMiles)}',
                    style: AppType.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Money is white everywhere; business rows are told apart by
                // the icon tile and the rate, not by a colored number.
                Text(
                  money(trip.deductionUsd),
                  style: t.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isBusiness
                        ? AppColors.money
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${centsPerMile(trip.ratePerMile)}/mi',
                  style: AppType.caption.copyWith(color: AppColors.textMuted),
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
      borderRadius: BorderRadius.circular(18),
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
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
