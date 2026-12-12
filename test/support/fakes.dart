import 'dart:async';

import 'package:milelog/domain/tracking/fix_source.dart';
import 'package:milelog/domain/tracking/gps_fix.dart';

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
