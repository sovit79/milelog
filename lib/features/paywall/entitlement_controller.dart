import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/entitlements/entitlement.dart';
import '../../platform/entitlement_store.dart';

final entitlementStoreProvider = Provider<EntitlementStore>(
  (ref) => PrefsEntitlementStore(ref.watch(sharedPreferencesProvider)),
);

/// The single source of truth for "is this user paid".
final entitlementProvider =
    NotifierProvider<EntitlementController, Entitlement>(EntitlementController.new);

class EntitlementController extends Notifier<Entitlement> {
  @override
  Entitlement build() => ref.watch(entitlementStoreProvider).read();

  bool get isPro => state.isActiveAt(DateTime.now());

  bool canStartTrip(int tripsThisMonth) => EntitlementRules.canStartTrip(
        entitlement: state,
        tripsThisMonth: tripsThisMonth,
        now: DateTime.now(),
      );

  bool get canExport => EntitlementRules.canExport(state, DateTime.now());

  /// Placeholder for the store purchase. Returns false until RevenueCat is
  /// wired, and never pretends a payment succeeded.
  Future<bool> purchase({required String productId}) async {
    // RevenueCat: Purchases.purchase(productId) writes the entitlement here.
    return false;
  }

  Future<bool> restore() async {
    // RevenueCat: Purchases.restorePurchases().
    return false;
  }

  /// Debug-only activation so the paid states can be exercised before the store
  /// exists. Never wired to a user-facing control.
  Future<void> debugActivate({Duration? duration}) async {
    final entitlement = Entitlement(
      plan: Plan.pro,
      expiresAt: duration == null ? null : DateTime.now().add(duration),
      source: EntitlementSource.debug,
    );
    await ref.read(entitlementStoreProvider).write(entitlement);
    state = entitlement;
  }

  Future<void> debugReset() async {
    await ref.read(entitlementStoreProvider).clear();
    state = Entitlement.free;
  }
}
