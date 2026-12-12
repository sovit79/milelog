# Architecture

Offline-first: the phone is the source of truth. The server exists for backup and
for pushing new IRS rates, never for core operation.

```
main.dart
  └─ ProviderScope (SharedPreferences injected)
       └─ RootGate ── onboarding not finished ──> OnboardingFlow (4 steps)
                  └─ finished ─────────────────> HomeScreen (trip feed)

domain/            pure Dart, no Flutter, no plugins, fully unit-tested
  tracking/        GpsFix, TrackingConfig, TripStateMachine, TripDraft
  tax/             TaxRateCalendar, DeductionCalculator, IrsRates seed
  onboarding/      DriverProfile, estimateSavings()
  geo/             haversineMiles, encoded-polyline codec

data/              drift + platform
  tables.dart      Trips, SavedPlaces, TaxRates
  app_database.dart  migrations + seed
  *_dao.dart       typed queries
  trip_repository.dart  TripDraft -> priced row (rate frozen at write time)

features/          UI + riverpod wiring
  onboarding/  paywall/  home/
app/providers.dart all Riverpod providers
```

## Why the domain layer is plugin-free

The state machine and the tax math are the two things that must not break, and
both are the two things you cannot debug inside a car. Keeping them free of
`geolocator`, `drift` and `DateTime.now()` means:

- a whole week of driving can be replayed from a recorded GPX log in a test;
- the machine takes the event timestamp as a parameter, so tests are instant and
  deterministic (no `FakeAsync`, no sleeps);
- the same code runs on Android, iOS, and in tests unchanged.

## Tracking: idle → armed → tracking

```
                ┌──────────────────────────── idle
                │   (high-accuracy GPS OFF)
  activity/     │
  bluetooth/ ───┼──> armed ── speed ≥ 10mph for 30s ──> tracking
  speed         │      │                                   │
                │      └── 3 min without speed ────────────┤
                │                                          │
                └── stop ≤ 2mph for 4 min ─────────────────┤
                    bluetooth disconnect ──────────────────┤
                    manual stop ───────────────────────────┘
                                          ↓
                          finalize: ≥0.2 mi and ≥3 fixes
                             → TripFinalized (saved)
                             else → TripDiscarded
```

Signals are deliberately redundant. Activity Recognition alone loses drives
(the exact complaint in the incumbents' 1-star reviews), so the machine also
arms on car Bluetooth and, as a last resort, on sustained speed. Any of the three
can start a trip; the trip only ends on stop, disconnect, or manual stop.

Noise handling:

| Guard | Value | Why |
|---|---|---|
| Entry speed | 10 mph for 30 s | walking / cycling never starts a trip |
| Arm timeout | 3 min | sitting on a bus next to your car doesn't arm forever |
| Exit | ≤2 mph for 4 min | lights, drive-thru, drop-offs don't split the drive |
| Min trip | 0.2 mi, ≥3 fixes | parked GPS drift never becomes a tax record |
| Accuracy filter | >60 m dropped | tunnels and garages don't inflate distance |

Bluetooth disconnect closes the trip immediately because waiting four minutes
while parked lets drift add tenths of a mile to the record.

## Schema

```sql
CREATE TABLE trips (
  id TEXT PRIMARY KEY,
  started_at INTEGER NOT NULL,      -- UTC
  ended_at INTEGER NOT NULL,
  distance_miles REAL NOT NULL,
  route_polyline TEXT,              -- encoded polyline, ~40 bytes/fix
  start_lat REAL, start_lng REAL, end_lat REAL, end_lng REAL,
  start_address TEXT, end_address TEXT,
  category TEXT NOT NULL DEFAULT 'unclassified',
  purpose_note TEXT,
  rate_per_mile REAL NOT NULL,      -- the rate actually applied
  deduction_usd REAL NOT NULL,
  detection_source TEXT NOT NULL DEFAULT 'activity',
  auto_classified INTEGER NOT NULL DEFAULT 0,
  synced_at INTEGER
);

CREATE TABLE saved_places (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL, lat REAL, lng REAL,
  radius_meters REAL NOT NULL DEFAULT 150,
  default_category TEXT NOT NULL
);

CREATE TABLE tax_rates (
  effective_from INTEGER PRIMARY KEY,
  effective_to INTEGER,             -- exclusive, NULL = open ended
  business_rate REAL NOT NULL,      -- dollars per mile
  medical_rate REAL, charity_rate REAL, source TEXT
);
```

Decisions worth knowing:

1. **The applied rate is stored on the row.** The IRS can revise rates mid-year
   (it did in 2026: 72.5¢ H1, 76¢ H2). A filed return must not silently change
   because the app updated its rate table. `ratePerMile` and `deductionUsd` are
   frozen at write time; the calendar is only used for new trips.
2. **A trip that crosses a rate boundary is priced in slices,** apportioned by
   time spent on each side. `DeductionCalculator.forTrip` returns the slices so
   the PDF can show the math.
3. **The route is one encoded-polyline TEXT column,** not a points table. A 40
   minute drive is ~2 KB instead of ~40 rows, and drawing it needs no join.
4. **Addresses are lazily geocoded for the two endpoints only,** which keeps
   map-API cost at zero for the MVP.
5. **`category` is TEXT, not an int enum,** so the database stays readable and
   reordering the Dart enum can never corrupt data.

## Riverpod layout

- `sharedPreferencesProvider` — overridden in `main()`.
- `databaseProvider` — created lazily, so onboarding and paywall never open SQLite.
- `taxCalendarProvider` — DB rows, falling back to the bundled seed.
- `deductionCalculatorProvider` — derived from the calendar.
- `recentTripsProvider` / `monthTripCountProvider` — drift streams.
- `yearSummaryProvider` — pure derivation over the trip stream (hero number).
- `onboardingCompletedProvider` — reads/writes prefs; drives `RootGate`.
- `savingsEstimateProvider` — uses the bundled seed on purpose: onboarding must
  render before any DB or network exists.

## Seams left open for weeks 2–6

| Seam | Week |
|---|---|
| `TripStateMachine` events → foreground service + notification | 2 |
| `GpsFix` producer (geolocator / Tracelet) + activity + Bluetooth | 2 |
| `TripFinalized` → `TripRepository.saveDraft` | 2 |
| PDF/CSV exporter reading `Trips` + `TaxRates` | 3 |
| RevenueCat entitlement → replace the hardcoded free gate | 4 |
| Supabase auth/backup; `syncedAt` already exists | 4 |
| Remote refresh of `tax_rates` (`TaxRateDao.upsertAll`) | 4 |
