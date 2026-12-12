import 'package:drift/drift.dart';

import '../domain/tracking/tracking_enums.dart';

/// One recorded drive. Money is stored, not recomputed on read, because the
/// IRS rate can change after the fact and a filed return must not move.
@DataClassName('TripRow')
class Trips extends Table {
  TextColumn get id => text()();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  RealColumn get distanceMiles => real()();

  /// Encoded polyline of the whole route (~40 bytes/fix). Null for manual trips.
  TextColumn get routePolyline => text().nullable()();

  RealColumn get startLat => real()();
  RealColumn get startLng => real()();
  RealColumn get endLat => real()();
  RealColumn get endLng => real()();

  /// Geocoded lazily: only the two endpoints are reverse-geocoded, so we never
  /// pay per-point map API cost.
  TextColumn get startAddress => text().nullable()();
  TextColumn get endAddress => text().nullable()();

  TextColumn get category =>
      textEnum<TripCategory>().withDefault(const Constant('unclassified'))();
  TextColumn get purposeNote => text().nullable()();

  /// Rate that was actually applied when the trip was written.
  RealColumn get ratePerMile => real()();
  RealColumn get deductionUsd => real()();

  TextColumn get detectionSource => textEnum<DetectionSource>()
      .withDefault(const Constant('activity'))();

  /// True when a saved-place rule picked the category (user can still override).
  BoolColumn get autoClassified =>
      boolean().withDefault(const Constant(false))();

  /// Null = not backed up yet.
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// "Home", "office", "customer X" — used to auto-classify both directions.
@DataClassName('SavedPlaceRow')
class SavedPlaces extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  RealColumn get radiusMeters => real().withDefault(const Constant(150))();
  TextColumn get defaultCategory => textEnum<TripCategory>()();
}

/// IRS standard-mileage windows. Remote-updatable, so a new notice in
/// December is a row insert, not an app update.
@DataClassName('TaxRateRow')
class TaxRates extends Table {
  DateTimeColumn get effectiveFrom => dateTime()();
  DateTimeColumn get effectiveTo => dateTime().nullable()();
  RealColumn get businessRate => real()();
  RealColumn get medicalRate => real().nullable()();
  RealColumn get charityRate => real().nullable()();
  TextColumn get source => text().nullable()();

  @override
  Set<Column> get primaryKey => {effectiveFrom};
}
