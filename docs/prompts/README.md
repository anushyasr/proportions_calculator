# Revamp prompts

This folder drives the v2 revamp of the app. The work is split into numbered prompts.

- **Reviewer** (Claude, planning session): writes each prompt, reviews the coder's report and diff, tests the build on Android emulators, then writes the next prompt (or a fix-up prompt).
- **Coder**: implements exactly one prompt at a time and writes a report.

## Workflow

1. The coder picks up the next prompt marked **Ready** below.
2. All work goes on the branch `revamp/v2`, created from `develop` by prompt 01. Use one or more commits per prompt, with messages prefixed `[NN]` (for example `[01] Extract EMI domain logic`). **Do not push** and do not merge into `develop`.
3. When done, the coder writes `docs/prompts/reports/NN-<slug>.report.md` using the template below, commits it, and hands the report back.
4. The reviewer reads the report, reviews `git diff` for the prompt's commits, and runs analyze/test/build. **Device reviews happen once every 4 prompts** (after 06, after 10, and a final one on the release build after 12) on the emulators `Pixel_10_Pro` (phone) and `Pixel_Tablet` (tablet), so coders must check their own work by hand on the phone as each prompt asks. Android only: no iOS testing in this revamp. **Only one emulator may run at a time, for the coder too:** the machine doesn't have enough memory for both. Shut one down (`adb -s <serial> emu kill`) before starting the other.
5. The reviewer writes `docs/prompts/reviews/NN-<slug>.review.md` and then either:
   - writes a fix-up prompt `NNa-...md`, or
   - marks the prompt **Done** and moves the next one to **Ready**.

## Ground rules for the coder

- **If you were asked to implement, run or "do" a prompt, you are the coder: write the code.** The "don't write app code" rule applies only to the reviewer session.

- Do only what the prompt asks. Don't edit `docs/prompts/README.md` or other prompt files: the reviewer owns them. If something is out of scope, list it under "Follow-ups" in the report instead of doing it.
- Never print, copy or commit secrets: keystores, passwords, `key.properties` contents.
- Before writing the report, these must pass: `flutter analyze` (0 errors, 0 warnings), `flutter test`, and `flutter build apk --debug`.
- If a requirement turns out to be wrong or impossible, stop at a sensible point and explain it in the report. Don't work around it silently.
- Toolchain on this machine: Flutter 3.50.1, Dart 3.14.0.

## Report template

```markdown
# Report NN – <title>

## Summary
<2–4 sentences: what changed>

## Checklist
<copy every task / acceptance criterion from the prompt; mark each ✅ done, ⚠️ partial, ❌ not done, with a one-line note>

## Commits
<git log --oneline for this prompt>

## Verification
- flutter analyze: <result>
- flutter test: <N passed / failed>
- flutter build apk --debug: <ok / error>
- Manual run (device + what you checked): <...>

## Decisions & deviations
<anything you decided that the prompt didn't specify, and why>

## Known issues / follow-ups
<bullets>
```

## Roadmap

Prompt files are deleted once their prompt is done; they stay in git history. Reports and reviews are kept.

Product decisions (name, audience, versioning, scope) are in [decisions.md](decisions.md). Read them before any prompt.

| #  | Prompt | Status |
|----|--------|--------|
| 01 | Foundations & security: repo hygiene, toolchain, architecture, domain logic + tests, logic bug fixes | Done ([review](reviews/01-foundations.review.md)) |
| 01a | Number formatting for non-Latin-digit locales | Done ([review](reviews/01a-number-locale.review.md)) |
| 02 | Design system, settings & number input: tokens, light/dark, fonts, l10n setup, settings (theme / currency / number format / decimals), number input field, component gallery | Done ([review](reviews/02-design-system.review.md)) |
| 03 | App shell: tool registry, home with search & favourites, navigation, responsive phone/tablet layout, host existing screens, carry-over fixes from 02 | Done ([review](reviews/03-app-shell.review.md)) |
| 04 | Redesign: Price change & Split | Done ([review](reviews/04-price-change-split.review.md)) |
| 05 | Redesign: Rule of three & Loan instalment | Done ([review](reviews/05-rule-of-three-loan.review.md)) |
| 06 | Visual refresh: "Soft · Berry" theme, components, home tiles, tool pages | Done ([review](reviews/06-visual-refresh.review.md)) |
| 07 | New tools, set 1 (trading): Average price, Profit & loss, Position size; fixes from review 06 | Done ([review](reviews/07-trading-tools.review.md)) |
| 08 | Persistence & history: remember inputs, recent and saved calculations, share/copy summary | Done ([review](reviews/08-persistence-history.review.md)) |
| 09 | New tools, set 2 (investing & everyday): CAGR, Compound interest, Recurring investment (SIP, with step-up), Percentage | Done ([review](reviews/09-investing-tools.review.md)) |
| 10 | Brand assets: "Rising chart" launcher icon, label, splash, store icon and feature graphic; device review of 07–10 | Done ([review](reviews/10-brand-assets.review.md)) |
| 11 | Fixes from the device review; store listing: framed screenshots (phone + tablet, light/dark), listing texts, data-safety draft, README | Done ([review](reviews/11-store-listing.review.md)) |
| 12 | Quality & release: version 2.0.0+11, release signing fallback, CI, large-text sweep of every tool, privacy policy, release checklist; final device review | Done ([review](reviews/12-quality-release.review.md)) |
| 12a | [Last fixes: keyboard after Settings, "See result" pill, contact email](12a-last-fixes.md) | **Ready** |
