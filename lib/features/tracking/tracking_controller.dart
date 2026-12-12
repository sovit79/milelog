import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/repository_trip_sink.dart';
import '../../domain/tracking/gps_fix.dart';
import '../../platform/geolocator_fix_source.dart';
import '../tracking/demo_drive.dart';
import '../tracking/tracking_engine.dart';

/// Live recording state for the HUD and the (coming) ongoing notification.
final trackingSnapshotProvider =
    NotifierProvider<TrackingController, TrackingSnapshot>(TrackingController.new);

class TrackingController extends Notifier<TrackingSnapshot> {
  TrackingEngine? _engine;
  Timer? _replayTimer;

  @override
  TrackingSnapshot build() {
    ref.onDispose(() {
      _replayTimer?.cancel();
      _engine?.detach();
    });
    return TrackingSnapshot.idle;
  }

  /// Created on first use: a phone that never drives never opens a recorder.
  TrackingEngine get engine => _engine ??= TrackingEngine(
        sink: RepositoryTripSink(ref.read(tripRepositoryProvider)),
        onSnapshot: (snapshot) => state = snapshot,
        onSaved: (_) => ref.invalidate(recentTripsProvider),
      );

  bool get isRecording => state.isRecording;
  bool get isReplaying => _replayTimer != null;

  /// Wires the real device sources. Called from the permission screen once the
  /// user has granted background location.
  Future<void> startPlatformTracking() async {
    try {
      await engine.attach(gps: GeolocatorFixSource());
    } catch (_) {
      // No location services / plugin missing: the app keeps working, it just
      // does not record. Surfacing this belongs on the permission screen.
    }
  }

  Future<void> stopTracking() async {
    engine.stop(DateTime.now());
    await _engine?.detach();
    _engine = null;
    state = TrackingSnapshot.idle;
  }

  /// QA path: replays a synthetic drive at ~10x speed through the same engine,
  /// so the HUD, the thresholds and the database write are all exercised
  /// without a car. Timestamps are synthetic, so behaviour matches a real drive.
  Future<void> replayDemoDrive() async {
    if (_replayTimer != null) return;
    final fixes = demoDriveFixes();
    var index = 0;

    final completer = Completer<void>();
    _replayTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (index >= fixes.length) {
        timer.cancel();
        _replayTimer = null;
        completer.complete();
        return;
      }
      engine.feed(fixes[index++]);
    });
    await completer.future;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    ref.invalidate(recentTripsProvider);
  }

  /// Feeds one sample. Used by the debug sheet and by tests.
  void feed(GpsFix fix) => engine.feed(fix);
}
