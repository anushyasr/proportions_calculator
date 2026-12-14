# Report 09 – New tools, set 2 (investing & everyday)

## Summary
Added CAGR, Compound interest, Recurring investment (SIP) and Percentage, bringing the app to 11 tools. The Loan's tenure field and yearly bars are now shared core widgets, and the three carry-overs from review 08 are done. As the prompt asked, there was no device run and there are no screenshots.

## Checklist
- ✅ Four tools in the registry, in the stated order, with category, keywords, form, summary, Reset, History, Save, Share and Copy.
- ✅ A1 `errorTooLarge` everywhere; `ruleTooLarge` and `priceChangeEmptyHuge` removed.
- ✅ A2 One evaluate function per new tool (`evaluateCagr`, `evaluateCompound`, `evaluateRecurring`, `evaluatePercentage`), used by screen and summary.
- ✅ A3 Results above 1e15 or not finite show the too-large message.
- ✅ A4 `YearBars` in core; Loan unchanged (its chart tests pass as before); two segments with legend for the growth charts.
- ✅ A5 `TenureField` shared; 100 years for the new tools, Loan keeps 50.
- ✅ B–E Inputs, rules, results and formulas; see deviations for two display points.
- ✅ F1 footnote, F2 record before replacing from History, F3 doc comment.
- ✅ G1–G7 tests. Worked examples are checked in the domain, on screen and in the share text.
- ✅ `flutter analyze` clean, tests pass, debug APK builds.

## Commits
See `git log --oneline --grep "^\[09\]"`: one code commit and this report.

## Verification
- flutter analyze: no issues
- flutter test: 816 passed, 0 failed
- flutter build apk --debug: ok
- Manual run: none (per the prompt).

## Decisions & deviations
- **Gains and interest are the difference of the two figures as shown.** For SIP with 10% step-up the exact gains are 730,917.656, which would display as .66; the prompt's table says 730,917.65, which is 1,687,163.13 − 956,245.48. The same rule applies to compound interest.
- **Percentage mode 3 is labelled "Y ± X%"**, because "Add / subtract" wrapped at 360 dp. Screen readers hear "Add or subtract X%".
- Percentage results use the decimals setting as a maximum, without trailing zeros, so they read "30" and "169.49" as in the examples (not "30.00").
- The Percentage sentence is the hero's sub-line, inside the result card.
- "See result" is enabled on all four tools; it only appears when the result is below the fold.
- The period field has its own label and error strings ("Period …"); Loan keeps its "Tenure …" strings.
- Older home-screen tests were updated for 11 tools and the new Investing chip (taller test windows, scrolling to chips).

## Screens to look at first in the device review after 10
1. Home at 412 dp: with the Investing chip the chip row now scrolls sideways, and "Loans" starts off screen.
2. Compound interest: the compounding dropdown next to the text fields (height and text style).
3. Recurring investment with "More options" open: the two timing labels in the segmented control, and the "See result" pill.
4. Growth chart, light and dark: contrast of the two segments, at 1 year and at 100 years.
5. Percentage: the three mode labels, and the long reverse-question tile.

## Known issues / follow-ups
- Layout tests cover each new screen with a valid result; empty and error states are not checked at every size.
