# Report 01 – Foundations & security

## Summary
Created `revamp/v2`, untracked secrets and generated iOS files, moved design sources to `design/legacy/`, modernised the toolchain (AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20, Java 17, SDK 37), migrated to `material_ui`, and restructured into feature folders with pure-Dart domain logic, formatters and 68 tests. The four screens now call the domain layer and the eight listed bugs are fixed.

## Checklist
- A1 branch + first commit `[01] Add revamp prompts`: ✅
- A2 `android/key.properties` untracked, still on disk, contents never printed: ✅
- A3 `ios/Flutter/ephemeral/` untracked; `Flutter/ephemeral/` added to `ios/.gitignore`: ✅
- A4 design files `git mv`'d to `design/legacy/` (nothing referenced them; `assets/` is gone): ✅
- A5 pubspec description, template comments, `cupertino_icons` removed (unused): ✅
- A6 README placeholder: ✅
- B1 `sdk: ^3.14.0` (same as `flutter create`): ✅
- B2 `analysis_options.yaml` with flutter_lints 6 + the 6 requested rules: ✅
- B3 `material_ui` migration: ✅ done (see decisions)
- B4 Android toolchain: ✅ (see decisions). `applicationId`/`namespace` untouched.
- B5 version unchanged (`1.1.0+1`): ✅
- C structure, domain APIs, formatters, `intl` added, formatter tests for en_US and en_IN: ✅
- D1–D8 bug fixes: ✅ (D8 grouping verified on EMI/Proportions; Split uses the same helper)
- E1 `widget_test.dart` deleted; E2 domain tests; E3 smoke test; E4 Stock regression test: ✅
- `grep -r "package:flutter" lib/features/*/domain` returns nothing: ✅
- Nothing pushed; all commits prefixed `[01]`: ✅

## Commits
See `git log --oneline develop..revamp/v2`.

## Verification
- flutter analyze: No issues found.
- flutter test: 68 passed, 0 failed.
- flutter build apk --debug: ok.
- Manual run (`Pixel_10_Pro`, en_US locale): D1 V1 only shows no result; D2 V1 (100) kept after switching to Target % Mode; D3 `2:4=5:?` shows `10`; D4 `0:5=0:?` shows the "can't solve" message; D5 0% / 25 lakh / 5 yr gives EMI 41,666.67 and a pie chart; D6 payments icon shown; D7 Yr→Mo toggle recalculates (500,000.00) without error; D8 grouped output (2,500,000.00). The en_IN grouping is covered by unit tests only, not on the device.

## Decisions & deviations
- **material_ui:** `material.dart` is deprecated in Flutter 3.50.1 in favour of `package:material_ui` (1.13.0, a published package with an official `dart fix --apply --code=migrate_design_widgets`). Treated as the stable path and migrated all imports; no lint ignore needed.
- **SDK 37:** installed platforms are 35, 36, 37.0; 37.0 is a non-preview release (`PreviewSdkInt=0`), so `compileSdk`/`targetSdk` = 37. This exceeds Google Play's requirement (API 36 for updates from Aug 2026). The build works with AGP 9.3.1. Reduce `targetSdk` to 36 if 37 behaviour changes cause trouble on device.
- **Gradle:** kept Groovy. As in the Flutter 3.50.1 template, `android.newDsl=false` and `android.builtInKotlin=false` are set; Gradle prints a warning that the Kotlin Gradle plugin should move to built-in Kotlin in future Flutter versions. Dropped the obsolete `enableR8` and `enableJetifier` flags. Java 17 and `kotlin { compilerOptions }` follow the template.
- **EMI reference (8678.23):** checked with an independent Decimal-precision (50 digits) evaluation of P·r(1+r)^n/((1+r)^n−1), giving 8678.2323336553…. Public calculators quote about ₹8,678 for ₹10 lakh at 8.5% over 20 years, e.g. [stockcalc.in](https://stockcalc.in/calculator/emi/10-lakh-home-loan-emi) and [numerral.com](https://www.numerral.com/loan-calculators/home-loan-emi/10-lakh); their total interest (₹10,82,720–₹10,82,776) matches ours (1,082,775.76).
- **EMI maths:** no intermediate rounding. The last instalment pays the remaining balance so the closing balance is exactly 0. `log1p`/`expm1` are hand-written (Dart has none) so very small rates stay accurate.
- **Split:** amounts are integer cents (`amountCents`), so the sum is exactly checkable. Percent mode applies largest-remainder only when balanced; unbalanced amounts are each rounded on their own.
- **Empty fields:** Stock/EMI/Proportions treat empty as "missing"; Split treats empty as 0 as before. EMI needs the rate field filled (a typed 0 works).
- Small UI additions the prompt didn't list: message when Target % < −100, and when EMI tenure exceeds 600 months.
- `dart format` was run over `lib/` and `test/`, so the diff touches formatting in the moved screens.
- Signed percent/amount use a real minus (U+2212) and no sign for zero.

## Known issues / follow-ups
- The full-schedule `DataTable` builds every row eagerly: a 600-month tenure is slow and will jank. Replaced in prompt 04 (lazy list, yearly view via `scheduleByYear`).
- `android/key.properties` was committed in earlier history: the owner must rotate those credentials (history still holds the old file).
- Tenure in the EMI screen takes whole numbers only (unchanged).
- Android's Kotlin Gradle plugin warning (see above) will need a migration in a later Flutter release.
- `ios/` was not built or tested (out of scope).
