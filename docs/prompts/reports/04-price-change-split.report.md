# Report 04 – Redesign: Price change & Split an amount

## Summary
Price change and Split were rebuilt on the design system (`CalculatorLayout`, `AppNumberField`, `ResultHero`, `ChangeBadge`, `StatRow`, `DonutChart`, `InlineMessage`, `EmptyState`, `SectionCard`). Each tool has a `ChangeNotifier` form state with `toJson`/`fromJson`, with the screen as a thin view. All strings are in the ARB. The old screens and their tests are deleted.

## Checklist
- ✅ Form-state object per tool (`PriceChangeForm`, `SplitForm`): `ChangeNotifier`, `toJson`/`fromJson`, round-trip and corrupt/partial JSON tests. Owned by the screen `State`, so it survives rotation and breakpoints (verified on the device in landscape).
- ✅ `CalculatorLayout`, `maxBodyWidth` 1040 for both tools. Results on the right in 2 columns (tested at 1280×800 list-detail).
- ✅ Live results, no Calculate button. Specific `EmptyState` hints.
- ✅ Validation as `errorText` on the field. Reset `TextButton` as the card's trailing action, enabled only when something differs from the defaults.
- ✅ Accessibility: labelled fields, hero semantics ("Change: up 12.5 percent"), arrows plus signs plus text next to colour, no overflow at 2.0× on 360×800 (both tools, both modes).
- ✅ Keyboard: `next` through the fields, `done` on the last one.
- ✅ Price change: both modes, remembered values per mode, chips in % mode, hero, `StatRow` with "To get back to start" (`recoveryPercent` added to the domain, with tests).
- ✅ Split: both modes, mode conversion (percent→ratio as is; ratio→percent by largest remainder, exactly 100.00), editable names (max 24), 2–20 shares, Split equally, allocation indicator, "Add to last share", donut with "Unallocated" slice, no donut over 100%, legend amounts add up to the total. `equalPercents` and `ratioToPercents` added, with tests.
- ✅ Tests: forms, domain, widgets (see below). Old screen tests removed.
- ✅ `flutter analyze` clean, `flutter test` passes, `flutter build apk --debug` OK.
- ✅ No hard-coded user strings, hex colours or font sizes in either tool.
- ✅ Pixel_10_Pro by hand: both tools in light and dark, typing with the keyboard (grouping as you type), mode switching, Split with 5 shares and a rename, rotation to landscape with values kept.
- ✅ 4 screenshots in `docs/prompts/reports/04/`.

## Commits
See `git log --oneline` for the `[04]` commits.

## Verification
- flutter analyze: No issues found
- flutter test: 396 passed, 0 failed
- flutter build apk --debug: ok
- Manual run: Pixel_10_Pro (only emulator running; shut down afterwards). Price change: loss in compare mode, % mode with the +10% chip, dark and light. Split: unbalanced percent mode (90%, "Add to last share" visible), ratio mode with 5 shares and a rename, dark. Landscape: list-detail, values kept.

Screenshots:
- `04/price-change-compare-loss-light.png`
- `04/price-change-percent-dark.png`
- `04/split-percent-unbalanced-light.png`
- `04/split-ratio-5-shares-dark.png`

## Decisions & deviations
- **Share row layout:** name line (dot, name field, remove button) above a value line (value field and right-aligned amount). Three fields on one line do not fit 296 dp of card width at 2.0× text. The amount uses `FittedBox.scaleDown`, so it shrinks rather than overflows.
- **Default share names** are stored as `null` and numbered by position ("Share N"), so they follow the row when a share is removed. The name field shows the default as real text.
- **`ResultHero`** got optional `valueColor`, `valueIcon`, `semanticsLabel` and `badge` (additive; the gallery is unchanged).
- **Programmatic value changes** (chips, reset, equal split, add-to-last, mode conversion) bump a `revision` that is part of the field keys, so fields re-read their value. Those fields lose focus; typing does not.
- Ratio→percent with all-zero parts falls back to equal percents; a share with an empty field counts as 0.
- Domain functions return `null` (not throw) when not computable: `recoveryPercent`, `ratioToPercents`.
- Split's hero equivalent is the donut: on a phone, the shares list pushes it below the fold (a 3-share list is about 1.1 screens). Price change's hero is visible without scrolling at 412×915 (tested).

## Known issues / follow-ups
- Quick chips wrap onto two lines on a phone (5 chips at the theme's chip padding). A tighter chip style in the theme would fit them on one line (prompt 05 or later).
- Split on a phone: consider a sticky mini-summary of the total/allocation if the review finds the donut too far down.
- Persistence of the form states is prompt 06 (`toJson`/`fromJson` are ready).
