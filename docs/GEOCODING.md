# Geocoding — trip endpoints to addresses

The report has had From/To columns since week 3, but they printed `(no address)`
because nothing filled them. This adds that, without a map SDK.

## Why the OS geocoder

A mileage log needs **two addresses per trip**, not a route line. Android's
`android.location.Geocoder` (and iOS's `CLGeocoder`) are free, need no API key,
and have no per-request billing — which is what keeps the "server cost ~0"
promise in the plan true even at 10k users. If either platform starts charging,
`Geocoder` is one interface and one implementation to swap.

## Pieces

| Piece | Path |
|---|---|
| `Geocoder` interface, cache key, unknown-coordinate rule | `lib/domain/geocoding/geocoder.dart` |
| `EndpointGeocoder` (dedupe + failure memory) | same file |
| `AndroidGeocoder` over `milelog/geocode` | `lib/platform/android_geocoder.dart` |
| Native side (single-thread executor, main-thread reply) | `MainActivity.kt` |
| Queue service + Riverpod provider | `lib/features/trips/trip_geocoding.dart` |
| `trips.setAddresses` | `lib/data/trip_dao.dart` |

## Behaviour

- **Dedupe by 4 decimals (~11 m).** Friday's commute home and Monday's start from
  home are one lookup, not two. The cache lives for the session.
- **Failures are remembered, successes are permanent.** A phone in a tunnel does
  not retry the same coordinate in a loop; `forgetFailures()` exists for an
  explicit retry.
- **One lookup at a time, 120 ms apart.** Some devices rate-limit the platform
  geocoder; a burst of 50 lookups gets throttled or returns nulls.
- **Manual trips (0,0) are skipped**, so `(no address)` stays honest instead of
  resolving the Gulf of Guinea.
- **Never blocks the UI.** `prime()` is called from a post-frame callback on the
  home screen and skips ids already queued or done, so drift stream emissions
  cannot start a second run.
- **Export flushes first, bounded.** Tapping PDF/CSV primes the year's trips,
  waits at most 4 seconds, refreshes the report, then shares. Offline still
  exports — with `(no address)` where it has nothing.

## Verified

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 115 tests pass (16 new in `test/geocoding_test.dart`) |
| Dedupe | two coordinates 0.00001° apart produce exactly one lookup |
| Unknown coords | 0,0 returns null with zero platform calls |
| Failure caching | a thrown lookup is swallowed, cached, and retried only after `forgetFailures()` |
| Partial rows | a trip with a start address only looks up the end |
| Idempotency | the same trip queued twice writes once |
| Write failure | one failing write does not stop the next trip |
| Offline | every lookup null → nothing written, queue drained |
| APK | `flutter build apk --debug` compiles the new Kotlin channel |

## Not verified — device only

- `Geocoder.isPresent()` / real address strings on a phone (the emulator and this
  machine cannot answer).
- Android 13+ deprecation path: the synchronous `getFromLocation` still works and
  returns street-level addresses, but Google has been pushing apps to Places.
- iOS has no implementation yet: `PlatformPermissionGateway` and the geocoder are
  Android-only. On iOS the columns stay `(no address)` until `CLGeocoder` is
  wired.
- Geocoder throughput under a 400-trip backfill (the 120 ms gap is a guess).

## Next

1. iOS `CLGeocoder` behind the same `Geocoder` interface.
2. Free-tier enforcement + RevenueCat (week 4), so export is a real paywall gate.
3. Real-car soak test to tune the detection thresholds.
