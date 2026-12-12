import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/app_database.dart';
import '../../data/trip_dao.dart';
import '../../domain/geocoding/geocoder.dart';
import '../../platform/android_geocoder.dart';

/// One trip that still needs an address. A plain value so the queueing logic
/// can be tested without a database.
class GeocodeJob {
  const GeocodeJob({
    required this.id,
    required this.startLat,
    required this.startLng,
    required this.endLat,
    required this.endLng,
    this.startAddress,
    this.endAddress,
  });

  final String id;
  final double startLat;
  final double startLng;
  final double endLat;
  final double endLng;
  final String? startAddress;
  final String? endAddress;

  bool get needsStart =>
      (startAddress?.trim().isEmpty ?? true) &&
      !isUnknownCoordinate(startLat, startLng);

  bool get needsEnd =>
      (endAddress?.trim().isEmpty ?? true) && !isUnknownCoordinate(endLat, endLng);

  bool get needsWork => needsStart || needsEnd;
}

abstract class AddressWriter {
  Future<void> saveAddresses(String id, {String? start, String? end});
}

class DaoAddressWriter implements AddressWriter {
  DaoAddressWriter(this._dao);

  final TripDao _dao;

  @override
  Future<void> saveAddresses(String id, {String? start, String? end}) =>
      _dao.setAddresses(id, start: start, end: end);
}

/// Fills `start_address` / `end_address` for trips that don't have them yet.
///
/// Runs in the background after the trip list loads and again before an export,
/// one lookup at a time so the OS geocoder is not hammered.
class TripGeocoding {
  TripGeocoding({
    required AddressWriter writer,
    required EndpointGeocoder geocoder,
    Duration gapBetweenLookups = const Duration(milliseconds: 120),
  })  : _writer = writer,
        _geocoder = geocoder,
        _gap = gapBetweenLookups;

  final AddressWriter _writer;
  final EndpointGeocoder _geocoder;
  final Duration _gap;

  final Set<String> _queued = <String>{};
  Future<void>? _running;

  int get pending => _queued.length;
  EndpointGeocoder get geocoder => _geocoder;

  /// Queues any job that still lacks an address. Safe to call on every stream
  /// emission: ids already handled are skipped, one run happens at a time.
  void enqueue(Iterable<GeocodeJob> jobs) {
    final batch = <GeocodeJob>[];
    for (final job in jobs) {
      if (!job.needsWork) continue;
      if (_queued.contains(job.id)) continue;
      _queued.add(job.id);
      batch.add(job);
    }
    if (batch.isEmpty) return;
    _running = (_running ?? Future<void>.value()).then((_) => _process(batch));
  }

  /// Production entry point: trip rows in, addresses out.
  void prime(Iterable<TripRow> trips) => enqueue(trips.map((trip) => GeocodeJob(
        id: trip.id,
        startLat: trip.startLat,
        startLng: trip.startLng,
        endLat: trip.endLat,
        endLng: trip.endLng,
        startAddress: trip.startAddress,
        endAddress: trip.endAddress,
      )));

  /// Waits for the queue to drain, bounded, so an export is never blocked for
  /// long. Rows that don't resolve simply print "(no address)".
  Future<void> flush({Duration budget = const Duration(seconds: 6)}) async {
    final current = _running;
    if (current == null) return;
    try {
      await current.timeout(budget);
    } catch (_) {
      // Ignored on purpose.
    }
  }

  Future<void> _process(List<GeocodeJob> batch) async {
    for (final job in batch) {
      try {
        final start = job.needsStart
            ? await _geocoder.resolve(job.startLat, job.startLng)
            : job.startAddress;
        final end = job.needsEnd
            ? await _geocoder.resolve(job.endLat, job.endLng)
            : job.endAddress;

        if (start != null || end != null) {
          await _writer.saveAddresses(job.id, start: start, end: end);
        }
      } catch (_) {
        // One bad row must not stop the batch.
      } finally {
        _queued.remove(job.id);
      }
      if (_gap > Duration.zero) await Future<void>.delayed(_gap);
    }
  }
}

final geocoderProvider = Provider<Geocoder>((ref) => AndroidGeocoder());

final tripGeocodingProvider = Provider<TripGeocoding>((ref) => TripGeocoding(
      writer: DaoAddressWriter(ref.watch(tripDaoProvider)),
      geocoder: EndpointGeocoder(ref.watch(geocoderProvider)),
    ));
