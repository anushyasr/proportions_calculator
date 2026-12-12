# Prompt 01 – Foundations & security

Read `docs/prompts/README.md` first: it covers the workflow, ground rules and report template.

## Context

This is a Flutter app (Android + iOS, Android is the release focus) with four calculators, each shown as a tab:

| Tab | File today | What it does |
|-----|-----------|--------------|
| Stock | `lib/screens/stock_movement_screen.dart` | % change between two values, or the target value from a % |
| Split | `lib/screens/share_allocator_screen.dart` | Splits a total by percentages or by ratio parts |
| Proportions | `lib/screens/proportions_screen.dart` | Rule of three: A : B = C : D, solves the one missing value |
| EMI | `lib/screens/emi_calculator_screen.dart` | Loan EMI, totals, pie chart, amortisation table |

All the calculation logic lives inside `State.build()` / `setState`, and nothing is tested. This prompt prepares the codebase for a full UI redesign in later prompts.

**Out of scope:** visual redesign, new colours or fonts, new navigation, persistence, icons or store assets. Leave the screens looking roughly as they do now. Only change the UI where a task below says so.

## Tasks

### A. Branch & repo hygiene

1. Create branch `revamp/v2` from `develop`. Your first commit adds the untracked `docs/prompts/` folder as it is (`[01] Add revamp prompts`).
2. **Signing secrets:** `android/key.properties` is already listed in `.gitignore` but is still tracked. Untrack it with `git rm --cached android/key.properties` and keep the local file. Never print its contents. (The owner will rotate the credentials separately. That isn't your task.)
3. `ios/Flutter/ephemeral/` is generated, but some of it is tracked. Untrack it and make sure `ios/.gitignore` covers it.
4. Move the design sources out of `assets/` into `design/legacy/`, keeping their file names: `*.psd`, `featureScreen.png`, `ProportionsCalculator-*.png`, `Screenshot_*.png`. They are not app assets. Use `git mv`.
5. `pubspec.yaml`:
   - Replace `description: A new Flutter project.` with a real one-line description.
   - Remove the template comments.
   - Remove `cupertino_icons` if nothing uses it.
6. `README.md`: short placeholder covering what the app is, how to run it, and how to run the tests. It will be rewritten in prompt 07.

### B. Toolchain

1. Set the Dart SDK constraint to the current stable, `sdk: ^3.14.0` (or whatever `flutter create` generates with Flutter 3.50.1).
2. Add `analysis_options.yaml`. None exists today. Use `flutter_lints` (latest) and also enable at least: `prefer_const_constructors`, `prefer_final_locals`, `avoid_print`, `require_trailing_commas`, `unawaited_futures`, `prefer_single_quotes`.
3. **Material import deprecation:** with Flutter 3.50.1, `flutter analyze` reports that `package:flutter/material.dart` is deprecated in favour of `package:material_ui/material_ui.dart`.
   - Check the official Flutter docs and pub.dev for the recommended migration.
   - If it's the stable recommended path, migrate all imports.
   - If it's still experimental or unstable, leave the imports as they are, add a single targeted `ignore` in `analysis_options.yaml` for that lint only, and explain why in the report.
4. Android:
   - Bring `compileSdk` / `targetSdk` up to the latest stable API level installed in the Android SDK on this machine, and at least what Google Play currently requires for app updates. Say in the report which level you chose and why.
   - Update AGP, Kotlin and the Gradle wrapper to the versions `flutter create` generates with Flutter 3.50.1. Keep Groovy unless the Flutter tooling requires migrating to Kotlin DSL.
   - Replace the hard-coded `JavaVersion.VERSION_11` with whatever the current Flutter template uses.
   - Don't change `applicationId` / `namespace`.
5. **Don't change the version** in `pubspec.yaml`. That's handled in prompt 08.

### C. Architecture

Restructure into feature folders. Pure Dart logic goes into `domain/`, and nothing under `domain/` may import Flutter.

```
lib/
  main.dart                 # bootstrap only (orientation lock, runApp)
  app.dart                  # MaterialApp + the existing bottom-nav shell
  core/
    theme/app_theme.dart    # current theme moved here unchanged
    format/number_format.dart
  features/
    stock_change/{domain,presentation}/
    split/{domain,presentation}/
    proportion/{domain,presentation}/
    emi/{domain,presentation}/
test/
  features/<feature>/domain/*_test.dart
  app_smoke_test.dart
```

Delete the old `lib/screens/` and `lib/theme.dart` once everything has moved.

#### Domain APIs

Make the result types immutable classes, and use sealed classes (or a similar pattern) for "valid result vs. reason it can't be computed". Don't use `Map<String, dynamic>`. The exact names are your call. The behaviour below is what matters.

**stock_change**
- `compare(initial, current)` returns absolute change, % change and multiplier. `initial` must be > 0, and `current` must be ≥ 0 **and provided**.
- `fromTargetPercent(initial, percent)` returns the target value plus the same fields. `percent` may be negative but not below −100.

**split**
- `byPercent(total, percents)` returns an amount per share, the sum of the percents, and the remaining percent (100 − sum). Also return `isBalanced` (within 0.01).
- `byRatio(total, parts)` returns an amount per share, and each share's % of the total.
- **Rounding:** amounts are money. Round each to 2 decimals so that the rounded amounts **add up exactly to the rounded total** (largest-remainder method). In percent mode this applies only when the split is balanced.
- Reject: total ≤ 0, any negative share, all-zero shares, fewer than 2 shares.

**proportion**
- `solve(a, b, c, d)` for A : B = C : D, i.e. A·D = B·C. Exactly one argument is `null` (missing), and the function returns its value.
- **0 is a valid input.** "Missing" means the field is empty, not that it is zero.
- If solving needs a division by zero, return a "can't solve" reason; don't return `Infinity` or `NaN`.
- Return distinct reasons for too few values and for all four filled.

**emi**
- `calculate(principal, annualRatePercent, months)` returns the EMI, total interest, total payment and the monthly schedule (month, opening balance, principal part, interest part, closing balance).
- **0% interest is valid:** EMI = principal / months.
- Adjust the last instalment so the closing balance is exactly 0. Make sure the schedule never ends with a tiny negative or positive remainder.
- `scheduleByYear(schedule)` returns yearly totals (principal paid, interest paid, closing balance), for the redesigned table in prompt 04.
- Reject: principal ≤ 0, rate < 0, months < 1, months > 600.

#### Number formatting (`core/format/number_format.dart`)
- Add `intl`.
- Provide helpers to format:
  - an amount (2 decimals, grouping separators, from the device locale),
  - a signed percent (`+12.50%`, `−3.10%`),
  - a multiplier (`1.250×`),
  - a "plain" number with up to N decimals and no trailing zeros (`10`, `2.5`, `3.1416`).
- Use the device locale. If `en_IN` is supported, Indian grouping (`25,00,000.00`) should come out automatically. Don't add a currency symbol yet: currency becomes a setting in prompt 02.
- Unit-test these helpers with `en_US` and `en_IN`.

### D. Wire the screens to the domain (minimal UI change)

Each screen keeps its current layout but calls its domain function and formats output with the helpers above. Fix these user-visible bugs as you go:

1. **Stock:** typing only V1 currently shows **−100.00%** in red, because the empty V2 is read as 0. Show no result until the inputs are valid.
2. **Stock:** switching between "Compare Values" and "Target % Mode" currently clears every field. Keep V1 when switching.
3. **Proportions:** trailing zeros are only partly trimmed (`10` shows as `10.000`). Use the plain-number formatter.
4. **Proportions:** a typed `0` counts as empty. Use the new domain rules, and show the "can't solve" message when it applies.
5. **EMI:** 0% interest currently shows nothing. It must calculate.
6. **EMI:** the principal field uses `Icons.attach_money` (`$`). Replace it with a currency-neutral icon such as `Icons.payments_outlined`.
7. **EMI:** the Yr/Mo toggle calls `_calculate()` (which itself calls `setState`) inside `setState`. Remove the nested call.
8. **All screens:** results use the new formatters, so you get grouping separators.

Leave the full-schedule `DataTable` as it is: it gets redesigned in prompt 04. Mention its performance with long tenures as a known issue in the report.

### E. Tests

1. Delete `test/widget_test.dart`. It refers to a class that no longer exists, so `flutter test` doesn't even compile.
2. Domain unit tests for every rule in section C, including edge cases (zeros, negatives, rounding, large values, invalid input). Cover at least these:
   - EMI: principal 1,000,000, 8.5% p.a., 240 months gives EMI ≈ **8678.23**. Check this against an independent source and give the source in the report.
   - EMI: 0% case, and the schedule's final balance is exactly 0.
   - EMI: `scheduleByYear` totals equal the monthly totals.
   - Split: 100 split by percent [33.33, 33.33, 33.34], and 100 split by ratio [1, 1, 1]. The rounded amounts add up to exactly 100.00.
   - Proportion: each of the 4 positions solved; a 0 input; division-by-zero.
   - Stock: compare, target %, −100% boundary, and the missing-V2 case.
3. `test/app_smoke_test.dart`: the app starts, all 4 tabs are present, and tapping each tab shows its screen.
4. One widget regression test: on the Stock screen, entering only V1 shows no % result.

## Acceptance criteria

- [ ] On `revamp/v2`, commits prefixed `[01]`, nothing pushed.
- [ ] `android/key.properties` untracked but still on disk. `ios/Flutter/ephemeral/` untracked and ignored.
- [ ] Legacy design files are in `design/legacy/`, and `assets/` no longer holds them.
- [ ] Folder structure as in section C. `domain/` has no Flutter imports (`grep -r "package:flutter" lib/features/*/domain` returns nothing).
- [ ] `flutter analyze`: 0 errors and 0 warnings. Any remaining infos are listed and explained.
- [ ] `flutter test`: all pass. Report the number of tests.
- [ ] `flutter build apk --debug` succeeds.
- [ ] App launches on the `Pixel_10_Pro` emulator, and each of the 8 bug fixes in section D is checked by hand.
- [ ] Report written to `docs/prompts/reports/01-foundations.report.md` and committed.
