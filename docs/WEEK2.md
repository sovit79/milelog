# Week 2 (part 1) — detection wired end to end, without a device

Scope: hand the state machine real inputs and a real output. Everything here is
verified by tests; the plugin side is wired but unverified, which is called out
below.

## What exists now

| Piece | File |
|---|---|
| Source/sink interfaces (`GpsFixSource`, `VehicleActivitySource`, `CarBluetoothSource`, `TripSink`) | `lib/domain/tracking/fix_source.dart` |
| GPX reader (speed from `<speed>` or derived from positions) | `lib/domain/tracking/gpx.dart` |
| Engine: sources → machine → sink, GPS accuracy switching | `lib/features/tracking/tracking_engine.dart` |
| DB sink | `lib/data/repository_trip_sink.dart` |
| Riverpod controller + live HUD | `lib/features/tracking/tracking_controller.dart`, `tracking_status_card.dart` |
| Synthetic drive for QA (`demoDriveFixes`) | `lib/features/tracking/demo_drive.dart` |
| Real GPS source | `lib/platform/geolocator_fix_source.dart` |
| Android permissions, iOS usage strings + background mode | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |

## Two behaviour changes that came out of testing

1. **Pre-roll.** The 30 second speed gate used to throw away the first quarter
   mile of every drive, because recording started at the confirming fix. The
   machine now buffers fixes while armed and replays them into the route when the
   trip opens, so a trip starts where the car started moving. This also means the
   fix that arms the machine (speed fallback) is kept.
2. **The engine no longer calls `acknowledgeSaved`.** It was a leftover from a
   design where the machine had a `saving` state; calling it after every event
   would have reset a live trip to idle.

## Verified

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 60 tests pass |
| GPX parsing | 6 tests: order, m/s→mph, derived speed, parked tail reads ~0, 0 mph first sample, junk input returns empty |
| Engine feeding | drive finalized once, live miles monotonic 0.3→6.0 mi, 0.05 mi blip discarded, manual stop closes the trip |
| Engine attached to fakes | subscriptions start, `setHighAccuracy(true)` on trip start and `false` after, trip saved, detach stops sources, Bluetooth disconnect ends the trip with `detectionSource=bluetooth` |
| GPX → money | recorded 2.07 mi log prices at 76¢ (H2 2026) with a single slice |
| Demo drive | replays to exactly one 3.4 mi trip detected by the speed fallback |
| Recorder HUD | golden `test/golden/goldens/06_recorder_states.png`, three states read back correctly |

## Not verified / not built (honest list)

- **Activity Recognition and Bluetooth adapters do not exist yet.** Only GPS is
  wired. On a real phone today the machine arms on sustained speed alone; that
  works, but it costs a little more battery than the motion trigger and it does
  not know a drive ended until the car has been parked for four minutes.
- **No foreground service.** `geolocator` gives foreground-only updates, so a
  drive that starts while the app is closed is not recorded yet. This is the
  single largest remaining gap between this build and the shipped product.
- **No device soak test.** Thresholds (10 mph / 30 s / 4 min / 0.2 mi) come from
  the plan, not from measured drives.
- **Android manifest permissions are declared but never requested at runtime**
  beyond what geolocator prompts for. The onboarding settings buttons still only
  show instructions.

## Next

1. `flutter_foreground_task` (or a small Kotlin service) for the ongoing
   notification with live miles — Android first, iOS Live Activity later.
2. `activity_recognition_flutter` adapter feeding `VehicleActivitySource`;
   `flutter_blue_plus` (or a platform channel) for `CarBluetoothSource`.
3. Runtime permission flow: background location must be requested *after*
   foreground, on a separate screen, per Play policy.
4. Then the real-car soak test: screen off, other apps, reboot, garage.
