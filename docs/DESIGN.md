# Brand and store art

## The mark

A route from a start dot to an arrowhead, drawn in code
(`lib/core/brand.dart`, `MileLogMark`), so the app bar, the launcher icon and the
video all show the same shape at any size.

Rejected first attempt: a road in perspective (two edges converging to the
horizon). At icon size it read as the letter **A**, and its lane dashes vanished
when scaled to 48 px. One thick stroke with a start dot and a clear arrowhead
survives the small sizes, which is what a launcher icon has to do.

Palette (from `lib/core/theme.dart`):

| Token | Value | Use |
|---|---|---|
| ink | `#070B0F` | background |
| surface | `#111A21` | cards |
| surfaceHigh | `#1A242D` | the deduction card |
| accent | `#19C37D` | money, active state, the mark |
| accentDim | `#0E3D2C` | accent fills |
| warn | `#FFB02E` | needs classification, armed |
| textPrimary | `#F2F6F8` | numbers and headings |
| textSecondary | `#9BB0BF` | labels |

## Generated assets

```bash
flutter test test/video_frames_test.dart --update-goldens   # raw app screens
uv run --with pillow python tool/make_store_assets.py       # icon + banner
flutter test test/store/screenshots_test.dart --update-goldens  # store tiles
```

| Output | Source | Notes |
|---|---|---|
| `store/app-icon-512.png` | `tool/make_store_assets.py` | Play icon, drawn from the same geometry as `MileLogMark` |
| `android/…/mipmap-*/ic_launcher.png` | same | 48–192 px launcher icons |
| `android/…/drawable/ic_launcher_foreground.png` + `mipmap-anydpi-v26/*.xml` | same | adaptive icon, ink background |
| `store/feature-graphic-1024x500.png` | same | banner: copy left, real home screen right |
| `store/screenshots/0*.png` | `test/store/screenshots_test.dart` | 1080×1920 store tiles with a caption band |
| `store/video-frames/*.png` | `test/video_frames_test.dart` | the same screens without the caption band, used by the video |

Store art never shows a price on the banner — prices differ by region and change.
The paywall is the only place a number appears, next to the comparison bars.

## Design decisions worth knowing

- **The deduction number is the product.** 56 px, weight 900, tabular figures so
  totals do not jitter as they tick up, and a faint dashed route behind it for
  depth instead of a bitmap.
- **The route watermark stays out of the way.** The first version ran under the
  number and ended in a dot next to the rate badge; it read as live data or a
  notification dot, so it now sits in the top-right corner only.
- **The paywall pins its CTA.** The price bars and the subscribe button have to
  be visible together or the comparison is wasted; the button lives in a fixed
  bottom bar, the argument scrolls above it.
- **Status wording matches the notification exactly.** `Watching for drives`,
  `Armed · waiting for speed`, `Recording · N.N mi` — one vocabulary in the HUD,
  the card and the notification, so the three never contradict each other.
