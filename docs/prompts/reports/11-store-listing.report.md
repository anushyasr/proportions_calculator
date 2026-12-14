# Report 11 – Fixes from the device review, and the store listing

## Summary
The four fixes from review 10 are in, with tests. There are 8 phone and 4 tablet framed screenshots (raw captures kept), the en-US listing texts with a data-safety draft, and a new README.

## Checklist

### Tasks
- ✅ A1 Launcher label "Finance Calc": `strings.xml`, `app_info.dart` comment, brand README.
- ✅ A2 No keyboard after sheets and menus: one helper, `dismissKeyboard()`, used by the save and remove sheets, both result menus, share and the confirm dialog. Widget tests for the save sheet and the app bar menu.
- ✅ A3 `StatTile` values are one line and scale down; labels wrap to 2 lines. Widget tests for CAGR and "−$1,234,567.89" at 360 × 800.
- ✅ A4 "Save calculation" heading (ARB `saveTitle`).
- ✅ B1 Demo mode, documented in the README, turned off afterwards.
- ✅ B2 Worked examples, USD, en-US, Auto decimals; 4 recent and 2 saved history entries.
- ✅ B3 8 phone shots. · ✅ B4 4 tablet shots.
- ✅ B5 Frames at the stated sizes (`tool/render_store.py`). · ✅ B6 Each framed image checked.
- ✅ C1–C7 `docs/store/listing.md`.
- ✅ D README. · ✅ E Checks.

### Acceptance criteria
- ✅ The four fixes in A, with tests.
- ✅ 8 phone and 4 tablet framed screenshots at the stated sizes; raw captures kept.
- ✅ Listing texts within limits. · ✅ README rewritten.
- ✅ One emulator at a time, window visible.

## Commits
```
8ae53e9 [11] Add store listing texts and rewrite the README
65fe5ab [11] Add store screenshots and the framing and demo-data scripts
6bc9953 [11] Fix review 10 findings: short label, keyboard after sheets, stat values, save title
```
(plus the commit adding this report)

## Verification
- flutter analyze: no issues
- flutter test: 824 passed
- flutter build apk --debug: ok
- Manual run, `Pixel_10_Pro`: all the screenshot screens; CAGR's "+$15,000.00" on one line; opening the save sheet from a focused field hides the keyboard, shows the heading, and the keyboard stays away after closing. Launcher label not looked at on the launcher.
- Manual run, `Pixel_Tablet`: SIP, Loan (dark), History, portrait home.

### Screenshot files (pixels)
| Raw (`assets/store/raw/`) | Size | Framed (`assets/store/`) | Size |
|---|---|---|---|
| phone_01_home.png | 1280 × 2856 | phone/01_home.png | 1080 × 1920 |
| phone_02_loan.png | 1280 × 2856 | phone/02_loan.png | 1080 × 1920 |
| phone_03_profit_loss.png | 1280 × 2856 | phone/03_profit_loss.png | 1080 × 1920 |
| phone_04_sip.png | 1280 × 2856 | phone/04_sip.png | 1080 × 1920 |
| phone_05_position_size.png | 1280 × 2856 | phone/05_position_size.png | 1080 × 1920 |
| phone_06_history.png | 1280 × 2856 | phone/06_history.png | 1080 × 1920 |
| phone_07_compound_dark.png | 1280 × 2856 | phone/07_compound_dark.png | 1080 × 1920 |
| phone_08_percentage.png | 1280 × 2856 | phone/08_percentage.png | 1080 × 1920 |
| tablet_01_sip.png | 2560 × 1600 | tablet/01_sip.png | 1920 × 1080 |
| tablet_02_loan_dark.png | 2560 × 1600 | tablet/02_loan_dark.png | 1920 × 1080 |
| tablet_03_history.png | 2560 × 1600 | tablet/03_history.png | 1920 × 1080 |
| tablet_04_home_portrait.png | 1600 × 2560 | tablet/04_home_portrait.png | 1080 × 1920 |

### Character counts (C)
| Text | Count | Limit |
|---|---|---|
| Title | 26 | 30 |
| Short description | 78 | 80 |
| Full description | 1,580 | 4,000 |
| What's new | 330 | 500 |

### Release manifest (C5)
`./gradlew :app:processReleaseMainManifest`, then the merged release manifest: **no `INTERNET`**. The only `uses-permission` is AndroidX's app-private `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. `allowBackup` is not set, so Auto Backup is on. Components added by dependencies: share_plus's file provider and receiver, AndroidX startup and profile installer.

## Decisions & deviations
- Short description says "daily maths": the prompt's example is 81 characters, over the limit.
- Captions avoid "every" and "month by month": the loan chart is by year.
- Added `tool/seed_demo.py`, which writes the demo data into a debug build, so the shots can be retaken exactly.
- Screens were opened with the `route` intent extra, then scrolled to the result.
- Phone shot 6 shows the Saved tab (2 entries), as asked; tablet shot 3 shows Recent.
- The full description adds two things not asked for: a note that Android backup may include the data, and "not financial advice".
- Tablet captures use a 20 px corner radius, because 40 px clipped the clock.
- Demo mode alone left a shield icon on the phone; it was hidden with `icon_blacklist` and the notification-icons disable flag (both reverted).

## Known issues / follow-ups
- Tablet captures have a short dark bar at the top centre: the Pixel Tablet's own window handle. It is system UI, not the app.
- The listing says "your data is on your device" while Auto Backup is on: the owner should confirm the Data safety answers.
