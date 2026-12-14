# Report 08 – Persistence & history

## Summary
Each tool now remembers its inputs, records recent calculations, and lets the user save, reopen, share and copy them; a History screen, a home Recent section and a "Your data" settings section were added. Storage is `shared_preferences` behind small repositories; only form JSON is stored. **No device or UI review was done** (owner's instruction, it will be done separately), so there are no screenshots and no tablet check.

## Checklist
- ✅ Tool contract (`createForm`, `summarise`, `shareText`) for all 7 tools; built at display time.
- ✅ Inputs remembered per tool across navigation and restart; Reset clears; setting works (widget tests).
- ✅ Recents on leave, pause, copy or share with a valid result; no duplicates; 50 cap; saved names; 200 cap.
- ✅ History screen (tabs, search, grouping, open with Undo, swipe delete, rename, clear recent); home Recent; both entry points.
- ✅ Share and Copy summary; `share_plus` 13.3.1 added (BSD-3-Clause, latest stable at time of adding).
- ✅ "Your data" section with confirm dialogs; Delete all resets everything.
- ✅ Corrupt storage is skipped with a debug log; `schema: 1` in stored values.
- ⚠️ F1–F2 done. Section G (tablet check, including D1) ❌ not done.
- ✅ No hard-coded strings (the debug-only gallery excepted, as before) or hex colours.
- ✅ `flutter analyze` clean, tests green, debug APK builds.
- ❌ 8 screenshots: not taken.
- ✅ `README.md` untouched.

## Commits
See `git log --oneline --grep "^\[08\]"`: one code commit and this report.

## Verification
- flutter analyze: no issues
- flutter test: 757 passed, 0 failed
- flutter build apk --debug: ok
- Manual run: **none**. The APK was installed on `Pixel_10_Pro` but the app was not launched or checked. That emulator was shut down because `Medium_Phone_API_37.0` was already running.

## Decisions & deviations
- **Recent and Saved are separate lists.** Saving moves an entry out of Recent. Leaving a tool whose inputs are already saved records nothing.
- Inputs identical to an older recent move it to the top instead of adding a copy.
- The Loan schedule view (Yearly/Monthly) is remembered but ignored when comparing calculations.
- Split has no result hero, so Save and Share sit in the header of its Result card. It has no hero Copy; "Copy summary" covers it.
- The hero's buttons moved to a row beside the label, so three buttons do not squeeze the value. The card is a little taller; one schedule test now scrolls the row into view first.
- With "Keep history" off, History shows only the Saved list, without tabs.
- Tool app bar titles now shrink to fit, because of the added overflow button.
- With no inputs differing from a fresh form, nothing is stored for that tool.

## Android backup
The manifest sets no `allowBackup` and there are no backup or data-extraction rules, so the Android defaults apply: Auto Backup is on and includes shared preferences (settings, favourites, inputs, history). Left as is. "Delete all app data" does not remove a copy already backed up, so the footnote "Stored only on this device." is not strictly true with Auto Backup on; the reviewer should decide whether to reword it or exclude the data from backup.

## Known issues / follow-ups
- Everything visual is unverified on a device: hero layout, app bar titles at three buttons, the share sheet, the save sheet with the keyboard, tablet list-detail history, D1.
- Screenshots listed in section I are still needed.
