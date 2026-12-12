# Prompt 01a – Fix number formatting for non-Latin-digit locales

Read `docs/prompts/README.md` (workflow, report template) and `docs/prompts/reviews/01-foundations.review.md` (finding 1) first. Work on `revamp/v2` with commits prefixed `[01a]`. Your first commit adds all of the reviewer's uncommitted files under `docs/prompts/` as they are (`[01a] Add reviewer docs`).

## Problem

`main.dart` sets `Intl.defaultLocale` to the device locale. `core/format/number_format.dart` decides whether to show a sign by checking the **formatted text** with `[1-9]`. With the phone set to Marathi, Bengali or Arabic:

- the digits come out in the native script (`२५,००,०००.००`), which doesn't match the Latin digits typed into the inputs;
- **no sign is shown at all**, so `formatSignedPercent(-3.1)` shows as `३.१०%`. A loss looks like a gain.

## Required behaviour

1. **Always use Latin digits (0–9)** in formatted output, whatever the device locale.
2. **Keep the locale's grouping and decimal style** when it uses Latin digits. For example: en-US `2,500,000.00`, en-IN `25,00,000.00`, de-DE `2.500.000,00`.
3. If the device locale uses non-Latin digits, use `en_<COUNTRY>` when intl supports it, otherwise `en`. Examples: mr-IN → en_IN (`25,00,000.00`), bn-IN → en_IN, ar-EG → en.
4. Locales intl doesn't support at all (for example `xx-YY`) fall back to `en`. Nothing may throw.
5. Decide the sign from the **number**, rounded to the decimals actually shown, not from the formatted text. A value that rounds to zero shows no sign and no minus (`0.00%`, not `−0.00%`).

## Tasks

1. Add a pure-Dart function in `core/format/` that turns a device locale tag (for example `mr-IN`) into the intl locale used for formatting, following rules 1–4. Its name is your call. You can detect "uses Latin digits" from intl's number symbols (`ZERO_DIGIT`) or by formatting `0`; pick one and say which in the report.
2. Use it in `main.dart` to set `Intl.defaultLocale`.
3. Fix the sign logic in `formatSignedPercent` and `formatSignedAmount`, per rule 5.
4. Tests, table-driven, in `test/core/format/`. For each of `en-US`, `en-IN`, `mr-IN`, `bn-IN`, `ar-EG`, `de-DE`, `fr-FR`, `haw-US`, `en-XA`, `xx-YY`:
   - check the resolved locale;
   - check that `formatAmount(2500000)`, `formatSignedPercent(5)`, `formatSignedPercent(-3.1)`, `formatSignedPercent(-0.001)` and `formatPlain(2.5)` contain only Latin digits and the expected sign.

   Write the exact expected strings for en-US, en-IN, mr-IN and de-DE.

## Out of scope

A user setting for number format (that's prompt 02), and changes to input parsing.

## Acceptance criteria

- [ ] `flutter analyze` clean, `flutter test` passes, `flutter build apk --debug` OK.
- [ ] Manual check on `Pixel_10_Pro` with the system language switched to Marathi (मराठी): the Stock screen shows `−12.50%` for 100 → 87.5, in Latin digits. Switch the language back to English afterwards.
- [ ] Report at `docs/prompts/reports/01a-number-locale.report.md`, committed.
