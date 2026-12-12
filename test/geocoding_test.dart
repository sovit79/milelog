import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/geocoding/geocoder.dart';
import 'package:milelog/features/trips/trip_geocoding.dart';

class _FakeGeocoder implements Geocoder {
  _FakeGeocoder([this.answers = const {}]);

  final Map<String, String?> answers;
  final List<String> calls = <String>[];
  bool throwNext = false;

  @override
  Future<String?> reverse(double lat, double lng) async {
    calls.add(addressCacheKey(lat, lng));
    if (throwNext) {
      throwNext = false;
      throw StateError('geocoder exploded');
    }
    return answers[addressCacheKey(lat, lng)];
  }
}

class _FakeWriter implements AddressWriter {
  final List<({String id, String? start, String? end})> writes = [];
  bool failOnNext = false;

  @override
  Future<void> saveAddresses(String id, {String? start, String? end}) async {
    if (failOnNext) {
      failOnNext = false;
      throw StateError('db is down');
    }
    writes.add((id: id, start: start, end: end));
  }
}

GeocodeJob _job(
  String id, {
  double startLat = 37.3382,
  double startLng = -121.8863,
  double endLat = 37.7749,
  double endLng = -122.4194,
  String? startAddress,
  String? endAddress,
}) =>
    GeocodeJob(
      id: id,
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
      startAddress: startAddress,
      endAddress: endAddress,
    );

void main() {
  group('addressCacheKey', () {
    test('rounds to four decimals so one parking lot is one lookup', () {
      expect(addressCacheKey(37.338211, -121.886301),
          addressCacheKey(37.338219, -121.886298));
    });

    test('keeps different places apart', () {
      expect(addressCacheKey(37.3382, -121.8863),
          isNot(addressCacheKey(37.7749, -122.4194)));
    });

    test('treats 0,0 as unknown, not as the Gulf of Guinea', () {
      expect(isUnknownCoordinate(0, 0), isTrue);
      expect(isUnknownCoordinate(0, -122.4), isFalse);
    });
  });

  group('EndpointGeocoder', () {
    test('resolves once per rounded coordinate', () async {
      final fake = _FakeGeocoder({
        addressCacheKey(37.3382, -121.8863): '1 Market St, San Jose, CA',
      });
      final geocoder = EndpointGeocoder(fake);

      expect(await geocoder.resolve(37.3382, -121.8863), '1 Market St, San Jose, CA');
      // 0.00001 degrees away — same parking lot, same key.
      expect(await geocoder.resolve(37.338211, -121.886301), '1 Market St, San Jose, CA');
      expect(fake.calls, hasLength(1));
      expect(geocoder.cachedCount, 1);
    });

    test('unknown coordinates never hit the platform', () async {
      final fake = _FakeGeocoder();
      final geocoder = EndpointGeocoder(fake);
      expect(await geocoder.resolve(0, 0), isNull);
      expect(fake.calls, isEmpty);
    });

    test('an empty string from the OS becomes null', () async {
      final key = addressCacheKey(37.3382, -121.8863);
      final fake = _FakeGeocoder({key: '   '});
      final geocoder = EndpointGeocoder(fake);
      expect(await geocoder.resolve(37.3382, -121.8863), isNull);
    });

    test('a thrown lookup is swallowed and remembered', () async {
      final fake = _FakeGeocoder()..throwNext = true;
      final geocoder = EndpointGeocoder(fake);

      expect(await geocoder.resolve(37.3382, -121.8863), isNull);
      expect(await geocoder.resolve(37.3382, -121.8863), isNull);
      expect(fake.calls, hasLength(1), reason: 'failure is cached for the session');
    });

    test('forgetFailures retries only the failures', () async {
      final key = addressCacheKey(37.3382, -121.8863);
      final other = addressCacheKey(37.7749, -122.4194);
      final fake = _FakeGeocoder({other: '2 Mission St, San Francisco, CA'});
      final geocoder = EndpointGeocoder(fake);

      await geocoder.resolve(37.3382, -121.8863); // fails (no answer)
      await geocoder.resolve(37.7749, -122.4194); // succeeds
      expect(fake.calls, hasLength(2));

      geocoder.forgetFailures();
      await geocoder.resolve(37.3382, -121.8863);
      await geocoder.resolve(37.7749, -122.4194);
      expect(fake.calls, hasLength(3), reason: 'only $key is retried');
    });
  });

  group('TripGeocoding', () {
    test('fills both endpoints and writes them once', () async {
      final fake = _FakeGeocoder({
        addressCacheKey(37.3382, -121.8863): 'Home',
        addressCacheKey(37.7749, -122.4194): 'Client site',
      });
      final writer = _FakeWriter();
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(fake),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([_job('t1')]);
      await service.flush();

      expect(writer.writes, hasLength(1));
      expect(writer.writes.single.start, 'Home');
      expect(writer.writes.single.end, 'Client site');
      expect(service.pending, 0);
    });

    test('a job that already has addresses is skipped', () async {
      final fake = _FakeGeocoder();
      final writer = _FakeWriter();
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(fake),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([
        _job('t1', startAddress: 'Home', endAddress: 'Office'),
      ]);
      await service.flush();

      expect(writer.writes, isEmpty);
      expect(fake.calls, isEmpty);
    });

    test('only the missing end is looked up', () async {
      final fake = _FakeGeocoder({
        addressCacheKey(37.7749, -122.4194): 'Client site',
      });
      final writer = _FakeWriter();
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(fake),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([_job('t1', startAddress: 'Home')]);
      await service.flush();

      expect(fake.calls, hasLength(1));
      expect(writer.writes.single.start, 'Home');
      expect(writer.writes.single.end, 'Client site');
    });

    test('manual trips with 0,0 coordinates are left alone', () async {
      final fake = _FakeGeocoder();
      final writer = _FakeWriter();
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(fake),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([
        _job('t1', startLat: 0, startLng: 0, endLat: 0, endLng: 0),
      ]);
      await service.flush();

      expect(writer.writes, isEmpty);
      expect(fake.calls, isEmpty);
    });

    test('the same trip queued twice is processed once', () async {
      final fake = _FakeGeocoder({
        addressCacheKey(37.3382, -121.8863): 'Home',
        addressCacheKey(37.7749, -122.4194): 'Client site',
      });
      final writer = _FakeWriter();
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(fake),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([_job('t1')]);
      service.enqueue([_job('t1'), _job('t2')]);
      await service.flush();

      expect(writer.writes.map((w) => w.id), containsAll(<String>['t1', 't2']));
      expect(writer.writes.where((w) => w.id == 't1'), hasLength(1));
    });

    test('a failing write does not stop the next trip', () async {
      final fake = _FakeGeocoder({
        addressCacheKey(37.3382, -121.8863): 'Home',
        addressCacheKey(37.7749, -122.4194): 'Client site',
      });
      final writer = _FakeWriter()..failOnNext = true;
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(fake),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([_job('t1'), _job('t2')]);
      await service.flush();

      expect(writer.writes, hasLength(1));
      expect(writer.writes.single.id, 't2');
      expect(service.pending, 0);
    });

    test('offline (every lookup null) writes nothing and clears the queue', () async {
      final writer = _FakeWriter();
      final service = TripGeocoding(
        writer: writer,
        geocoder: EndpointGeocoder(_FakeGeocoder()),
        gapBetweenLookups: Duration.zero,
      );

      service.enqueue([_job('t1')]);
      await service.flush();

      expect(writer.writes, isEmpty);
      expect(service.pending, 0);
    });

    test('flush returns immediately when there is nothing queued', () async {
      final service = TripGeocoding(
        writer: _FakeWriter(),
        geocoder: EndpointGeocoder(_FakeGeocoder()),
      );
      await service.flush().timeout(const Duration(milliseconds: 100));
    });
  });
}
