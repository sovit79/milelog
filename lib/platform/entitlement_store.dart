import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entitlements/entitlement.dart';

/// Persistence for the entitlement. RevenueCat will write through this; until
/// then a debug toggle can, and nothing else can.
abstract class EntitlementStore {
  Entitlement read();
  Future<void> write(Entitlement entitlement);
  Future<void> clear();
}

class PrefsEntitlementStore implements EntitlementStore {
  PrefsEntitlementStore(this._prefs);

  static const planKey = 'entitlement.plan';
  static const expiresKey = 'entitlement.expires_at';
  static const sourceKey = 'entitlement.source';

  final SharedPreferences _prefs;

  @override
  Entitlement read() {
    final planName = _prefs.getString(planKey);
    if (planName == null) return Entitlement.free;
    final plan = Plan.values.firstWhere(
      (p) => p.name == planName,
      orElse: () => Plan.free,
    );
    final expiresRaw = _prefs.getString(expiresKey);
    final sourceName = _prefs.getString(sourceKey);
    return Entitlement(
      plan: plan,
      expiresAt: expiresRaw == null ? null : DateTime.tryParse(expiresRaw),
      source: EntitlementSource.values.firstWhere(
        (s) => s.name == sourceName,
        orElse: () => EntitlementSource.none,
      ),
    );
  }

  @override
  Future<void> write(Entitlement entitlement) async {
    await _prefs.setString(planKey, entitlement.plan.name);
    await _prefs.setString(sourceKey, entitlement.source.name);
    if (entitlement.expiresAt == null) {
      await _prefs.remove(expiresKey);
    } else {
      await _prefs.setString(expiresKey, entitlement.expiresAt!.toIso8601String());
    }
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(planKey);
    await _prefs.remove(expiresKey);
    await _prefs.remove(sourceKey);
  }
}
