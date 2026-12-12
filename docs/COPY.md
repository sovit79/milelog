# Copy deck — onboarding, paywall, store listing

Everything below is the literal English shown in the app (source of truth is
`lib/features/onboarding/onboarding_copy.dart` and
`lib/features/paywall/paywall_copy.dart`). Tone rules used throughout: concrete
numbers over adjectives, never a claim we cannot show, and no "AI-powered" noise.

---

## 1. Onboarding — screen 1 / 4 (welcome)

**Kicker** — AUTOMATIC MILEAGE LOG
**Headline** — Every business mile / is money back.

**Sub** — MileLog records your drives in the background, sorts business from
personal in one swipe, and hands your accountant an IRS-ready report.

**Live-drive card (illustration of the ongoing notification)**
- Recording drive
- 16.7 mi · 22 min · 1:04 PM
- $12.40

**Bullets**
- No start or stop buttons — it just knows
- One swipe: business or personal
- Export PDF + CSV for your tax return

**CTA** — See what I would save

---

## 2. Onboarding — screen 2 / 4 (profile)

**Kicker** — ABOUT YOUR DRIVING
**Headline** — What do you drive for?
**Sub** — This only sets your starting estimate. You can change it any time.

**Options** (label / sub / default weekly miles)
- Rideshare — Uber, Lyft, private rides — 500
- Delivery — DoorDash, Instacart, Amazon Flex — 450
- Real estate — Showings, listings, closings — 350
- Outside sales — Client visits, site work — 400
- Trades & service — Plumbing, HVAC, cleaning, repairs — 500
- Something else — Freelance, side gig, mixed use — 250

**Question** — About how many business miles in a typical week?
**Chips** — 150 mi · 250 mi · 350 mi · 450 mi · 600 mi · 800 mi
**CTA** — Continue

---

## 3. Onboarding — screen 3 / 4 (estimate)

**Kicker** — YOUR 2026 ESTIMATE
**Headline** — This is what you are leaving on the road.

**Hero** — ESTIMATED 2026 DEDUCTION · **$17,823** · 24,000 business miles a year

**Rows**
| Label | Value | Hint |
|---|---|---|
| Weekly business miles | 500 mi | — |
| Business miles a year | 24,000 mi | 500 a week × 48 weeks |
| Blended 2026 IRS rate | 74.26¢/mi | — |
| Estimated tax saved | $3,921 | at a 22% bracket |
| MileLog 1 year | $29.99 | vs $140/yr elsewhere |

**Disclaimer** — An estimate, not tax advice. Your real deduction depends on the
miles you actually drive for work and on your filing situation.

**CTA** — Start tracking my miles

*Why these numbers:* 24,000 mi × 74.26¢ = $17,822.4 → $17,823. The blended rate
is the day-weighted average of the 2026 halves (72.5¢ Jan–Jun, 76¢ Jul–Dec), so
the estimate matches what a whole-year log will actually produce at year end.

---

## 4. Onboarding — screen 4 / 4 (permissions)

**Kicker** — ONE LAST THING
**Headline** — Three settings stand between you and never missing a drive.

**Sub** — Background tracking only works if the phone is allowed to keep the app
alive. Both settings live in the system settings app.

**Card 1 — Location: always**
Choose "Allow all the time". If you pick "While using the app", drives that start
while the app is closed are never recorded. → *Open system settings*

**Card 2 — Battery: unrestricted**
Samsung, Xiaomi, Oppo and Huawei kill background apps after a few hours. Set the
app to "Unrestricted" / "Don't optimize" so it survives. → *Open system settings*

**Card 3 — Notifications: on**
Shows live miles in the status bar while a drive is recording. It is the only way
to know tracking is alive.

**CTA** — I am ready to drive · **Secondary** — Do this later

**Settings hint (snackbar)** — Open system settings, then set Location to "Allow
all the time" for MileLog. This screen cannot be changed from inside the app.

---

## 5. Paywall

**Kicker** — MILELOG PRO
**Headline** — Stop paying $140 a year / to log your miles.
**Sub** — MileLog records every drive in the background, sorts business from
personal in one swipe, and gives your accountant an IRS-ready report.

**Comparison card**
- MileIQ yearly — $140
- MileLog yearly — $29.99
- You keep — $110 a year
- *Competitor price as of Jan 2026. MileLog: $29.99 a year.*

**Features**
1. **Never misses a drive** — Vehicle activity, car Bluetooth and speed are all
   watched, so a drive still gets recorded when one signal dies.
2. **Classify in one second** — Swipe right for business, left for personal. Saved
   places and usual hours can classify themselves.
3. **CPA-ready reports** — Date, route, miles and the exact IRS rate for each day —
   PDF and CSV, emailed straight from your phone.
4. **No ads, no insurance upsells** — You pay for the app. Nobody pays us to sell
   you anything else.

**Plans**
- Yearly — $29.99 / year — about $2.50 a month — BEST VALUE · SAVE 50%
- Monthly — $4.99 / month — cancel any time

**CTA** — Start 7-day free trial
**Under CTA** — 40 drives a month are free, forever. Pro removes the limit and
unlocks exports.

**Fine print** — Payment is charged to your store account at confirmation. The
subscription renews automatically unless cancelled at least 24 hours before the
period ends. Manage or cancel in your store account settings.

**FAQ (in-app, week 4)**
- *What counts as a business drive?* Anything driven for work: client visits,
  deliveries, showings, job sites, driving between two work locations. Commuting
  to a regular office usually does not count.
- *What happens if I cancel?* You keep every trip already recorded and can export
  them for 30 days after cancelling. Nothing is held hostage.
- *Do you sell my location data?* No. Routes stay on your phone and are only
  uploaded if you turn on backup. We never sell or share location data with
  advertisers.
- *Can I delete my account and data?* Yes, from Settings in two taps. Everything is
  deleted within 30 days.

---

## 6. Store listing (draft, week 6)

**Title (30)** — MileLog: Mileage Tracker
**Subtitle (30)** — Auto drive log & tax report
**Short description (80)** — Automatic mileage tracker. Swipe to classify, export
an IRS-ready PDF. No ads. $29.99/yr.

**Long description opener**

> Your miles are worth 76¢ each this year. MileLog records every drive while the
> app is closed, sorts business from personal with one swipe, and exports the
> report your accountant actually wants — for $29.99 a year, with no ads and no
> insurance sales calls.

**Screenshot 1 caption** — Stop paying $140/yr. $29.99/yr, zero ads.
**Screenshot 2 caption** — Records drives even when the app is closed.
**Screenshot 3 caption** — Swipe right for business. Left for personal.
**Screenshot 4 caption** — Your 2026 deduction, live.
**Screenshot 5 caption** — One-tap PDF for your CPA.

**Keyword field (100)** — mileage tracker, mileage log, irs deduction, business
miles, drive log, doordash, uber, tax write off, self employed

---

## 7. Claims to verify before shipping

- [ ] $140 competitor price (re-check the store page on launch day)
- [ ] 2026 IRS rates 72.5¢ / 76¢ against the published notice
- [ ] "76¢" phrasing in store copy vs the H1/H2 split
- [ ] Any "never misses" claim backed by the QA log from week 2
