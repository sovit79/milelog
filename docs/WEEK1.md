# Week 1 — what was built and what was actually verified

Target from the plan: project structure, Drift schema, drive-detection state
machine, 4-step onboarding, paywall copy, privacy policy page.

## Verified

| Check | Command | Result |
|---|---|---|
| Static analysis | `flutter analyze` | 0 issues |
| Test suite | `flutter test` | 45 tests pass |
| Drift codegen | `dart run build_runner build` | 4 `.g.dart` files generated |
| Screens render | `flutter test test/golden/... --update-goldens` | 5 PNGs written and reviewed by eye |
| Onboarding persists | widget test | `onboarding.completed_at`, profile and weekly miles written to prefs |
| Paywall copy present | widget test | both plans, comparison, fine print, legal links |

Test coverage by area:

- `test/geo_test.dart` (5) — haversine against known distances; polyline codec
  round-trips the canonical Google example byte for byte.
- `test/deduction_calculator_test.dart` (13) — H1 72.5¢, H2 76¢, a drive that
  crosses midnight June 30 split by time ($74.25 on 100 mi), rounding to whole
  cents, fallback flagging for unrated dates, blended rate for 2026.
- `test/tracking_state_machine_test.dart` (12) — arming by activity / Bluetooth /
  speed, walking speed never starting a trip, arm expiry, red light shorter than
  4 minutes not splitting a drive, Bluetooth disconnect closing immediately,
  0.05 mi blip discarded, 500 m accuracy teleport excluded from distance, machine
  reuse across trips.
- `test/savings_estimate_test.dart` (4) — 500 mi/wk × 48 wk = 24,000 mi,
  blended-rate math, zero miles never NaN.
- `test/free_tier_test.dart` (5) — 40/month boundary, Pro unlimited, "50% off"
  claim is actually ≥50%, "$110 saved" arithmetic.
- `test/widget/onboarding_flow_test.dart` (4) — the 4 steps end to end.

## Reviewed visually (goldens)

`test/golden/goldens/`

- `01_welcome.png` — problem found on first render: the CTA label drew as boxes
  because the button's `TextStyle` was a bare `const` and lost the font family.
  Fixed by deriving it from `labelLarge`. Re-rendered and confirmed.
- `03_estimate.png` — problem found: miles printed as `24000` and the row
  "Miles per week × 48 weeks → 24000 mi" was ambiguous. Added thousands
  separators and split it into weekly miles / annual miles / rate rows.
- `04_permissions.png` — problem found: headline said "Two settings" above three
  cards, and the kicker said "STEP 3 OF 3" while the progress bar shows four
  steps. Both copy bugs fixed.
- `02_profile.png`, `05_paywall.png` — clean.

## Not verified (cannot be, this week)

- Real GPS capture on a device: no location plugin is wired yet (week 2).
- Background survival on Samsung/Xiaomi: requires a physical device and a
  multi-day soak test (week 2 DoD).
- In-app purchases: RevenueCat is not integrated; paywall CTA is honest about it.
- Store review: accounts and store listings do not exist yet.
- iOS build: no Mac in this environment; Codemagic is the plan (week 5).

## Deviations from the plan

1. **Flutter 3.41.1 / Dart 3.11 pins `meta 1.17.0`**, so `drift_dev` cannot go
   above 2.34.0 (analyzer ≥13.1 needs `meta 1.18`). Pinned `drift 2.34.2` +
   `drift_dev 2.34.0`; upgrade both together after a Flutter upgrade.
2. **The paywall uses the bundled seed rate, not the DB, for the onboarding
   estimate.** Onboarding must render before SQLite exists. The DB calendar takes
   over once the app is in use.
3. **No UUID package** — one 128-bit hex generator in `TripRepository`, so the
   dependency list stays at drift + riverpod + prefs + intl + url_launcher.
4. **Web build is not supported** by design: `sqlite3` needs `dart:ffi`. Goldens
   stand in for a browser preview.

## Next (week 2)

1. `GpsFix` producer behind an interface with a GPX replay implementation first
   (so the machine can be exercised on real drives without a device).
2. Activity Recognition + Bluetooth triggers; foreground service notification
   with live miles; iOS Live Activity stub.
3. Wire `TripFinalized` → `TripRepository.saveDraft` with a Riverpod listener.
4. 3–4 day real-car soak test: screen off, other apps, reboot, parking garage.
5. Battery measurement: idle drain must stay under ~1%/hour.
