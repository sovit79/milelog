import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/tracking/gpx.dart';

const _gpx = '''<?xml version="1.0" encoding="UTF-8"?>
<gpx version="1.1" creator="MileLog test">
  <trk>
    <name>Home to client</name>
    <trkseg>
      <trkpt lat="37.00000" lon="-122.00000">
        <ele>10</ele>
        <time>2026-03-02T08:00:00Z</time>
      </trkpt>
      <trkpt lat="37.00690" lon="-122.00000">
        <time>2026-03-02T08:00:30Z</time>
        <extensions><gpxtpx:TrackPointExtension><gpxtpx:speed>13.41</gpxtpx:speed></gpxtpx:TrackPointExtension></extensions>
      </trkpt>
      <trkpt lat="37.01380" lon="-122.00000">
        <time>2026-03-02T08:01:00Z</time>
        <extensions><gpxtpx:TrackPointExtension><gpxtpx:speed>13.41</gpxtpx:speed></gpxtpx:TrackPointExtension></extensions>
      </trkpt>
      <trkpt lat="37.02070" lon="-122.00000">
        <time>2026-03-02T08:01:30Z</time>
      </trkpt>
      <trkpt lat="37.02070" lon="-122.00000">
        <time>2026-03-02T08:05:30Z</time>
      </trkpt>
    </trkseg>
  </trk>
</gpx>''';

void main() {
  group('GpxParser', () {
    test('reads every track point in order', () {
      final fixes = GpxParser.parse(_gpx);
      expect(fixes, hasLength(5));
      expect(fixes.first.lat, closeTo(37.0, 1e-9));
      expect(fixes.first.lng, closeTo(-122.0, 1e-9));
      expect(fixes.first.timestamp, DateTime.utc(2026, 3, 2, 8));
      expect(fixes.last.timestamp, DateTime.utc(2026, 3, 2, 8, 5, 30));
    });

    test('converts GPX metres/second to miles per hour', () {
      final fixes = GpxParser.parse(_gpx);
      // 13.41 m/s == 30.0 mph
      expect(fixes[1].speedMph, closeTo(30.0, 0.05));
      expect(fixes[2].speedMph, closeTo(30.0, 0.05));
    });

    test('derives speed for points that carry no speed element', () {
      final fixes = GpxParser.parse(_gpx);
      // 0.0069 deg of latitude in 30 s ~= 0.476 mi in 0.00833 h ~= 57 mph.
      expect(fixes[3].speedMph, greaterThan(50));
      expect(fixes[3].speedMph, lessThan(65));
      // Parked for four minutes: derived speed must be ~0, not 57.
      expect(fixes[4].speedMph, closeTo(0, 0.01));
    });

    test('does not let a 0 mph first sample suppress the drive', () {
      final fixes = GpxParser.parse(_gpx);
      // The first point has no speed element and nothing to diff against; it
      // must inherit the second point's speed instead of reading 0.
      expect(fixes.first.speedMph, greaterThan(1));
    });

    test('unparseable and empty input yield an empty list, never throw', () {
      expect(GpxParser.parse(''), isEmpty);
      expect(GpxParser.parse('<gpx></gpx>'), isEmpty);
      expect(GpxParser.parse('<trkpt lat="x" lon="y"></trkpt>'), isEmpty);
    });

    test('points without a timestamp are skipped', () {
      const xml = '''
<trk><trkseg>
  <trkpt lat="37.0" lon="-122.0"><time>2026-03-02T08:00:00Z</time></trkpt>
  <trkpt lat="37.1" lon="-122.0"></trkpt>
  <trkpt lat="37.2" lon="-122.0"><time>2026-03-02T08:02:00Z</time></trkpt>
</trkseg></trk>''';
      final fixes = GpxParser.parse(xml);
      expect(fixes, hasLength(2));
    });
  });
}
