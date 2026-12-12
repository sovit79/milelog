import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../domain/tracking/fix_source.dart';
import '../domain/tracking/gps_fix.dart';

/// Real GPS source. Every other part of the pipeline is written against
/// [GpsFixSource], so this is the only file that knows a plugin exists.
///
/// Accuracy is not a fixed setting: the engine asks for balanced fixes while
/// idle and best-accuracy fixes only once a trip is recording. Re-subscribing is
/// how geolocator applies a new [LocationSettings].
class GeolocatorFixSource implements GpsFixSource {
  StreamController<GpsFix>? _controller;
  StreamSubscription<Position>? _sub;
  bool _highAccuracy = false;

  static const double _metersPerSecondToMph = 2.2369362920544;

  @override
  Stream<GpsFix> get fixes =>
      (_controller ??= StreamController<GpsFix>.broadcast()).stream;

  @override
  bool get isRunning => _sub != null;

  @override
  Future<void> start() async {
    if (!await Geolocator.isLocationServiceEnabled()) return;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }
    await _resubscribe();
  }

  Future<void> _resubscribe() async {
    await _sub?.cancel();
    final settings = LocationSettings(
      accuracy: _highAccuracy ? LocationAccuracy.best : LocationAccuracy.medium,
      // While idle we only need "did we start moving", so 50 m is plenty.
      distanceFilter: _highAccuracy ? 0 : 50,
    );
    _sub = Geolocator.getPositionStream(locationSettings: settings).listen(
      (p) {
        // 28 is Android's "no speed reported" sentinel; treat it as unknown so
        // the masker can fall back to deribing speed from positions.
        final speed = p.speed;
        final mph = speed > 28 ? 0.0 : speed * _metersPerSecondToMph;
        _controller?.add(GpsFix(
          timestamp: p.timestamp,
          lat: p.latitude,
          lng: p.longitude,
          speedMph: mph,
          accuracyMeters: p.accuracy,
          headingDeg: p.heading,
        ));
      },
      onError: (_) {},
      cancelOnError: false,
    );
  }

  @override
  Future<void> setHighAccuracy(bool high) async {
    if (_highAccuracy == high) return;
    _highAccuracy = high;
    if (isRunning) await _resubscribe();
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
  }
}
