import '../geo/geo.dart';
import 'gps_fix.dart';
import 'tracking_config.dart';
import 'tracking_enums.dart';
import 'trip_draft.dart';

/// idle -> armed -> tracking -> (finalize) -> idle
///
/// * [TrackingState.idle]      high-accuracy GPS is OFF. We listen to vehicle
///                             activity, car Bluetooth and (optionally) a cheap
///                             speed signal only.
/// * [TrackingState.armed]     something said "you might be driving". We wait
///                             for sustained speed before spending battery.
/// * [TrackingState.tracking]  full-rate GPS, live distance for the ongoing
///                             notification / Live Activity.
/// * [TrackingState.saving]    terminal write is in flight; fixes are ignored.
enum TrackingState { idle, armed, tracking, saving }

enum ArmSource {
  none,
  activity,
  bluetooth,
  speed;

  DetectionSource toDetectionSource() => switch (this) {
        ArmSource.none => DetectionSource.manual,
        ArmSource.activity => DetectionSource.activity,
        ArmSource.bluetooth => DetectionSource.bluetooth,
        ArmSource.speed => DetectionSource.speed,
      };
}

/// Everything the machine emits. The platform layer turns these into a
/// foreground-service notification, a database write, or nothing.
sealed class TrackingEvent {
  const TrackingEvent();
}

class TrackingStateChanged extends TrackingEvent {
  const TrackingStateChanged(this.from, this.to, this.at);
  final TrackingState from;
  final TrackingState to;
  final DateTime at;
}

class TripStarted extends TrackingEvent {
  const TripStarted(this.at, this.source);
  final DateTime at;
  final ArmSource source;
}

class TripFinalized extends TrackingEvent {
  const TripFinalized(this.trip);
  final TripDraft trip;
}

/// A candidate drive that did not clear [TrackingConfig.minTripMiles] etc.
/// Useful telemetry: if this fires a lot, the thresholds are wrong.
class TripDiscarded extends TrackingEvent {
  const TripDiscarded({required this.miles, required this.reason, required this.at});
  final double miles;
  final String reason;
  final DateTime at;
}

/// Pure-Dart drive detection. No timers, no plugins, no `DateTime.now()`:
/// every entry point takes the event time, which makes the whole thing
/// replayable from a recorded GPX file and testable in milliseconds.
class TripStateMachine {
  TripStateMachine({this.config = const TrackingConfig()});

  final TrackingConfig config;

  TrackingState _state = TrackingState.idle;
  ArmSource _armSource = ArmSource.none;
  DateTime? _stateSince;
  DateTime? _movingSince;
  DateTime? _stoppedSince;
  DateTime? _armedAt;
  DateTime? _tripStartedAt;
  double _distanceMiles = 0;
  int _usableSamples = 0;
  final List<GpsFix> _route = <GpsFix>[];

  /// Fixes received while `armed`, before speed confirmed the drive. They are
  /// replayed into the route when the trip opens, so the 30 second entry gate
  /// does not throw away the first quarter mile of every drive.
  final List<GpsFix> _preRoll = <GpsFix>[];

  TrackingState get state => _state;
  ArmSource get armSource => _armSource;
  bool get isRecording => _state == TrackingState.tracking;
  double get distanceMiles => _distanceMiles;
  DateTime? get tripStartedAt => _tripStartedAt;
  List<GpsFix> get route => List<GpsFix>.unmodifiable(_route);

  /// Android Activity Recognition / iOS CMMotionActivity result.
  List<TrackingEvent> onVehicleActivity({required bool inVehicle, required DateTime at}) {
    final out = <TrackingEvent>[];
    if (inVehicle && _state == TrackingState.idle) {
      _arm(at, ArmSource.activity, out);
    } else if (!inVehicle && _state == TrackingState.armed) {
      // Walked away before we ever saw speed: nothing to record.
      _resetSession();
      _setState(TrackingState.idle, at, out);
    }
    return out;
  }

  /// Car head-unit / CarPlay / Android Auto Bluetooth link changed.
  List<TrackingEvent> onBluetooth({required bool connected, required DateTime at}) {
    final out = <TrackingEvent>[];
    if (connected && _state == TrackingState.idle) {
      _arm(at, ArmSource.bluetooth, out);
    } else if (!connected &&
        _state == TrackingState.tracking &&
        config.endOnBluetoothDisconnect) {
      // Radio gone == driver out of the car. Close now rather than 4 minutes
      // of parked drift inflating the distance.
      _finalize(at, out, reason: 'bluetooth_disconnect');
    }
    return out;
  }

  List<TrackingEvent> onFix(GpsFix fix) {
    final out = <TrackingEvent>[];
    final usable = fix.accuracyMeters == null ||
        fix.accuracyMeters! <= config.maxAccuracyMeters;

    switch (_state) {
      case TrackingState.idle:
        if (config.armOnSustainedSpeed &&
            usable &&
            fix.speedMph >= config.entrySpeedMph) {
          _arm(fix.timestamp, ArmSource.speed, out);
          _movingSince = fix.timestamp;
          // The fix that armed us is the first fix of the drive; keep it so the
          // pre-roll starts where the car was, not 30 seconds later.
          _preRoll.add(fix);
        }
      case TrackingState.armed:
        if (usable && fix.speedMph >= config.entrySpeedMph) {
          _movingSince ??= fix.timestamp;
          final sustained = fix.timestamp.difference(_movingSince!);
          if (sustained >= config.entrySustain) {
            _startTracking(fix, out);
            break;
          }
        } else if (fix.speedMph < config.entrySpeedMph) {
          _movingSince = null;
        }
        if (usable) {
          _preRoll.add(fix);
          if (_preRoll.length > 40) _preRoll.removeAt(0);
        }
        final armedFor = fix.timestamp.difference(_armedAt ?? fix.timestamp);
        if (_state == TrackingState.armed && armedFor > config.armTimeout) {
          _resetSession();
          _setState(TrackingState.idle, fix.timestamp, out);
        }
      case TrackingState.tracking:
        _ingest(fix, usable: usable, out: out);
      case TrackingState.saving:
        break;
    }
    return out;
  }

  /// Manual stop (user taps "Stop", or the app is being terminated gracefully).
  List<TrackingEvent> forceFinalize(DateTime at) {
    final out = <TrackingEvent>[];
    switch (_state) {
      case TrackingState.tracking:
        _finalize(at, out, reason: 'manual');
      case TrackingState.armed:
        _resetSession();
        _setState(TrackingState.idle, at, out);
      case TrackingState.idle:
      case TrackingState.saving:
        break;
    }
    return out;
  }

  /// Call after the platform layer has persisted a [TripFinalized].
  List<TrackingEvent> acknowledgeSaved(DateTime at) {
    final out = <TrackingEvent>[];
    _setState(TrackingState.idle, at, out);
    return out;
  }

  // ---------------------------------------------------------------- internals

  void _arm(DateTime at, ArmSource source, List<TrackingEvent> out) {
    if (_state != TrackingState.idle) return;
    _armSource = source;
    _armedAt = at;
    _movingSince = null;
    _setState(TrackingState.armed, at, out);
  }

  void _startTracking(GpsFix fix, List<TrackingEvent> out) {
    // Replay the pre-roll so the drive starts where the car started moving, not
    // where the speed gate finally opened.
    final seed = List<GpsFix>.of(_preRoll);
    if (seed.isEmpty || seed.last.timestamp.isBefore(fix.timestamp)) {
      seed.add(fix);
    }

    _route
      ..clear()
      ..addAll(seed);
    _distanceMiles = 0;
    for (var i = 1; i < _route.length; i++) {
      _distanceMiles += haversineMiles(
        _route[i - 1].lat,
        _route[i - 1].lng,
        _route[i].lat,
        _route[i].lng,
      );
    }
    _usableSamples = _route.length;
    _stoppedSince = null;
    _preRoll.clear();

    _tripStartedAt = _route.first.timestamp;
    _setState(TrackingState.tracking, fix.timestamp, out);
    out.add(TripStarted(_tripStartedAt!, _armSource));
  }

  void _ingest(GpsFix fix, {required bool usable, required List<TrackingEvent> out}) {
    // Speed is always trusted for stop detection: a tunnel fix with 900m
    // accuracy still tells us the car is moving.
    if (fix.speedMph <= config.exitSpeedMph) {
      _stoppedSince ??= fix.timestamp;
      if (fix.timestamp.difference(_stoppedSince!) >= config.exitSustain) {
        _finalize(fix.timestamp, out, reason: 'stopped');
        return;
      }
    } else {
      _stoppedSince = null;
    }

    if (!usable) return; // drop the bad fix from route + distance

    final last = _route.isEmpty ? null : _route.last;
    if (last != null) {
      _distanceMiles +=
          haversineMiles(last.lat, last.lng, fix.lat, fix.lng);
    }
    _route.add(fix);
    _usableSamples++;
  }

  void _finalize(DateTime at, List<TrackingEvent> out, {required String reason}) {
    final start = _tripStartedAt ?? _stateSince ?? at;
    final miles = _distanceMiles;

    if (miles >= config.minTripMiles &&
        _usableSamples >= config.minUsableSamples &&
        _route.length >= 2) {
      final trip = TripDraft(
        // A drive that starts before midnight belongs to the day it started;
        // the tax split is done later from startedAt/endedAt.
        startedAt: start.isAfter(at) ? at : start,
        endedAt: at,
        distanceMiles: miles,
        route: List<GpsFix>.of(_route),
        detectionSource: _armSource.toDetectionSource(),
      );
      out.add(TripFinalized(trip));
    } else {
      out.add(TripDiscarded(
        miles: miles,
        reason: miles < config.minTripMiles ? 'below_min_trip' : 'too_few_samples',
        at: at,
      ));
    }

    _resetSession();
    _setState(TrackingState.idle, at, out);
  }

  void _resetSession() {
    _armSource = ArmSource.none;
    _armedAt = null;
    _movingSince = null;
    _stoppedSince = null;
    _tripStartedAt = null;
    _distanceMiles = 0;
    _usableSamples = 0;
    _route.clear();
    _preRoll.clear();
  }

  void _setState(TrackingState next, DateTime at, List<TrackingEvent> out) {
    if (next == _state && _stateSince != null) {
      _stateSince = at;
      return;
    }
    final prev = _state;
    _state = next;
    _stateSince = at;
    out.add(TrackingStateChanged(prev, next, at));
  }
}
