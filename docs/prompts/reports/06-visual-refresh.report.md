# Report 06 – Visual refresh: "Soft · Berry"

## Summary
The whole app (theme, shared components, home, the four tools, settings, gallery, Android launch background) is restyled to Soft · Berry in light and dark. Plus Jakarta Sans replaces Inter. Home is now a headline, search, category chips and a tinted tile grid. Loan gets a solid hero with a compact donut, principal/interest tiles and a "Balance over time" bar chart. No calculation, route, settings or form-state code changed.

## Checklist
- ✅ A. Tokens: colour scheme, `AppColors` hero / `ToolTint` (`context.appColors.tint(category)`) / per-theme chart palettes, `neutralContainer` dark, `Radii`. No value needed adjusting: every contrast test passed as specified.
- ✅ Contrast tests, both themes: 4.5 : 1 for every listed pair (plus chips, segment track, highlighted field); 3 : 1 for the 8 chart colours on the card and `heroRing` on `heroTrack`.
- ✅ Typography: Plus Jakarta Sans variable TTF and OFL licence bundled and registered in `font_license.dart`; Inter removed. Weights 800 / 700 / 600 / 400–500; letter spacing −0.6 (headlineMedium and up), −0.8 hero value, 0 elsewhere.
- ✅ Tabular-figure test (`typography_test.dart`): "1111" and "8888" are equally wide at 400/600/700/800 with real glyphs loaded. **No Inter fallback needed.**
- ✅ B. Components: SectionCard, ResultHero (+ `trailing`, hidden under 340 dp), StatTile/StatRow (+ dot), AppNumberField, ChoiceSegment, chips, DonutChart (+ `.compact`), `SquareIconButton` / `AppBarBackButton`, InlineMessage, EmptyState, ChangeBadge. Cards have no border and no elevation. Component tests cover both themes at 2.0× on 360 dp.
- ✅ C. Home: headline (`homeHeadline`) that collapses into an app bar showing the app name, white search pill, chips (All + used categories), "Pinned" first, tinted tile grid (2 columns compact, 3 medium), restyled `ToolRow` with `primaryContainer` pill for list-detail.
- ✅ D. Tool pages: square icon buttons, titleLarge 800 title, hairline `outline` divider only once scrolled. Loan: hero + compact donut, Principal / Interest tiles with % and dot, Total payable / Interest vs loan tiles, Balance over time (≤ 30 bars, single summary semantics label), schedule restyled inside one borderless card shape.
- ✅ E. Settings (grouped cards, `ChoiceSegment` theme selector), gallery (all components, hero/tint swatches, icon buttons).
- ✅ F. `colors.xml` in `values` and `values-night` (`#F5F5F7` / `#141218`) used by `launch_background.xml`; no colour flash seen. Launcher icon and splash untouched.
- ✅ G. Tests updated and added (see below); 8 screenshots in `docs/prompts/reports/06/`.
- ✅ No hex colours outside `lib/core/theme`; new strings are in the ARB. `README.md` untouched.

## Commits
See `git log --oneline` for `[06]` commits on `revamp/v2`.

## Verification
- flutter analyze: no issues
- flutter test: 575 passed, 0 failed
- flutter build apk --debug: ok
- Manual run: `Pixel_10_Pro`, light and dark. Checked home, Loan (1,000,000 at 8.5% for 20 years = $8,678.23, total $2,082,775.76, 48 % / 52 %), Price change (100 → 112.5 = +12.50 %), Split (1,000 → 500 / 300 / 200), Rule of three (2 : 4 = 5 : 10), settings. The emulator was shut down afterwards.

## Decisions & deviations
- **Results sit directly on the grey page**, not in a white `SectionCard`: hero and stat tiles would otherwise be white-on-white. Messages and empty states stay in a card. This applies to Price change, Rule of three and Loan. Rule of three's "How it's solved" is now its own card under the stat tiles.
- **`ChoiceSegment` is custom** (track + pills), not `SegmentedButton`: `SegmentedButton` squares the inner corners of the selected segment, so a pill was impossible. It keeps button / selected / mutually-exclusive semantics. The settings test now finds `ChoiceSegment<int?>`.
- **Price change, compare mode:** the hero value is the % change itself, so a `ChangeBadge` would repeat it and break the "findsOneWidget" assertions. The value is `onHero` with the arrow icon. The pill is used in "apply a %" mode (new price + badge).
- **Loan, expanded width:** the big donut card is dropped on every width; the hero donut and the two tiles cover it.
- **`valueColor` was removed** from `ResultHero` (value is always `onHero`).
- **Favourite star on tiles** is shown only for pinned tools (decorative, `onSurface`). Toggling stays in the tool app bar and the long-press menu, as before.
- The price-change chip test now loads Plus Jakarta Sans. The 5 chips still fit one line at 412 dp.
- Several shell tests use a taller window (the home is taller now) to tap tiles; assertions are unchanged except where text changed ("Pinned", "for N months · total …", chip + header counts).
- `loanHeroSub` now takes the total; `favouritesTitle` reads "Pinned".

## Known issues / follow-ups
- The floating label of a filled, borderless field sits on the field's top edge (Material outline-style label). It reads fine but looks slightly unusual; a design call for the device review.
- Loan hero sub-line wraps to two lines at 412 dp because the donut takes the right side.
- The screenshots for Loan show the tenure unit as "Months" (240) from my own tapping; the numbers are the same.
- Outlined buttons (Split's "Add share", "Split equally") keep their outline; the spec didn't cover them.
- Device review still to check on a tablet: list-detail rows, 3-column grid at 700 dp.
