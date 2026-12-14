# Stock & Finance Calculator

[![CI](https://github.com/anushyasr/proportions_calculator/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/anushyasr/proportions_calculator/actions/workflows/ci.yml)

A Flutter app with 11 calculators for stocks, investing, loans and everyday maths, for Android phones and tablets (iOS builds, but is not tested).

<p>
  <img src="assets/store/phone/01_home.png" width="30%" alt="Home screen with recent calculations">
  <img src="assets/store/phone/02_loan.png" width="30%" alt="Loan instalment with balance chart">
  <img src="assets/store/phone/04_sip.png" width="30%" alt="Recurring investment with growth chart">
</p>

## Tools

| Category | Tools |
|----------|-------|
| Trading | Price change, Average price, Profit & loss, Position size |
| Investing | CAGR, Compound interest, Recurring investment (SIP) |
| Loans | Loan instalment (EMI) |
| Everyday | Split an amount, Rule of three, Percentage |

## Privacy

Everything stays on the device: no account, no ads, no data collected, and the release build has no internet permission. Android's own backup may include the app's data.

## Build and run

Flutter 3.50.1.

```sh
flutter pub get
flutter run
```

Release signing reads `android/key.properties` (not in git). Without that file the release build is signed with the debug key, which Play rejects. See [docs/release-checklist.md](docs/release-checklist.md).

The privacy policy is in [docs/privacy-policy.md](docs/privacy-policy.md).

## Test

```sh
flutter analyze
flutter test
```

## Project structure

| Path | What is there |
|------|---------------|
| `lib/core/` | Theme, shared widgets, number formatting, settings, history |
| `lib/core/tools/tool_registry.dart` | The list of tools: add a tool here |
| `lib/features/<tool>/domain/` | Pure Dart logic, no Flutter imports, unit tested |
| `lib/features/<tool>/presentation/` | Screen, form state and share summary |
| `lib/features/shell/` | Home, navigation and the tablet list-detail layout |
| `lib/l10n/app_en.arb` | Every user-facing string |
| `test/` | Mirrors `lib/` |
| `docs/prompts/` | How the v2 revamp was planned, reported and reviewed |
| `docs/store/listing.md` | Play listing texts and screenshot captions |

## Brand and store assets

The mark, launcher icons and Play graphics are described in [assets/brand/README.md](assets/brand/README.md).

## Store screenshots

Raw captures are in `assets/store/raw/`, framed images in `assets/store/phone/` (1080 × 1920) and `assets/store/tablet/` (1920 × 1080, or 1080 × 1920 for portrait). Use `Pixel_10_Pro`, then `Pixel_Tablet`, one at a time.

1. Install a debug build: `flutter build apk --debug`, then `adb install -r build/app/outputs/flutter-apk/app-debug.apk`.
2. Clean the status bar (the last two commands hide icons demo mode leaves behind):

   ```sh
   adb shell settings put global sysui_demo_allowed 1
   demo() { adb shell am broadcast -a com.android.systemui.demo -e command "$@"; }
   demo enter
   demo clock -e hhmm 1200
   demo battery -e level 100 -e plugged false
   demo network -e wifi show -e level 4 -e fully true   # phone only: the tablet shows two Wi-Fi icons
   demo network -e mobile hide                          # phone only
   demo notifications -e visible false
   adb shell settings put secure icon_blacklist secure,vpn,managed_profile,data_saver,ime
   adb shell cmd statusbar send-disable-flag notification-icons
   ```

3. Load the demo data (USD, en-US numbers, worked examples, history). This replaces the app's data:

   ```sh
   python3 tool/seed_demo.py <serial> light   # or dark
   ```

4. Open a screen and capture it:

   ```sh
   adb shell am force-stop com.anushyasr.proportions_calculator
   adb shell am start -W -n com.anushyasr.proportions_calculator/.MainActivity --es route /tool/loan-emi
   adb exec-out screencap -p > assets/store/raw/phone_02_loan.png
   ```

   Scroll by hand to the result and chart first. For the Saved shot, open `/history` and tap **Saved**. For the tablet portrait home, rotate the device.

5. Turn everything back off:

   ```sh
   demo exit
   adb shell settings put global sysui_demo_allowed 0
   adb shell settings delete secure icon_blacklist
   adb shell cmd statusbar send-disable-flag none
   ```

6. Frame them: `python3 tool/render_store.py` (headless Google Chrome). Captions come from `docs/store/listing.md`.
