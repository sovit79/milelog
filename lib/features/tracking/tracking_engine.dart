import 'dart:async';

import '../../domain/tracking/fix_source.dart';
import '../../domain/tracking/gps_fix.dart';
import '../../domain/tracking/tracking_config.dart';
import '../../domain/tracking/tracking_state_machine.dart';
import '../../domain/tracking/trip_draft.dart';

/// What the UI/notification needs to know at any instant.
class TrackingSnapshot {
  const TrackingSnapshot({
    required this.state,
    required this.liveMiles,
    this.startedAt,
    this.enabled = false,
  });

  final TrackingState state;
  final double liveMiles;
  final DateTime? startedAt;

  /// The recorder is running (service up, sources attached) even if no drive is
  /// under way. Without this the card would say "off" while the notification
  /// says "watching for drives", and the user would tap Enable again — which
  /// used to attach a second set of listeners and double-count miles.
  final bool enabled;

  bool get isRecording => state == TrackingState.tracking;
  bool get isArmed => state == TrackingState.armed;

  static const idle = TrackingSnapshot(state: TrackingState.idle, liveMiles: 0);
}

/// Glue between the platform sources and the pure state machine.
///
/// Owns three subscriptions, translates their events into machine calls, and
/// hands finished trips to a [TripSink]. Everything time-related comes from the
/// event itself (a fix timestamp, or now for activity/Bluetooth), so replaying a
/// recorded drive and living it produce identical results.
class TrackingEngine {
  TrackingEngine({
    required TripSink sink,
    TrackingConfig config = const TrackingConfig(),
    this.onSnapshot,
    this.onDiscarded,
    this.onSaved,
  })  : _sink = sink,
        _machine = TripStateMachine(config: config),
        _config = config;

  final TripSink _sink;
  final TripStateMachine _machine;
  final TrackingConfig _config;

  final void Function(TrackingSnapshot)? onSnapshot;
  final void Function(String reason, double miles)? onDiscarded;
  final void Function(TripDraft draft)? onSaved;

  GpsFixSource? _gps;
  VehicleActivitySource? _activity;
  CarBluetoothSource? _bluetooth;
  final List<StreamSubscription<dynamic>> _subs = <StreamSubscription<dynamic>>[];

  TrackingState get state => _machine.state;
  double get liveMiles => _machine.distanceMiles;

  TrackingSnapshot get snapshot => TrackingSnapshot(
        state: _machine.state,
        liveMiles: _machine.distanceMiles,
        startedAt: _machine.tripStartedAt,
      );

  /// Connects the platform sources. Safe to call once.
  Future<void> attach({
    required GpsFixSource gps,
    VehicleActivitySource? activity,
    CarBluetoothSource? bluetooth,
  }) async {
    _gps = gps;
    _activity = activity;
    _bluetooth = bluetooth;

    _subs.add(gps.fixes.listen(_handleFix, onError: (_) {}));
    if (activity != null) {
      _subs.add(activity.inVehicle.listen(
        (inVehicle) => handleActivity(inVehicle, DateTime.now()),
        onError: (_) {},
      ));
      await activity.start();
    }
    if (bluetooth != null) {
      _subs.add(bluetooth.connected.listen(
        (connected) => handleBluetooth(connected, DateTime.now()),
        onError: (_) {},
      ));
      await bluetooth.start();
    }
    await gps.start();
  }

  Future<void> detach() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    await _gps?.stop();
    await _activity?.stop();
    await _bluetooth?.stop();
    _gps = null;
    _activity = null;
    _bluetooth = null;
  }

  // ---------------------------------------------------------------- inputs

  void _handleFix(GpsFix fix) => feed(fix);

  /// Feeds one sample. Public so a GPX replay or a test can drive the engine
  /// without any plugin.
  void feed(GpsFix fix) {
    final events = _machine.onFix(fix);
    _apply(events);
  }

  void handleActivity(bool inVehicle, DateTime at) {
    final events = _machine.onVehicleActivity(inVehicle: inVehicle, at: at);
    _apply(events);
  }

  void handleBluetooth(bool connected, DateTime at) {
    final events = _machine.onBluetooth(connected: connected, at: at);
    _apply(events);
  }

  /// User pressed stop, or the app is shutting down.
  void stop(DateTime at) {
    final events = _machine.forceFinalize(at);
    _apply(events);
  }

  // ---------------------------------------------------------------- outputs

  void _apply(List<TrackingEvent> events) {
    var changed = false;
    for (final e in events) {
      switch (e) {
        case TrackingStateChanged():
          changed = true;
        case TripStarted():
          _setAccuracy(high: true);
          changed = true;
        case TripFinalized():
          _setAccuracy(high: false);
          unawaited(_persist(e.trip));
          changed = true;
        case TripDiscarded():
          onDiscarded?.call(e.reason, e.miles);
          changed = true;
      }
    }
    // Live miles change on every accepted fix while recording, so the UI gets
    // an update even when the state itself did not move.
    if (changed || _machine.state == TrackingState.tracking) _emitSnapshot();
  }

  Future<void> _persist(TripDraft draft) async {
    try {
      await _sink.save(draft);
      onSaved?.call(draft);
    } catch (_) {
      // A failed write must not take the recorder down; the next trip still
      // records and the UI keeps working.
    }
  }

  void _setAccuracy({required bool high}) {
    // Balanced GPS while idle is the entire battery story.
    final gps = _gps;
    if (gps != null) unawaited(gps.setHighAccuracy(high));
  }

  void _emitSnapshot() => onSnapshot?.call(snapshot);

  TrackingConfig get config => _config;
}
