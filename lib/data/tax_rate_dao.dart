import 'package:drift/drift.dart';

import '../domain/tax/irs_rates.dart';
import '../domain/tax/tax_rate.dart';
import 'app_database.dart';
import 'tables.dart';

part 'tax_rate_dao.g.dart';

@DriftAccessor(tables: [TaxRates])
class TaxRateDao extends DatabaseAccessor<AppDatabase> with _$TaxRateDaoMixin {
  TaxRateDao(super.db);

  Future<List<TaxRateRow>> all() =>
      (select(taxRates)..orderBy([(t) => OrderingTerm.asc(t.effectiveFrom)])).get();

  Future<TaxRateCalendar> calendar() async {
    final rows = await all();
    if (rows.isEmpty) return IrsRates.defaultCalendar;
    return TaxRateCalendar(rows
        .map((r) => TaxRatePeriod(
              effectiveFrom: r.effectiveFrom,
              effectiveTo: r.effectiveTo,
              businessRate: r.businessRate,
              medicalRate: r.medicalRate,
              charityRate: r.charityRate,
              source: r.source,
            ))
        .toList());
  }

  /// Insert-and-replace, used both by the schema seed and by the remote refresh.
  Future<void> upsertAll(Iterable<TaxRatePeriod> periods) async {
    await batch((b) {
      b.insertAll(
        taxRates,
        periods.map((p) => TaxRatesCompanion.insert(
              effectiveFrom: p.effectiveFrom,
              effectiveTo: Value(p.effectiveTo),
              businessRate: p.businessRate,
              medicalRate: Value(p.medicalRate),
              charityRate: Value(p.charityRate),
              source: Value(p.source),
            )),
        mode: InsertMode.insertOrReplace,
      );
    });
  }
}
