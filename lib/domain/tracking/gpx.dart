import 'dart:convert';

import '../geo/geo.dart';
import 'gps_fix.dart';

/// Reads a GPX track into [GpsFix]es.
///
/// Why this exists: the state machine is only as good as the drives you test it
/// against, and you cannot iterate on thresholds while driving. Log a real drive
/// once (any phone, any GPX recorder), commit the file, and the whole detection
/// pipeline becomes a repeatable test.
class GpxParser {
  const GpxParser._();

  static final RegExp _trkpt = RegExp(
    r'<trkpt\b([^>]*)>([\s\S]*?)</trkpt>',
    caseSensitive: false,
  );

  static List<GpsFix> parse(String xml, {double fallbackSpeedMph = 0}) {
    final fixes = <GpsFix>[];

    for (final match in _trkpt.allMatches(xml)) {
      final attrs = match.group(1) ?? '';
      final body = match.group(2) ?? '';

      final lat = _doubleAttr(attrs, 'lat');
      final lon = _doubleAttr(attrs, 'lon') ?? _doubleAttr(attrs, 'lon'.toUpperCase());
      if (lat == null || lon == null) continue;

      final timeText = _tag(body, 'time');
      final at = timeText == null ? null : DateTime.tryParse(timeText);
      if (at == null) continue;

      // GPX <speed> is metres per second (gpxx/gpxtpx extensions).
      final speedMps = _doubleTag(body, 'speed');
      final accuracy = _doubleTag(body, 'accuracy') ?? _doubleTag(body, 'hacc');

      fixes.add(GpsFix(
        timestamp: at.toUtc(),
        lat: lat,
        lng: lon,
        // -1 marks "unknown"; filled in from the next point below.
        speedMph: speedMps == null ? -1 : speedMps * _mpsToMph,
        accuracyMeters: accuracy,
      ));
    }

    return _fillMissingSpeeds(fixes, fallbackSpeedMph);
  }

  /// Parses either a GPX string or raw bytes.
  static List<GpsFix> parseBytes(List<int> bytes) =>
      parse(utf8.decode(bytes, allowMalformed: true));

  static List<GpsFix> _fillMissingSpeeds(List<GpsFix> fixes, double fallback) {
    if (fixes.isEmpty) return fixes;

    final out = <GpsFix>[];
    for (var i = 0; i < fixes.length; i++) {
      final f = fixes[i];
      if (f.speedMph >= 0) {
        out.add(f);
        continue;
      }
      // Derive from the previous accepted point; the first point has nothing to
      // compare against, so it inherits the next point's speed in pass 2.
      final prev = i == 0 ? null : out.last;
      if (prev == null) {
        out.add(f.copyWith(speedMph: fallback));
        continue;
      }
      final seconds = f.timestamp.difference(prev.timestamp).inMilliseconds / 1000.0;
      if (seconds <= 0) {
        out.add(f.copyWith(speedMph: prev.speedMph));
        continue;
      }
      final miles = haversineMiles(prev.lat, prev.lng, f.lat, f.lng);
      out.add(f.copyWith(speedMph: miles / (seconds / 3600.0)));
    }

    // Ordering matters for the machine: it listens to time, not list order.
    out.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Back-fill the first point so a parked-then-moving log doesn't start a trip
    // on a bogus 0 mph sample.
    if (out.length > 1 && out.first.speedMph == fallback) {
      out[0] = out.first.copyWith(speedMph: out[1].speedMph);
    }
    return out;
  }

  static const double _mpsToMph = 2.2369362920544;

  static double? _doubleAttr(String attrs, String name) {
    final m = RegExp('$name\\s*=\\s*["\']([^"\']+)["\']', caseSensitive: false)
        .firstMatch(attrs);
    return m == null ? null : double.tryParse(m.group(1)!);
  }

  static String? _tag(String body, String name) {
    // Accept both <time> and <gpxtpx:time>.
    final m = RegExp('<(?:[a-zA-Z0-9]+:)?$name\\b[^>]*>([^<]*)<', caseSensitive: false)
        .firstMatch(body);
    return m?.group(1)?.trim();
  }

  static double? _doubleTag(String body, String name) {
    final v = _tag(body, name);
    return v == null ? null : double.tryParse(v);
  }
}
