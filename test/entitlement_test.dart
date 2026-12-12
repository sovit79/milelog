import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/app/providers.dart';
import 'package:milelog/domain/entitlements/entitlement.dart';
import 'package:milelog/features/paywall/entitlement_controller.dart';
import 'package:milelog/features/paywall/free_tier.dart';
import 'package:milelog/platform/entitlement_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime.utc(2026, 12, 13, 10);

Entitlement _pro({DateTime? until}) => Entitlement(
      plan: Plan.pro,
      expiresAt: until,
      source: EntitlementSource.store,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('recording gate', () {
    test('free plan records up to 40 drives a month', () {
      expect(
        EntitlementRules.canStartTrip(
            entitlement: Entitlement.free, tripsThisMonth: 0, now: _now),
        isTrue,
      );
      expect(
        EntitlementRules.canStartTrip(
            entitlement: Entitlement.free, tripsThisMonth: 39, now: _now),
        isTrue,
      );
      expect(
        EntitlementRules.canStartTrip(
            entitlement: Entitlement.free, tripsThisMonth: 40, now: _now),
        isFalse,
      );
      expect(
        EntitlementRules.canStartTrip(
            entitlement: Entitlement.free, tripsThisMonth: 120, now: _now),
        isFalse,
      );
    });

    test('pro records without a limit', () {
      expect(
        EntitlementRules.canStartTrip(
            entitlement: _pro(until: _now.add(const Duration(days: 30))),
            tripsThisMonth: 500,
            now: _now),
        isTrue,
      );
    });

    test('an expired subscription falls back to the free limit', () {
      final expired = _pro(until: _now.subtract(const Duration(days: 1)));
      expect(expired.isActiveAt(_now), isFalse);
      expect(
        EntitlementRules.canStartTrip(
            entitlement: expired, tripsThisMonth: 40, now: _now),
        isFalse,
      );
      expect(
        EntitlementRules.canStartTrip(
            entitlement: expired, tripsThisMonth: 10, now: _now),
        isTrue,
      );
    });

    test('a lifetime entitlement never expires', () {
      expect(_pro().isActiveAt(_now.add(const Duration(days: 3650))), isTrue);
    });
  });

  group('export gate', () {
    test('free users cannot export, pro users can', () {
      expect(EntitlementRules.canExport(Entitlement.free, _now), isFalse);
      expect(EntitlementRules.canExport(_pro(), _now), isTrue);
      expect(
        EntitlementRules.canExport(
            _pro(until: _now.subtract(const Duration(hours: 1))), _now),
        isFalse,
      );
    });

    test('the limit and the price copy come from one constant', () {
      expect(FreeTier.freeTripsPerMonth, FreeLimits.tripsPerMonth);
      expect(FreeLimits.tripsPerMonth, 40);
    });
  });

  group('status line', () {
    test('counts down on the free plan', () {
      expect(
        EntitlementRules.statusLine(
            entitlement: Entitlement.free, tripsThisMonth: 12, now: _now),
        contains('28 of 40'),
      );
    });

    test('says so when the limit is reached', () {
      expect(
        EntitlementRules.statusLine(
            entitlement: Entitlement.free, tripsThisMonth: 40, now: _now),
        contains('Free limit reached'),
      );
    });

    test('pro says unlimited', () {
      expect(
        EntitlementRules.statusLine(
            entitlement: _pro(), tripsThisMonth: 99, now: _now),
        contains('unlimited'),
      );
    });

    test('remaining never goes negative', () {
      expect(
        EntitlementRules.remaining(
            entitlement: Entitlement.free, tripsThisMonth: 55),
        0,
      );
      expect(
        EntitlementRules.remaining(entitlement: _pro(), tripsThisMonth: 55),
        -1,
      );
    });
  });

  group('PrefsEntitlementStore', () {
    test('writes and reads a pro entitlement', () async {
      SharedPreferences.setMockInitialValues({});
      final store = PrefsEntitlementStore(await SharedPreferences.getInstance());
      expect(store.read().plan, Plan.free);

      final expiry = DateTime.utc(2027, 12, 13);
      await store.write(Entitlement(
        plan: Plan.pro,
        expiresAt: expiry,
        source: EntitlementSource.store,
      ));

      final restored = store.read();
      expect(restored.plan, Plan.pro);
      expect(restored.source, EntitlementSource.store);
      expect(restored.expiresAt, expiry);
      expect(restored.isActiveAt(_now), isTrue);
    });

    test('clear returns to free', () async {
      SharedPreferences.setMockInitialValues({});
      final store = PrefsEntitlementStore(await SharedPreferences.getInstance());
      await store.write(_pro());
      await store.clear();
      expect(store.read().plan, Plan.free);
      expect(store.read().expiresAt, isNull);
    });

    test('junk in prefs degrades to free instead of throwing', () async {
      SharedPreferences.setMockInitialValues({
        PrefsEntitlementStore.planKey: 'enterprise',
        PrefsEntitlementStore.expiresKey: 'not-a-date',
      });
      final store = PrefsEntitlementStore(await SharedPreferences.getInstance());
      expect(store.read().plan, Plan.free);
      expect(store.read().expiresAt, isNull);
    });
  });

  group('EntitlementController', () {
    late ProviderContainer container;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
    });

    test('starts free', () {
      expect(container.read(entitlementProvider).plan, Plan.free);
      expect(container.read(entitlementProvider.notifier).canExport, isFalse);
    });

    test('purchase and restore refuse to fake a payment', () async {
      final controller = container.read(entitlementProvider.notifier);
      expect(await controller.purchase(productId: 'annual'), isFalse);
      expect(await controller.restore(), isFalse);
      expect(container.read(entitlementProvider).plan, Plan.free);
    });

    test('debug activation unlocks export and persists', () async {
      final controller = container.read(entitlementProvider.notifier);
      await controller.debugActivate(duration: const Duration(days: 365));

      expect(container.read(entitlementProvider).plan, Plan.pro);
      expect(controller.canExport, isTrue);
      expect(controller.canStartTrip(999), isTrue);
      expect(controller.state.source, EntitlementSource.debug);

      // Survives a rebuild, i.e. it was written through the store.
      expect(PrefsEntitlementStore(prefs).read().plan, Plan.pro);
    });

    test('debug reset returns to the free gate', () async {
      final controller = container.read(entitlementProvider.notifier);
      await controller.debugActivate();
      await controller.debugReset();
      expect(container.read(entitlementProvider).plan, Plan.free);
      expect(controller.canExport, isFalse);
      expect(controller.canStartTrip(0), isTrue);
    });
  });
}
