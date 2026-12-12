# Week 2 (part 2) — foreground service + permission flow

## What was added

| Piece | File |
|---|---|
| Permission model + ordering rules (pure) | `lib/domain/permissions/permission_plan.dart` |
| OS gateway (geolocator + a MethodChannel for motion/notifications) | `lib/platform/permission_gateway.dart`, `android/.../MainActivity.kt` |
| Foreground service wrapper + notification copy | `lib/platform/foreground_tracking_service.dart` |
| Live permission state | `lib/features/permissions/permission_controller.dart` |
| Permissions step with live status + per-card grant | `lib/features/onboarding/steps/permissions_step.dart` |
| `<service foregroundServiceType="location">` | `android/app/src/main/AndroidManifest.xml` |

## Behaviour

1. Home → **Enable** → `startPlatformTracking()` refreshes OS state, asks for
   foreground location if missing, then starts the foreground service *before*
   GPS. The service is what keeps the process alive with the screen off.
2. Every state snapshot updates the notification: `MileLog · watching for drives`
   → `Recording drive / 2.4 mi · tap to mark business or personal`.
3. Onboarding step 4 shows real status per setting (`Not allowed yet` /
   `Allowed` / `Blocked in system settings`) and each card has its own grant
   button. Background location routes to system settings, and the step refreshes
   on `AppLifecycleState.resumed` — that is the only way Android 11+ grants
   "Allow all the time".
4. Background location is never requested before foreground (enforced in
   `PermissionPlan.canRequest`, tested).

## Verified

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 73 tests pass |
| Permission ordering | all-granted walk visits kinds in `PermissionPlan.order`; background blocked until foreground |
| `withStatus` / `withGranted` | revoke, permanent denial, and grant-clears-block all covered |
| Notification copy | one decimal in both notification and HUD; idle copy avoids claiming GPS use |
| Onboarding step 4 widget test | "Allow location" calls the gateway, then disappears |
| Golden `04_permissions.png` | three cards read back with status + action buttons |

## Not verified — needs a device

- **The service actually staying alive.** `flutter_foreground_task` is wired and
  the manifest declares `foregroundServiceType="location"`, but no soak test has
  run. Expect surprises on Samsung/Xiaomi battery managers.
- **Android 14+ FGS start rules.** Starting a location service requires location
  permission to already be granted; the code checks, but the runtime path
  (`POST_NOTIFICATIONS` denied, permission revoked mid-drive) is untested.
- **iOS.** The plugin's iOS mode is "runs ~30s every 15 minutes", which is not
  the always-on recording this product needs. iOS needs `CLLocationManager`
  with `allowsBackgroundLocationUpdates` (geolocator's
  `foregroundNotificationConfig` / `LocationSettings` with `forceLocationManager`)
  or a custom plugin. Flagged for the iOS milestone.
- **Activity recognition and Bluetooth adapters still do not exist.** The
  permission is requested and the card explains it, but nothing subscribes yet.

## Next

1. Activity Recognition adapter → `VehicleActivitySource`; Bluetooth adapter →
   `CarBluetoothSource`. Both are small and testable against the existing fakes.
2. Offline geocoding of trip endpoints (start/end address columns are still null).
3. PDF/CSV export (week 3) — the data model already carries everything the
   report needs, including the applied rate and the slices.
