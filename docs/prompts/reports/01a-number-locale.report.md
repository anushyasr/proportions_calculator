# Report 01a – Number formatting for non-Latin-digit locales

## Summary
Added `resolveFormatLocale` (`core/format/format_locale.dart`), used in `main.dart` for `Intl.defaultLocale`. It keeps Latin-digit locales, maps native-digit locales to `en_<COUNTRY>` or `en`, and falls back to `en` for unsupported ones. The sign in `formatSignedPercent` and `formatSignedAmount` is now decided from the number rounded to 2 decimals, not from the formatted text.

## Checklist
- ✅ Pure-Dart locale resolver in `core/format/`. Latin digits are detected by formatting `0` with the candidate locale (no reliance on `ZERO_DIGIT`).
- ✅ Used in `main.dart`.
- ✅ Sign logic fixed (`_roundsToZero`, based on `toStringAsFixed`); `-0.001` → `0.00%`.
- ✅ Table-driven tests in `test/core/format/format_locale_test.dart` for all 10 locales: resolved locale, Latin-only digits, sign checks, exact strings for en-US, en-IN, mr-IN, de-DE. Extra: junk tags never throw, defaultLocale integration, rounding-to-zero amount.
- ✅ analyze / test / build OK.
- ⚠️ Manual check on `Pixel_10_Pro`: done with the **per-app** locale set to mr-IN (`adb shell cmd locale set-app-locales`), not the system language. Changing system locale from adb didn't take effect. The Flutter locale seen by the app is the same. Stock screen showed `−12.50%`, `100.00`, `−12.50`, `0.875×` in Latin digits. Locale reset to en-US afterwards.

## Commits
- `[01a] Add reviewer docs`
- `[01a] Resolve Latin-digit format locale, fix sign logic`
- `[01a] Add report`

## Verification
- flutter analyze: no issues
- flutter test: 81 passed
- flutter build apk --debug: ok
- Manual run: Pixel_10_Pro, mr-IN per-app locale, 100 → 87.5 shows −12.50%.

## Decisions & deviations
- intl has no `de_DE`/`fr_FR` entries, so they resolve to `de`/`fr` (same formatting); `en-XA` is unsupported and resolves to `en`; `haw-US` → `haw` (Latin digits). Test expectations reflect that.
- bn-IN → `en_IN`, ar-EG → `en` as specified.
- Per-app locale used for the manual check (see above).

## Known issues / follow-ups
- Rounding check is fixed at 2 decimals, matching the helpers; prompt 02's decimals setting will need to pass the digits through.
