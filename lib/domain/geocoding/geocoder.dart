/// Reverse geocoding, always through the OS geocoder.
///
/// Why no map SDK: a mileage log needs two addresses per trip, not a route. The
/// platform geocoder is free, needs no API key and no per-request billing, which
/// keeps the "server cost ~0" promise. If Apple/Google start charging for it,
/// swapping the implementation is one class.
abstract class Geocoder {
  /// Best-effort single-line address. Null means "no answer", never a fake.
  Future<String?> reverse(double lat, double lng);
}

/// Rounds a coordinate so the same parking lot resolves once.
///
/// 4 decimals is ~11 m: tight enough that two different customers never collide,
/// loose enough that repeated trips from home hit the cache.
String addressCacheKey(double lat, double lng) =>
    '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

/// Coordinates that were never recorded (manual entries, permission denied).
bool isUnknownCoordinate(double lat, double lng) => lat == 0 && lng == 0;

/// Wraps a [Geocoder] with a session cache so a hundred trips from the same
/// office produce one lookup, not two hundred.
class EndpointGeocoder {
  EndpointGeocoder(this._geocoder);

  final Geocoder _geocoder;
  final Map<String, String?> _cache = <String, String?>{};

  int get lookups => _lookups;
  int _lookups = 0;

  Future<String?> resolve(double lat, double lng) async {
    if (isUnknownCoordinate(lat, lng)) return null;
    final key = addressCacheKey(lat, lng);
    if (_cache.containsKey(key)) return _cache[key];

    _lookups++;
    String? value;
    try {
      final raw = await _geocoder.reverse(lat, lng);
      value = raw?.trim();
      if (value != null && value.isEmpty) value = null;
    } catch (_) {
      value = null;
    }
    _cache[key] = value;
    return value;
  }

  /// Drops remembered failures so a retry can succeed once the phone is back
  /// online, while keeping every successful address.
  void forgetFailures() {
    _cache.removeWhere((_, value) => value == null);
  }

  void clear() => _cache.clear();

  int get cachedCount => _cache.length;
}
