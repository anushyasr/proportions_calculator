# Report 02 – Design system, settings & number input

## Summary
Added the design system (tokens, light/dark themes, bundled Inter, tabular figures), ARB-based l10n, persisted settings (theme, currency, number format, decimals), an immutable `AppNumberFormat`, a pure-Dart `NumberCodec` behind a new `AppNumberField`, eight shared components and a debug-only component gallery. The four existing screens now use theme tokens and `context.numberFormat` (dark mode works; currency and number-format settings take effect). The global `Intl.defaultLocale` approach is gone.

## Checklist
- ✅ A. Tokens & themes in `lib/core/theme/` (`AppColors` extension, `AppTheme.light/dark`, spacing/radii, typography). Component themes for every listed widget. Grep for `Color(0x` / `Colors.x` outside `core/theme` finds nothing.
- ✅ A. Contrast test (22 pairs × 2 themes). Two values adjusted, see below.
- ✅ A. Inter variable TTF bundled (`assets/fonts/`), licence registered via `LicenseRegistry`; no `google_fonts`. Tabular figures baked into every text style plus a `.tabular` extension.
- ✅ B. `flutter_localizations` + `gen-l10n` (`l10n.yaml`, `lib/l10n/app_en.arb`, output in `lib/l10n/`, committed). App name is one constant (`core/app_info.dart`).
- ⚠️ B. New strings are in the ARB, except the debug-only gallery (hard-coded English, developer tool).
- ✅ C. `SettingsController` (ChangeNotifier + `shared_preferences`), `SettingsScope` (InheritedWidget), loaded before `runApp`. No state-management package.
- ✅ C. Currency picker (searchable bottom sheet, 100 currencies incl. every Auto target), number-format picker, decimals chips, live preview, About (name, version via `package_info_plus`, licences, privacy line), debug-only gallery entry.
- ✅ C. `AppNumberFormat` in `core/format/`: amount, currency amount, signed amount, signed percent, percent, multiplier, plain, parse. Latin digits and value-based signs kept.
- ✅ D. `AppNumberField` + `NumberCodec` (grouping while typing, caret, decimal key, paste, negatives, max decimals, min/max messages, prefix/suffix, clear button, `double?` value, keyboard type/actions).
- ✅ E. `SectionCard`, `ResultHero`, `StatTile`/`StatRow`, `ChangeBadge`, `ChoiceSegment<T>`, `InlineMessage`, `DonutChart` + `DonutLegend`, `EmptyState`.
- ✅ E. Gallery shows every component and state, plus `AppNumberField` in all 5 styles + Auto.
- ✅ F. MaterialApp uses new themes, `themeMode`, delegates; settings icon in the app bar; the 4 screens use tokens and `AppNumberFormat`; layout unchanged; old `AppTheme` constants deleted. The stock gain/loss chip is now a `ChangeBadge` (adds an arrow icon).
- ✅ G. All listed tests (see Verification).
- ⚠️ Manual checks on `Pixel_10_Pro`: only partly done (see Verification).

## Commits
- `[02] Design system, settings, number input, shared components`
- `[02] Add report`

## Verification
- flutter analyze: no issues
- flutter test: 295 passed, 0 failed (was 81)
- flutter build apk --debug: ok
- Acceptance grep for hex colours / `Colors.*` outside `core/theme`: empty.
- Manual run, `Pixel_10_Pro` (already running; no second emulator started): app launches, Inter renders, light theme and the settings screen look right; switching to Dark in Settings works live, preview line `$1,234,567.89 · +12.50%` shown; theme set back to System afterwards.
- **Not done by hand** (covered only by unit/widget tests): currency Auto/None/EUR/JPY on the device, each number style on the EMI result, `AppNumberField` in the gallery in Indian and German styles, airplane-mode run (no network code or runtime font fetching exists, fonts are bundled assets). Please check these in the gallery. One fix made after the device run (section-card title padding in `SectionCard`) was not re-checked on the device.

## Decisions & deviations
- **Colours changed** (contrast < 4.5 on own container): light `gain` `#12805C` → `#117C59` (4.29 → 4.52); light `loss`/`error` `#C8312F` → `#C5302E` (4.42 → 4.53). Everything else is as specified. `error` = `loss` in both themes. Added tokens: `neutral`/`neutralContainer` (= onSurfaceVariant / raised) for zero change.
- **fr_FR grouping:** kept intl's narrow no-break space (U+202F), the correct CLDR character, which never wraps. The codec treats U+202F, no-break space and plain space as group separators when pasting, so `1 234,5` pastes correctly. Inter has no guarantee for that glyph; I did not verify it renders on the device (Android falls back to another font if missing).
- **de_CH** uses intl's ASCII apostrophe `'`; the paste path also accepts `’`.
- intl has no `de_DE`/`fr_FR` locale data, so those styles resolve to `de`/`fr` (same output).
- **Currency Auto** uses my own region→currency table (~110 regions); intl's number symbols only cover 22 regions, so it couldn't satisfy ja-JP/mr-IN. Currency names are hand-written English (intl exposes none); symbols and standard digits come from intl.
- **Number-format Auto for currency spacing:** letter symbols (CHF, KWD) get a no-break space.
- **Negative output** uses `−` (U+2212) for all negatives, including plain `amount` (was ASCII `-`). Parsing accepts both.
- **Decimal key rule:** typed `.` or `,` is the decimal in comma styles; typed `,` is ignored in dot styles. For *pasted* text the decimal separator is inferred (e.g. `12,5` → 12.5 in a `.` style, `1,234` → 1234).
- Backspace over a group separator deletes the digit before it; the caret lands right after the digit, before the separator.
- Integer digits are capped at 15 so a `double` stays exact.
- `context.numberFormat` falls back to defaults when there is no `SettingsScope` (existing widget tests need no scope). Existing tests changed only in their wrapper (`testApp` adds delegates, `FinancialCalculatorApp` now takes `settings`).
- `lib/l10n/app_localizations*.dart` is excluded from analysis (generated code uses deprecated `flutter_localizations` delegates); the app builds its own delegate list with `material_ui`'s `GlobalMaterialLocalizations`.
- Orientation lock left in `main.dart` (out of scope).
- Percent output stays at 2 decimals; the decimals setting only affects amounts (as specified).
- Bottom navigation left as `BottomNavigationBar` (themed).

## Known issues / follow-ups
- Existing screens still use plain `TextField`s with a `.`-only filter, so in German/French styles results show commas but input needs `.` until 04/05 swap in `AppNumberField`.
- Settings decimals chip row wraps `4` onto a second line on a phone with Auto label; cosmetic.
- Gallery strings are not in the ARB.
- New packages: `shared_preferences 2.5.6`, `package_info_plus 10.2.2`, `flutter_localizations` (SDK). Font: Inter 4.1 variable (SIL OFL).
- Version shown in About is still `1.1.0 (1)` (pubspec), to be fixed in prompt 11.
