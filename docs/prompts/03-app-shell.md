# Prompt 03 – App shell, navigation & responsive layout

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md` (workflow, report template)
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/02-design-system.review.md`

Work on `revamp/v2`, with commits prefixed `[03]`. The reviewer won't test this prompt on a device until after prompt 06, so **check your own work by hand** on `Pixel_10_Pro` and then on `Pixel_Tablet`, as listed in the acceptance criteria. Run one emulator at a time.

## Goal

Replace the 4-tab bottom bar with a shell that scales to 10–15 tools:
- a tool registry,
- a home screen with search and favourites,
- proper navigation with predictive back,
- layouts for phone portrait/landscape and tablet portrait/landscape.

The 4 existing tool screens are hosted in the new shell with minimal changes; they get redesigned in 04/05. This prompt also starts with three carry-over fixes from review 02.

**Out of scope:** redesigning tool screens, remembering inputs between launches, recents/history (06), new tools (07/08), icons and splash (09).

## A. Carry-over fixes from review 02

1. **`AppNumberField` + `initialValue`** (review 02, finding 1):
   - Setting the initial or re-rendered text must not call `onChanged` synchronously during build or `didChangeDependencies`.
   - The parent must still end up with the right value. Either give `onChanged` the initial value after the frame, or document that the parent already knows its initial value and add a `value` getter. Choose one and explain it in the report.
   - Add a regression test: a parent `StatefulWidget` that calls `setState` in `onChanged` and passes `initialValue: 5`. Expect no exception, and the parent shows 5.
   - Also test switching the number style while the parent listens: no exception, and the value is unchanged.
2. **Currency affix** (finding 2):
   - Give `AppNumberFormat` getters such as `currencyPrefix` / `currencySuffix`. They include the symbol and its spacing, and are `null` when there is no currency or the symbol goes on the other side.
   - Give `AppNumberField` a convenience option such as `currency: true` that uses them.
   - Update the gallery to use it.
   - Test: US `$` before the number, German `€` after it with a space, None gives no affix.
3. **Settings polish** (finding 3):
   - Align "Decimal places" with the other rows.
   - Keep the decimals options on one line at 360 dp width (for example a `ChoiceSegment`, or compact chips).
   - Give each option in the number-format picker a localised name plus its example:
     - "Device default" (Auto)
     - "US / UK"
     - "Indian"
     - "German / European"
     - "French"
     - "Swiss"

## B. Tool registry

Create `lib/core/tools/` (or similar) with:

- `ToolCategory`: `trading`, `investing`, `loans`, `everyday`. Each has a localised name and an icon.
- `ToolDefinition`: `id` (stable string, used in routes and storage), localised title, one-line description, search keywords, category, icon, and a builder for the tool's body.
- One registry list, in display order.

The 4 current tools (titles use the neutral, global wording from `decisions.md`; all strings go in the ARB):

| id | Title | Description | Category |
|---|---|---|---|
| `price-change` | Price change | % change between two prices, or the price after a % move | trading |
| `split` | Split an amount | Divide a total by percentages or ratios | everyday |
| `rule-of-three` | Rule of three | Solve A : B = C : D for the missing value | everyday |
| `loan-emi` | Loan instalment (EMI) | Monthly payment, total interest and repayment schedule | loans |

Categories with no tools (investing, for now) are hidden.

## C. Navigation

- Add `go_router` (latest stable). Routes:
  - `/`: home;
  - `/tool/:id`: a tool;
  - `/settings`;
  - `/settings/gallery`: debug only, and the route doesn't exist in release builds;
  - an unknown tool id redirects to `/`.
- **Predictive back:** set `android:enableOnBackInvokedCallback="true"`, and use the predictive-back page transition on Android in `pageTransitionsTheme`. The system back gesture from a tool returns to home, and from home it exits the app.
- **Edge-to-edge:** transparent status and navigation bars, with content respecting insets. Status-bar icon brightness follows the theme. Nothing may sit under the gesture bar or the camera cutout.
- Remove the bottom navigation bar and the old `MainNavigationScreen`.
- **Remove the orientation lock** from `main.dart`.
- Keep "tap outside a field hides the keyboard" at the shell level.

## D. Favourites

- A small persisted store (`shared_preferences`) of favourite tool ids, in display order. Ignore unknown ids, e.g. a tool that was removed.
- Toggle with a star icon in the tool's app bar, and with a long-press on a tool card or row that opens a small menu (Add to / Remove from favourites).
- Semantics labels on the star ("Add to favourites" / "Remove from favourites").

## E. Home & responsive layout

Use the M3 window-size classes on the **available width**: compact < 600 dp, medium 600–839 dp, expanded ≥ 840 dp.

### Home (compact & medium)
- Large collapsing app bar with the title "Calculators" (an ARB string; the brand name gets decided in prompt 09) and a settings action.
- A search field below the title. It filters by title, description and keywords as you type. With no matches, show an `EmptyState` ("No calculators match "x"").
- A **Favourites** section, only when there are favourites: a horizontal row of compact cards.
- One section per category: a header, then tool cards. Each card has the icon in a tonal rounded square, the title, the description (max 2 lines) and a chevron. The whole card is tappable (ripple, 48 dp minimum).
- Compact: 1 column. Medium: 2-column grid. Content max width 1040 dp, centred.

### Tool page (compact & medium)
- App bar with back, the tool title, the favourite star and a settings action.
- The body is the tool's existing screen, constrained to a max width of 720 dp and centred.

### Expanded (list-detail)
- **Left pane** (360 dp, its own scroll): search, favourites and the categories as compact list rows, with the selected tool highlighted. Settings is reachable from the pane header.
- **Right pane:** the selected tool, with its title, star and settings action, but no back button.
- The route stays `/tool/:id`. Opening `/` on an expanded screen selects the first favourite, or else the first tool.
- **Crossing breakpoints** (rotating a tablet, or resizing a window):
  - expanded → compact/medium with a tool selected shows that tool's page, and back goes home;
  - compact/medium on a tool page → expanded shows list-detail with that tool selected.

### Keep tool state across layout changes
Rotating the device or crossing a breakpoint **must not clear what the user typed** in a tool. Tool state is still only kept in memory (persistence is prompt 06). For example, keep each tool's subtree alive under a stable `GlobalKey`, or lift the controllers into a per-tool state object owned by the shell. Choose one and explain it in the report.

### `CalculatorLayout` (for 04/05)
A shared layout widget with these slots: optional mode selector, inputs, results.
- Below 720 dp of available width: one column (mode, then inputs, then results).
- At 720 dp and wider: two columns. Inputs go left (max 440 dp), results right, and the results column stays visible while the inputs scroll.

Don't use it in the existing screens yet. Add it to the gallery with placeholder content.

## F. Tests

- Registry: unique ids, every tool has a title, description, icon and category in the ARB.
- Favourites store: toggle, order, persistence round-trip, unknown ids dropped.
- Router: `/tool/loan-emi` opens the EMI tool, an unknown id redirects home, and back from a tool goes home.
- Responsive widget tests at 360×800 (compact), 700×1000 (medium) and 1280×800 (expanded):
  - the right layout is shown;
  - in expanded, tapping a tool shows it in the right pane.
- **State survives a breakpoint:** type V1 = 100 in Price change at 1280×800, resize to 360×800, and the field still shows 100 (and the reverse).
- Search filtering, and the empty state.
- Home and a tool page at `TextScaler.linear(2.0)` on 360×800 show no overflow.
- The carry-over tests from section A.
- All existing tests still pass, updated only where the old bottom-nav shell is gone.

## Acceptance criteria

- [ ] `flutter analyze` clean, `flutter test` passes (report the count), `flutter build apk --debug` OK.
- [ ] No `BottomNavigationBar` and no orientation lock left in `lib/`.
- [ ] **Pixel_10_Pro** (by hand):
  - portrait home, search, open a tool, back gesture to home;
  - add a favourite and see it on home;
  - rotate to landscape with a value typed, and the value is kept;
  - dark mode;
  - nothing hidden under the status or gesture bar.
- [ ] Shut the phone emulator down, then on **Pixel_Tablet** (by hand):
  - landscape shows list-detail, and selecting tools switches the right pane;
  - rotate to portrait with a value typed: the layout changes and the value is kept;
  - rotate back.
- [ ] Report at `docs/prompts/reports/03-app-shell.report.md`, committed. Include one screenshot each of phone home, tablet landscape list-detail and tablet portrait, saved under `docs/prompts/reports/03/` (PNG, max 1080 px on the long side).
