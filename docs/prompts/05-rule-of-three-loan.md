# Prompt 05 – Redesign: Rule of three & Loan instalment (EMI)

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/04-price-change-split.review.md`

Work on `revamp/v2`, with commits prefixed `[05]`. Check your own work by hand on `Pixel_10_Pro` (phone only). The reviewer's device review comes after 06.

## Goal

Rebuild **Rule of three** (`rule-of-three`) and **Loan instalment (EMI)** (`loan-emi`) from scratch on the design system, the same way Price change and Split were rebuilt in prompt 04. Use those two tools as the reference pattern: `lib/features/stock_change/presentation/` and `lib/features/split/presentation/`. Delete the old screen code. Also make the small quick-chip fix described in section C.

## Shared requirements (same as prompt 04)

1. **A form-state object per tool** (a `ChangeNotifier`) with `toJson()` / `fromJson()`. Test the round-trip and the fallback to defaults on corrupt or partial JSON. The screen is a thin view over it, and the state survives rotation and breakpoints.
2. **Layout:** use `CalculatorLayout`, with `maxBodyWidth` 1040. In one column the results come below the inputs, and **the hero result is visible without scrolling on 412×915 dp with the keyboard closed**.
3. **Results appear live** as the user types, with no Calculate button. When inputs are incomplete, show an `EmptyState` with a specific hint.
4. **Field validation:** errors go on the field (`errorText`), worded for people.
5. **Reset:** the trailing action of the inputs `SectionCard`, enabled only when something differs from the defaults.
6. **Accessibility:** labelled fields; a natural semantics label on the hero; no overflow at `TextScaler.linear(2.0)` on 360×800.
7. **Keyboard:** `next` moves through the fields, and the last one uses `done`.
8. **No hard-coded user-facing strings, hex colours or raw font sizes.**

## A. Rule of three

**Concept:** A : B = C : D. The user fills in any three values, and the empty one is solved.

### Inputs
- A small help line: "Fill in any three values. The empty one is calculated."
- An **equation card** with 4 `AppNumberField`s laid out as the equation:
  - Wide layouts: `A : B = C : D` on one line.
  - Compact: two lines, `A : B` then `C : D`, with a clear `=` between them.

  The `:` and `=` symbols are visual only, hidden from screen readers. The fields are labelled "A", "B", "C", "D".
- No currency affix. Up to 6 decimals, no negatives, 0 allowed (domain rules).
- **The solved slot:** while exactly one field is empty and the result is valid, that field gets a highlighted "solved" style (primaryContainer fill), the label changes to "D (solved)", and its **hint text shows the value**. It stays editable: typing into it makes that value an input, which leaves four values filled.

### Results
- `ResultHero`:
  - label: "D =" (whichever letter was solved);
  - value: a plain number with up to 6 decimals and no trailing zeros, using the number-format setting;
  - copy button;
  - sub-line: the full proportion, e.g. "2 : 4 = 5 : 10".
- **"How it's solved":** one line, e.g. `D = B × C ÷ A = 4 × 5 ÷ 2`, using formatted numbers.
- `StatRow`:
  - "Ratio A : B", simplified when both values are integers (2 : 4 → 1 : 2), otherwise shown as `1 : 2.5`;
  - "Scale factor" (C ÷ A, or B ÷ A when C is missing; pick the meaningful one and note the rule in the report).

### Messages
- All four filled: an `InlineMessage` "All four values are filled. Clear one to solve for it."
- Fewer than three: `EmptyState`.
- Division by zero: an `InlineMessage` "Can't solve: this would divide by zero", naming the value that is zero.

### Domain
Add `simplifyRatio(a, b)` for integers (via the GCD; return `null` for non-integers), with tests.

## B. Loan instalment (EMI)

Change the tool icon to a currency-neutral one (no `$`), for example `Icons.account_balance_outlined` or `Icons.real_estate_agent_outlined`.

### Inputs
- **Loan amount:** currency affix, > 0.
- **Interest rate:** suffix "% per year"; 0 allowed; max 100; up to 3 decimals.
- **Tenure** plus a unit `ChoiceSegment` (**Years** / **Months**):
  - Years allow 1 decimal (2.5 years = 30 months; round to whole months). Months are whole numbers.
  - Max 50 years / 600 months.
  - Helper text shows the conversion: "= 30 months" or "= 2.5 years".
  - Switching the unit converts the value; it doesn't clear it.
- **Optional start month**, under a collapsed "More options" section: month + year (default: the current month). When set, schedule rows show real dates ("Jan 2027", or the calendar year in the yearly view). Use a simple month/year picker; no new package unless one is clearly needed, and justify it in the report.

### Results
- `ResultHero`: "Monthly instalment", the currency amount, and the sub-line "for 240 months".
- `DonutChart` of principal vs. total interest, with the total payable in the centre. Legend: Principal and Interest, each with % and amount.
- `StatRow`: "Total interest", "Total payable", and "Interest vs loan" (e.g. "108% of the loan amount").
- **The last instalment differs** (the domain adjusts it): show a small note, "Last instalment: $8,677.97", only when it differs from the regular EMI by at least one unit of the shown decimals.

### Repayment schedule (full width, under the inputs/results)
- A section header "Repayment schedule" plus a `ChoiceSegment` **Yearly** (default) / **Monthly**.
- **Yearly** rows: the year (or calendar year when a start month is set), principal paid, interest paid and closing balance, plus a thin stacked bar showing that year's principal vs. interest split (chart palette, with a legend in the header).
  - Tapping a year expands it to its months.
  - A partial first or last calendar year is labelled correctly.
- **Monthly** rows: month number (or date), principal, interest and balance.
- **Must be lazy:** a 600-month schedule scrolls smoothly, and rows are built only when visible. Use slivers for the tool page if `CalculatorLayout` needs to work with a `CustomScrollView`, or render the schedule in a way that doesn't build every row. If `CalculatorLayout` needs changing, change it, and keep the Price change / Split tests passing.
- Numbers right-aligned and tabular. On phones, the columns fit 360 dp at 1.0× text and wrap gracefully at 2.0× (for example, two lines per row).
- Domain: reuse `scheduleByYear`. Add calendar-year grouping for a start month, with tests: a start in October gives a first "year" of 3 months.

## C. Small fix carried over from review 04

The Price change quick chips wrap onto two lines on a 412 dp phone, with a big gap between the arrow and the label. Tighten the chip style (in the theme or locally) so the 5 chips fit on one line at 1.0× text on 412 dp. They may wrap at larger text sizes.

## D. Tests

- Form-state round-trip and corrupt-input fallback for both tools.
- Domain: `simplifyRatio`, and calendar-year grouping.
- **Rule of three widgets:**
  - 2, 4, 5 → D = 10, with the solved-slot style and label;
  - solving each of the 4 positions;
  - all four filled shows the message;
  - 0 in a divisor position shows the divide-by-zero message;
  - the ratio simplifies (2 : 4 → 1 : 2).
- **Loan widgets:**
  - 1,000,000 at 8.5% for 20 years → 8,678.23, total interest 1,082,775.76;
  - 0% → principal ÷ months;
  - switching years ↔ months converts 2.5 years to 30 months;
  - the yearly schedule shows 20 rows and expands one year to 12 months;
  - a 600-month monthly view builds far fewer than 600 rows;
  - start month October 2026 → the first yearly row is "2026", covering 3 months.
- No overflow at 2.0× on 360×800 for both tools, and the two-column layout at 1280×800.
- Price change chips: one line at 412 dp and 1.0× text.

## Acceptance criteria

- [ ] `flutter analyze` clean, `flutter test` passes (report the count), `flutter build apk --debug` OK.
- [ ] Old `proportion_screen.dart` / `emi_screen.dart` code replaced. No `DataTable` left in `lib/`.
- [ ] **Pixel_10_Pro** by hand:
  - both tools in light and dark;
  - a 30-year loan in the monthly view, scrolled fast to the end (smooth, no jank);
  - expanding a year;
  - setting a start month;
  - rotating to landscape with values typed.
- [ ] Report at `docs/prompts/reports/05-rule-of-three-loan.report.md`, committed, with 4 phone screenshots in `docs/prompts/reports/05/`:
  - Rule of three solved, light;
  - Loan results, dark;
  - Loan yearly schedule with one year expanded, light;
  - Price change chips on one line.
- [ ] Don't edit `docs/prompts/README.md`.
