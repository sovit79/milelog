import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/geo/geo.dart';

void main() {
  group('haversineMiles', () {
    test('one degree of latitude is ~69 miles', () {
      final d = haversineMiles(37.0, -122.0, 38.0, -122.0);
      expect(d, closeTo(69.05, 0.2));
    });

    test('identical points are zero', () {
      expect(haversineMiles(37.7, -122.4, 37.7, -122.4), 0);
    });

    test('a 1 mile drive is about 1 mile', () {
      // ~0.0145 degrees of latitude at this scale.
      final d = haversineMiles(37.0000, -122.0, 37.01449, -122.0);
      expect(d, closeTo(1.0, 0.01));
    });
  });

  group('polyline', () {
    test('round trips coordinates within 1e-5', () {
      final points = <RoutePoint>[
        (lat: 38.5, lng: -120.2),
        (lat: 40.7, lng: -120.95),
        (lat: 43.252, lng: -126.453),
      ];
      final encoded = encodePolyline(points);
      expect(encoded, r'_p~iF~ps|U_ulLnnqC_mqNvxq`@');
      final decoded = decodePolyline(encoded);
      expect(decoded.length, points.length);
      for (var i = 0; i < points.length; i++) {
        expect(decoded[i].lat, closeTo(points[i].lat, 1e-5));
        expect(decoded[i].lng, closeTo(points[i].lng, 1e-5));
      }
    });

    test('empty route encodes to empty string', () {
      expect(encodePolyline(const []), '');
      expect(decodePolyline(''), isEmpty);
    });
  });
}
