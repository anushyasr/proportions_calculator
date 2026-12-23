# Review 12 – Quality & release (and the final device review)

**Verdict:** Accepted. Two small fixes go into prompt 12a. Publishing is blocked by the signing keystore, which only the owner can fix.

## Checks
| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 1034/1034 pass |
| Version | Installed release APK reports versionCode 11 / 2.0.0, target SDK 37 ✅ |
| Signing | Debug fallback without `key.properties`; clear errors that print no values; only release builds are stopped (code read) ✅ |
| Signing with the real key | ❌ Not possible here: `storeFile` names a keystore that isn't on this machine (from the report) |
| CI | Actions pinned to SHAs, `contents: read`, no secrets. Runs for the first time on this push |
| Privacy policy | Accurate; the contact is still `[OWNER CONTACT EMAIL]` in the doc and the ARB |
| Release checklist | Complete, secrets first ✅ |

## Final device review
Debug-signed **release** APK (`build/review/app-release-debugsigned.apk`), installed over the older build. `Pixel_10_Pro`, then `Pixel_Tablet`, one at a time with the window visible. No crashes in the crash log on either.

| Area | Result |
|------|--------|
| Update over the older build | ✅ History and settings kept |
| Launcher label | ✅ "Finance Calc" fits |
| About | ✅ "Version 2.0.0 (11)", Privacy policy opens, no component gallery |
| CAGR 10,000 → 25,000 and → 250,000, 5 years | ✅ +20.11% and +90.37%; "+$240,000.00" stays on one line |
| Save | ✅ Sheet has its title; the keyboard stays closed afterwards |
| Split 1,000 at 50/30/20 | ✅ 500 / 300 / 200 |
| Dark mode | ✅ Follows the system when the theme is System |
| 2× text on the phone: home, SIP, Split, Loan | ✅ Readable; titles wrap, segments and stats stack |
| Tablet: landscape, 2× text, History, Privacy, portrait home | ✅ |

Not checked: a build signed with the real key, and the update over the Play version 1.2.0. Both need the owner's key (checklist step 23).

## Findings (prompt 12a)
1. **Keyboard returns after Settings.** Open Settings from a tool while a field has focus, then go back: the keyboard opens again. This is the review 10 bug on a route that `dismissKeyboard()` doesn't cover.
2. **"See result" shows with no result.** In Split with no total, the pill reads "See result" although there is nothing to see.
