import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/repository_trip_sink.dart';
import '../../domain/permissions/permission_plan.dart';
import '../../domain/tracking/gps_fix.dart';
import '../../platform/android_sensors.dart';
import '../../platform/geolocator_fix_source.dart';
import '../permissions/permission_controller.dart';
import '../tracking/demo_drive.dart';
import '../tracking/tracking_engine.dart';

/// Live recording state for the HUD and the ongoing notification.
final trackingSnapshotProvider =
    NotifierProvider<TrackingController, TrackingSnapshot>(TrackingController.new);

class TrackingController extends Notifier<TrackingSnapshot> {
  TrackingEngine? _engine;
  Timer? _replayTimer;
  bool _enabled = false;
  bool _attached = false;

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
        onSnapshot: (snapshot) {
          // Keep the "recorder is running" flag across engine snapshots.
          state = TrackingSnapshot(
            state: snapshot.state,
            liveMiles: snapshot.liveMiles,
            startedAt: snapshot.startedAt,
            enabled: _enabled,
          );
          // The lock screen should say the same thing as the HUD.
          unawaited(ref.read(liveRecordingServiceProvider).update(
                recording: snapshot.isRecording,
                miles: snapshot.liveMiles,
              ));
        },
        onSaved: (_) => ref.invalidate(recentTripsProvider),
      );

  bool get isRecording => state.isRecording;
  bool get isReplaying => _replayTimer != null;

  /// Called from the home screen. Checks the OS state first, asks for what is
  /// missing, then starts the foreground service before touching GPS — the
  /// service is what keeps the process alive once the screen goes off.
  Future<bool> startPlatformTracking() async {
    // A second tap must not attach a second set of listeners: duplicate GPS
    // fixes would be counted twice and the trip distance would double.
    if (_enabled) return true;

    final permissions = ref.read(permissionSnapshotProvider.notifier);
    await permissions.refresh();

    if (!ref.read(permissionSnapshotProvider).canRecord) {
      await permissions.request(PermissionKind.foregroundLocation);
      await permissions.refresh();
    }
    if (!ref.read(permissionSnapshotProvider).canRecord) {
      return false;
    }

    // Ask for the rest without blocking the start; they only improve battery
    // and visibility.
    unawaited(permissions.requestAllMissing());

    await ref.read(liveRecordingServiceProvider).start();
    try {
      // Three signals, in the order that costs least: motion activity, car
      // Bluetooth, then GPS speed as the fallback. All three are optional; the
      // engine keeps working with whichever ones are alive.
      if (!_attached) {
        final isAndroid = Platform.isAndroid;
        await engine.attach(
          gps: GeolocatorFixSource(),
          activity: isAndroid ? AndroidActivitySource() : null,
          bluetooth: isAndroid ? AndroidCarBluetoothSource() : null,
        );
        _attached = true;
      }
    } catch (_) {
      // No location services / plugin missing: the app keeps working, it just
      // does not record.
      return false;
    }
    _enabled = true;
    state = TrackingSnapshot(
      state: engine.state,
      liveMiles: engine.liveMiles,
      enabled: true,
    );
    return true;
  }

  Future<void> stopTracking() async {
    engine.stop(DateTime.now());
    await _engine?.detach();
    _engine = null;
    _attached = false;
    _enabled = false;
    await ref.read(liveRecordingServiceProvider).stop();
    state = TrackingSnapshot.idle;
  }

  /// QA path: replays a synthetic drive at ~10x speed through the same engine,
  /// so the HUD, the thresholds and the database write are all exercised
  /// without a car. Timestamps are synthetic, so behaviour matches a real drive.
  Future<void> replayDemoDrive() async {
    if (_replayTimer != null) return;
    // Live GPS must not interleave with the synthetic drive: a real fix in
    // between turns a 3-mile QA trip into a cross-country one. Detach the
    // sources for the replay and reattach afterwards when tracking is on.
    await engine.detach();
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
    if (_enabled) {
      try {
        final isAndroid = Platform.isAndroid;
        await engine.attach(
          gps: GeolocatorFixSource(),
          activity: isAndroid ? AndroidActivitySource() : null,
          bluetooth: isAndroid ? AndroidCarBluetoothSource() : null,
        );
      } catch (_) {
        // Reattach failure only stops live tracking; the trip is already saved.
      }
    }
  }

  /// Feeds one sample. Used by the debug sheet and by tests.
  void feed(GpsFix fix) => engine.feed(fix);
}
