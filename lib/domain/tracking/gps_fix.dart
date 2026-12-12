/// One raw location sample. Deliberately dumb: no package types leak into the
/// domain layer, so the state machine stays unit-testable with plain Dart.
class GpsFix {
  const GpsFix({
    required this.timestamp,
    required this.lat,
    required this.lng,
    this.speedMph = 0,
    this.accuracyMeters,
    this.headingDeg,
  });

  final DateTime timestamp;
  final double lat;
  final double lng;

  /// Ground speed in statute miles per hour. On Android this is
  /// `Location.speed` (m/s) converted; when the OS reports no speed we fall
  /// back to the delta of the previous two fixes in `GpsFixBuilder`.
  final double speedMph;

  /// Horizontal accuracy radius. Null means "the platform didn't say".
  final double? accuracyMeters;
  final double? headingDeg;

  GpsFix copyWith({double? speedMph, double? accuracyMeters}) => GpsFix(
        timestamp: timestamp,
        lat: lat,
        lng: lng,
        speedMph: speedMph ?? this.speedMph,
        accuracyMeters: accuracyMeters ?? this.accuracyMeters,
        headingDeg: headingDeg,
      );

  @override
  String toString() =>
      'GpsFix(${timestamp.toIso8601String()}, $lat/$lng, ${speedMph.toStringAsFixed(1)}mph)';
}
