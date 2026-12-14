# Prompt 08 – Persistence & history: remember inputs, recent and saved calculations, share

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/07-trading-tools.review.md`

Work on `revamp/v2`, with commits prefixed `[08]`. Check your work by hand on `Pixel_10_Pro`. Then shut it down and check the tablet items (section G) on `Pixel_Tablet`. **Never run both emulators at once.**

## Goal

Today every tool forgets what you typed when you leave it or the app restarts. After this prompt:
1. **Each tool remembers its inputs**, across navigation and app restarts.
2. **Recent calculations** are recorded automatically. The user can **save** a calculation with an optional name and reopen it later.
3. **Every result can be shared** as a short plain-text summary.

Everything stays on the device: no network, no accounts.

## A. Architecture

1. **A tool contract.** Extend `ToolDefinition` (or add a sibling registered next to it) so each tool provides:
   - `createForm([Object? json])`: builds its form object from JSON. The forms from 04–07 already have `fromJson`.
   - `summarise(form, l10n, format)` → a `ToolSummary?`, `null` when the inputs give no valid result. A `ToolSummary` has:
     - `headline`: the main result, formatted, e.g. "$8,678.23 / month";
     - `detail`: one line of key inputs, e.g. "$1,000,000 · 8.5% · 20 years";
     - `shareText`: a multi-line summary (section D).

   Implement it for **all 7 tools**. Summaries are built **when displayed**, from the stored form JSON, so they follow the current currency, number format and language settings. **Never store formatted text.**
2. **Screens take their form from outside.** Each tool screen gets its form object from the shell, not from `final _form = XForm()`. That lets the shell restore saved inputs and open a history entry.
   - Keep the form alive per tool for the session, and keep the 03 `GlobalKey`/breakpoint guarantee.
   - Loan already takes an optional `form`; do the same for all of them.
3. **Storage.** Use `shared_preferences` (already a dependency); no database package.
   - Put storage behind small repositories with in-memory fakes for tests:
     - `FormStore`: key `form.<toolId>.v1`, value = form JSON;
     - `HistoryStore`: key `history.v1`, value = a JSON list.
   - Writes are debounced (about 400 ms) and flushed when the app goes to the background (`AppLifecycleState.paused`).
4. **Robustness:**
   - corrupt or unknown JSON, or an unknown tool id, is skipped with a debug log and never crashes;
   - an entry whose form fails `fromJson` is dropped;
   - add a `schema` int inside the stored values so later prompts can migrate.

## B. Remember inputs

- On by default. A setting can turn it off (section E).
- Opening a tool restores its last inputs, including the mode (Compare/Apply, Years/Months, Long/Short, …), Split shares and Average buys.
- **Reset** clears the saved inputs for that tool too.
- Results are recomputed on restore. Nothing derived is stored.

## C. History

### Entry
An entry stores:
- `id` (unique string);
- `toolId`;
- `createdAt` (UTC ISO-8601);
- `form` (JSON);
- `saved` (bool);
- `name` (optional, saved entries only, max 40 characters).

### When a recent is recorded (no noise from keystrokes)
A recent is recorded when the user, with a **valid** result:
- leaves the tool (back, another tool on expanded width, or the app going to the background);
- or copies or shares the result.

Skip it if it equals that tool's latest recent. Compare the form JSON, ignoring formatting.

### Limits
- Keep the **50** newest recents; the oldest unsaved ones drop off.
- Saved entries never expire; there are at most 200. At the limit, show a message instead of saving.

### Save
- Add a **Save** (bookmark) icon button to the `ResultHero`, next to Copy, with the same style.
- Tapping it opens a small bottom sheet with an optional name field (hint: tool title + headline) and **Save**.
- A saved entry shows a filled bookmark. Tapping it again offers "Remove from saved".

### History screen (`/history`)
1. **Entry points:**
   - a history icon button in the home header, next to settings;
   - on expanded width, in the list pane header.
   - On expanded width, `/history` opens in the detail pane.
2. **Tabs:** **Recent** | **Saved**, using `ChoiceSegment`. A search field filters by tool title, entry name, headline and detail.
3. **Grouping:** Recent is grouped by day (Today, Yesterday, then a localised date). Saved is sorted newest first.
4. **Rows:**
   - the tool's tinted badge;
   - name or tool title;
   - headline (titleMedium, tabular);
   - detail (labelMedium);
   - time.
5. **Actions:**
   - **Tap:** opens the tool with that entry's inputs. If the tool's current inputs differ and are not empty, show a snackbar: "Inputs replaced", with **Undo**.
   - **Long-press, or the row's overflow menu:** Save / Rename / Remove from saved / Delete.
   - **Swipe to delete**, with a snackbar Undo.
6. **App bar overflow:** "Clear recent", with a confirm dialog that says saved items are kept.
7. **Empty states:** "No recent calculations yet" and "Nothing saved yet". Each has a one-line hint.

### Home
- Above "Pinned", add a **Recent** section with the 3 newest recents as compact rows (same row widget) and a "See all" link to `/history`.
- Hide it when there are none, or when "Keep history" is off.

## D. Share and copy

- **Add Share to `ResultHero`**, next to Copy. It opens the Android share sheet with the tool's `shareText`.
- Use `share_plus`. It is a new dependency: check its licence, keep it on the latest stable version, and note it in the report.
- `shareText` format (example: Loan):
  ```
  Loan instalment (EMI)
  Loan amount: $1,000,000.00
  Interest rate: 8.5% per year
  Tenure: 20 years
  Monthly instalment: $8,678.23
  Total interest: $1,082,775.76
  — Stock & Finance Calculator
  ```
- Each tool chooses its 2–4 key results.
- Every line goes through ARB with placeholders. The last line uses the app-name constant.
- **Copy** keeps copying the hero value only (as now).
- Add **"Copy summary"** to the tool app bar overflow; it copies `shareText`. A tool without an overflow menu yet gets one.
- **Hero buttons:** Copy, Save and Share are three icon buttons on the hero.
  - Below 340 dp of card width, put Save and Share into one overflow button.
  - Check 2.0× text.

## E. Settings: new "Your data" section
- **Remember inputs:** a switch, default on. Turning it off deletes the stored inputs (confirm first) and stops saving them.
- **Keep history:** a switch, default on. Turning it off stops recording recents and hides the Recent sections; saved entries stay. Turning it off does not delete anything. Show a hint that "Clear recent" does that.
- **Clear recent calculations:** with a confirm dialog.
- **Delete all app data:** a red text button with a confirm dialog that names what goes: settings, pinned tools, saved and recent calculations, remembered inputs. It resets the app to first-launch state without restarting.
- A footnote under the section: "Stored only on this device."

**Android backup:** report the current `allowBackup` and backup-rules behaviour. Leave the defaults (Auto Backup of shared prefs is fine for this data) unless a problem shows up.

## F. Carry-over from review 07
1. Add `MoreOptions`, `UnitNumberField` and the "See result" pill to the component gallery.
2. Turn on the "See result" pill for Profit & loss.

## G. Tablet check (`Pixel_Tablet`, after shutting the phone down)
- Home headline at the top after coming back from a tool, in portrait (fix D1 from 07).
- The three trading tools in list-detail (landscape).
- History in the detail pane; tapping an entry switches the selected tool in the list pane.

## H. Tests
- **Repositories:**
  - round-trip;
  - corrupt JSON, unknown tool and a bad form are skipped;
  - the 50-recent cap (saved entries are never dropped);
  - the 200-saved cap;
  - debounced writes are flushed on pause (fake clock).
- **Remember inputs:**
  - for each of the 7 tools: type, leave, come back → same inputs and result;
  - after an app "restart" (new widget tree over the same fake store) → the same;
  - Reset clears it;
  - with the setting off → not stored.
- **Recents:**
  - recorded on leave and on copy/share only with a valid result;
  - no duplicates;
  - not recorded with "Keep history" off.
- **History screen:**
  - grouping;
  - search;
  - tap opens the tool with the inputs;
  - Undo restores the previous inputs;
  - swipe delete + Undo;
  - rename;
  - Clear recent keeps saved entries.
- **Summaries:** `summarise` for every tool; it is `null` when invalid; it follows a currency/number-format change without re-saving; `shareText` golden strings for Loan and P&L.
- **Settings:**
  - Delete all data resets favourites, settings, forms and history;
  - the confirm dialogs;
  - no overflow at 2.0×.
- **Hero:** three buttons fit at 412 dp, and the overflow appears below 340 dp.

## I. Screenshots
In `docs/prompts/reports/08/`:
- `history-recent-light.png`
- `history-saved-dark.png`
- `save-sheet-light.png`
- `share-sheet-light.png` (the Android sheet showing the text)
- `home-recent-light.png`
- `settings-data-light.png`
- `tablet-history-landscape.png`
- `tablet-home-portrait.png`

## Acceptance criteria
- [ ] Tool contract (`createForm`, `summarise`, `shareText`) for all 7 tools; summaries built at display time, with no formatted text stored.
- [ ] Inputs remembered per tool across navigation and restart; Reset clears them; the setting works.
- [ ] Recents recorded only on leave or copy/share with a valid result; no duplicates; 50 cap; saved entries with names; 200 cap.
- [ ] History screen (tabs, search, grouping, open with Undo, swipe delete, rename, clear recent); home Recent section; entry points on compact and expanded widths.
- [ ] Share and Copy summary; `share_plus` added and noted.
- [ ] Settings "Your data" section with the confirm dialogs; Delete all data resets everything.
- [ ] Robust to corrupt storage; a `schema` field present.
- [ ] Carry-overs F1–F2 done; tablet items in section G checked (one emulator at a time).
- [ ] No hard-coded strings or hex colours.
- [ ] `flutter analyze` clean, `flutter test` green, `flutter build apk --debug` OK.
- [ ] 8 screenshots; report written. `README.md` untouched.
