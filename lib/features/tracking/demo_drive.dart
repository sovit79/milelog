import '../../domain/tracking/gps_fix.dart';

/// A synthetic drive used for QA: press "Simulate a drive" and watch the live
/// counter climb, then the trip lands in the list exactly as a real one would.
///
/// Timestamps are synthetic, so the state machine's thresholds behave exactly as
/// they would over ten minutes of real driving even though the replay takes a
/// few seconds.
List<GpsFix> demoDriveFixes({
  DateTime? startedAt,
  double miles = 3.4,
  double lat = 37.7749,
  double lng = -122.4194,
}) {
  final t0 = startedAt ?? DateTime.now();
  final fixes = <GpsFix>[];
  const secondsPerFix = 5.0;

  // 40 seconds parked with the engine armed, then 45 mph.
  for (var i = 0; i < 8; i++) {
    fixes.add(GpsFix(
      timestamp: t0.add(Duration(seconds: (i * secondsPerFix).round())),
      lat: lat,
      lng: lng,
      speedMph: 0,
      accuracyMeters: 6,
    ));
  }

  final segments = 14;
  final perSegment = miles / segments;
  for (var i = 0; i <= segments; i++) {
    fixes.add(GpsFix(
      timestamp: t0.add(Duration(seconds: (40 + i * 30).round())),
      lat: lat + (perSegment * i) / 69.05,
      lng: lng,
      speedMph: 45,
      accuracyMeters: 6,
    ));
  }

  // Parked long enough to close the trip.
  final end = t0.add(Duration(seconds: 40 + segments * 30 + 10));
  final parked = GpsFix(
    timestamp: end,
    lat: lat + miles / 69.05,
    lng: lng,
    speedMph: 0,
    accuracyMeters: 6,
  );
  fixes
    ..add(parked)
    ..add(GpsFix(
      timestamp: end.add(const Duration(minutes: 5)),
      lat: parked.lat,
      lng: parked.lng,
      speedMph: 0,
      accuracyMeters: 6,
    ));
  return fixes;
}
