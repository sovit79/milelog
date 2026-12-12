# Week 2 (part 3) — motion + car Bluetooth adapters

The two signals that make battery life work now exist, implemented natively
instead of through a plugin (see `docs/WEEK2B.md` for why plugins have been a
bad bet on this toolchain).

## Native side — `MainActivity.kt`

| Channel | Type | Payload |
|---|---|---|
| `milelog/activity` | EventChannel | `"in_vehicle"` / `"not_in_vehicle"` |
| `milelog/car_bluetooth` | EventChannel | `"connected"` / `"disconnected"` |
| `milelog/permissions` | MethodChannel | `activityRecognition`, `notifications` status/request |

Details that matter:

- Activity Recognition runs at a 30 s interval through
  `ActivityRecognitionClient.requestActivityUpdates` with a mutable
  `PendingIntent` (required from Android 12), and only reports `in_vehicle` when
  the detected activity is `IN_VEHICLE` with confidence ≥ 60.
- The A2DP receiver answers `ACTION_CONNECTION_STATE_CHANGED`, and on listen it
  immediately emits the current state from `AudioManager.getDevices()`, so a car
  that was already connected at app start is not missed.
- `BLUETOOTH_CONNECT` is checked before registering on Android 12+; the legacy
  `BLUETOOTH` / `BLUETOOTH_ADMIN` permissions are declared with
  `maxSdkVersion="30"`.
- Both receivers are unregistered and activity updates removed in `onDestroy`,
  and again on `onCancel` of each stream — a leaked receiver would keep the
  process awake.
- `play-services-location:21.3.0` is a direct dependency in
  `app/build.gradle.kts` so the version stays under this project's control.

## Dart side — `lib/platform/android_sensors.dart`

`AndroidActivitySource` and `AndroidCarBluetoothSource` implement the existing
`VehicleActivitySource` / `CarBluetoothSource` interfaces, so the engine and its
tests did not change. Both accept an injected `EventChannel`, which is what makes
them testable without a device.

`TrackingController.startPlatformTracking()` now attaches all three sources on
Android:

```dart
await engine.attach(
  gps: GeolocatorFixSource(),
  activity: isAndroid ? AndroidActivitySource() : null,
  bluetooth: isAndroid ? AndroidCarBluetoothSource() : null,
);
```

## Verified

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 77 tests pass |
| Stream mapping | mock EventChannel: `"in_vehicle"` → `true`, `"not_in_vehicle"` → `false`, junk payload ignored |
| Error path | native `sink.error(...)` (permission denied) stops the subscription and emits nothing |
| Missing native side | `start()` does not throw, `stop()` is safe, no phantom events |
| Compiles into an APK | `flutter build apk --debug` (see build log) |

## Not verified — device only

- Whether `IN_VEHICLE` fires reliably in a real car (Play Services activity
  detection can lag 30–60 s; that is why the speed fallback exists).
- Whether the A2DP broadcast is delivered for a **car head unit** specifically
  (it is for A2DP devices; some cars use HFP-only profiles, which this does not
  listen for yet).
- Battery impact of the 30 s activity interval versus a plain foreground service.
- iOS has no equivalent path yet: no CarPlay/Bluetooth detection, and
  `CMMotionActivity` is not wired.

## Next

1. Real-car soak test with the debug APK (screen off, reboot, garage) — the
   thresholds in `TrackingConfig` are still guesses.
2. Reverse-geocode the two endpoints (address columns are still null).
3. Week 3: PDF/CSV export with the mid-year rate split already in the data model.
