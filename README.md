# Proportions Calculator

Flutter app (Android + iOS; Android is the release focus) with four calculators:

- **Stock**: % change between two values, or the target value for a given %.
- **Split**: split a total by percentages or by ratio parts.
- **Proportions**: rule of three (A : B = C : D), solves the one missing value.
- **EMI**: loan EMI, totals, pie chart and repayment schedule.

## Run

```sh
flutter pub get
flutter run
```

## Test

```sh
flutter analyze
flutter test
```

Pure Dart logic lives in `lib/features/*/domain/` (no Flutter imports) and is unit tested under `test/features/`.

> Placeholder README; a full one comes later in the revamp.
