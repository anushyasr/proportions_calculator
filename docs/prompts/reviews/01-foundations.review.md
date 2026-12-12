# Review 01 – Foundations & security

**Verdict:** Accepted, with one fix-up ([01a](../01a-number-locale.md)) for a correctness bug in number formatting.

## Verified by reviewer

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 68/68 pass |
| `flutter build apk --debug` | OK |
| `android/key.properties` untracked, still on disk | ✅ |
| `ios/Flutter/ephemeral/` untracked and ignored | ✅ |
| `domain/` has no Flutter imports | ✅ |
| Stock: V1 alone shows no result; 100 → 87.5 shows −12.50%, −12.50, 0.875× (Pixel_10_Pro) | ✅ |
| EMI: 10,00,000 @ 8.5% × 20 yr = 8,678.23, interest 1,082,775.76, total 2,082,775.76 (Pixel_10_Pro) | ✅ |
| App installs and runs on Pixel_Tablet | ✅ |

The code is good. The domain APIs are clean (sealed outcomes, integer cents for splits, exact last EMI instalment), the tests are meaningful, and the decisions are well explained. The jump to SDK 37 and AGP 9 is accepted.

## Findings

### 1. Signs lost and native digits shown in some locales (important → 01a)
`Intl.defaultLocale` is set to the device locale, and `_isZeroText` uses the regex `[1-9]` to decide whether to show a sign. I ran the formatters with different device locales:

| Device locale | `formatSignedPercent(5)` | `formatAmount(2500000)` | `formatSignedPercent(-3.1)` |
|---|---|---|---|
| en-US | +5.00% | 2,500,000.00 | −3.10% |
| en-IN | +5.00% | 25,00,000.00 | −3.10% |
| **mr-IN** | **५.००%** | **२५,००,०००.००** | **३.१०%** (loss shown without minus) |
| **bn-IN** | ৫.০০% | ২৫,০০,০০০.০০ | ৩.১০% |
| **ar-EG** | ٥٫٠٠% | ٢٬٥٠٠٬٠٠٠٫٠٠ | ٣٫١٠% |
| de-DE | +5,00% | 2.500.000,00 | −3,10% |

- A loss shown as a gain is a correctness bug.
- Native digits also don't match the Latin digits in the input fields.

Fix in 01a.

### 2. Tablet ignores the portrait lock (input for prompt 03)
On Pixel_Tablet the app runs in landscape: recent Android ignores orientation locks on large screens. The single column stretches the full 2560 px width. Prompt 03 must design for phone portrait, tablet portrait/landscape, and phone landscape, and should drop the orientation lock rather than rely on it.

### 3. Input UX (input for prompts 02–05)
- The numeric keyboard shows a `,` key, which the input filter ignores without any feedback.
- Inputs show `1000000` without grouping, while outputs show `1,000,000.00`.
- de-DE shows outputs with a decimal comma but accepts only `.` when typing.

### 4. Release signing without `key.properties` (input for prompt 11)
`signingConfigs.release` reads `key.properties` without a fallback. On a machine or CI runner without that file, the release build will fail. Handle this in prompt 11.

### 5. Owner action, still open
Change the keystore and key passwords: the old `key.properties` is still in the public git history.
