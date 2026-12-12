# Prompt 07 – New tools, set 1 (trading): Average price, Profit & loss, Position size

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/06-visual-refresh.review.md`

Work on `revamp/v2`, with commits prefixed `[07]`. Check your own work by hand on `Pixel_10_Pro`. Only start `Pixel_Tablet` after shutting the phone down. The next reviewer device review is after prompt 10, so your manual check matters.

## Goal

The owner wants more stock tools. Add three **trading** tools, built the same way as the four existing ones (use Loan and Price change as the reference):
- **Average price**
- **Profit & loss**
- **Position size**

Also fix the six findings from review 06 (section D).

## Shared requirements (same as prompts 04–06)

1. **Domain** in `lib/features/<feature>/domain/`:
   - pure Dart, with no Flutter imports;
   - a sealed outcome (result | failure with an error enum), like `stock_change.dart`;
   - unit tests for every formula, edge case and error.
2. **A form-state object per tool** (`ChangeNotifier`) with `toJson()` / `fromJson()`, round-trip tested, falling back to defaults on corrupt or partial JSON. This is needed for prompt 08 (persistence).
3. **Screen:**
   - `CalculatorLayout` with `maxBodyWidth` 1040;
   - live results with no Calculate button; a specific `EmptyState` hint while inputs are incomplete;
   - errors on the field;
   - Reset is the trailing action of the inputs card, enabled only when something differs from the defaults;
   - `TextInputAction.next` through the fields, and `done` on the last one.
4. **Look:** the 06 components only:
   - `ResultHero` (berry card) for the main answer, `StatTile`s for the rest, `ChoiceSegment` for modes, `InlineMessage` for warnings;
   - gain/loss values pair colour with an arrow or sign, never colour alone.
5. **Numbers:**
   - money uses the currency affix and decimals from Settings;
   - percentages use 2 decimals;
   - quantities show up to 4 decimals, trimmed;
   - everything goes through `AppNumberFormat` / `NumberCodec`.
6. **Accessibility and size:**
   - labelled fields and a natural semantics label on the hero;
   - **the hero is visible without scrolling on 412×915 with the keyboard closed** (default inputs);
   - no overflow at 2.0× text on 360×800.
7. **Registration:**
   - add each tool to `toolRegistry` in category `trading`, after Price change, in this order: Average price, Profit & loss, Position size;
   - ids: `average-price`, `profit-loss`, `position-size`;
   - title, description and keywords go in ARB (keywords below);
   - pick distinct Material icons that read well in the 42 dp badge. Suggestions: `Icons.stacked_line_chart`, `Icons.account_balance_wallet_outlined`, `Icons.straighten`.
8. **Strings:**
   - no hard-coded user-facing strings or hex colours;
   - neutral, global wording: "shares / units" (not just "shares"), "fees", "tax on profit".

## A. Average price (`average-price`)

**Description:** "Average cost of several buys, or how much to buy to reach a target average". **Keywords:** "average down up cost basis dca buy more shares units".

A `ChoiceSegment` switches between two modes: **Average of buys** | **Reach a target average**.

### Mode 1: Average of buys

**Inputs:**
- A list of buys. Each row has **Quantity** and **Price** (the price has the currency affix).
  - Start with 2 rows; minimum 1, maximum 20.
  - "Add buy" sits below the list; each row has a remove button once there are 2 or more rows.
  - The rows are labelled "Buy 1", "Buy 2" and so on, for screen readers too.
- Under "More options": **Total fees**, an optional amount added to the cost.

**Results:**
- The hero shows the **Average price**, with the sub-line "{totalQty} units · cost {totalCost}".
- Stats: Total quantity, Total cost (fees included), and the price range (lowest–highest).
- Rows that are completely empty are ignored. A row with only one of its two values gets a field error.

**Example:** 100 @ 50 and 50 @ 40 gives an average of **46.67**, quantity 150 and cost 7,000.00.

### Mode 2: Reach a target average

**Inputs:**
- Quantity you hold;
- Your average price;
- Price of the new buy;
- Target average.

**Formula:**
- q = Q₀·(P₀ − T) / (T − P₁).
- It is valid only when T lies strictly between P₁ and P₀.
- Otherwise show a field error on Target average:
  - "To average down, the target must be between {P₁} and {P₀}", or the averaging-up equivalent;
  - when P₁ = P₀: "The new price equals your average, so it can't change".

**Results:**
- The hero shows "**Buy {q} units**" (exact, up to 4 decimals), with the sub-line "costs {q·P₁}".
- **"In whole units":** q rounded **up**, its cost, and the resulting average. Rounding up makes sure the target is reached.
- Stats: New total quantity, New total cost.

**Examples:**
- Q₀ 100, P₀ 50, P₁ 40, T 45 → **buy 100**, cost 4,000.00; the new average is exactly 45.
- With T 46 → buy 66.6667; in whole units **67**, giving an average of **45.99**.

## B. Profit & loss (`profit-loss`)

**Description:** "Net profit after fees and tax, return %, and break-even price". **Keywords:** "profit loss pnl p&l gain return brokerage commission fees break even breakeven trade".

**Inputs:**
- **Direction:** `ChoiceSegment`, **Long (buy → sell)** | **Short (sell → buy back)**.
- **Quantity**, **Buy price**, **Sell price**. The two prices are labelled in trade order:
  - Long: Buy price, then Sell price.
  - Short: Sell price (entry), then Buy-back price (exit).
- **Fees per side** (Buy fee, Sell fee):
  - each is a number with a small unit toggle, **%** of that side's trade value or a **fixed** amount;
  - the default is % with an empty value, which means 0.
- Under "More options": **Tax on profit (%)**, applied only when the net result before tax is positive.

**Formulas:**
- Buy fee = Q·B·f_b% + F_b, and the same for the sell side.
- Net = Q·S − Q·B − buy fee − sell fee − tax.
- Return % = net ÷ entry cost. The entry cost is:
  - Long: Q·B + buy fee;
  - Short: Q·S.
- **Break-even exit price** (net = 0, before tax):
  - Long: S = (Q·B + buy fee + F_s) / (Q·(1 − f_s));
  - Short: B = (Q·S·(1 − f_s) − F_s − F_b) / (Q·(1 + f_b)).
- If a break-even can't exist (fees of 100% or more, or a negative result), show "–" with a short message.

**Results:**
- The hero label is **"Net profit"** or **"Net loss"**, the value is signed, and a `ChangeBadge` shows the return %.
- Sub-line: "after {totalFees} fees" (plus "and {tax} tax" when there is tax).
- Stats: Gross P&L, Total fees, Tax (only when set), **Break-even {exit} price**, and Entry value / Exit value.

**Examples:**
- **Long:** Q 100, buy 50, sell 55, fees 0.1% each side → buy fee 5.00, sell fee 5.50, **net 489.50**, return **9.78%**, break-even sell **50.10**. With tax 20% → net **391.60**.
- **Short:** Q 100, sell 55, buy back 50, fees 0.1% each side → net **489.50**, return **8.90%**, break-even buy-back **54.89**.

## C. Position size (`position-size`)

**Description:** "How many units to buy for a set risk, with risk/reward". **Keywords:** "position size sizing risk reward stop loss r multiple money management lot".

**Inputs:**
- **Account size** (money).
- **Risk per trade:** a number with a unit toggle, **% of account** (default) or **amount**.
- **Entry price**, **Stop-loss price**.
- **Target price** (optional).
- Under "More options": **Allow fractional units**, a switch, off by default. Turn it on for crypto and forex.
- A help line: "Fees and slippage are not included."

**Direction:** inferred. Stop below entry means long; stop above entry means short. A stop equal to the entry gets a field error. Show the direction as a small label: "Long" or "Short".

**Formulas:**
- Risk amount R = account·% (or the fixed amount).
- Risk per unit r = |entry − stop|.
- **Units** = floor(R ÷ r): whole units, or floored to 4 decimals when fractional units are allowed. Never round up, because that would exceed the risk.
- Units = 0 → the message "Your risk is smaller than one unit's risk".

**Results:**
- The hero shows "**{units} units**", with the sub-line "position {units·entry} · risk {units·r}".
- Stats:
  - Position value;
  - **% of account**: with an `InlineMessage` warning when it is over 100%: "Needs more than your account: margin or leverage";
  - Actual risk.
- **With a target:**
  - Reward per unit = |target − entry|.
  - **Risk : reward "1 : {reward ÷ r}"**, to 2 decimals.
  - Potential profit = units·reward.
  - A target on the wrong side of the entry gets a field error.

**Example:** account 10,000, risk 1%, entry 50, stop 48, target 56 → **50 units**, position 2,500.00 (25% of the account), risk 100.00, **R:R 1 : 3.00**, potential profit 300.00.

## D. Fixes from review 06

1. **Home header:**
   - the large headline must show whenever the list is at the top;
   - check returning from a tool, and rotating, on the phone and the tablet in portrait;
   - add a widget test: open a tool, go back, and the headline is visible.
2. **Loan hero sub-line:**
   - it must not break mid-phrase at 412 dp;
   - put "for N months" and "total X" on separate lines on purpose, or shrink the hero donut to 72 dp when the card is narrower than 400 dp.
3. **"Interest vs loan"** must not wrap:
   - the value becomes "177%" and the label "Interest as % of loan";
   - stat tiles in one row get equal height (`IntrinsicHeight` or similar) everywhere.
4. **Expanded width:** remove the duplicate settings button from the tool app bar, and keep the one in the list pane.
5. **Keyboard "next"** must move focus through every field in every tool, including the new ones. Add a widget test per tool that sends `TextInputAction.next` and checks the focused field. The reviewer saw Loan's next key close the keyboard on the phone; check that by hand.
6. **"Jump to result"** in `CalculatorLayout`, for one-column layouts:
   - When the hero is below the fold, show a small pill at the bottom: "See result ↓", with the hero value when there is one.
   - Tapping it scrolls the hero into view.
   - It hides when the hero is visible or the keyboard is open.
   - Turn it on for Split and Average price (long input lists).
   - Test that it appears with 3 Split shares at 412×915, and that it scrolls.

## E. Tests

- **Domain:** every example above, to the cent, plus:
  - Average: 1 row; a half-filled row (field error); empty rows ignored; fees included in the cost; 20 rows.
  - Target average: averaging down and averaging up; T outside the range; P₁ = P₀; whole-unit rounding.
  - P&L: long and short; % and fixed fees mixed; a loss with tax set (no tax); break-even with no solution.
  - Position: long, short, stop = entry, units = 0, fractional flooring, wrong-side target, > 100% of the account.
- **Forms:** JSON round-trip plus corrupt input, for all three.
- **Widgets, per tool:**
  - an example gives the hero value;
  - mode / direction switches;
  - field errors;
  - Reset;
  - the "next" focus chain;
  - no overflow at 2.0× on 360×800;
  - two columns at 1280×800.
- **Home:** the Trading chip shows 4 tools in registry order; searching "stop loss" finds Position size and "break even" finds Profit & loss.
- **Section D** tests as listed.

## F. Screenshots

In `docs/prompts/reports/07/`, from `Pixel_10_Pro`, using the examples above:
- `average-light.png` (mode 1);
- `average-target-dark.png`;
- `pnl-long-light.png` (with tax);
- `pnl-short-dark.png`;
- `position-light.png` (with target);
- `home-trading-light.png` (Trading chip selected);
- `loan-hero-light.png` (fixes 2 and 3).

## Acceptance criteria
- [ ] Three tools with pure domain logic, sealed outcomes and unit tests; every example matches to the cent.
- [ ] Form objects with JSON round-trip; screens follow the shared requirements; the hero is visible on 412×915.
- [ ] Registered under Trading in the order Price change, Average price, Profit & loss, Position size, with ARB titles, descriptions and keywords.
- [ ] Review-06 fixes 1–6 done and tested.
- [ ] No hard-coded strings or hex colours; neutral global wording.
- [ ] `flutter analyze` clean, `flutter test` green, `flutter build apk --debug` OK.
- [ ] Manual check on `Pixel_10_Pro` (light and dark) of every new tool and every fix; 7 screenshots; report written. `README.md` untouched.
