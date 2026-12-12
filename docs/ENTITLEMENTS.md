# Entitlements and the free-tier gate

Week 4 of the plan is RevenueCat. That needs two things I cannot create: store
product IDs and a RevenueCat public key. So the *rules* are built and enforced
now, behind an interface the SDK will plug into; nothing fakes a payment.

## Model

```dart
Entitlement { Plan plan; DateTime? expiresAt; EntitlementSource source; }
```

- `isActiveAt(now)` is the only truth. A stored `plan: pro` with a past
  `expiresAt` is **not** pro — that is the offline-renewal case.
- `EntitlementSource` (`none` / `debug` / `store` / `restored`) is kept so the UI
  and logs can tell a debug unlock from a real purchase.

## Rules (pure, tested)

| Action | Free | Pro |
|---|---|---|
| Record a drive | first 40 per calendar month | unlimited |
| Finish the drive already in progress | always | always |
| Classify business/personal | yes | yes |
| Export PDF / CSV | **no → paywall** | yes |

`FreeLimits.tripsPerMonth = 40` is the single constant; `FreeTier.freeTripsPerMonth`
(paywall copy) reads it, so the gate and the marketing cannot drift.

`EntitlementRules.statusLine()` produces the one line the home meter shows:
`Free plan · 28 of 40 drives left this month` / `Free limit reached · exports
need Pro` / `Pro · unlimited drives and exports`.

## Wiring

- `entitlementProvider` reads `PrefsEntitlementStore` at build; `purchase()` and
  `restore()` return **false** until the SDK exists, and the paywall CTA says so
  in a snackbar instead of pretending.
- Debug builds get an **"Activate Pro (debug, 1 year)"** button on the paywall, so
  every paid state can be exercised without a store. It is `kDebugMode` only.
- Home meter switches to `Pro plan / Unlimited` when active.
- Recorder: pressing **Enable** with the monthly limit reached opens the paywall
  instead of starting a recorder that would drop the drive. A drive already
  recording is never cut off.
- Report: PDF/CSV open the paywall for free users; Pro reaches the exporter.

## Verified

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 135 tests pass (17 entitlement + 3 gate widget tests) |
| Limits | 39 allowed, 40 blocked, 120 blocked; Pro at 500 allowed |
| Expiry | expired Pro falls back to free limits; lifetime (`expiresAt == null`) never expires |
| Export gate | free canExport false; expired Pro false; active Pro true |
| Store | round-trip writes/reads; `clear()` returns free; junk prefs degrade to free, no throw |
| Controller | purchase/restore return false and leave the plan free |
| UI gate | free tap on PDF → `PaywallScreen` and the exporter is never called; Pro tap → exporter called once |

## Not done (needs you)

- **Google Play products + RevenueCat key.** With those, `purchase()` becomes
  `Purchases.purchase(productId)`, `restore()` becomes `restorePurchases()`, and
  the store writes the same `Entitlement` this code already reads. Nothing else
  in the app changes.
- Purchase verification on a device (sandbox), cancellation/refund handling, and
  the "subscription lapsed while offline" path.
- Apple side is untouched.

## A robustness fix that came out of testing

The export flow originally awaited `dao.forYear()` and the address backfill with
no bound; in a widget test the platform channels never answer and the button sat
on "Working…" forever. Both steps are now time-boxed (2 s each) and a failure
skips the backfill — **addresses are a nice-to-have, the tax paperwork is not.**
