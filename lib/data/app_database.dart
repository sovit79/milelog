import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/tax/irs_rates.dart';
import '../domain/tracking/tracking_enums.dart';
import 'saved_place_dao.dart';
import 'tables.dart';
import 'tax_rate_dao.dart';
import 'trip_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Trips, SavedPlaces, TaxRates],
  daos: [TripDao, SavedPlaceDao, TaxRateDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'milelog'));

  /// In-memory instance for widget tests / previews.
  factory AppDatabase.memory() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Seed the IRS windows so the app is useful the moment it opens and
          // still works offline on day one.
          await taxRateDao.upsertAll(IrsRates.seed2026());
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA journal_mode=WAL');
          await customStatement('PRAGMA foreign_keys=ON');
        },
      );
}
