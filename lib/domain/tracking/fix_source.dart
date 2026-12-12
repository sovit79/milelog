import 'dart:async';

import 'gps_fix.dart';
import 'trip_draft.dart';

/// Where GPS samples come from. The production implementation wraps
/// geolocator; tests and the real-car replay use a recorded track.
///
/// Keeping this an interface is what lets the whole detection pipeline run in a
/// unit test — no plugin, no device, no fake clock.
abstract class GpsFixSource {
  /// Broadcast stream: several listeners (machine, live UI) may subscribe.
  Stream<GpsFix> get fixes;

  /// Whether the platform is currently delivering fixes.
  bool get isRunning;

  Future<void> start();
  Future<void> stop();

  /// High accuracy while a trip is recording, balanced while idle. Called by the
  /// engine on state changes so the battery cost tracks the drive, not the day.
  Future<void> setHighAccuracy(bool high);
}

/// Android Activity Recognition / iOS CMMotionActivity.
abstract class VehicleActivitySource {
  /// Emits true when the OS is confident the user is in a vehicle.
  Stream<bool> get inVehicle;
  Future<void> start();
  Future<void> stop();
}

/// Car head-unit / CarPlay / Android Auto connection state.
abstract class CarBluetoothSource {
  Stream<bool> get connected;
  Future<void> start();
  Future<void> stop();
}

/// Where finalized trips go. The app writes them to SQLite; tests collect them.
abstract class TripSink {
  Future<void> save(TripDraft draft);
}

/// Collects trips in memory — used by tests and by the "simulate a drive" screen.
class InMemoryTripSink implements TripSink {
  final List<TripDraft> saved = <TripDraft>[];

  @override
  Future<void> save(TripDraft draft) async => saved.add(draft);
}
