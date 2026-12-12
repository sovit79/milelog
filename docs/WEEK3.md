# Week 3 — IRS report (PDF + CSV)

## What a preparer gets

`ReportScreen` (home → **Report**) builds the year from the same rows the app
shows, then exports:

- **PDF** — letter size, one row per business trip with date, start, end,
  purpose, miles, the rate actually applied and the dollars. Summary strip at the
  top (business miles / deduction / personal miles), the rate windows in force,
  a bold TOTAL row aligned to the numeric columns, page numbers, and the "not tax
  advice" line on every page. 500 trips paginate cleanly.
- **CSV** — RFC 4180 quoted, ISO dates, totals row, opens in Excel/Sheets/Numbers.

Both go through the OS share sheet (`share_plus`), so "email it to my
accountant" is one tap.

## Files

| Piece | Path |
|---|---|
| Report model + builder (pure) | `lib/domain/reports/report_models.dart` |
| CSV writer (pure) | `lib/domain/reports/csv_report.dart` |
| Rate-window footnotes | `lib/domain/reports/rate_notes.dart` |
| PDF builder | `lib/features/reports/report_pdf.dart` |
| Year provider + exporter | `lib/features/reports/report_controller.dart` |
| Screen | `lib/features/reports/report_screen.dart` |
| Share sheet | `lib/platform/report_sharer.dart` |
| Sample PDF generator | `tool/sample_pdf.dart` + `tool/render_pdf.py` |

## Decisions

- **Business trips only.** Personal and unclassified drives are counted in the
  summary and named in a warning, never listed as deductions. An unclassified
  count on the screen says how many are being left out.
- **Rate is read from the row, not recomputed.** The row's `ratePerMile` is what
  the trip was priced at; a mid-year rate change therefore shows as
  `$0.725` on H1 rows and `$0.760` on H2 rows, which is what the IRS wants to
  see. The TOTAL row's rate is the effective average.
- **Money is summed in cents** so 46 or 500 rows never drift.
- **The PDF says when it is unsure.** If a business trip fell outside every
  published rate window, the document prints a warning instead of quietly
  borrowing a rate.
- **Latin-1 sanitising.** Built-in PDF fonts cannot render `“ ” — ·’` or CJK; those
  are transliterated so a pasted address cannot produce a black box in a tax
  document.

## Verified

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 99 tests pass (20 new in `test/reports_test.dart`) |
| Totals | 12.5 mi + 8 mi + 30 mi at the right rates = $37.66, personal excluded |
| Year filter | 2025 trips never leak into the 2026 report |
| CSV escaping | commas, quotes and newlines round-trip; column count verified per line |
| PDF bytes | starts with `%PDF-`, 500-row report renders, empty year renders, accents/CJK do not break fonts |
| Visual | `build/sample-render-page1..3.png` rendered with pypdfium2 and read back: header repeats, rate switch visible on Jul 7, TOTAL row aligned, footer/disclaimer correct |
| Screen | golden `test/golden/goldens/07_report.png` reviewed |

## Toolchain notes (cost me time, written down so it does not again)

- `pdf 3.12` requires `archive < 4.1`, `image 4.11` requires `archive >= 4.0.9`, and
  `image 4.11` calls `ZLibDecoder.decodeLazy` / `InputMemoryStream`, which are gone.
  Pinned `image: 4.10.2` via `dependency_overrides`. Drop the pin when `pdf`
  allows `archive 4.1+`.
- Wrapping `TableHelper.fromTextArray` in a `pw.Column(crossAxisAlignment:
  stretch)` inside `MultiPage` makes the layout hang forever (no error, no
  output). Put the table and the totals strip as siblings in the build list.

## Not verified

- The share sheet on a real device (Android chooser / iOS activity view).
- Whether an accountant's Excel opens the CSV without a "text import" dialog —
  depends on their locale/bom. If it comes up, add a UTF-8 BOM.
- Address columns are still null in real data: every row currently prints
  `(no address)` until reverse geocoding lands.
