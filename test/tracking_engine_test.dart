import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/data/repository_trip_sink.dart';
import 'package:milelog/domain/tax/deduction_calculator.dart';
import 'package:milelog/domain/tax/irs_rates.dart';
import 'package:milelog/domain/tracking/fix_source.dart';
import 'package:milelog/domain/tracking/gps_fix.dart';
import 'package:milelog/domain/tracking/gpx.dart';
import 'package:milelog/domain/tracking/tracking_enums.dart';
import 'package:milelog/domain/tracking/tracking_state_machine.dart';
import 'package:milelog/domain/tracking/trip_draft.dart';
import 'package:milelog/features/tracking/demo_drive.dart';
import 'package:milelog/features/tracking/tracking_engine.dart';

import 'support/fakes.dart';

final _t0 = DateTime.utc(2026, 3, 2, 8);

double _latAfter(double miles) => 37.0 + miles / 69.05;

GpsFix _fix(DateTime at, {double miles = 0, double mph = 30, double? acc = 5}) => GpsFix(
      timestamp: at,
      lat: _latAfter(miles),
      lng: -122.0,
      speedMph: mph,
      accuracyMeters: acc,
    );

/// A 6 mile drive with a 4 minute stop at the end.
List<GpsFix> _drive() {
  final fixes = <GpsFix>[
    _fix(_t0, miles: 0, mph: 0),
    _fix(_t0.add(const Duration(seconds: 5)), miles: 0),
    _fix(_t0.add(const Duration(seconds: 40)), miles: 0.4),
  ];
  for (var i = 1; i <= 12; i++) {
    fixes.add(_fix(
      _t0.add(Duration(seconds: 40 + i * 30)),
      miles: 0.4 + i * 0.4666,
      mph: 55,
    ));
  }
  final stopAt = _t0.add(const Duration(minutes: 7));
  fixes
    ..add(_fix(stopAt, miles: 6.0, mph: 0))
    ..add(_fix(stopAt.add(const Duration(minutes: 4, seconds: 10)), miles: 6.0, mph: 0));
  return fixes;
}

void main() {
  group('TrackingEngine feeding fixes', () {
    test('a drive is finalized once and handed to the sink', () async {
      final sink = InMemoryTripSink();
      final snapshots = <TrackingSnapshot>[];
      final engine = TrackingEngine(
        sink: sink,
        onSnapshot: snapshots.add,
      );

      engine.handleActivity(true, _t0);
      expect(engine.snapshot.isArmed, isTrue);

      for (final f in _drive()) {
        engine.feed(f);
      }
      await Future<void>.delayed(Duration.zero);

      expect(sink.saved, hasLength(1));
      expect(sink.saved.single.distanceMiles, closeTo(6.0, 0.2));
      expect(engine.state, TrackingState.idle);
      expect(snapshots.any((s) => s.isRecording), isTrue);
      expect(snapshots.last.isRecording, isFalse);
    });

    test('live miles grow while recording', () async {
      final sink = InMemoryTripSink();
      final lives = <double>[];
      final engine = TrackingEngine(
        sink: sink,
        onSnapshot: (s) {
          if (s.isRecording) lives.add(s.liveMiles);
        },
      );
      engine.handleActivity(true, _t0);
      for (final f in _drive()) {
        engine.feed(f);
      }
      expect(lives.length, greaterThan(5));
      expect(lives.first, lessThan(lives.last));
      expect(lives.last, closeTo(6.0, 0.3));
    });

    test('a 0.05 mile blip never reaches the sink', () async {
      final sink = InMemoryTripSink();
      final discarded = <String>[];
      final engine = TrackingEngine(
        sink: sink,
        onDiscarded: (reason, miles) => discarded.add(reason),
      );
      engine.handleActivity(true, _t0);
      engine.feed(_fix(_t0.add(const Duration(seconds: 5)), miles: 0, mph: 25));
      engine.feed(_fix(_t0.add(const Duration(seconds: 40)), miles: 0.02, mph: 25));
      final stopAt = _t0.add(const Duration(minutes: 1));
      engine.feed(_fix(stopAt, miles: 0.05, mph: 0));
      engine.feed(_fix(stopAt.add(const Duration(minutes: 5)), miles: 0.05, mph: 0));
      await Future<void>.delayed(Duration.zero);

      expect(sink.saved, isEmpty);
      expect(discarded, contains('below_min_trip'));
    });

    test('stop() closes an in-progress drive', () async {
      final sink = InMemoryTripSink();
      final engine = TrackingEngine(sink: sink);
      engine.handleActivity(true, _t0);
      for (final f in _drive().take(10)) {
        engine.feed(f);
      }
      expect(engine.state, TrackingState.tracking);
      engine.stop(_t0.add(const Duration(minutes: 6)));
      await Future<void>.delayed(Duration.zero);
      expect(sink.saved, hasLength(1));
    });
  });

  group('TrackingEngine attached to sources', () {
    test('subscribes, flips GPS accuracy with the state, saves on finalize',
        () async {
      final sink = InMemoryTripSink();
      final gps = FakeGpsSource();
      final activity = FakeActivitySource();
      final engine = TrackingEngine(sink: sink);

      await engine.attach(gps: gps, activity: activity);
      expect(gps.started, isTrue);
      expect(activity.started, isTrue);

      activity.emit(true);
      await Future<void>.delayed(Duration.zero);
      expect(engine.state, TrackingState.armed);

      for (final f in _drive()) {
        gps.emit(f);
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(sink.saved, hasLength(1));
      // High accuracy while driving, balanced again after the trip ends.
      expect(gps.accuracyChanges.first, isTrue);
      expect(gps.accuracyChanges.last, isFalse);

      await engine.detach();
      expect(gps.started, isFalse);
    });

    test('bluetooth connect/disconnect carries a trip end to end', () async {
      final sink = InMemoryTripSink();
      final gps = FakeGpsSource();
      final bt = FakeBluetoothSource();
      final engine = TrackingEngine(sink: sink);
      await engine.attach(gps: gps, bluetooth: bt);

      bt.emit(true);
      await Future<void>.delayed(Duration.zero);
      for (final f in _drive().take(12)) {
        gps.emit(f);
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(engine.state, TrackingState.tracking);

      bt.emit(false);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(sink.saved, hasLength(1));
      expect(sink.saved.single.detectionSource.name, 'bluetooth');
      await engine.detach();
    });
  });

  group('GPX replay to money', () {
    test('a recorded drive becomes a priced trip', () async {
      const gpx = '''<gpx><trk><trkseg>
<trkpt lat="37.00000" lon="-122.00000"><time>2026-09-14T15:00:00Z</time></trkpt>
<trkpt lat="37.00100" lon="-122.00000"><time>2026-09-14T15:00:10Z</time></trkpt>
<trkpt lat="37.01000" lon="-122.00000"><time>2026-09-14T15:01:40Z</time></trkpt>
<trkpt lat="37.02000" lon="-122.00000"><time>2026-09-14T15:03:20Z</time></trkpt>
<trkpt lat="37.03000" lon="-122.00000"><time>2026-09-14T15:05:00Z</time></trkpt>
<trkpt lat="37.03000" lon="-122.00000"><time>2026-09-14T15:10:00Z</time></trkpt>
<trkpt lat="37.03000" lon="-122.00000"><time>2026-09-14T15:16:00Z</time></trkpt>
</trkseg></trk></gpx>''';
      final fixes = GpxParser.parse(gpx);
      final sink = InMemoryTripSink();
      final engine = TrackingEngine(sink: sink);

      // The log starts already moving; the speed fallback should arm on its own.
      for (final f in fixes) {
        engine.feed(f);
      }
      await Future<void>.delayed(Duration.zero);

      expect(sink.saved, hasLength(1));
      final trip = sink.saved.single;
      expect(trip.distanceMiles, closeTo(2.07, 0.15));
      expect(trip.detectionSource.name, anyOf('speed', 'activity'));

      final priced = DeductionCalculator(IrsRates.defaultCalendar).forTrip(
        startedAt: trip.startedAt,
        endedAt: trip.endedAt,
        miles: trip.distanceMiles,
      );
      // September is in the 76c half of 2026.
      expect(priced.amountUsd, closeTo(trip.distanceMiles * 0.76, 0.02));
      expect(priced.slices.single.rate, closeTo(0.76, 1e-9));
    });
  });

  test('the QA demo drive replays into exactly one priced trip', () async {
    final sink = InMemoryTripSink();
    final engine = TrackingEngine(sink: sink);
    final fixes = demoDriveFixes(startedAt: _t0);
    for (final f in fixes) {
      engine.feed(f);
    }
    await Future<void>.delayed(Duration.zero);

    expect(sink.saved, hasLength(1));
    expect(sink.saved.single.distanceMiles, closeTo(3.4, 0.2));
    // The demo log starts parked, so the trip must be opened by the speed
    // fallback rather than by a motion event.
    expect(sink.saved.single.detectionSource.name, 'speed');
  });

  test('RepositoryTripSink forwards the draft to the repository', () async {
    final sink = RepositoryTripSink(null);
    final draft = TripDraft(
      startedAt: _t0,
      endedAt: _t0.add(const Duration(minutes: 10)),
      distanceMiles: 1,
      route: [_fix(_t0), _fix(_t0.add(const Duration(minutes: 10)), miles: 1)],
      detectionSource: DetectionSource.activity,
    );
    // A null repository is a programming error, not a silent no-op.
    expect(() => sink.save(draft), throwsA(isA<StateError>()));
  });
}
