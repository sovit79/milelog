import 'package:drift/drift.dart';

import '../domain/geo/geo.dart';
import '../domain/tracking/tracking_enums.dart';
import 'app_database.dart';
import 'tables.dart';

part 'saved_place_dao.g.dart';

@DriftAccessor(tables: [SavedPlaces])
class SavedPlaceDao extends DatabaseAccessor<AppDatabase> with _$SavedPlaceDaoMixin {
  SavedPlaceDao(super.db);

  Stream<List<SavedPlaceRow>> watchAll() => select(savedPlaces).watch();

  Future<List<SavedPlaceRow>> all() => select(savedPlaces).get();

  Future<int> addPlace({
    required String name,
    required double lat,
    required double lng,
    double radiusMeters = 150,
    required TripCategory defaultCategory,
  }) =>
      into(savedPlaces).insert(SavedPlacesCompanion.insert(
        name: name,
        lat: lat,
        lng: lng,
        radiusMeters: Value(radiusMeters),
        defaultCategory: defaultCategory,
      ));

  Future<int> removePlace(int id) =>
      (delete(savedPlaces)..where((p) => p.id.equals(id))).go();

  /// Auto-classification rule: the closest saved place whose radius covers the
  /// point wins. Returns null when the trip ends somewhere unknown.
  Future<TripCategory?> classifyPoint(double lat, double lng) async {
    final places = await all();
    SavedPlaceRow? best;
    var bestDistance = double.infinity;
    for (final p in places) {
      final dMeters = haversineMiles(p.lat, p.lng, lat, lng) * 1609.344;
      if (dMeters <= p.radiusMeters && dMeters < bestDistance) {
        best = p;
        bestDistance = dMeters;
      }
    }
    return best?.defaultCategory;
  }
}
