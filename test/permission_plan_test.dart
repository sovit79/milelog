import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/domain/permissions/permission_plan.dart';

void main() {
  group('PermissionPlan order', () {
    test('foreground location is asked first everywhere', () {
      expect(PermissionPlan.order.first, PermissionKind.foregroundLocation);
      expect(PermissionPlan.next(const PermissionSnapshot()), PermissionKind.foregroundLocation);
    });

    test('background location is never requested before foreground', () {
      const snapshot = PermissionSnapshot();
      expect(PermissionPlan.canRequest(snapshot, PermissionKind.backgroundLocation), isFalse);
      expect(PermissionPlan.canRequest(snapshot, PermissionKind.foregroundLocation), isTrue);

      final foregroundOnly = snapshot.withGranted(PermissionKind.foregroundLocation);
      expect(PermissionPlan.canRequest(foregroundOnly, PermissionKind.backgroundLocation), isTrue);
    });

    test('next walks the checklist in order and then returns null', () {
      var snapshot = const PermissionSnapshot();
      final asked = <PermissionKind>[];
      while (true) {
        final kind = PermissionPlan.next(snapshot);
        if (kind == null) break;
        asked.add(kind);
        snapshot = snapshot.withGranted(kind);
      }
      expect(asked, PermissionPlan.order);
      expect(snapshot.allGranted, isTrue);
      expect(snapshot.missing, isEmpty);
    });

    test('pending keeps request order even when only some are missing', () {
      final snapshot = const PermissionSnapshot().withGranted(PermissionKind.notifications);
      expect(PermissionPlan.pending(snapshot), [
        PermissionKind.foregroundLocation,
        PermissionKind.activityRecognition,
        PermissionKind.backgroundLocation,
      ]);
    });
  });

  group('PermissionSnapshot', () {
    test('can record with foreground location alone', () {
      final snapshot = const PermissionSnapshot()
          .withGranted(PermissionKind.foregroundLocation);
      expect(snapshot.canRecord, isTrue);
      expect(snapshot.allGranted, isFalse);
    });

    test('cannot record with only notifications', () {
      final snapshot = const PermissionSnapshot()
          .withGranted(PermissionKind.notifications);
      expect(snapshot.canRecord, isFalse);
    });

    test('withStatus can revoke and mark permanent denial', () {
      var snapshot = const PermissionSnapshot().withGranted(PermissionKind.notifications);
      expect(snapshot.isGranted(PermissionKind.notifications), isTrue);

      snapshot = snapshot.withStatus(PermissionKind.notifications, granted: false);
      expect(snapshot.isGranted(PermissionKind.notifications), isFalse);
      expect(snapshot.isPermanentlyDenied(PermissionKind.notifications), isFalse);

      snapshot = snapshot.withStatus(
        PermissionKind.notifications,
        granted: false,
        permanent: true,
      );
      expect(snapshot.isPermanentlyDenied(PermissionKind.notifications), isTrue);
      expect(PermissionPlan.describe(snapshot, PermissionKind.notifications),
          'Blocked in system settings');

      snapshot = snapshot.withGranted(PermissionKind.notifications);
      expect(snapshot.isPermanentlyDenied(PermissionKind.notifications), isFalse);
    });

    test('needsSettingsTrip is true while background is missing', () {
      expect(const PermissionSnapshot().needsSettingsTrip, isTrue);
      expect(
        const PermissionSnapshot()
            .withGranted(PermissionKind.foregroundLocation)
            .needsSettingsTrip,
        isTrue,
      );
      expect(
        const PermissionSnapshot()
            .withGranted(PermissionKind.backgroundLocation)
            .needsSettingsTrip,
        isFalse,
      );
    });
  });
}
