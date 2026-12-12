# Revamp prompts

This folder drives the v2 revamp of the app. The work is split into numbered prompts.

- **Reviewer** (Claude, planning session): writes each prompt, reviews the coder's report and diff, tests the build on Android emulators, then writes the next prompt (or a fix-up prompt).
- **Coder**: implements exactly one prompt at a time and writes a report.

## Workflow

1. The coder picks up the next prompt marked **Ready** below.
2. All work goes on the branch `revamp/v2`, created from `develop` by prompt 01. Use one or more commits per prompt, with messages prefixed `[NN]` (for example `[01] Extract EMI domain logic`). **Do not push** and do not merge into `develop`.
3. When done, the coder writes `docs/prompts/reports/NN-<slug>.report.md` using the template below, commits it, and hands the report back.
4. The reviewer reads the report, reviews `git diff` for the prompt's commits, and runs the app on the emulators `Pixel_10_Pro` (phone) and `Pixel_Tablet` (tablet). Android only: no iOS testing in this revamp.
5. The reviewer writes `docs/prompts/reviews/NN-<slug>.review.md` and then either:
   - writes a fix-up prompt `NNa-...md`, or
   - marks the prompt **Done** and moves the next one to **Ready**.

## Ground rules for the coder

- Do only what the prompt asks. If something is out of scope, list it under "Follow-ups" in the report instead of doing it.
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

| #  | Prompt | Status |
|----|--------|--------|
| 01 | [Foundations & security](01-foundations.md): repo hygiene, toolchain, architecture, domain logic + tests, logic bug fixes | **Ready** |
| 02 | Design system & app shell: tokens, light/dark, typography, navigation, shared components, settings | Waiting on 01 + brand decisions |
| 03 | Screen redesign: Stock change & Split | Planned |
| 04 | Screen redesign: Rule of Three & EMI (charts, lazy schedule) | Planned |
| 05 | Persistence & history: remember inputs, saved calculations, copy/share | Planned |
| 06 | Brand assets: icon (adaptive + monochrome), splash, feature graphic | Planned |
| 07 | Store listing: screenshots (phone + tablet), descriptions, README | Planned |
| 08 | Quality & release: widget/golden tests, CI, versioning, release checklist | Planned |
| 09 | (Optional) New tools: stock averaging, CAGR, SIP, position sizing | Not decided |
