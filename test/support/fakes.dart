import 'dart:async';

import 'package:milelog/domain/permissions/permission_plan.dart';
import 'package:milelog/domain/tracking/fix_source.dart';
import 'package:milelog/domain/tracking/gps_fix.dart';
import 'package:milelog/platform/permission_gateway.dart';

class FakeGpsSource implements GpsFixSource {
  final controller = StreamController<GpsFix>.broadcast();
  bool started = false;
  bool highAccuracy = false;
  final List<bool> accuracyChanges = <bool>[];

  @override
  Stream<GpsFix> get fixes => controller.stream;

  @override
  bool get isRunning => started;

  @override
  Future<void> start() async => started = true;

  @override
  Future<void> stop() async {
    started = false;
    await controller.close();
  }

  @override
  Future<void> setHighAccuracy(bool high) async {
    highAccuracy = high;
    accuracyChanges.add(high);
  }

  void emit(GpsFix fix) => controller.add(fix);
}

class FakeActivitySource implements VehicleActivitySource {
  final controller = StreamController<bool>.broadcast();
  bool started = false;

  @override
  Stream<bool> get inVehicle => controller.stream;

  @override
  Future<void> start() async => started = true;

  @override
  Future<void> stop() async {
    started = false;
    await controller.close();
  }

  void emit(bool inVehicle) => controller.add(inVehicle);
}

class FakeBluetoothSource implements CarBluetoothSource {
  final controller = StreamController<bool>.broadcast();
  bool started = false;

  @override
  Stream<bool> get connected => controller.stream;

  @override
  Future<void> start() async => started = true;

  @override
  Future<void> stop() async {
    started = false;
    await controller.close();
  }

  void emit(bool connected) => controller.add(connected);
}

/// Stands in for the OS permission dialogs. Every grant is recorded so tests can
/// assert what the flow asked for and in what order.
class FakePermissionGateway implements PermissionGateway {
  FakePermissionGateway({PermissionSnapshot? initial})
      : _snapshot = initial ?? PermissionSnapshot.none;

  PermissionSnapshot _snapshot;
  final List<PermissionKind> requested = <PermissionKind>[];
  int settingsOpened = 0;

  /// Set to false to simulate the user tapping "Don't allow".
  bool grantOnRequest = true;

  PermissionSnapshot get current => _snapshot;

  @override
  Future<PermissionSnapshot> snapshot() async => _snapshot;

  @override
  Future<bool> request(PermissionKind kind) async {
    requested.add(kind);
    if (!grantOnRequest) return false;
    _snapshot = _snapshot.withGranted(kind);
    return true;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}
