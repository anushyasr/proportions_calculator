# Review 02 – Design system, settings & number input

**Verdict:** Accepted. Three findings carry over into prompt 03, section A ("Carry-over fixes").

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 295/295 pass |
| `flutter build apk --debug` | OK |
| Phone (Pixel_10_Pro): light → dark switch live; settings screen; currency search ("yen" → JPY); JPY Auto = 0 decimals | ✅ |
| Phone: EMI in German style + JPY → `8.678 ¥`, `1.000.000 ¥`, `2.082.776 ¥` | ✅ |
| Phone: gallery in dark mode; all 5 number styles render, including the French narrow space | ✅ |
| Code: `AppNumberFormat`, `NumberCodec`, `SettingsController`/`SettingsScope` (reacts to locale changes) | ✅ well structured, good tests |

Strong work overall. The contrast adjustments and the fr_FR / de_CH decisions are accepted.

## Findings

### 1. `AppNumberField` with `initialValue` throws "setState() called during build" (important)
Reproduced with a widget test:
- A parent `StatefulWidget` builds `AppNumberField(initialValue: 5, onChanged: (v) => setState(...))`.
- On the first pump: `setState() or markNeedsBuild() called during build`, and the parent's value stays `null`.

Cause: `didChangeDependencies` → `_applyCodec` sets `_controller.text` → the listener `_onText` → `widget.onChanged` → the parent calls `setState` while still building.

Prompt 06 restores saved inputs through exactly this path, so it must be fixed now.

### 2. Currency symbol position in inputs
`AppNumberFormat` knows whether the symbol goes before or after the number (`symbolBefore`, `symbolSpace`). But `AppNumberField` takes a raw `prefix`/`suffix`, and the gallery always passes `€` as a prefix. The result is `€1.234.567,89` in German style, where it should be `1.234.567,89 €`. Callers need an easy, correct way to get the currency affix.

### 3. Settings polish (minor)
- "Decimal places" is indented more than the Currency / Number format rows above it.
- On a 412 dp-wide phone the decimals chips wrap: `4` drops onto a second line.
- The number-format picker shows only bare examples (`1.234.567,89`). Add a name to each, e.g. "German / European".

### Notes (no action)
- Typed negatives show an ASCII `-` in inputs, while outputs use `−`. Acceptable.
- About shows version `1.1.0 (1)`; fixed in prompt 11.
- Typing on the device wasn't exercised: my taps landed on the keyboard. The codec tests are thorough, and typing will be checked in the device review after 06.
