import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/tracking/fix_source.dart';

/// Android Activity Recognition, over an EventChannel implemented in
/// `MainActivity.kt`.
///
/// No plugin: the activity-recognition packages on pub either pull a Play
/// Services dependency we cannot pin or ship Gradle scripts that do not compile
/// against this toolchain. The Android API is four lines once the channel
/// exists, and it stays testable from Dart because the channel is injectable.
class AndroidActivitySource implements VehicleActivitySource {
  AndroidActivitySource({EventChannel? channel})
      : _channel = channel ?? const EventChannel('milelog/activity');

  final EventChannel _channel;

  StreamController<bool>? _controller;
  StreamSubscription<dynamic>? _subscription;

  @override
  Stream<bool> get inVehicle =>
      (_controller ??= StreamController<bool>.broadcast()).stream;

  /// True when the OS actually accepted the subscription (permission granted).
  bool get isListening => _subscription != null;

  @override
  Future<void> start() async {
    if (_subscription != null) return;
    final controller = _controller ??= StreamController<bool>.broadcast();
    try {
      _subscription = _channel.receiveBroadcastStream().listen(
        (event) {
          // The native side speaks in strings: "in_vehicle" / "not_in_vehicle".
          if (event is String) controller.add(event == 'in_vehicle');
        },
        onError: (Object _) {
          // Permission revoked or Play Services missing: stay quiet, the GPS
          // speed fallback still records drives.
          _subscription = null;
        },
      );
    } catch (_) {
      _subscription = null;
    }
  }

  @override
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}

/// Car head-unit Bluetooth (A2DP) connection state.
///
/// This is the highest-value signal we have: a car radio connecting is a
/// stronger "you are about to drive" marker than motion, and it costs nothing —
/// no scanning, no pairing, just listening to a broadcast the OS already sends.
class AndroidCarBluetoothSource implements CarBluetoothSource {
  AndroidCarBluetoothSource({EventChannel? channel})
      : _channel = channel ?? const EventChannel('milelog/car_bluetooth');

  final EventChannel _channel;

  StreamController<bool>? _controller;
  StreamSubscription<dynamic>? _subscription;

  @override
  Stream<bool> get connected =>
      (_controller ??= StreamController<bool>.broadcast()).stream;

  bool get isListening => _subscription != null;

  @override
  Future<void> start() async {
    if (_subscription != null) return;
    final controller = _controller ??= StreamController<bool>.broadcast();
    try {
      _subscription = _channel.receiveBroadcastStream().listen(
        (event) {
          if (event is String) controller.add(event == 'connected');
        },
        onError: (Object _) {
          _subscription = null;
        },
      );
    } catch (_) {
      _subscription = null;
    }
  }

  @override
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
