# Prompt 06 – Visual refresh: "Soft · Berry"

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md` (see "Visual style")
- `docs/prompts/reviews/05-rule-of-three-loan.review.md`

Work on `revamp/v2`, with commits prefixed `[06]`. Check your own work by hand on `Pixel_10_Pro`. **The reviewer's device review comes right after this prompt**, on the phone and then the tablet.

## Goal

The owner finds the current look dated: blue accent, outlined cards, plain lists. They picked a new direction from mockups. It is called **"Soft · Berry"**:
- a light grey page with borderless white cards;
- one berry accent, with a **solid berry result card**;
- soft pastel tool tiles on the home screen;
- a rounder, bolder typeface (Plus Jakarta Sans).

Restyle the **whole app** (theme, shared components, home, tool pages, settings, gallery) to this look in light and dark. **No calculation logic changes.** Tool behaviour, routes, settings and form state stay as they are.

Visual reference (the owner's mockups; the "Plum variants → Berry" boards are the target): https://claude.ai/artifact/JxVAUyFV4KHHaTRjBU3Rbg. If you cannot open it, the tokens and descriptions below are complete. Where the mockup and this prompt differ, this prompt wins.

## A. Tokens (`lib/core/theme`)

### Colour scheme

| Role | Light | Dark |
|------|-------|------|
| `surface` (page background) | `#F5F5F7` | `#141218` |
| `surfaceContainerLowest` / `Low` (cards) | `#FFFFFF` | `#1E1B23` |
| `surfaceContainer` / `High` (input fill, chip background, icon-button background in dark) | `#F0EFF4` | `#2A2630` |
| `surfaceContainerHighest` | `#E9E7EF` | `#332E3A` |
| `onSurface` | `#16151F` | `#F3EFF6` |
| `onSurfaceVariant` | `#6B6880` | `#B4ADC0` |
| `outline` / `outlineVariant` | `#E4E2EA` | `#3A3542` |
| `primary` | `#A0185E` | `#FF8CC6` |
| `onPrimary` | `#FFFFFF` | `#4D0A2E` |
| `primaryContainer` | `#FFE0EF` | `#5C1238` |
| `onPrimaryContainer` | `#6E0F40` | `#FFD9EB` |
| `secondary*` | same as primary* | same as primary* |
| `error` / `errorContainer` / `onErrorContainer` | keep the current values | keep |
| `inverseSurface` / `onInverseSurface` / `inversePrimary` | `#16151F` / `#F5F5F7` / `#FF8CC6` | `#F3EFF6` / `#141218` / `#A0185E` |

### `AppColors` additions

**Hero** (the solid result card):

| Token | Light | Dark |
|-------|-------|------|
| `heroContainer` | `#A0185E` | `#7D1449` |
| `onHero` | `#FFFFFF` | `#FFFFFF` |
| `onHeroMuted` (label, sub-line) | `#FFD6EA` | `#FFC9E2` |
| `heroTrack` (donut track, bar background) | `#D35A97` | `#B0457F` |
| `heroRing` (donut value) | `#FFFFFF` | `#FFFFFF` |

**Tool tints.** Four sets, one per `ToolCategory`. Each set has `tile` (card background), `badge` (icon square), `onBadge` (icon colour), `onTileMuted` (description text). Title text on a tile is `onSurface`.

| Category | Light tile / badge / onBadge / muted | Dark tile / badge / onBadge / muted |
|----------|---------------------------------------|-------------------------------------|
| loans | `#FFE0EF` / `#A0185E` / `#FFFFFF` / `#5A2A42` | `#3A1729` / `#FF8CC6` / `#3A0A22` / `#E3C4D4` |
| trading | `#D9F2EC` / `#0F6E5A` / `#FFFFFF` / `#2D5048` | `#12302A` / `#5FD3B4` / `#04251D` / `#BFDCD3` |
| everyday | `#FFEACC` / `#9A5208` / `#FFFFFF` / `#5C3A12` | `#3A2814` / `#FFB35C` / `#2E1A00` / `#E6D0B5` |
| investing | `#E0E6FF` / `#3B4FC4` / `#FFFFFF` / `#2F3760` | `#1E2546` / `#9AABFF` / `#101A4D` / `#C9D0F2` |

Model these as a small `ToolTint` class with a lookup like `context.appColors.tint(ToolCategory)`. Do not use a map keyed by string.

**Chart palette:** now separate for light and dark.
- Light: `#A0185E #0F6E5A #D97A0B #3B4FC4 #8B5CF6 #0E8FA8 #D35A49 #64748B`
- Dark: `#FF8CC6 #5FD3B4 #FFB35C #9AABFF #C4A1FF #5CC8E0 #F28B6B #A9B4C8`

**Gain / loss / warning / neutral:** keep the light values. In dark, keep them, but set `neutralContainer` to `#2A2630`.

### Contrast tests
Extend `test/core/theme/contrast_test.dart` for **both** themes:
- **4.5 : 1** for:
  - `onSurface` and `onSurfaceVariant` on `surface`, cards and input fill;
  - `onPrimary` on `primary`;
  - `onHero` and `onHeroMuted` on `heroContainer`;
  - `onSurface` and `onTileMuted` on each `tile`;
  - `onBadge` on each `badge`.
- **3 : 1** for chart colours against the card colour, and for `heroRing` against `heroTrack`.

If any value above fails a test, adjust it slightly and list the change in the report. Don't drop the test.

### Typography
- **Use Plus Jakarta Sans** (SIL OFL) as the app font. Bundle the variable TTF and its licence in `assets/fonts/`, and register the licence the same way Inter's is (`font_license.dart`). **Remove Inter**, unless the check below fails.
- **Check tabular figures.** The app relies on tabular figures. Add a test that renders "1111" and "8888" with `.tabular` and checks the widths are equal. If Plus Jakarta Sans fails it, keep Inter for numeric styles only (hero value, stat values, number fields, schedule) and say so in the report.
- **New weights:**
  - display, headline: 800;
  - title: 700;
  - label: 600;
  - body: 400/500.
- **Letter spacing:**
  - −0.6 on headlineMedium and larger;
  - −0.8 on the hero value;
  - 0 everywhere else.
- Keep the M3 sizes.

### Shape and spacing (`Radii`)

| Element | Radius |
|---------|--------|
| card | 24 |
| hero | 28 |
| tile | 24 |
| stat | 20 |
| input | 14 |
| button | 14 |
| icon button (square) | 14 |
| chip, segment | pill |

- **Cards** have **no border and no elevation**: a white card on the grey page.
- **Dark cards:** use `surfaceContainerLow` on `surface`, also without a border.

## B. Components (`lib/core/widgets`)

1. **`SectionCard`:**
   - borderless;
   - radius 24;
   - padding 16;
   - title in titleMedium (700).
2. **`ResultHero`:** becomes the solid hero card.
   - Background `heroContainer`, radius 28, padding 22.
   - Label and sub-line in `onHeroMuted`; the value in `onHero` at headlineLarge size, weight 800, tabular.
   - The copy button sits on the card in `onHero`.
   - **`valueColor` / `valueIcon` for gain and loss:**
     - On the berry card, red and green text fails contrast. Show the value in `onHero` instead.
     - Keep the arrow icon.
     - Show the existing `ChangeBadge` as a pill on the card: gain/loss container colour with gain/loss text. It must meet 4.5 : 1 on its own container.
   - **New optional `trailing` widget** on the right, vertically centred. It is used by Loan for a donut and hidden below 340 dp of card width.
   - Semantics unchanged.
3. **`StatTile` / `StatRow`:**
   - white (dark: card colour), radius 20, padding 14×16, no border;
   - label in labelMedium `onSurfaceVariant`; value in titleMedium 700, tabular;
   - an optional small leading colour dot (used for chart legends).
4. **`AppNumberField`:**
   - filled with `surfaceContainer`, radius 14, no border at rest;
   - **focus: a 2 dp `primary` border**;
   - value text in titleMedium 700, tabular;
   - keep the floating label and every behaviour (codec, affixes, `highlighted`, `revision`);
   - `highlighted` uses `primaryContainer`.
5. **`ChoiceSegment`:**
   - a pill track on `surfaceContainer`;
   - the selected segment is a `primary` pill with `onPrimary` text;
   - height 44 or more.
6. **Chips:**
   - the quick chips in Price change, and the home filter chips;
   - pill; unselected: card colour (light) or `surfaceContainer` (dark), with no border; selected: `primary` with `onPrimary`;
   - **Price change's 5 quick chips must still fit one line at 412 dp.** The test from 05 must still pass.
7. **`DonutChart`:**
   - use the theme chart palette;
   - add a compact mode for the hero: ring only, no centre text, 84 dp, colours `heroTrack` / `heroRing`, semantics label passed in.
8. **Icon buttons in app bars:**
   - a 44 dp rounded square (radius 14) on the card colour, around back, favourite, settings and search;
   - the touch target stays 48 dp or more.
9. **`InlineMessage`, `EmptyState`, `ChangeBadge`:** restyle to the new tokens (pill badges, borderless tinted message boxes). Their behaviour stays the same.

Add a test for each restyled component, both themes. At minimum, each builds without overflow at 2.0× text on 360 dp.

## C. Home (`lib/features/shell`)

Compact width (phone portrait):
1. **Header:**
   - a large title, headlineMedium 800: **"What do you want to work out?"** (new ARB string `homeHeadline`);
   - the settings icon button on the right;
   - the system app bar title stays "Stock & Finance Calculator" for semantics and the window title only; it is not shown big.
   - Scrolling collapses the header into a normal app bar showing the app name.
2. **Search field:**
   - a white (dark: card) pill field, height 50, radius 16, with a search icon;
   - the same search behaviour as now.
3. **Category filter chips:** **All**, then one chip per category that has tools, in `ToolCategory` order.
   - The chips replace the category section headers while "All" is not selected.
   - With **All**, keep the category headers (small labelMedium `onSurfaceVariant`) so the list stays scannable as tools grow to 10–15.
   - Searching ignores the chip, and the chips stay visible.
4. **Favourites:** keep them as the first section, titled "Pinned" (existing string if one fits, otherwise a new ARB string), using the same tiles. Hide the section when empty, as now.
5. **Tool tiles:**
   - replace `ToolCard` and `FavouriteCard`;
   - a grid, 2 columns on compact, 3 on medium;
   - each tile: tinted by its category's `ToolTint`, radius 24, min height 150, padding 16;
   - top-left: a 42 dp badge (radius 14) with the tool icon in `onBadge`;
   - bottom: the title (titleMedium 700) and the description (labelMedium in `onTileMuted`, max 2 lines);
   - long-press and the favourite star keep working as now, with the star at top-right in `onSurface`;
   - at 2.0× text, tiles grow in height and never clip.
6. **Expanded width (list-detail):** keep the 360 dp list pane, but restyle `ToolRow`.
   - Each row: the tinted badge (36 dp) plus title and description.
   - The selected row gets a `primaryContainer` pill background.
   - The pane background is `surface`; the detail pane shows cards on `surface`.

## D. Tool pages

All four tools pick up the new components automatically. Check each by hand and fix spacing where needed. Specific changes:

1. **App bar (`tool_page.dart`):**
   - back and favourite as rounded-square icon buttons;
   - title in titleLarge 800;
   - on scroll: no colour change, just a thin `outline` divider.
2. **Loan instalment:**
   - The hero shows the monthly instalment, with the sub-line "for 240 months · total $2,082,775.76". Use existing strings or add ARB strings.
   - The hero's `trailing` is the compact donut: principal vs interest. Its semantics label is "Principal 48 percent, interest 52 percent", with real values.
   - **Under the hero, 2 stat tiles:** Principal and Interest, each with % and a colour dot.
     - These replace the separate donut card on compact and medium.
     - On expanded, the large donut card can stay in the results column if it fits. Decide and say which in the report.
   - Total payable and "Interest vs loan" move into the stat row below.
   - **New "Balance over time" card** below the stats:
     - a simple bar chart, one bar per year, showing the remaining balance at the end of each year;
     - bars use chart colour 0, fading toward `primaryContainer` for later years;
     - radius 4, height 70, labels "Year 1" and "Year N" under it;
     - **at most 30 bars:** above 30 years, group the years evenly;
     - `aria`: one semantics label summarising the start and end balance;
     - pure presentation over the existing schedule data, with no new domain maths.
   - The schedule stays as built in 05. Restyle its rows: card, radius 24, tabular figures.
   - **Fix from review 05:** the expanded month rows lose the card's side border. With borderless cards this mostly goes away. Make sure the expanded rows sit inside the same card shape.
3. **Price change, Split, Rule of three:** no layout changes beyond what the components give. Rule of three's solved slot uses `primaryContainer`.

## E. Settings and gallery

- **Settings:**
  - grouped `SectionCard`s on the grey page;
  - list tiles inside without dividers, or with inset `outline` dividers;
  - the theme selector uses `ChoiceSegment`.
- **Component gallery:** show every restyled component in both themes, plus a swatch block for the tool tints and the hero tokens.

## F. Android system UI
- Light: the status and navigation bars stay transparent with dark icons, over `#F5F5F7`.
- Dark: the same, with light icons over `#141218`.
- **Do not** change the launcher icon or splash; that is the brand-assets prompt. Do set `android/app/src/main/res/values*/colors.xml` / `styles.xml` so the launch background matches the new `surface` (light and night) and there's no colour flash on start.

## G. Tests and screenshots

**Tests:**
- Update existing widget tests that depended on old styling (borders, Card types, `ToolCard`). Never weaken assertions about behaviour.
- Add:
  - contrast tests (section A);
  - the tabular-figure font test;
  - component tests (section B);
  - home: chips filter tools, searching ignores the chip, the grid has 2 columns at 412 dp and 3 at 700 dp, favourites appear first;
  - Loan: the hero donut has the right semantics; the balance bars count is ≤ 30 for a 50-year loan; the bars are hidden from semantics apart from the summary label.
- Hero visible without scrolling on 412×915: still required for all 4 tools.
- No overflow at 2.0× text on 360×800 for home and all 4 tools.

**Screenshots** in `docs/prompts/reports/06/`, from `Pixel_10_Pro`:
- `home-light.png`, `home-dark.png`;
- `loan-light.png`, `loan-dark.png`;
- `price-change-light.png`;
- `rule-of-three-dark.png`;
- `split-light.png`;
- `settings-light.png`.

## Acceptance criteria
- [ ] Tokens, `AppColors` hero/tint/chart tokens and contrast tests for light and dark; any value adjusted is listed in the report.
- [ ] Plus Jakarta Sans bundled with its licence; the tabular test passes, or the Inter fallback for numbers is documented.
- [ ] Every component in section B restyled and tested; no borders or elevation on cards.
- [ ] Home: headline, search, category chips, tinted 2/3-column tile grid, pinned favourites, restyled list-detail rows.
- [ ] Loan: hero with compact donut, principal/interest tiles, balance-over-time bars (≤ 30), restyled schedule.
- [ ] Settings, gallery and launch background updated; no colour flash on start.
- [ ] No calculation, route, settings or form-state behaviour changed; every existing behaviour test still passes.
- [ ] No hard-coded hex colours outside `lib/core/theme`; no new hard-coded user-facing strings.
- [ ] `flutter analyze` clean, `flutter test` green, `flutter build apk --debug` OK.
- [ ] Manual check on `Pixel_10_Pro`, light and dark, all screens; 8 screenshots; report written. `README.md` untouched.
