import 'dart:math' as math;

/// Earth radius in statute miles (the unit US mileage deductions use).
const double _earthRadiusMiles = 3958.7613;

double _rad(double deg) => deg * math.pi / 180.0;

/// Great-circle distance between two coordinates, in statute miles.
double haversineMiles(double lat1, double lng1, double lat2, double lng2) {
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return _earthRadiusMiles * c;
}

/// A route point as stored/encoded for the `routePolyline` column.
typedef RoutePoint = ({double lat, double lng});

/// Google encoded-polyline (precision 1e5) compression.
///
/// We keep the whole route as one TEXT column instead of a points table:
/// ~40 bytes of text per fix instead of a SQLite row, and the app can draw the
/// route later without a second query.
String encodePolyline(List<RoutePoint> points) {
  final out = StringBuffer();
  var lastLat = 0;
  var lastLng = 0;
  for (final p in points) {
    final lat = (p.lat * 1e5).round();
    final lng = (p.lng * 1e5).round();
    out.write(_encodeSigned(lat - lastLat));
    out.write(_encodeSigned(lng - lastLng));
    lastLat = lat;
    lastLng = lng;
  }
  return out.toString();
}

String _encodeSigned(int value) {
  var v = value < 0 ? ~(value << 1) : (value << 1);
  final buf = StringBuffer();
  while (v >= 0x20) {
    buf.writeCharCode((0x20 | (v & 0x1f)) + 63);
    v >>= 5;
  }
  buf.writeCharCode(v + 63);
  return buf.toString();
}

List<RoutePoint> decodePolyline(String encoded) {
  final points = <RoutePoint>[];
  var index = 0;
  var lat = 0;
  var lng = 0;
  while (index < encoded.length) {
    final latResult = _decodeValue(encoded, index);
    lat += latResult.$1;
    index = latResult.$2;
    if (index >= encoded.length) break;
    final lngResult = _decodeValue(encoded, index);
    lng += lngResult.$1;
    index = lngResult.$2;
    points.add((lat: lat / 1e5, lng: lng / 1e5));
  }
  return points;
}

(int, int) _decodeValue(String encoded, int start) {
  var shift = 0;
  var result = 0;
  var index = start;
  int byte;
  do {
    byte = encoded.codeUnitAt(index) - 63;
    result |= (byte & 0x1f) << shift;
    shift += 5;
    index++;
  } while (byte >= 0x20 && index < encoded.length);
  final value = (result & 1) == 1 ? ~(result >> 1) : (result >> 1);
  return (value, index);
}
