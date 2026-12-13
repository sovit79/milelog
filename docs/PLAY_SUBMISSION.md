# Play Store submission pack

Everything needed to put MileLog on Google Play from the current build. Items
marked **[you]** need the console or a credential I cannot create.

## 1. Assets (already generated)

| Asset | File | Spec |
|---|---|---|
| Feature graphic | `store/feature-graphic-1024x500.png` | 1024×500 PNG, no price/CTA |
| App icon | `store/app-icon-512.png` | 512×512 PNG — **placeholder**, brand mark is your call |
| Phone screenshots ×5 | `store/screenshots/01_home.png` … `05_paywall.png` | 1080×1920 (9:16), rendered from the real widgets |

Regenerate:

```bash
flutter test test/store/screenshots_test.dart --update-goldens
uv run --with pillow python tool/make_store_assets.py
```

Screenshots are the actual app UI (not mockups), captured by pumping the real
widgets with fixed data; the debug icons are hidden through
`debugToolsProvider`.

## 2. Listing copy

**App name (30)** — `MileLog: Mileage Tracker`

**Short description (80)** — `Automatic mileage tracker. Swipe to classify, export an IRS-ready PDF. No ads.`

**Full description**

> Your miles are worth 76 cents each in 2026. MileLog records every drive while
> the app is closed, sorts business from personal with one swipe, and exports the
> report your accountant actually wants.
>
> **RECORDS ITSELF**
> Three signals watch for a drive — motion activity, your car's Bluetooth, and
> speed — so a drive is still caught when one of them fails. A live notification
> shows the miles climbing while you drive, so you never wonder whether it is
> working.
>
> **CLASSIFY IN ONE SECOND**
> Swipe right for business, left for personal. Saved places (home, office, a
> client) can classify themselves.
>
> **TAX-READY REPORTS**
> Date, route, miles, and the exact IRS rate for each day — including the 2026
> mid-year change from 72.5 to 76 cents. Export PDF or CSV and email it to your
> preparer from your phone.
>
> **NO ADS, NO UPSELLS**
> You pay for the app. Nobody pays us to sell you insurance or a loan.
>
> **YOUR DATA STAYS YOURS**
> Trips are stored on your phone first. No location data is sold or shared with
> advertisers, and you can delete everything from Settings.
>
> Free plan: 40 drives a month, forever. Pro ($29.99/year or $4.99/month)
> removes the limit and unlocks exports.
>
> MileLog is a record-keeping tool, not tax advice. Confirm deductions with a
> qualified tax professional.

**What's new (first release)** — `First release: automatic drive detection, one-swipe classification, and PDF/CSV tax reports.`

## 3. Location permission declaration **[you]**

Play Console → App content → Sensitive permissions and APIs → **Location**
(`ACCESS_BACKGROUND_LOCATION`).

**Feature description** (paste):

> MileLog automatically records business mileage for tax deduction. The app must
> detect when the user starts driving and measure distance while the app is
> closed or not in use; without background access those drives are never
> recorded and the user loses deductible mileage. Location is used only to detect
> drives and measure their distance — it is never used for advertising, never
> sold, and never shared with third parties.

**Prominent disclosure** — must appear in the app **before** the Android
permission dialog, in its own screen (onboarding step 4 does this). The wording
shown there:

> MileLog records your location in the background — while the app is closed or
> not in use — to detect when you are driving and measure trip distance for your
> mileage log.

The onboarding screen already states this in
`lib/features/onboarding/steps/permissions_step.dart` plus
`OnboardingCopy.permissionLocationBody`; keep any wording change in sync.

**Demo video script (30–45 s, unlisted YouTube is fine)**

1. 0:00 — app installed, home screen, press **Enable**.
2. 0:08 — system dialog: choose **Allow all the time** (show the settings trip).
3. 0:18 — lock the phone, put it down, drive (or use the debug *Simulate a
   drive* button on a debug build, say so).
4. 0:30 — unlock: notification shows `Recording · X mi`, then the trip appears in
   the list with miles and deduction.
5. 0:40 — open **Report**, export PDF, show the file.

## 4. Data safety form **[you]**

| Question | Answer |
|---|---|
| Collects location? | Yes — precise location |
| Purpose | App functionality (mileage tracking) |
| Shared with third parties? | No |
| Sold? | No |
| Collected in background? | Yes |
| Encrypted in transit? | Yes (backup only; local data stays on device) |
| User can request deletion? | Yes — in-app Settings → Delete account |
| Data types | Approximate + precise location, purchase history, account identifiers |
| Optional | Crash logs (opt-in only) |

## 5. Content rating **[you]**

No user-generated content, no ads, no in-app purchases of virtual goods, no
data collection for advertising → expect **Everyone / PEGI 3**. The app does sell
a subscription, which the questionnaire asks about separately.

## 6. Build and upload — done, matches the other apps

Same layout as PixSweep and 리알림:

- Keystore `~/src/milelog-secrets/milelog-release.jks` (RSA 2048, 10,000 days,
  alias `upload`), password in `~/src/milelog-secrets/keystore.properties`.
- Copy of that file at `android/keystore.properties` (gitignored). `storeFile`
  points at the secrets dir, so the key never enters the repo.
- `android/app/build.gradle.kts` loads it and falls back to debug signing when
  the file is absent, so a clone still builds.
- **Back this up.** Without the keystore or its password you can never update
  the app again; Play cannot reset an upload key without a support request.

```bash
flutter build appbundle --release     # -> build/app/outputs/bundle/release/app-release.aab
```

Verify the signature before every upload:

```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
# Owner: CN=Sovit Kim, O=MileLog … SHA-256: 21:63:64:D6:…
```

Play Console state (2026-12-13):

- App `MileLog: Mileage Tracker`, id `4976176219384481053`, package
  `com.sovit.milelog`, free, default language en-US.
- Internal test release **1 (1.0.0)** published, 9.65 MB, minSdk 24 / targetSdk 36.
- Testers: existing list `이메일리스트테스트` (10 accounts), track active.

Still required before a closed/production track: app content declarations
(privacy policy URL, data safety, content rating, ads), store listing text and
graphics, then the closed test with 12 testers for 14 days.


## 7. Internal testing track

1. Play Console → Testing → Internal testing → Create track.
2. Upload the AAB, fill the listing from section 2, add the 512 icon and at least
   2 screenshots.
3. Add your own account as a tester (no 12-tester requirement for internal).
4. Install from the opt-in link, walk the script in section 3, and confirm:
   - permission flow on a clean install
   - a real drive is recorded with the screen off
   - the report exports and opens in a mail client
   - the free limit blocks the 41st drive and opens the paywall
5. Only then move to closed testing (that track *does* require 12 testers for 14
   days for new personal developer accounts).

## 8. Still missing before submission

- [ ] **Hosted privacy policy** — `docs/privacy-policy.html` is written but not
      published. `lib/core/app_links.dart` points at
      `https://sovit79.github.io/milelog/privacy-policy.html`; enable GitHub
      Pages on that repo (or give me the real URL). Placeholders
      `[FILL: legal entity]` and the postal address must be filled — Play
      requires both.
- [ ] **Terms page** at `docs/terms.html` (in-app link points at it).
- [ ] **Upload keystore** (section 6).
- [ ] **Billing** — subscription products + RevenueCat key, or ship the first
      version with exports unlocked and no paywall.
- [ ] Product decision: the app currently records 40 drives/month free and gates
      *exports*. If the first release has no billing, set `purchase()` to grant
      Pro or the paywall becomes a dead end.
- [ ] Real-car QA log (thresholds in `TrackingConfig` are still unverified).
