# Prompt 11 – Fixes from the device review, and the store listing

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/10-brand-assets.review.md`

Work on `revamp/v2`, with commits prefixed `[11]`.

**This prompt needs emulators** for the store screenshots: first `Pixel_10_Pro`, then `Pixel_Tablet`.
- Start each one **with its window visible** (no `-no-window`).
- Run **only one at a time**: shut one down (`adb -s <serial> emu kill`) before starting the other.
- If an emulator you didn't start is already running, stop and say so in the report. Don't kill it.

## Goal

Fix what the device review found (section A), then make everything the Play listing needs (sections B–D): screenshots, texts and a proper README. Prompt 12 does the version, CI and release build. Nothing is uploaded to Play here.

## A. Fixes from review 10

1. **Launcher label "Finance Calc"** (the owner's choice, Dec 14, 2026):
   - set `app_name` in `strings.xml`;
   - update the comment in `lib/core/app_info.dart`;
   - update `assets/brand/README.md` if it mentions the label.

   The store title and the in-app name stay "Stock & Finance Calculator".
2. **No keyboard after sheets and menus (finding 2).** Before showing the save sheet, the hero overflow menu, the app bar overflow, the share sheet or a confirm dialog, clear focus with `FocusManager.instance.primaryFocus?.unfocus()`. That way, closing them doesn't bring the keyboard back. Put this in one place (e.g. a small helper the result actions call) rather than at each call site.
   - Widget test: focus a field, open and close the save sheet, and no text field has focus afterwards.
3. **Stat values stay on one line (finding 3).** In `StatTile` (and anything else showing one formatted number in a tight box):
   - the value is a single line that scales down to fit (`FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart)` or equivalent), never breaking inside the number;
   - the label may wrap to 2 lines.

   Widget test at 360 × 800: CAGR's three tiles with "+$15,000.00", and a tile with "−$1,234,567.89", each render on one line (no second line box).
4. **Save sheet title (finding 4).** Add "Save calculation" (ARB) as the sheet's heading, above the name field.

## B. Store screenshots

Play rules that shape this:
- the longest side may be at most twice the shortest;
- 16:9 or 9:16 is needed to be eligible for some promotion surfaces.

Raw emulator captures don't fit: the phone is about 9:20 and the tablet 16:10. So every screenshot is a **framed image** made from a raw capture.

1. **Clean status bar.** Use demo mode: `sysui_demo_allowed 1`; clock 12:00; full battery, not charging; full Wi-Fi; no notifications. Document the commands in the README of section D (a "Store screenshots" section). Turn demo mode off afterwards.
2. **Demo data.** Use the worked examples from prompts 07 and 09, so the numbers are right and familiar to the reviewer. Settings: currency USD and en-US number format, decimals Auto. Prepare History with 4–6 entries across tools, including 1–2 saved ones with names, so it doesn't look empty.
3. **Phone set** (`Pixel_10_Pro`; light unless noted), 8 images:
   1. Home with Recent;
   2. Loan instalment (20 years, 1,000,000 at 8.5%) with the balance chart visible;
   3. Profit & loss with fees and tax;
   4. Recurring investment (SIP) with a 10% step-up and the growth chart;
   5. Position size;
   6. History (Saved);
   7. Compound interest, **dark**;
   8. Percentage, Y ± X%.
4. **Tablet set** (`Pixel_Tablet`, landscape), 4 images:
   1. list-detail with SIP;
   2. list-detail with Loan, **dark**;
   3. History in the detail pane;
   4. portrait home.
5. **Frames.**
   - Phone frames: **1080 × 1920** (9:16). Tablet frames: **1920 × 1080** (16:9); the portrait home goes in a **1080 × 1920** frame.
   - Background `#A0185E`, or `#141218` for the dark shots.
   - A caption at the top, in Plus Jakarta Sans ExtraBold, white, at most 2 lines of 6–8 words each, e.g. "Every stock calculation in one place", "See your loan, month by month", "Plan a growing monthly investment".
   - The capture sits below the caption, scaled to fit, with rounded corners (about 40 px at 1080 width). No fake device frame, and no added content that isn't in the app.
   - Render with `tool/render_brand.py`, extended (or a sibling script); the same headless-Chrome approach is fine. Raw captures go to `assets/store/raw/`, framed images to `assets/store/phone/` and `assets/store/tablet/`, numbered in listing order.
   - Captions are store copy: keep them in `docs/store/listing.md` (section C), not in the ARB.
6. Look at every framed image yourself before committing:
   - the caption is readable;
   - nothing is cut off;
   - the numbers are the worked-example values.

## C. Listing texts (`docs/store/listing.md`, en-US)

1. **Title:** "Stock & Finance Calculator" (≤ 30 characters).
2. **Short description:** ≤ 80 characters, e.g. "11 calculators for stocks, investing, loans and everyday maths. Private, offline." Count the characters and state the count.
3. **Full description:** ≤ 4,000 characters, plain text, laid out the way Play renders it:
   - a 2-sentence opening;
   - the tools grouped by category, with one line each;
   - features: remember inputs, history and saved calculations, share, light/dark, tablet layout, your currency and number format;
   - privacy: everything is on the device, no account, no ads, no data collected.

   Use neutral global wording (decisions.md). Don't promise anything the app doesn't do, and don't name competitors. State the character count.
4. **What's new (2.0.0):** ≤ 500 characters: a redesign, new tools, history and share.
5. **Data safety answers (draft for the owner):**
   - no data collected or shared;
   - no network access, or say what there is: check the manifest and dependencies, and note whether `INTERNET` is present and why (Flutter debug builds add it; check the **release** manifest merge);
   - sharing happens only when the user taps Share, through the system sheet;
   - Android Auto Backup is on.

   Mark this section clearly as a draft for the owner to confirm in Play Console.
6. **Category and tags:** suggest the Play category ("Finance") and 3–5 tags.
7. **The captions** used in B5, in order.

## D. README (repo root)

Replace the placeholder `README.md`. Keep it short and accurate:
- the name, one line on what it is, and the framed phone screenshots 1, 2 and 4 in a row;
- the tool list (11);
- privacy (on-device);
- build and run (`flutter pub get`, `flutter run`; Flutter 3.50.1), tests, and the project structure (feature folders, `domain` vs `presentation`, the tool registry, `docs/prompts`);
- brand and store assets (pointing to `assets/brand/README.md` and the "Store screenshots" steps).

Don't include anything about signing secrets beyond "release signing reads `android/key.properties` (not in git)".

## E. Checks

- `flutter analyze` clean, all tests pass, `flutter build apk --debug` OK.
- Report:
  - the list of raw and framed files with their pixel sizes (from `sips -g pixelWidth -g pixelHeight` or similar);
  - the character counts from C;
  - the release manifest check for C5.

## Acceptance criteria

- The four fixes in A are done, with tests.
- 8 phone and 4 tablet framed screenshots exist at the stated sizes, with correct numbers and readable captions; the raw captures are kept.
- `docs/store/listing.md` holds every text in C, within its limits.
- `README.md` is rewritten.
- Only one emulator ran at a time, with its window visible.
