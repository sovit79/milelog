import 'package:drift/drift.dart';

import '../domain/tracking/tracking_enums.dart';
import 'app_database.dart';
import 'tables.dart';

part 'trip_dao.g.dart';

@DriftAccessor(tables: [Trips])
class TripDao extends DatabaseAccessor<AppDatabase> with _$TripDaoMixin {
  TripDao(super.db);

  Stream<List<TripRow>> watchRecent({int limit = 200}) => (select(trips)
        ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
        ..limit(limit))
      .watch();

  Stream<List<TripRow>> watchRange(DateTime fromInclusive, DateTime toExclusive) =>
      (select(trips)
            ..where((t) =>
                t.startedAt.isBiggerOrEqualValue(fromInclusive) &
                t.startedAt.isSmallerThanValue(toExclusive))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .watch();

  Future<List<TripRow>> recent({int limit = 200}) => (select(trips)
        ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
        ..limit(limit))
      .get();

  Future<List<TripRow>> forYear(int year) => (select(trips)
        ..where((t) =>
            t.startedAt.isBiggerOrEqualValue(DateTime.utc(year)) &
            t.startedAt.isSmallerThanValue(DateTime.utc(year + 1))))
      .get();

  /// How many drives were recorded in a window — the free-tier meter.
  Future<int> countInRange(DateTime fromInclusive, DateTime toExclusive) async {
    final c = countAll();
    final q = selectOnly(trips)
      ..addColumns([c])
      ..where(trips.startedAt.isBiggerOrEqualValue(fromInclusive) &
          trips.startedAt.isSmallerThanValue(toExclusive));
    final row = await q.getSingle();
    return row.read(c) ?? 0;
  }

  Stream<int> watchCountInRange(DateTime fromInclusive, DateTime toExclusive) {
    final c = countAll();
    final q = selectOnly(trips)
      ..addColumns([c])
      ..where(trips.startedAt.isBiggerOrEqualValue(fromInclusive) &
          trips.startedAt.isSmallerThanValue(toExclusive));
    return q.map((row) => row.read(c) ?? 0).watchSingle();
  }

  Future<List<TripRow>> unclassified({int limit = 200}) => (select(trips)
        ..where((t) => t.category.equalsValue(TripCategory.unclassified))
        ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
        ..limit(limit))
      .get();

  Future<void> upsert(Insertable<TripRow> row) => into(trips).insertOnConflictUpdate(row);

  Future<bool> setCategory(
    String id,
    TripCategory category, {
    bool auto = false,
    String? purposeNote,
  }) async {
    final rows = await (update(trips)..where((t) => t.id.equals(id))).write(
      TripsCompanion(
        category: Value(category),
        autoClassified: Value(auto),
        purposeNote: purposeNote == null ? const Value.absent() : Value(purposeNote),
      ),
    );
    return rows > 0;
  }

  Future<int> markSynced(Iterable<String> ids, DateTime at) async {
    if (ids.isEmpty) return 0;
    return (update(trips)..where((t) => t.id.isIn(ids)))
        .write(TripsCompanion(syncedAt: Value(at)));
  }

  /// Reverse-geocoding result. Only overwrites what was asked for (null keeps
  /// the existing value) so a partial lookup cannot blank an address.
  Future<int> setAddresses(String id, {String? start, String? end}) {
    return (update(trips)..where((t) => t.id.equals(id))).write(
      TripsCompanion(
        startAddress: start == null ? const Value.absent() : Value(start),
        endAddress: end == null ? const Value.absent() : Value(end),
      ),
    );
  }

  Future<int> deleteById(String id) =>
      (delete(trips)..where((t) => t.id.equals(id))).go();

  /// Yearly totals for the report header (business trips only).
  Future<({double miles, double deductionUsd, int trips})> yearTotals(int year) async {
    final miles = trips.distanceMiles.sum();
    final money = trips.deductionUsd.sum();
    final biz = countAll();
    final q = selectOnly(trips)
      ..addColumns([miles, money, biz])
      ..where(trips.startedAt.isBiggerOrEqualValue(DateTime.utc(year)) &
          trips.startedAt.isSmallerThanValue(DateTime.utc(year + 1)) &
          trips.category.equalsValue(TripCategory.business));
    final row = await q.getSingle();
    return (
      miles: row.read(miles) ?? 0,
      deductionUsd: row.read(money) ?? 0,
      trips: row.read(biz) ?? 0,
    );
  }
}
