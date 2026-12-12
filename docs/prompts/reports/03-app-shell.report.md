# Report 03 – App shell, navigation & responsive layout

## Summary
The 4-tab bottom bar is replaced by a tool registry, `go_router` navigation (predictive back, edge-to-edge), a home screen with search and favourites, and phone / small-tablet / list-detail layouts. The three review-02 carry-over fixes are done. The four existing screens are hosted unchanged, apart from one small overflow fix in Split.

## Checklist
**A. Carry-over**
- ✅ `AppNumberField` + `initialValue`: no `onChanged` during build. Regression tests added (parent `setState`, style switch).
- ✅ `currencyPrefix` / `currencySuffix` on `AppNumberFormat`, `currency: true` on the field, gallery updated, tests (US `$` before, German `€` after with a space, None gives none).
- ✅ Settings: "Decimal places" aligned with other rows, one-line segment at 360 dp, picker shows localised name plus example.

**B. Registry** ✅ `lib/core/tools/` (`ToolCategory`, `ToolDefinition`, `toolRegistry`); all strings in the ARB; empty categories hidden.
**C. Navigation**
- ✅ go_router 18.2: `/`, `/tool/:id`, `/settings`, `/settings/gallery` (debug only), unknown id and unknown path go home.
- ✅ `enableOnBackInvokedCallback`, `PredictiveBackPageTransitionsBuilder`.
- ✅ Edge-to-edge with transparent bars and theme-driven icon brightness.
- ✅ Bottom bar, `MainNavigationScreen` and orientation lock removed. The `bottomNavigationBarTheme` was removed too.
- ✅ Tap-outside-hides-keyboard at the app builder.

**D. Favourites** ✅ `FavouritesController` (shared_preferences, ordered, unknown ids and duplicates dropped), star in the app bar with semantic tooltip, long-press menu.
**E. Layout**
- ✅ Home (compact 1 column, medium 2 columns, max 1040), tool page (max 720), expanded list-detail (360 dp pane), crossing breakpoints, state kept.
- ✅ `CalculatorLayout`, shown in the gallery only.

**F. Tests** ✅ all listed groups. 343 tests pass (295 before).

## Commits
See `git log --oneline` for `[03]` commits (code commit `cd3bd75`, plus the report commit).

## Verification
- flutter analyze: no issues
- flutter test: 343 passed, 0 failed
- flutter build apk --debug: ok
- Manual, Pixel_10_Pro (alone):
  - portrait home, search ("emi"), open a tool, star it, and see it on home;
  - system back swipe from a tool returns to home; back from home exits;
  - rotated to landscape with 100 typed: kept;
  - dark mode, light status icons, nothing under the status or gesture bar;
  - settings decimals on one line.
- Manual, Pixel_Tablet (phone emulator shut down first):
  - landscape is list-detail, and selecting tools switches the right pane;
  - typed 1000 in Split, rotated to portrait (page layout, back arrow) and back: value kept both ways.
- Screenshots: `docs/prompts/reports/03/` (`phone-home.png`, `tablet-landscape.png`, `tablet-portrait.png`).

## Decisions & deviations
- **`initialValue` / `onChanged`:** the field reports a value it set itself once, after the frame (post-frame callback), and never synchronously during build. A parent that starts with `null` ends up with the right value. A style switch that doesn't change the value reports nothing.
- **State across layouts:** each `ToolPage` state owns a `GlobalKey` per tool for the body subtree. Rotating or resizing re-lays out the same page and moves the body, so nothing is rebuilt. The key lives in the page, not the app, so a popped page that is still animating can't clash with a freshly opened one. The tool route uses one constant page key, so switching tools in list-detail updates the page in place.
- **Expanded `/`:** the home page forwards (`go`) to `/tool/<first favourite or first tool>` after the first frame. In list-detail "back" exits the app (`PopScope`), since the list is always visible. Rotating to compact then shows the tool page, and back goes home.
- **Phone landscape is expanded:** the Pixel 10 Pro is about 952 dp wide in landscape, so it gets list-detail, per the width rule.
- **`ToolDefinition.maxBodyWidth` (default 720):** a 720 dp body cap would make `CalculatorLayout` (two columns from 720) cramped: 440 dp inputs plus about 280 dp results. Tools built on it in 04/05 should raise it, for example to 1040.
- **Search:** hides the Favourites section while a query is active, to avoid duplicates.
- **Split overflow fix:** the allocations header `Row` overflowed at 360 dp and at 2x text under the new theme. It is now a `Wrap`. This is the only edit to an existing tool screen, and it was needed for the 2.0x test.
- Number-format picker uses `isScrollControlled` with a scroll view, because six two-line tiles overflowed short screens.

## Known issues / follow-ups
- Tool input state is lost when you leave a tool (back to home, or selecting another tool in list-detail). It survives only layout changes. Persistence is prompt 06.
- Expanded cold start shows a short slide as `/` forwards to the first tool. Cosmetic.
- Tool screens still use old hard-coded strings (04/05).
- `flutter test` renders in the Ahem font, so some overflow checks are stricter than on a device.
