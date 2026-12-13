import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/app/providers.dart';
import 'package:milelog/core/theme.dart';
import 'package:milelog/data/app_database.dart';
import 'package:milelog/domain/geocoding/geocoder.dart';
import 'package:milelog/domain/reports/report_models.dart';
import 'package:milelog/domain/tracking/tracking_enums.dart';
import 'package:milelog/domain/tracking/tracking_state_machine.dart';
import 'package:milelog/features/home/home_screen.dart';
import 'package:milelog/features/onboarding/onboarding_copy.dart';
import 'package:milelog/features/onboarding/onboarding_flow.dart';
import 'package:milelog/features/paywall/paywall_screen.dart';
import 'package:milelog/features/reports/report_controller.dart';
import 'package:milelog/features/reports/report_screen.dart';
import 'package:milelog/features/tracking/tracking_controller.dart';
import 'package:milelog/features/tracking/tracking_engine.dart';
import 'package:milelog/features/trips/trip_geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bare app screens at 1080x1920 — no caption band — for the promo video.
///
///   flutter test test/video_frames_test.dart --update-goldens
///   -> store/video-frames/*.png
const _fonts = r'C:\dev\flutter\bin\cache\artifacts\material_fonts';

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
  tester.view.devicePixelRatio = 1080 / 420;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _NoopWriter implements AddressWriter {
  @override
  Future<void> saveAddresses(String id, {String? start, String? end}) async {}
}

class _RecordingController extends TrackingController {
  @override
  TrackingSnapshot build() => const TrackingSnapshot(
        state: TrackingState.tracking,
        liveMiles: 16.7,
        enabled: true,
      );
}

class _WatchingController extends TrackingController {
  @override
  TrackingSnapshot build() =>
      const TrackingSnapshot(state: TrackingState.idle, liveMiles: 0, enabled: true);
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
  required String from,
  required String to,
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

Widget _bare(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: child,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('frame: home', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({
      'entitlement.plan': 'pro',
      'entitlement.source': 'store',
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
        recentTripsProvider.overrideWith((ref) => Stream.value(_trips())),
        monthTripCountProvider.overrideWith((ref) => Stream.value(12)),
        trackingSnapshotProvider.overrideWith(_RecordingController.new),
        tripGeocodingProvider.overrideWithValue(TripGeocoding(
          writer: _NoopWriter(),
          geocoder: EndpointGeocoder(_NullGeocoder()),
        )),
      ],
      child: _bare(const HomeScreen()),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../store/video-frames/10_home.png'));
  });

  testWidgets('frame: watching', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({
      'entitlement.plan': 'pro',
      'entitlement.source': 'store',
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
        recentTripsProvider.overrideWith((ref) => Stream.value(<TripRow>[])),
        monthTripCountProvider.overrideWith((ref) => Stream.value(0)),
        trackingSnapshotProvider.overrideWith(_WatchingController.new),
        tripGeocodingProvider.overrideWithValue(TripGeocoding(
          writer: _NoopWriter(),
          geocoder: EndpointGeocoder(_NullGeocoder()),
        )),
      ],
      child: _bare(const HomeScreen()),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../store/video-frames/11_watching.png'));
  });

  testWidgets('frame: report', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({
      'entitlement.plan': 'pro',
      'entitlement.source': 'store',
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
        reportProvider(2026).overrideWith((ref) async => _report()),
      ],
      child: _bare(const ReportScreen()),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../store/video-frames/12_report.png'));
  });

  testWidgets('frame: paywall', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
      ],
      child: _bare(const PaywallScreen()),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../store/video-frames/13_paywall.png'));
  });

  testWidgets('frame: onboarding estimate', (tester) async {
    _phone(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
        debugToolsProvider.overrideWithValue(false),
      ],
      child: _bare(const OnboardingFlow()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text(OnboardingCopy.welcomeCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rideshare'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, OnboardingCopy.profileCta));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../store/video-frames/14_estimate.png'));
  });
}
