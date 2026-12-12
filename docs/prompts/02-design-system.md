# Prompt 02 – Design system, settings & number input

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md` (workflow, report template)
- `docs/prompts/decisions.md` (global audience, l10n, naming)
- `docs/prompts/reviews/01-foundations.review.md` (finding 3: input UX)

Work on `revamp/v2`, with commits prefixed `[02]`. Prompt 01a must be done first.

## Goal

Build the visual and formatting foundation that every later screen uses:
- design tokens and light/dark themes,
- bundled fonts,
- localisation setup,
- user settings (theme, currency, number format, decimals),
- a locale-aware number input field,
- a set of shared components, shown in a debug-only component gallery.

**Out of scope** (prompt 03 and later): new navigation or home screen, tool registry, responsive layouts, removing the orientation lock, redesigning the 4 tool screens, history or persistence of calculator inputs. The current bottom-nav shell stays for now. Add only a settings entry point to it (task F).

## A. Design tokens & themes

Put everything in `lib/core/theme/`. **No widget outside `core/theme` may use hex colours, `Colors.*` (except `Colors.transparent`) or raw font sizes.** Everything comes from `Theme.of(context)` or a `ThemeExtension`.

**Style direction:** calm, modern fintech. Neutral surfaces, one confident accent, numbers as the hero. No saturated full-width coloured app bar. App bars are surface-coloured. Flat, with depth from surface tones and thin outlines, not shadows.

### Colour tokens

Build a `ColorScheme` for each brightness from these values. Use a `ThemeExtension` (for example `AppColors`) for the tokens that `ColorScheme` doesn't have.

| Token | Light | Dark |
|---|---|---|
| background (`surface`) | `#F6F7FB` | `#0B0F19` |
| card (`surfaceContainerLowest`/`Low`) | `#FFFFFF` | `#121826` |
| raised/input (`surfaceContainer`) | `#EEF1F8` | `#1A2133` |
| outline | `#D9DEEA` | `#2A3247` |
| text primary (`onSurface`) | `#0E1525` | `#E8ECF5` |
| text secondary (`onSurfaceVariant`) | `#5B6478` | `#9AA3B8` |
| primary | `#2F54EB` | `#8EA6FF` |
| onPrimary | `#FFFFFF` | `#0A1A66` |
| primaryContainer / on | `#E5EAFF` / `#0F2280` | `#22336F` / `#DCE3FF` |
| gain / gainContainer | `#12805C` / `#DDF5EA` | `#4CD69B` / `#123A2C` |
| loss / lossContainer | `#C8312F` / `#FDE4E3` | `#FF8A80` / `#4A1A1A` |
| warning / warningContainer | `#A15C00` / `#FFF1D6` | `#FFB74D` / `#3D2A0A` |
| error | use `loss` | use `loss` |

**Chart palette** (8 series, used for splits and donuts; the same in both themes unless contrast fails): `#2F54EB`, `#12A3A3`, `#F59E0B`, `#8B5CF6`, `#EC4899`, `#10B981`, `#F97316`, `#64748B`.

**Gain/loss must never rely on colour alone.** Always pair the colour with a sign and/or an up/down arrow icon.

**Contrast test** (required): a unit test that checks WCAG contrast ≥ 4.5:1 for every text-on-background pair you actually use, in both themes:
- text primary and secondary on background, card and raised;
- onPrimary on primary;
- gain, loss and warning on card and on their own containers.

If one of my values fails, adjust it minimally and list the change in the report.

### Typography

- Bundle **Inter** (variable TTF, SIL OFL) under `assets/fonts/`. Register its licence with `LicenseRegistry`. Do **not** use `google_fonts` runtime fetching: the app must work fully offline.
- Map it onto the M3 `TextTheme`:

  | Role | Size / line height | Weight | Used for |
  |---|---|---|---|
  | displaySmall | 36/44 | 600 | result hero |
  | headlineSmall | 24/32 | 600 | |
  | titleLarge | 20/28 | 600 | app bar |
  | titleMedium | 16/24 | 600 | |
  | bodyLarge | 16/24 | 400 | |
  | bodyMedium | 14/20 | 400 | |
  | labelLarge | 14/20 | 500 | |
  | labelMedium | 12/16 | 500 | |

- **All numbers use tabular figures** (`FontFeature.tabularFigures()`). Provide a helper or text-style extension so numeric text gets them consistently.

### Shape & spacing

- Radii: cards 20, inputs 14, buttons 14, chips and segmented controls fully rounded.
- Spacing constants on a 4-pt scale: 4, 8, 12, 16, 20, 24, 32, 40.
- Minimum touch target 48 dp.
- Component themes: AppBar (surface colour, no elevation, no scroll tint colour change), Card, InputDecoration (filled with "raised", outline only on focus or error), FilledButton/OutlinedButton/TextButton, SegmentedButton, NavigationBar, Chip, Divider, SnackBar, BottomSheet, Dialog, ListTile, Switch.

## B. Localisation setup

- `flutter_localizations` plus `gen-l10n` with `l10n.yaml` and `lib/l10n/app_en.arb`. Output generated code into `lib/l10n/` (not the deprecated synthetic package).
- Every **new** string from this prompt goes in the ARB, with descriptions for placeholders.
- The 4 existing tool screens may keep hard-coded strings until they're redesigned in 04/05.
- The app name is in a single place, used by `MaterialApp.title` and the About section.

## C. Settings

Add `shared_preferences`.

Create a `SettingsController` (a `ChangeNotifier`, with persistence) and provide it with an `InheritedNotifier` (or similar). **No state-management package.** Settings load before the first frame, so there's no flash of the wrong theme.

| Setting | Options | Default |
|---|---|---|
| Theme | System, Light, Dark | System |
| Currency | **Auto** (from the device locale's region, e.g. en-GB → GBP; no region → no symbol) · **None** · a specific ISO 4217 currency | Auto |
| Number format | **Auto** (prompt 01a's resolution of the device locale) · `1,234,567.89` · `12,34,567.89` · `1.234.567,89` · `1 234 567,89` · `1'234'567.89` | Auto |
| Decimal places for amounts | Auto (the currency's standard digits: USD 2, JPY 0, KWD 3), 0, 1, 2, 3, 4 | Auto |

Notes:
- **Currency picker:** a searchable bottom sheet or full-screen list with code, symbol and English name. At least the ~40 most-traded currencies, plus every currency that Auto could resolve to for the locales intl supports. If intl exposes the full currency list, use it.
- **Number format:** each style maps to a fixed intl locale (for example en_US, en_IN, de_DE, fr_FR, de_CH). Make sure those locales really produce the separators shown, with Latin digits. Check `fr_FR`'s grouping character (narrow no-break space) and say in the report what you did about it.
- **Currency symbol position and spacing** follow the selected number-format locale's currency pattern.
- **Formatting API:** replace the global-`Intl.defaultLocale` approach with an immutable `AppNumberFormat` (pure Dart, in `core/format/`), built from settings plus the device locale. Widgets get it from context (for example `context.numberFormat`). It provides amount, currency amount, signed amount, signed percent, multiplier and plain number formatting, plus parsing (section D). Keep 01a's guarantees: Latin digits, and signs decided by value.

**Settings screen** (`lib/features/settings/`), with sections:
- **Appearance:** Theme.
- **Numbers & currency:** Currency, Number format, Decimal places. Show a live preview line, e.g. `Preview: $1,234,567.89 · +12.50%`.
- **About:** app name, version (via `package_info_plus`), open-source licences (`showLicensePage`), and a privacy line: "All calculations happen on your device. No data is collected."
- **Debug builds only:** "Component gallery".

## D. Number input field

This fixes review finding 3. Build `AppNumberField` in `lib/core/widgets/`, backed by a **pure-Dart codec** with thorough unit tests:

- Uses the active number format's decimal and grouping separators.
- **Groups as you type** (`1000000` → `1,000,000`, or `10,00,000` in Indian style), keeping the cursor in the right place when typing, deleting and pasting mid-string.
- **Decimal key:** whichever decimal key the keyboard has (`.` or `,`), treat it as the decimal separator when the style uses `,` for decimals. In `.`-decimal styles, a typed `,` is ignored. Never silently drop a decimal the user clearly meant.
- Options: `allowNegative`, `maxDecimals`, `min`/`max` (validation message, not blocking), prefix/suffix (currency symbol from settings, `%`, `×`, `yrs`), a clear (×) button when not empty, helper and error text.
- Exposes the parsed `double?` value (empty → `null`).
- Pasting `1,234.5` or `₹ 12,34,567` gives a sensible value or an error message; never a crash.
- Keyboard: `TextInputType.numberWithOptions(decimal: true, signed: allowNegative)`. `TextInputAction.next` moves to the next field; the last field uses `done`.

The codec has table-driven tests for all 5 number styles, covering typing, deleting a grouping separator, pasting, negatives, max decimals, and round-trip format → parse.

## E. Shared components

Put these in `lib/core/widgets/`. Each one is theme-driven, works in light and dark, and is accessible (semantics labels for icon-only buttons, and contrast as in section A).

- `SectionCard`: card with an optional title, trailing action and padding.
- `ResultHero`: label plus a big number (displaySmall, tabular), an optional sub-line, and a **copy** button (copies the plain formatted value and shows a SnackBar "Copied").
- `StatTile` / `StatRow`: small label plus value. 2–4 per row, which wrap to the next line rather than overflow at large text sizes.
- `ChangeBadge`: a signed % or amount in a gain/loss/neutral container, with an arrow icon.
- `ChoiceSegment<T>`: the themed segmented control used for modes.
- `InlineMessage`: info, warning or error banner, with icon and text.
- `DonutChart`: a simple custom-painted donut that takes values and chart-palette colours, with an optional centre label. A legend widget goes with it. Animate on value change (≤ 250 ms). Respect "reduce motion" (`MediaQuery.disableAnimations`).
- `EmptyState`: icon plus a one-line hint, e.g. "Enter values to see the result".

**Component gallery** (debug only): one scrollable screen showing every component, in every variant and state (empty, filled, error, gain, loss, neutral), including `AppNumberField` in each number style. I'll use it to review the design on the emulators.

## F. Apply to the current app (minimal)

- `MaterialApp` uses the new light and dark themes and `themeMode` from settings, plus localisation delegates.
- Add a settings icon button to the current app bar that opens the Settings screen.
- The 4 existing screens: replace the hard-coded colours and `AppTheme.*` constants with theme tokens, so they look right in **dark mode**. Switch their results to `AppNumberFormat` from context, so the currency and number-format settings take effect. **Don't** change their layout, and don't swap in `AppNumberField` yet (that's prompts 04/05).
- Delete the old `AppTheme` colour constants once nothing uses them.

## G. Tests

- Contrast test (section A).
- `AppNumberFormat`: every style × amount / currency / signed percent / plain, plus currency Auto resolution (en-US → USD, en-GB → GBP, ja-JP → JPY with 0 decimals, de-DE → EUR, mr-IN → INR, bare `en` → none).
- Codec tests (section D).
- `SettingsController`: defaults, persistence round-trip, and a corrupted stored value falls back to the default.
- Widget tests:
  - `AppNumberField` grouping while typing.
  - Settings: changing the theme switches `Theme.of(context).brightness`.
  - The gallery builds without overflow at `TextScaler.linear(2.0)` on a 360×800 screen.
- All existing tests still pass.

## Acceptance criteria

- [ ] `flutter analyze` clean, `flutter test` passes (report the count), `flutter build apk --debug` OK.
- [ ] `grep -rnE "Color\(0x|Colors\.[a-z]" lib --include=*.dart | grep -v "lib/core/theme"` finds nothing except `Colors.transparent`.
- [ ] Fonts are bundled and the app works in airplane mode.
- [ ] On `Pixel_10_Pro`, checked by hand:
  - light/dark/system switching;
  - currency Auto, None, EUR and JPY;
  - each number style on the EMI result;
  - `AppNumberField` in the gallery, in Indian and German styles.
- [ ] Report at `docs/prompts/reports/02-design-system.report.md`, committed. It includes the final colour values (if changed) and the new packages with their versions.
