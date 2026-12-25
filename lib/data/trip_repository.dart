import 'dart:math';

import 'package:drift/drift.dart' show Value;

import '../domain/tax/deduction_calculator.dart';
import '../domain/tracking/tracking_enums.dart';
import '../domain/trips/trip_classifier.dart';
import '../domain/tracking/trip_draft.dart';
import 'app_database.dart';
import 'saved_place_dao.dart';
import 'trip_dao.dart';

/// The single place that turns a finished drive into a priced database row.
/// Rate + deduction are frozen at write time, so a later IRS update never
/// rewrites history.
class TripRepository {
  TripRepository({
    required this.dao,
    required this.places,
    required this.calculator,
  });

  final TripDao dao;
  final SavedPlaceDao places;
  final DeductionCalculator calculator;

  static final Random _random = Random.secure();

  /// 128-bit hex id — cheaper than a uuid package for this single use.
  static String newId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Persists a detected drive and returns the stored row.
  Future<TripRow> saveDraft(TripDraft draft) async {
    final priced = calculator.forTrip(
      startedAt: draft.startedAt,
      endedAt: draft.endedAt,
      miles: draft.distanceMiles,
    );
    var auto = await places.classifyPoint(draft.end.lat, draft.end.lng);
    // Saved-place rule missed -> try the driver's own history (same time of
    // day, same weekday/weekend). Transparent 70% rule; null keeps unclassified.
    if (auto == null) {
      final history = await dao.recent(limit: 200);
      auto = const TripClassifier().suggest(
        TripRow(
          id: '',
          startedAt: draft.startedAt,
          endedAt: draft.endedAt,
          distanceMiles: draft.distanceMiles,
          startLat: draft.start.lat,
          startLng: draft.start.lng,
          endLat: draft.end.lat,
          endLng: draft.end.lng,
          category: TripCategory.unclassified,
          ratePerMile: 0,
          deductionUsd: 0,
          detectionSource: DetectionSource.activity,
          autoClassified: false,
        ),
        history,
      );
    }
    final category = auto ?? TripCategory.unclassified;
    final id = newId();

    await dao.upsert(TripsCompanion.insert(
      id: id,
      startedAt: draft.startedAt,
      endedAt: draft.endedAt,
      distanceMiles: draft.distanceMiles,
      routePolyline: Value(draft.encodedRoute),
      startLat: draft.start.lat,
      startLng: draft.start.lng,
      endLat: draft.end.lat,
      endLng: draft.end.lng,
      category: Value(category),
      ratePerMile: priced.effectiveRate,
      deductionUsd: category.isBusiness ? priced.amountUsd : 0,
      detectionSource: Value(draft.detectionSource),
      autoClassified: Value(auto != null),
    ));

    return (await (dao.select(dao.trips)..where((t) => t.id.equals(id))).getSingle());
  }

  /// Manual entry (rental car, phone left in the bag).
  Future<TripRow?> addManualTrip({
    required DateTime startedAt,
    required DateTime endedAt,
    required double distanceMiles,
    required TripCategory category,
    String? purposeNote,
  }) async {
    final priced = calculator.forTrip(
      startedAt: startedAt,
      endedAt: endedAt,
      miles: distanceMiles,
    );
    final id = newId();
    await dao.upsert(TripsCompanion.insert(
      id: id,
      startedAt: startedAt,
      endedAt: endedAt,
      distanceMiles: distanceMiles,
      startLat: 0,
      startLng: 0,
      endLat: 0,
      endLng: 0,
      category: Value(category),
      purposeNote: Value(purposeNote),
      ratePerMile: priced.effectiveRate,
      deductionUsd: category.isBusiness ? priced.amountUsd : 0,
      detectionSource: const Value(DetectionSource.manual),
    ));
    return (await (dao.select(dao.trips)..where((t) => t.id.equals(id)))
        .getSingleOrNull());
  }

  /// Flip business <-> personal. The stored rate is reused so the amount agrees
  /// with what the report header already claims.
  Future<void> setCategory(TripRow trip, TripCategory category) async {
    final deduction = category.isBusiness
        ? (trip.distanceMiles * trip.ratePerMile * 100).round() / 100
        : 0.0;
    await dao.upsert(trip.copyWith(
      category: category,
      deductionUsd: deduction,
    ));
  }

  Future<void> delete(TripRow trip) => dao.deleteById(trip.id);
}
