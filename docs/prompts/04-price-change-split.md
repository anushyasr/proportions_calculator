# Prompt 04 – Redesign: Price change & Split an amount

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/03-app-shell.review.md`

Work on `revamp/v2`, with commits prefixed `[04]`. The reviewer's device review happens after 06, so check your own work by hand on `Pixel_10_Pro` (phone only for this prompt).

## Goal

Rebuild the **Price change** (`price-change`) and **Split an amount** (`split`) tools from scratch on the design system:
- `CalculatorLayout`, `AppNumberField`, `ResultHero`, `ChangeBadge`, `StatRow`, `DonutChart`, `InlineMessage`, `EmptyState`, `SectionCard`;
- all strings in the ARB;
- theme tokens only.

Delete the old screen code. The domain layers stay, apart from the additions below.

## Shared requirements (both tools)

1. **A form-state object per tool**, separate from the widget. This prepares prompt 06, which persists inputs.
   - It holds every input: mode, raw values, and for Split the share names and values.
   - It is a `ChangeNotifier`, or an immutable value plus a controller.
   - It has `toJson()` / `fromJson()`, tested for round-trip and for tolerating corrupt or partial JSON (fall back to defaults).
   - The screen is a thin view over it.
   - For now it stays in memory, owned as in prompt 03, so it still survives rotation and breakpoints.
2. **Layout:** use `CalculatorLayout`, and set the tool's `maxBodyWidth` to 1040. In two-column mode the results sit on the right and stay visible. In one column the results come below the inputs, and the hero result must be visible without scrolling on a 412×915 dp phone **with the keyboard closed**.
3. **Results appear live** as the user types; there's no Calculate button. When the inputs are incomplete, show an `EmptyState` with a specific hint, not a generic one.
4. **Validation messages** go on the field they belong to (`errorText`), worded for people. Examples: "Start price must be greater than 0", "% can't be below −100". Don't use a separate red text block.
5. **Reset:** a `TextButton` ("Reset") as the trailing action of the inputs `SectionCard`. It's only enabled when something differs from the defaults.
6. **Accessibility:**
   - every field has a label;
   - the hero result has a semantics label that reads naturally (e.g. "Change: up 12.5 percent");
   - gain and loss are never shown by colour alone;
   - no overflow at `TextScaler.linear(2.0)` on 360×800.
7. **Keyboard flow:** `next` moves through the fields in order, and the last field uses `done`.

## A. Price change

### Modes (`ChoiceSegment`)
- **Compare prices** (default): Start price → End price.
- **Apply a % change:** Start price → % change.

Switching modes keeps the start price and **remembers the other mode's value**, so switching back restores it.

### Inputs
- **Start price:** currency affix, > 0.
- **End price:** currency affix, ≥ 0.
- **% change:** `allowNegative`, suffix `%`, ≥ −100.
- **Quick chips**, only in % mode and below the % field: `−10%`, `−5%`, `+5%`, `+10%`, `+25%`. Tapping one sets the field. The chips use the theme's chip style; `+`/`−` and the colour hint direction, but the label text carries the meaning.

### Results
**Compare mode:**
- `ResultHero`: the label "Change", the value = signed % in gain/loss/neutral colour with an up/down arrow (reuse `ChangeBadge` styling or an equivalent hero variant), and the sub-line "from $100.00 to $112.50".
- `StatRow`:
  - "Change in price" (signed, with currency);
  - "Multiplier" (`1.125×`);
  - **"To get back to start"**: the % move needed from the end price back to the start price, i.e. `start / end − 1`. For example, after −20% you need +25%. Show "–" when the end price is 0.

**% mode:**
- `ResultHero`: the label "New price", the value = the target price with currency, and a `ChangeBadge` with the %.
- `StatRow`: "Change in price", "Multiplier", "To get back to start".

### Domain
Add `recoveryPercent(start, end)` (or put it on the result) to `stock_change`, with tests: −20% → +25%, +25% → −20%, end = 0 → not computable, no change → 0.

## B. Split an amount

### Modes (`ChoiceSegment`)
- **By percentage** (default)
- **By ratio**

### Converting between modes (keeps names and the number of shares)
- **Percent → ratio:** the percents become the parts as they are (50/30/20 → 50 : 30 : 20).
- **Ratio → percent:** parts become percents of the sum, rounded to 2 decimals so they **add up to exactly 100.00** (largest remainder). For example, 1 : 1 : 1 → 33.34 / 33.33 / 33.33.

### Inputs
- **Total amount:** currency affix, > 0.
- **Shares list.** Each row has:
  - a colour dot, using the chart palette in order and cycling;
  - an **editable name** (default "Share 1", "Share 2", …; max 24 characters);
  - a value field (`%` suffix, or "parts");
  - the computed amount, right-aligned and tabular;
  - a remove button (disabled at 2 shares, with a semantics label).
- **Add share** button (max 20 shares). A new share gets the next default name, and its value is 0 in percent mode or 1 in ratio mode.
- **Split equally** action:
  - percent mode: equal percents adding to exactly 100.00;
  - ratio mode: all parts set to 1.
- **Percent mode only:** a progress indicator showing the allocated total (e.g. "Allocated 90% of 100%").
  - Under 100 it uses the warning colour, with an `InlineMessage` "10% left to allocate" and an action **"Add to last share"**.
  - Over 100: "Over by 5%", with no automatic fix.
  - At 100 (within 0.01): the success state, and the message is hidden.

On phones, keep rows readable: the name above, with the value field and amount on one line below it, is fine. Pick what fits 360 dp at 2.0× text, and explain the choice in the report.

### Results
- `DonutChart` of the shares, with the formatted total in the centre.
- A legend list: dot, name, % of total, amount. The amounts come from the domain's cents, so they **add up exactly to the total** shown.
- In percent mode while unbalanced, the donut includes a neutral "Unallocated" slice. If over 100, show no donut; show an `EmptyState` explaining it.

### Domain
Add to `split`, with tests:
- `equalPercents(n)`: n percents with 2 decimals that sum to exactly 100.00.
- `ratioToPercents(parts)`: as above; it rejects all-zero.

## C. Tests

- Form-state `toJson`/`fromJson` round-trip and corrupt-input fallback, for both tools.
- Domain additions (see above).
- Widget tests:
  - **Price change:** compare 100 → 87.5 shows −12.50% and "To get back to start" +14.29%; switching modes keeps the start price and restores the other mode's value; tapping the `+10%` chip gives a new price of 110.00; a start price of 0 shows its field error.
  - **Split:** 1000 at 50/30/20 shows 500/300/200; ratio 1:1:1 on 100 shows 33.34/33.33/33.33 (amounts sum to 100.00); switching ratio → percent gives 33.34/33.33/33.33 %; "Split equally" with 3 shares; "Add to last share" fixes 90% to 100%; adding and removing shares (minimum 2); renaming a share appears in the legend.
  - No overflow at 2.0× text on 360×800 for either tool, in both modes.
  - In two-column layout (1280×800 list-detail) the results sit beside the inputs.
- Remove or replace any old tests for the deleted screen code.

## Acceptance criteria

- [ ] `flutter analyze` clean, `flutter test` passes (report the count), `flutter build apk --debug` OK.
- [ ] No hard-coded user-facing strings, hex colours or raw font sizes in either tool.
- [ ] Old `stock_change_screen.dart` / `split_screen.dart` code replaced. Nothing references the old widgets.
- [ ] **Pixel_10_Pro** by hand:
  - both tools in light and dark;
  - type with the keyboard (grouping as you type);
  - switch modes;
  - Split with 5 shares, renaming one;
  - rotate to landscape with values typed.
- [ ] Report at `docs/prompts/reports/04-price-change-split.report.md`, committed, with 4 phone screenshots under `docs/prompts/reports/04/`:
  - Price change, compare mode with a loss, light;
  - Price change, % mode, dark;
  - Split, percent mode unbalanced, light;
  - Split, ratio mode with 5 shares, dark.
