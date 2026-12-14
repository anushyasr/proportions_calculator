# Prompt 09 – New tools, set 2: CAGR, Compound interest, Recurring investment (SIP), Percentage

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/08-persistence-history.review.md`

Work on `revamp/v2`, with commits prefixed `[09]`.

**No device run and no screenshots in this prompt** (the owner's call; the reviewer's device review comes after 10). In their place, the widget tests in section G must cover the layouts.

## Goal

Add four tools, which brings the app to 11:

| Id | Title | Category | Search keywords (examples) |
|----|-------|----------|----------------------------|
| `cagr` | CAGR | investing | growth rate, annual return, annualised, compound annual |
| `compound-interest` | Compound interest | investing | savings, deposit, FD, future value, interest |
| `recurring-investment` | Recurring investment (SIP) | investing | SIP, monthly investment, step-up, mutual fund, savings plan |
| `percentage` | Percentage | everyday | percent, discount, tax, VAT, GST, tip, markup |

Register them in `tool_registry.dart` in this order: the investing tools after the trading tools, and Percentage last. Each tool:
- is built on `CalculatorLayout`, with its own form (`toJson`/`fromJson`/`isDefault`/`reset`) and summary;
- follows every 04–08 convention:
  - the hero shows Copy, Save and Share;
  - Reset;
  - keyboard "next" order;
  - the "See result" pill if the hero can fall below the fold;
  - 4-decimal inputs;
  - no hard-coded strings or colours.

All money uses the currency and number format from Settings. Use neutral global wording (decisions.md): "Recurring investment (SIP)", never just "SIP".

## A. Shared pieces

1. **One "too large" string.** Rename `ruleTooLarge` to `errorTooLarge` and use it everywhere `ruleTooLarge` is used today (Loan, Average price, P&L, Position size, Rule of three). `priceChangeEmptyHuge` has the same text, so merge it into `errorTooLarge` too. The new tools use it as well.
2. **One validity check per tool (review 08, note 4).** Each new tool has a single pure function, e.g. `evaluateCagr(form) → sealed outcome`, that both the screen and `summarise…` call. The summary must not repeat any checks.
3. **A limit.** Any result above `1e15`, or one that isn't finite, shows `errorTooLarge` instead of a number.
4. **A yearly chart.** Move the Loan's "balance over time" bars into a core widget (e.g. `lib/core/widgets/year_bars.dart`):
   - one bar per year, grouped above 30 bars exactly as Loan groups them today;
   - an optional second, stacked segment, colour-coded with a legend.

   Loan keeps its look (one segment). Compound interest and Recurring investment use two segments: **invested** at the base, **growth** stacked on top.
   - Use the existing chart palette tokens (light and dark).
   - The chart needs a text alternative: a semantics label with the first and last year's values.
5. **Tenure input.** Reuse the Loan's years/months tenure field (`TenureUnit`) for CAGR, Compound interest and Recurring investment, extracting it into a shared widget if it isn't one already. Limits: 1 month to 100 years.

## B. CAGR (`cagr`)

**Inputs:** start value, end value, period (years or months).

**Rules:**
- start must be > 0;
- end must be ≥ 0 (an end of 0 gives −100%);
- the period must be > 0.

**Results:**
- **Hero:** CAGR, as a % with a sign and an up or down arrow (as in Price change); sub-line "per year over N years".
- **Stats:**
  - total growth % ((end − start) ÷ start);
  - absolute change (with a sign);
  - multiple (end ÷ start, e.g. "2.50×").

**Formula:** CAGR = (end ÷ start)^(1 ÷ years) − 1, where years = months ÷ 12 for the months unit.

**Worked examples:**
| Start | End | Period | CAGR | Total growth | Change | Multiple |
|-------|-----|--------|------|--------------|--------|----------|
| 10,000 | 25,000 | 5 years | +20.11% | +150.00% | +15,000.00 | 2.50× |
| 10,000 | 8,000 | 3 years | −7.17% | −20.00% | −2,000.00 | 0.80× |
| 10,000 | 12,000 | 18 months | +12.92% | +20.00% | +2,000.00 | 1.20× |

## C. Compound interest (`compound-interest`)

**Inputs:**
- amount invested (one-off);
- annual interest rate % (0–100);
- period;
- **compounding**: Yearly, Half-yearly, Quarterly, Monthly (the default), Daily (365 a year). Five options don't fit a pill segment on a phone, so use a dropdown-style field that matches `AppNumberField`.

**Results:**
- **Hero:** future value; sub-line "after N years at R% compounded monthly". As `trailing`, a compact donut of invested vs interest (as in Loan).
- **Stats:**
  - total interest;
  - effective annual rate ((1 + r/n)^n − 1).
- **Chart:** "Growth over time", from A4.

**Formula:** FV = P × (1 + r/n)^(n × t), where t is in years (months ÷ 12).

**Worked examples** (P = 10,000, 8%):
| Period | Compounding | Future value | Interest | Effective rate |
|--------|-------------|--------------|----------|----------------|
| 10 years | Monthly | 22,196.40 | 12,196.40 | 8.30% |
| 10 years | Yearly | 21,589.25 | 11,589.25 | 8.00% |
| 10 years | Daily | 22,253.46 | 12,253.46 | 8.33% |
| 30 months | Quarterly | 12,189.94 | 2,189.94 | 8.24% |

A rate of 0 gives FV = P with 0 interest. That is a valid result, not an error.

## D. Recurring investment (SIP) (`recurring-investment`)

**Inputs:**
- monthly amount;
- expected annual return % (0–100);
- period.

**Under `MoreOptions`:**
- **annual step-up %** (0–100; default 0): the monthly amount grows by this % every 12 months;
- **one-off amount at the start** (default 0);
- **timing**: "Start of each month" (the default; this is the usual SIP convention) or "End of each month". Use a ChoiceSegment.

**Maths:** returns compound monthly at i = annual ÷ 12 (say so in a one-line info text under the result). Simulate month by month:

```
balance = lumpSum; amount = monthly
for month k in 0 ..< totalMonths:
  if k > 0 and k % 12 == 0: amount *= (1 + stepUp)
  start of month: balance = (balance + amount) × (1 + i)
  end of month:   balance = balance × (1 + i) + amount
invested = lumpSum + every amount paid
```

Don't round the stepped-up amount between years. Round only when displaying.

**Results:**
- **Hero:** future value; as `trailing`, a compact donut of invested vs gains.
- **Stats:**
  - total invested;
  - estimated gains;
  - with step-up > 0: the final monthly amount.
- **Chart:** "Growth over time", from A4.

**Worked examples** (5,000 a month, 12%, 10 years):
| Options | Future value | Invested | Gains | Final monthly |
|---------|--------------|----------|-------|---------------|
| — (start of month) | 1,161,695.38 | 600,000.00 | 561,695.38 | — |
| End of month | 1,150,193.45 | 600,000.00 | 550,193.45 | — |
| Step-up 10% | 1,687,163.13 | 956,245.48 | 730,917.65 | 11,789.74 |
| One-off 100,000 | 1,491,734.07 | 700,000.00 | 791,734.07 | — |
| Step-up 10%, return 0% | 956,245.48 | 956,245.48 | 0.00 | 11,789.74 |

## E. Percentage (`percentage`)

**Three modes** (a ChoiceSegment; keep the labels short enough for 360 dp):

1. **X% of Y**. Example: 15% of 200 = **30**.
2. **X as a % of Y**. Example: 30 of 200 = **15%**. Y = 0 → an inline message, no result.
3. **Add or subtract X%** (a +/− toggle).
   - Example: 200 + 18% = **236**, with "Amount added: 36". 200 − 25% = **150**, with "Amount taken off: 50".
   - A second stat answers the reverse question, because many users have a price that already includes tax or a discount:
     - "If 200 already includes +18%: before was 169.49" (Y ÷ (1 + X%));
     - "If 200 is after −25%: before was 266.67" (Y ÷ (1 − X%)).
   - Hide the reverse stat when X ≥ 100 in subtract mode.

**Inputs and results:**
- Negative numbers are allowed in modes 1 and 2.
- Results are plain numbers, not money: use the decimals setting, with no currency symbol.
- A sentence under the hero repeats the calculation in words, e.g. "15% of 200 is 30".

Make the hero, the sentence and the share text agree in every mode.

## F. Carry-over from review 08

1. **Footnote (note 2).** Replace "Stored only on this device." with: "Stored on this device. Android may include it in your device backup." Leave Auto Backup on.
2. **Opening from History (note 3).** Before `openEntry` replaces a tool's inputs, record the current inputs as a recent if they give a result and history is on.
3. **Doc comment (note 5).** Fix the `ToolSessions.record` comment so it matches the microtask.

## G. Tests

1. **Domain:** every worked example above, to the cent or 0.01%. Also these edge cases:
   - CAGR: end 0; start 0 (an error); a period of 1 month;
   - Compound interest: rate 0; 100 years at 100% (`errorTooLarge`);
   - Recurring investment: 1 month only (start vs end timing); step-up across exactly 12 and 13 months;
   - Percentage: Y = 0 in mode 2; X = 100 in subtract mode.
2. **Summaries** (extend `summaries_test.dart`): a headline for a valid form and `null` for a fresh form, for all 11 tools. Also a full `shareText` test for Recurring investment with step-up, and one for Percentage mode 3.
3. **History round trip:** for each new tool, `createForm(form.toJson())` gives an equal `identity`, and a recorded entry reopens with the same result.
4. **Layout:** each new screen at 360×800 and at 1280×800 in light and dark, with no overflow. Also check:
   - the compounding dropdown and the ChoiceSegments at 360 dp;
   - the chart with 1 year and with 100 years (grouped bars).
5. **Loan after the chart move:** the Loan chart tests still pass, with the same bars.
6. **Strings:** `errorTooLarge` is used everywhere, and `ruleTooLarge` and `priceChangeEmptyHuge` no longer exist.
7. **History (F2):** opening a history entry over different valid inputs records them as a recent.

## Acceptance criteria

- The four tools are on home in the right categories, can be found by search, and open in list-detail on wide screens.
- Every worked example matches on screen, in the summary and in the share text.
- Each tool remembers its inputs and works with History, Save, Share and Copy summary like the existing tools.
- `flutter analyze` is clean, all tests pass, and `flutter build apk --debug` succeeds.
- The report lists any deviations, and the screens the reviewer should look at first in the device review after 10.
