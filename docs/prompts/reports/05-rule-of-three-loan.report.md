# Report 05 – Redesign: Rule of three & Loan instalment (EMI)

## Summary
Rule of three and Loan instalment (EMI) are rebuilt from scratch on the design system, following the Price change / Split pattern: a `ChangeNotifier` form per tool with `toJson`/`fromJson`, live results, `CalculatorLayout` (maxBodyWidth 1040), field-level errors and a Reset action. The loan schedule is lazy (slivers). `CalculatorLayout` gained a `belowSlivers` slot. The Price change quick chips now fit one line at 412 dp.

## Checklist
- ✅ Form-state object per tool, JSON round-trip + corrupt-input fallback tests (`RuleOfThreeForm`, `LoanForm`).
- ✅ `CalculatorLayout`, `maxBodyWidth` 1040 for both; hero visible without scrolling on 412×915 (tested, and seen on Pixel_10_Pro).
- ✅ Live results, specific `EmptyState` hints; errors on fields; Reset enabled only when changed; keyboard next/done; accessibility labels; no overflow at 2.0× on 360×800 (tests, both tools, yearly and monthly).
- ✅ No hard-coded user-facing strings or hex colours (all via ARB / theme / `AppColors`). Only `:` and `=` equation symbols are literals (visual only, hidden from screen readers).
- ✅ **A. Rule of three:** help line; equation card (one line when ≥ 520 dp of card width at 1.0× text, else two lines with `=` between); solved slot (primaryContainer fill, "D (solved)", value as hint, still editable); hero "D =", up to 6 decimals, sub-line "2 : 4 = 5 : 10"; "How it's solved" line; Ratio A : B (simplified for integers) and Scale factor; all-filled, fewer-than-three (plural hint) and divide-by-zero messages (names the zero term); `simplifyRatio` + `divisorOf` with tests.
- ✅ **B. Loan:** icon changed to `Icons.account_balance_outlined`; loan amount / rate (% per year, ≤100, 3 decimals) / tenure with Years–Months segment (1 decimal / whole; max 50 y / 600 m; helper "= 30 months" / "= 2.5 years"; switching converts); optional start month under "More options" (month + year dropdowns, no new package); hero + "for 240 months"; donut with total payable in the centre and legend with % and amounts; stats (Total interest, Total payable, Interest vs loan); last-instalment note (only when it differs by ≥ one displayed unit).
- ✅ **Schedule:** header + Yearly/Monthly; yearly rows with stacked principal/interest bar and legend, tap to expand months, partial first/last year labelled ("3 months"); monthly rows; lazy `SliverList`; right-aligned tabular figures; two-line rows from 1.3× text; `scheduleByCalendarYear` added (Oct start → first group of 3 months). `DataTable` is gone.
- ✅ **C. Chips:** all five on one line at 412 dp (test loads the real Inter font, since the test fallback font is much wider); arrow moved into the label, tighter padding.
- ✅ **D. Tests:** see Verification. Rule-of-three widget tests (2/4/5 → D = 10 with solved style; each of the 4 positions; all-filled; divide by zero; 2 : 4 → 1 : 2); Loan widget tests (8,678.23 / 1,082,775.76; 0%; 2.5 y ↔ 30 m; 20 yearly rows, one year expands to 12 months; 600-month monthly builds < 40 rows and the last row is reachable; Oct 2026 → "2026", "3 months"); 2.0× no-overflow; 1280×800 two-column for both.
- ✅ Old `proportion_screen.dart` / `emi_screen.dart` removed. No `DataTable` in `lib/`.
- ⚠️ Manual run on Pixel_10_Pro: see Verification for exactly what was and was not checked.
- ✅ 4 screenshots in `docs/prompts/reports/05/`. `README.md` untouched.

## Commits
```
[05] Rebuild Rule of three and Loan instalment on the design system; lazy schedule; tighter quick chips
[05] Add report and screenshots
```

## Verification
- flutter analyze: No issues found
- flutter test: 452 passed, 0 failed (was 396)
- flutter build apk --debug: ok
- Manual run, Pixel_10_Pro (phone only; tablet emulator not started):
  - Rule of three, light: 2 / 4 / 5 → D (solved) = 10, hero, formula, ratio 1 : 2, scale 2.500×.
  - Loan 1,000,000 @ 8.5% for 20 y → $8,678.23; light and dark; donut, legend, stats; yearly schedule; year expanded; 30-year loan with start month December 2026 shows calendar years 2026 … 2056 with the partial last year ("11 months").
  - Rotated to landscape with values typed: values and results kept.
  - Price change chips on one line.
  - **Not verified by hand:** the "scroll the 30-year *monthly* view fast to the end" jank check. I scrolled the yearly view quickly (smooth) and covered the monthly view with the widget test (only a screenful of rows is built, end reachable), but did not look at the monthly view on the device. Please check it in the device review.
  - Dark mode was checked for the Loan results only; Rule of three dark was not looked at.

## Decisions & deviations
- **Schedule in two columns:** in the two-column layout the schedule sits under the results in the right column (still lazy), not full width under both columns, because the two columns scroll independently. In one column it is full width under the results, as specified.
- **`CalculatorLayout`** now builds a `CustomScrollView` (it was a `SingleChildScrollView` in the one-column case); the new `belowSlivers` list is rendered after the results. Tests that dragged `SingleChildScrollView` were updated; Price change / Split behaviour is unchanged.
- **Scale factor** = C ÷ A (how many times the second pair is larger than the first, computed with the solved value, so it is defined whichever slot was solved); falls back to D ÷ B if A is 0, and "–" if neither works. The prompt's "B ÷ A when C is missing" was not needed because the solved value fills the gap. **Ratio A : B** uses the solved values too; it is simplified only when both are whole numbers, otherwise `1 : x`; "–" when A is 0.
- **Months → years rounds to one decimal**, so toggling can drift by one month (3 months → 0.3 years → 4 months). Years → months is exact for multiples of 0.5 y. This follows from "1 decimal for years"; tested to stay within 1 month.
- **Start month** means the month of the *first instalment* (stated in the UI). Year dropdown spans now −1 … now +10, plus the chosen year if outside that range.
- `AppNumberField` got a `highlighted` flag (tinted fill, label kept raised so the hint shows) for the solved slot.
- `LoanScreen` takes an optional `form` (for tests only).
- The last-instalment note cannot show with the current domain maths (the final payment equals the regular EMI up to float noise), so it is untested; the code path follows the spec.
- Test-only: the chip test loads the real Inter font (`FontLoader`) because the default test font is far wider than Inter.
- The loan-amount, rate and tenure help strings reuse `ruleTooLarge` as the "too large" message for non-finite results.

## Known issues / follow-ups
- Expanded month rows inside a year lose the side border of the card frame slightly (cosmetic).
- The partial-year note ("11 months") wraps onto two lines in the narrow label column at 1.0× on a phone; fine but could be a tooltip/second column later.
- Rename `ruleTooLarge` to a shared "too large" string when the next tool needs it.
- Stat tiles in the loan results show two per row on a phone (the three amounts do not fit one row); intentional.
