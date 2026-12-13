# Device test log — 2026-12-13

Device: Samsung SM-F966N (Galaxy Z Fold7), Android 17 (API 37), folded → 1080×2520
cover display. Build: `flutter build apk --debug` (same Dart code as the release
bundle, plus the debug simulators).

Method: `adb shell input tap/swipe` at coordinates read off screenshots, state
taken from `dumpsys` (window focus, activity services, notifications) and from
the app database pulled with `run-as`.

## Passed

| Check | Evidence |
|---|---|
| Installs and launches | `MainActivity` focused, no crash in logcat |
| Foreground permissions requested | `ACCESS_FINE/COARSE_LOCATION`, `ACTIVITY_RECOGNITION`, `POST_NOTIFICATIONS`, `BLUETOOTH_CONNECT` all `granted=true` |
| Background location goes through Settings, not an in-app dialog | Tapping Enable with background missing opened `com.android.settings/…InstalledAppDetails` — the Android 11+ requirement, handled by the permission plan |
| Enable starts the recorder | `flutter_foreground_task.…ForegroundService isForeground=true types=0x00000008` (location) and notification `MileLog · watching for drives` |
| Status card matches the notification | card reads `Watching for drives` with a green dot and a `Stop` action |
| Stop tears everything down | after Stop: foreground services `0`, notification `0`, card back to `Auto-tracking off` / `Enable` |
| Trip pipeline writes to the database | `trips` row: 3.4021 mi, rate 0.761286 frozen, `source='speed'`, route polyline stored, start/end geocoded |
| Swipe right classifies as business | card shows `Business drive` + briefcase; deduction card went `$0.00` → `$2.59` |
| Deduction math | 3.4021 mi × $0.761286 = $2.59 |
| Report totals | `DEDUCTION $2.59`, `Business miles 3`, `Trips 1`, `Personal 0`; rates block lists 72.5¢ H1 and 76.0¢ H2 |
| Free tier blocks exports | tapping `PDF` on the free plan opened the paywall instead of the share sheet |

The trip used for the tests is the debug *demo drive* (Market St, San Francisco →
Alcatraz). It exercises the same engine, state machine and repository as a real
drive, but it is not real movement — see "Not verified".

## Bugs found on device, fixed

1. **The card contradicted the notification.** After Enable the service was
   running and the notification said "watching for drives", but the card still
   said `Auto-tracking off` and offered `Enable` again. Added `enabled` to
   `TrackingSnapshot`, a `Watching for drives` state and a `Stop` action.
2. **Tapping Enable twice attached two sets of listeners.** `startPlatformTracking`
   called `engine.attach()` unconditionally; the engine is cached, so a second
   tap added a second GPS subscription and would have counted every fix twice.
   Guarded with `_enabled` / `_attached`.

Covered by `test/tracking_status_card_test.dart` (3 widget tests) and the
4-state golden `test/golden/goldens/06_recorder_states.png`.

## Not verified

- **A real drive.** The 10 mph / 30 s entry threshold, the 4-minute stop rule and
  battery use over a day of driving still need a car. Until then the thresholds
  in `TrackingConfig` are unproven.
- **Screen-off survival on this OEM.** The foreground service is running, but
  Samsung battery optimisation was not exercised over hours.
- **Purchases.** No billing products are configured, so the paywall's subscribe
  button cannot complete; the gate itself (free plan → paywall) was verified.
- **Export with Pro.** Blocked by the same missing billing; the code path is
  covered by `test/widget/paywall_gate_test.dart`.

## Device automation notes

`uiautomator dump` fails on this build ("output did not contain XML"), so UI
state was read from screenshots. Other apps' heads-up notifications steal taps
mid-sequence — `settings put global heads_up_notifications_enabled 0` for the
duration of a tap run (restore to 1 afterwards), and check `mCurrentFocus`
immediately before tapping.
