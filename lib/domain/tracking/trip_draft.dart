import '../geo/geo.dart';
import 'gps_fix.dart';
import 'tracking_enums.dart';

/// A finished drive, before it is priced and written to SQLite.
class TripDraft {
  TripDraft({
    required this.startedAt,
    required this.endedAt,
    required this.distanceMiles,
    required this.route,
    required this.detectionSource,
  });

  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceMiles;
  final List<GpsFix> route;
  final DetectionSource detectionSource;

  GpsFix get start => route.first;
  GpsFix get end => route.last;

  Duration get duration => endedAt.difference(startedAt);

  /// Compressed route for the `routePolyline` column (null when a trip only has
  /// its endpoints).
  String? get encodedRoute => route.length < 2
      ? null
      : encodePolyline(
          route.map((f) => (lat: f.lat, lng: f.lng)).toList(growable: false),
        );

  @override
  String toString() => 'TripDraft(#${route.length} fixes, '
      '${distanceMiles.toStringAsFixed(2)}mi, ${duration.inMinutes}min)';
}
