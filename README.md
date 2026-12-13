# MileLog — week 1 scaffold

Automatic mileage tracker for US gig drivers, delivery drivers, realtors and
anyone else who drives for work and deducts it. Positioned as the cheap, quiet
alternative to the $140/yr incumbents: **$29.99/yr, no ads, no insurance
upsells, offline-first.**

Working codename: **MileLog**. The name lives in `lib/app.dart`
(`MaterialApp.title`), `lib/core/app_links.dart` and `docs/*.html` — nothing
else depends on it.

## Run

```bash
flutter pub get
dart run build_runner build          # drift codegen (already committed)
flutter run                          # device or emulator
flutter test                         # 45 tests
flutter analyze                      # clean
```

Regenerate screenshots:

```bash
flutter test test/golden/screens_golden_test.dart --update-goldens
# -> test/golden/goldens/0*.png
```

## What exists after week 1

| Deliverable | Where |
|---|---|
| Drift schema (3 tables) + DAOs | `lib/data/` |
| Drive-detection state machine (pure Dart, replayable) | `lib/domain/tracking/tracking_state_machine.dart` |
| GPX reader + replay (real drives as tests) | `lib/domain/tracking/gpx.dart` |
| Engine: GPS/activity/Bluetooth sources → machine → SQLite | `lib/features/tracking/tracking_engine.dart` |
| Real GPS source (geolocator), Android/iOS permission config | `lib/platform/`, `android/`, `ios/` |
| IRS rate calendar with mid-year split | `lib/domain/tax/` |
| Deduction calculator | `lib/domain/tax/deduction_calculator.dart` |
| 4-step onboarding (profile → estimate → permissions) | `lib/features/onboarding/` |
| Paywall + free-tier gate (40 drives/month) | `lib/features/paywall/` |
| Trip list with swipe-to-classify, live recorder HUD | `lib/features/home/`, `lib/features/tracking/` |
| Entitlements + free-tier gate | `lib/domain/entitlements/`, `lib/features/paywall/` |
| Play listing assets (5 screenshots, banner, icon) | `store/` |
| Submission pack (permission declaration, listing copy, data safety) | `docs/PLAY_SUBMISSION.md` |
| Privacy policy + terms (ready to host) | `docs/privacy-policy.html`, `docs/terms.html` |

## Not built yet (roadmap weeks 2–6)

- Real GPS/activity/Bluetooth plugins wired to the state machine (week 2)
- Foreground service + iOS Live Activity (week 2)
- PDF/CSV export (week 3)
- RevenueCat, Supabase backup, account deletion (week 4)
- Store submissions, ASO, launch (weeks 5–6)

## Docs

- `docs/ARCHITECTURE.md` — schema, state machine, module boundaries, decisions
- `docs/COPY.md` — every user-facing string (onboarding, paywall, store listing)
- `docs/WEEK1.md` — what was verified and how
