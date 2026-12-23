# Prompt 12a – Last fixes before release

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first: `docs/prompts/README.md` and `docs/prompts/reviews/12-quality-release.review.md`.

Work on `revamp/v2`, with commits prefixed `[12a]`. No emulator needed.

## Tasks

1. **Keyboard after leaving a tool page.** Call `dismissKeyboard()` before every navigation that covers a tool: Settings from the tool app bar, and Settings and History from the list pane and home. Coming back must not reopen the keyboard.
   - Widget test: focus a field, open Settings, go back; no text field has focus.
2. **"See result" only when there is one.** Hide the pill while the form gives no valid result, in every tool that uses `jumpToResult`. With a valid result it works as today.
   - Widget test: Split with no total shows no pill at 360 × 800; with a total of 1,000 it does.
3. **Contact email, only if the owner has given you one in chat.** Replace `[OWNER CONTACT EMAIL]` in `docs/privacy-policy.md` and in `privacyContactBody` in `lib/l10n/app_en.arb`, then run `flutter gen-l10n`. Don't look one up or guess. If you weren't given one, leave it and say so.

## Checks

`flutter analyze` clean, all tests pass, `flutter build apk --debug` OK. The report goes in `reports/12a-last-fixes.report.md`.
