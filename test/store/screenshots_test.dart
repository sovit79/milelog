import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/app/providers.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/data/app_database.dart';
import 'package:milelog/domain/geocoding/geocoder.dart';
import 'package:milelog/domain/tracking/tracking_enums.dart';
import 'package:milelog/features/home/home_screen.dart';
import 'package:milelog/features/onboarding/onboarding_copy.dart';
import 'package:milelog/features/onboarding/onboarding_flow.dart';
import 'package:milelog/features/paywall/paywall_screen.dart';
import 'package:milelog/features/reports/report_controller.dart';
import 'package:milelog/features/reports/report_screen.dart';
import 'package:milelog/features/tracking/tracking_status_card.dart';
import 'package:milelog/features/tracking/tracking_controller.dart';
import 'package:milelog/features/tracking/tracking_engine.dart';
import 'package:milelog/features/trips/trip_geocoding.dart';
import 'package:milelog/domain/reports/report_models.dart';
import 'package:milelog/domain/tracking/tracking_state_machine.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders the Play Store screenshots at 1080x1920 from the real widgets.
///
///   flutter test test/store/screenshots_test.dart --update-goldens
///   -> store/screenshots/0*.png
const _fonts = r'C:\dev\flutter\bin\cache\artifacts\material_fonts';
const double _w = 420; // logical width; dpr below turns it into 1080 px

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$_fonts\\$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]);
  await load('MaterialIcons', ['materialicons-regular.otf']);
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1080 / _w;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _NoopWriter implements AddressWriter {
  @override
  Future<void> saveAddresses(String id, {String? start, String? end}) async {}
}

/// The real card, driven by a recording snapshot, so the store shot shows the
/// product working instead of "Auto-tracking off".
class _RecordingController extends TrackingController {
  @override
  TrackingSnapshot build() => const TrackingSnapshot(
        state: TrackingState.tracking,
        liveMiles: 16.7,
      );
}

class _NullGeocoder implements Geocoder {
  @override
  Future<String?> reverse(double lat, double lng) async => null;
}

TripRow _trip(
  int i, {
  required DateTime at,
  required double miles,
  required TripCategory category,
  required double rate,
  String from = 'Home',
  String to = 'Client site',
  String? purpose,
}) =>
    TripRow(
      id: 'trip-$i',
      startedAt: at,
      endedAt: at.add(Duration(minutes: (miles * 2).round())),
      distanceMiles: miles,
      startLat: 37.3382,
      startLng: -121.8863,
      endLat: 37.7749,
      endLng: -122.4194,
      startAddress: from,
      endAddress: to,
      category: category,
      purposeNote: purpose,
      ratePerMile: rate,
      deductionUsd: ((miles * rate * 100).round()) / 100,
      detectionSource: DetectionSource.activity,
      autoClassified: false,
      syncedAt: null,
    );

List<TripRow> _trips() {
  final today = DateTime(2026, 12, 13, 8);
  const purposes = [
    'Client visit',
    'Property showing',
    'Job site walkthrough',
    'Airport pickup',
    'Delivery route',
  ];
  const ends = [
    '1 Almaden Blvd, San Jose',
    '900 Cherry Ave, San Bruno',
    '88 Kearny St, San Francisco',
  ];
  return [
    for (var i = 0; i < 6; i++)
      _trip(
        i,
        at: today.subtract(Duration(days: i, hours: i)),
        miles: [20.0, 30.0, 40.0, 12.0, 35.0, 22.0][i],
        category: TripCategory.business,
        rate: 0.76,
        from: i.isEven ? 'Home' : ends[i % ends.length],
        to: ends[i % ends.length],
        purpose: purposes[i % purposes.length],
      ),
  ];
}

TripReport _report() => TripReportBuilder.build(
      year: 2026,
      generatedAt: DateTime(2026, 12, 13, 9),
      rateNotes: const [
        '72.5 cents/mi (Jan 1 - Jun 30, 2026)',
        '76.0 cents/mi (Jul 1 - Dec 31, 2026)',
      ],
      trips: [
        for (var i = 0; i < 9; i++)
          ReportTrip(
            startedAt: DateTime(2026, 2 + i, 4 + i, 9),
            endedAt: DateTime(2026, 2 + i, 4 + i, 10),
            distanceMiles: 14.0 + i * 5.3,
            isBusiness: true,
            ratePerMile: 0.76,
            deductionUsd: ((14.0 + i * 5.3) * 0.76 * 100).round() / 100,
            startAddress: 'Home',
            endAddress: '1 Almaden Blvd, San Jose',
            purposeNote: i.isEven ? 'Client visit' : 'Job site walkthrough',
          ),
      ],
    );

/// Caption + phone screen, the shape Play Store listings expect.
Widget _sheet({
  required String kicker,
  required String headline,
  required Widget child,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: Scaffold(
      backgroundColor: AppColors.ink,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.navigation_rounded,
                          size: 13, color: Color(0xFF04150E)),
                    ),
                    const SizedBox(width: 8),
                    Text('MileLog',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          letterSpacing: 0.3,
                        )),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  headline,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 23,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  kicker,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: AppColors.ink),
                child: child,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('01 home', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({
      'entitlement.plan': 'pro',
      'entitlement.source': 'store',
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
        recentTripsProvider.overrideWith((ref) => Stream.value(_trips())),
        monthTripCountProvider.overrideWith((ref) => Stream.value(12)),
        trackingSnapshotProvider.overrideWith(_RecordingController.new),
        tripGeocodingProvider.overrideWithValue(TripGeocoding(
          writer: _NoopWriter(),
          geocoder: EndpointGeocoder(_NullGeocoder()),
        )),
      ],
      child: _sheet(
        kicker: 'Every drive recorded in the background',
        headline: 'Your deduction,\nupdating live.',
        child: const HomeScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../store/screenshots/01_home.png'));
  });

  testWidgets('02 estimate', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
      ],
      child: _sheet(
        kicker: 'Based on the 2026 IRS standard mileage rates',
        headline: 'Know the number\nbefore you drive.',
        child: const OnboardingFlow(),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rideshare'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, OnboardingCopy.profileCta));
    await tester.pumpAndSettle();

    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../store/screenshots/02_estimate.png'));
  });

  testWidgets('03 report', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({
      'entitlement.plan': 'pro',
      'entitlement.source': 'store',
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
        reportProvider(2026).overrideWith((ref) async => _report()),
      ],
      child: _sheet(
        kicker: 'PDF and CSV, ready for your accountant',
        headline: 'One tap to the\npaperwork.',
        child: const ReportScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../store/screenshots/03_report.png'));
  });

  testWidgets('04 recorder', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      _sheet(
        kicker: 'Bluetooth, motion and GPS all watch for a drive',
        headline: 'It starts itself.\nIt never loses a mile.',
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              TrackingStatusView(
                snapshot: TrackingSnapshot(state: TrackingState.tracking, liveMiles: 16.7),
                onStop: _noop,
              ),
              SizedBox(height: 14),
              TrackingStatusView(
                snapshot: TrackingSnapshot(state: TrackingState.armed, liveMiles: 0),
                onEnable: _noop,
              ),
              SizedBox(height: 14),
              TrackingStatusView(
                snapshot: TrackingSnapshot.idle,
                onEnable: _noop,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../store/screenshots/04_recorder.png'));
  });

  testWidgets('05 paywall', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
      ],
      child: _sheet(
        kicker: 'No ads. No insurance upsells. Cancel any time.',
        headline: r'$29.99 a year, not $140.',
        child: const PaywallScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../store/screenshots/05_paywall.png'));
  });
}

void _noop() {}
