# Report 07 – New tools, set 1 (trading) + review-06 fixes

## Summary
Added Average price, Profit & loss and Position size (pure-Dart domain with sealed outcomes, JSON-capable form objects, live screens on `CalculatorLayout`, ARB strings, registered under Trading after Price change). Fixed all six review-06 findings. Shared additions: `MoreOptions`, `UnitNumberField` (% | amount toggle), `focusNextTextField`, and a "See result" pill in `CalculatorLayout`.

## Checklist
- ✅ Three tools: domain, sealed outcomes, unit tests; every example matches to the cent (tests assert them).
- ✅ Forms with `toJson`/`fromJson`, round-trip and corrupt/partial JSON tests.
- ✅ Screens: live results, specific hints, field errors, Reset trailing and enabled only when changed, next/done chain.
- ✅ Hero visible on 412×915 (widget tests; on device for all three); no overflow at 2.0× on 360×800; two columns at 1280×800.
- ✅ Registry order Price change, Average price, Profit & loss, Position size; ids, ARB title/description/keywords.
- ✅ No hard-coded strings or hex colours.
- ✅ D1 home header; D2 Loan sub-line (two lines on purpose); D3 "Interest as % of loan" / `108%` and equal-height tiles in `StatRow`; D4 one settings button on expanded width; D5 keyboard next; D6 "See result" pill (Split, Average price).
- ✅ analyze clean, `flutter test` 708 pass, `flutter build apk --debug` OK.
- ✅ Manual check on `Pixel_10_Pro` (light + dark): Average (both modes), P&L long/short with tax, Position size with target, home Trading chip, Loan hero and tiles, keyboard next in Average and Loan. 7 screenshots in `reports/07/`. `Pixel_Tablet` was not started (see follow-ups). `README.md` untouched.

## Commits
See `git log --oneline` for `[07]` commits.

## Verification
- flutter analyze: no issues
- flutter test: 708 passed
- flutter build apk --debug: ok
- Manual run: `Pixel_10_Pro`; examples reproduced: average 46.67 / 150 / 7,000.00; buy 66.6667, 67 whole, 45.99; net +489.50 (9.78%), with 20% tax +391.60; short +489.50 (8.90%), break-even 54.89; 50 units, 25.00%, 1 : 3.00.

## Root causes
- **D1 header:** with one-line headline (wide screens) the expanded height (52 dp) equalled the collapsed height (56 dp), so the header always looked collapsed. Expanded is now at least `kToolbarHeight + 16`. Not reproducible in tests with the test font; a test pins expanded > collapsed.
- **D5 next key:** the field's clear (✕) button and other buttons are focus stops, so "next" landed on them and closed the keyboard. `AppNumberField` (and Split's name field) now use `focusNextTextField`, which jumps to the next text field in reading order. Confirmed by hand on Loan and Average price.

## Decisions & deviations
- Prices/quantities/fees accept up to 4 decimals (forex, crypto); results still use the Settings decimals.
- P&L stores entry/exit prices and fees (not buy/sell), so switching Long/Short keeps typed values in trade order.
- Tax tile and "and X tax" appear only when tax is actually charged (not for a loss).
- Position size with a wrong-side target keeps the size and puts the error on the Target field.
- Pill measures the first 120 dp of the results block, so it shows when the hero is not fully visible; it reads the window's own keyboard inset (a Scaffold hides it from the body).
- `StatRow` now uses `IntrinsicHeight` rows (all tools).
- With "More options" open on P&L, the hero can sit below the fold (collapsed default is visible).

## Known issues / follow-ups
- `Pixel_Tablet` not run (the prompt asks for the phone; tablet is covered by widget tests at 1280×800 and 800×1280). The header fix (D1) should be rechecked on the tablet at the next device review.
- New shared widgets (`MoreOptions`, `UnitNumberField`, the pill) are not in the component gallery.
