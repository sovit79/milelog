import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/tracking/gps_fix.dart';
import 'package:milelog/domain/tracking/tracking_config.dart';
import 'package:milelog/domain/tracking/tracking_enums.dart';
import 'package:milelog/domain/tracking/tracking_state_machine.dart';

final _t0 = DateTime.utc(2026, 3, 2, 8, 0, 0);

/// ~0.69 miles per 0.01 degrees of latitude.
double _latAfter(double miles) => 37.0 + miles / 69.05;

GpsFix _fix(
  DateTime at, {
  double milesDriven = 0,
  double speedMph = 30,
  double? accuracyMeters = 5,
}) =>
    GpsFix(
      timestamp: at,
      lat: _latAfter(milesDriven),
      lng: -122.0,
      speedMph: speedMph,
      accuracyMeters: accuracyMeters,
    );

List<T> _of<T extends TrackingEvent>(List<TrackingEvent> events) =>
    events.whereType<T>().toList();

void main() {
  group('arming', () {
    test('vehicle activity arms without starting a trip', () {
      final sm = TripStateMachine();
      final events = sm.onVehicleActivity(inVehicle: true, at: _t0);
      expect(sm.state, TrackingState.armed);
      expect(sm.armSource, ArmSource.activity);
      expect(_of<TripStarted>(events), isEmpty);
    });

    test('walking speed never starts a trip and the arm expires', () {
      final sm = TripStateMachine();
      sm.onVehicleActivity(inVehicle: true, at: _t0);

      // 5 mph for three minutes: below the 10 mph entry gate, still armed.
      for (var i = 1; i <= 3; i++) {
        final e = sm.onFix(_fix(_t0.add(Duration(minutes: i)), speedMph: 5));
        expect(sm.state, TrackingState.armed);
        expect(_of<TripStarted>(e), isEmpty);
      }
      // armTimeout is 3 minutes, so the fourth idle minute drops the arm.
      sm.onFix(_fix(_t0.add(const Duration(minutes: 4)), speedMph: 5));
      expect(sm.state, TrackingState.idle);
    });

    test('leaving the vehicle while armed cancels silently', () {
      final sm = TripStateMachine();
      sm.onVehicleActivity(inVehicle: true, at: _t0);
      final events = sm.onVehicleActivity(
        inVehicle: false,
        at: _t0.add(const Duration(seconds: 20)),
      );
      expect(sm.state, TrackingState.idle);
      expect(_of<TripDiscarded>(events), isEmpty);
    });

    test('speed alone arms when activity and bluetooth both miss', () {
      final sm = TripStateMachine();
      final events = sm.onFix(_fix(_t0, speedMph: 40));
      expect(sm.state, TrackingState.armed);
      expect(sm.armSource, ArmSource.speed);
      expect(_of<TrackingStateChanged>(events).last.to, TrackingState.armed);
    });
  });

  group('driving', () {
    test('sustained speed starts recording, stopping finalizes it', () {
      final sm = TripStateMachine();
      sm.onVehicleActivity(inVehicle: true, at: _t0);

      // Not yet: 20 seconds of speed is under the 30s sustain.
      expect(_of<TripStarted>(sm.onFix(_fix(_t0.add(const Duration(seconds: 5)), milesDriven: 0.0))),
          isEmpty);
      expect(sm.state, TrackingState.armed);

      // 40 seconds after the first fast fix the gate opens.
      final started =
          _of<TripStarted>(sm.onFix(_fix(_t0.add(const Duration(seconds: 40)), milesDriven: 0.3)));
      expect(started, hasLength(1));
      expect(sm.state, TrackingState.tracking);
      expect(sm.isRecording, isTrue);

      // 10 more fixes, 0.7 miles apart, one a minute.
      var miles = 0.3;
      for (var i = 1; i <= 10; i++) {
        miles += 0.7;
        sm.onFix(_fix(_t0.add(Duration(seconds: 40 + i * 60)), milesDriven: miles, speedMph: 45));
      }
      expect(sm.distanceMiles, closeTo(7.0, 0.02));

      // Parked: first zero-speed fix starts the 4 minute clock.
      final stopAt = _t0.add(const Duration(minutes: 11, seconds: 40));
      final firstStop = sm.onFix(_fix(stopAt, milesDriven: miles, speedMph: 0));
      expect(_of<TripFinalized>(firstStop), isEmpty);
      expect(sm.state, TrackingState.tracking);

      // Still parked 4 minutes later -> trip closes.
      final finalized = _of<TripFinalized>(
        sm.onFix(_fix(stopAt.add(const Duration(minutes: 4, seconds: 5)),
            milesDriven: miles, speedMph: 0)),
      );
      expect(finalized, hasLength(1));
      expect(sm.state, TrackingState.idle);
      expect(finalized.single.trip.distanceMiles, closeTo(7.0, 0.02));
      expect(finalized.single.trip.encodedRoute, isNotNull);
    });

    test('red light shorter than the stop window does not split the drive', () {
      final sm = TripStateMachine();
      sm.onVehicleActivity(inVehicle: true, at: _t0);
      sm.onFix(_fix(_t0.add(const Duration(seconds: 5)), milesDriven: 0.2, speedMph: 30));
      sm.onFix(_fix(_t0.add(const Duration(seconds: 40)), milesDriven: 0.5, speedMph: 30));
      expect(sm.state, TrackingState.tracking);

      var miles = 0.5;
      var t = _t0.add(const Duration(seconds: 40));
      // Normal driving with a 90 second stop in the middle.
      for (var i = 0; i < 6; i++) {
        t = t.add(const Duration(seconds: 30));
        miles += 0.2;
        sm.onFix(_fix(t, milesDriven: miles, speedMph: 30));
      }
      for (var i = 0; i < 3; i++) {
        t = t.add(const Duration(seconds: 30));
        sm.onFix(_fix(t, milesDriven: miles, speedMph: 0));
      }
      expect(sm.state, TrackingState.tracking, reason: '90s stop < 4 min');

      t = t.add(const Duration(seconds: 30));
      miles += 0.2;
      final events = sm.onFix(_fix(t, milesDriven: miles, speedMph: 30));
      expect(_of<TripFinalized>(events), isEmpty);
      expect(sm.state, TrackingState.tracking);
    });

    test('bluetooth disconnect closes the trip immediately', () {
      final sm = TripStateMachine();
      sm.onBluetooth(connected: true, at: _t0);
      expect(sm.state, TrackingState.armed);

      sm.onFix(_fix(_t0.add(const Duration(seconds: 5)), milesDriven: 0.2, speedMph: 30));
      sm.onFix(_fix(_t0.add(const Duration(seconds: 40)), milesDriven: 0.4, speedMph: 30));
      for (var i = 1; i <= 5; i++) {
        sm.onFix(_fix(_t0.add(Duration(seconds: 40 + i * 30)),
            milesDriven: 0.4 + i * 0.6, speedMph: 40));
      }
      expect(sm.state, TrackingState.tracking);

      final events = sm.onBluetooth(
        connected: false,
        at: _t0.add(const Duration(minutes: 5)),
      );
      final finalized = _of<TripFinalized>(events);
      expect(finalized, hasLength(1));
      expect(finalized.single.trip.detectionSource, DetectionSource.bluetooth);
      expect(sm.state, TrackingState.idle);
    });
  });

  group('noise rejection', () {
    test('a 0.05 mile blip is discarded, not stored', () {
      final sm = TripStateMachine();
      sm.onVehicleActivity(inVehicle: true, at: _t0);
      sm.onFix(_fix(_t0.add(const Duration(seconds: 5)), milesDriven: 0.0, speedMph: 25));
      sm.onFix(_fix(_t0.add(const Duration(seconds: 40)), milesDriven: 0.01, speedMph: 25));
      sm.onFix(_fix(_t0.add(const Duration(seconds: 50)), milesDriven: 0.02, speedMph: 25));
      final stopAt = _t0.add(const Duration(minutes: 1));
      sm.onFix(_fix(stopAt, milesDriven: 0.02, speedMph: 0));
      final events =
          sm.onFix(_fix(stopAt.add(const Duration(minutes: 5)), milesDriven: 0.02, speedMph: 0));

      expect(_of<TripFinalized>(events), isEmpty);
      final discarded = _of<TripDiscarded>(events);
      expect(discarded, hasLength(1));
      expect(discarded.single.reason, 'below_min_trip');
    });

    test('a 500m accuracy teleport is excluded from distance', () {
      const config = TrackingConfig(exitSustain: Duration(minutes: 10));
      final sm = TripStateMachine(config: config);
      sm.onVehicleActivity(inVehicle: true, at: _t0);
      sm.onFix(_fix(_t0.add(const Duration(seconds: 5)), milesDriven: 0.0, speedMph: 30));
      sm.onFix(_fix(_t0.add(const Duration(seconds: 40)), milesDriven: 0.5, speedMph: 30));
      expect(sm.state, TrackingState.tracking);

      var t = _t0.add(const Duration(seconds: 40));
      for (var i = 1; i <= 4; i++) {
        t = t.add(const Duration(seconds: 30));
        sm.onFix(_fix(t, milesDriven: 0.5 + i * 0.5, speedMph: 30));
      }
      expect(sm.distanceMiles, closeTo(2.0, 0.01));

      // Junk fix 5 miles away with terrible accuracy must not add 5 miles.
      final routeBefore = sm.route.length;
      sm.onFix(_fix(t.add(const Duration(seconds: 30)),
          milesDriven: 7.0, speedMph: 30, accuracyMeters: 500));
      expect(sm.distanceMiles, closeTo(2.0, 0.01));
      expect(sm.route.length, routeBefore, reason: 'bad fix is not in the route');

      // The next good fix connects back to the last good one, not to the junk.
      sm.onFix(_fix(t.add(const Duration(seconds: 60)),
          milesDriven: 2.5, speedMph: 30));
      expect(sm.distanceMiles, closeTo(2.0, 0.01));
    });

    test('forceFinalize on an armed machine produces nothing', () {
      final sm = TripStateMachine();
      sm.onVehicleActivity(inVehicle: true, at: _t0);
      final events = sm.forceFinalize(_t0.add(const Duration(seconds: 10)));
      expect(events.whereType<TripFinalized>(), isEmpty);
      expect(sm.state, TrackingState.idle);
    });

    test('a trip can be counted and the machine reused', () {
      final sm = TripStateMachine();
      for (var run = 0; run < 2; run++) {
        final base = _t0.add(Duration(hours: run * 3));
        sm.onVehicleActivity(inVehicle: true, at: base);
        sm.onFix(_fix(base.add(const Duration(seconds: 5)), milesDriven: 0, speedMph: 30));
        sm.onFix(_fix(base.add(const Duration(seconds: 40)), milesDriven: 0.5, speedMph: 30));
        for (var i = 1; i <= 3; i++) {
          sm.onFix(_fix(base.add(Duration(seconds: 40 + i * 30)),
              milesDriven: 0.5 + i, speedMph: 30));
        }
        final stopAt = base.add(const Duration(minutes: 3));
        sm.onFix(_fix(stopAt, milesDriven: 3.5, speedMph: 0));
        final events = sm.onFix(
            _fix(stopAt.add(const Duration(minutes: 5)), milesDriven: 3.5, speedMph: 0));
        expect(_of<TripFinalized>(events), hasLength(1));
        expect(sm.distanceMiles, 0, reason: 'reset after finalize');
      }
    });
  });
}
