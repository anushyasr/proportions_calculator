# Review 08 – Persistence & history

**Verdict:** Accepted. I did a light review (report, diff, checks). The device review is after 10.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 757/757 pass |
| `flutter build apk --debug` | OK |
| Storage | `form.<toolId>.v1` and `history.v1` with `schema: 1`; debounced 400 ms; flushed on pause and dispose ✅ |
| Corrupt data | Unreadable JSON, unknown tools and unreadable forms are skipped with a debug log ✅ |
| History rules | No duplicates (an identical older recent moves to the top); 50 recent; 200 saved; saved entries never expire ✅ |
| Recording | On leaving a tool (page pop, or another tool picked in list-detail), on pause, and on copy/share; only with a valid result ✅ |
| Delete all | Inputs, history, favourites, then settings, in an order that stops settings writing inputs back ✅ |
| Share text | Loan and P&L texts match the format in the prompt (tests) ✅ |

The coder did no manual run and took no screenshots or tablet check, on your instruction. This is in line with the review cadence. Everything visual is checked at the device review after 10 (see note 1).

These decisions are accepted:
- Recent and Saved are separate lists, and saving moves an entry out of Recent;
- the Loan schedule view is left out of a calculation's identity;
- Split has Save and Share in its Result card header;
- the hero's buttons sit in the label row;
- with "Keep history" off, History shows only Saved;
- app bar titles shrink to fit;
- a tool whose inputs equal a fresh form stores nothing.

## Notes
1. **Device review after 10:** check
   - the hero label row with Copy, Save and Share at 412 dp, and the overflow below 340 dp;
   - app bar titles with three buttons;
   - the save sheet with the keyboard open;
   - the system share sheet;
   - History in the list-detail pane on the tablet;
   - D1 (the home headline on the tablet).
2. **Android backup.** Auto Backup is on by default and includes shared preferences. Keep it: restoring saved calculations on a new phone is a benefit. The footnote "Stored only on this device." is then not quite true. Reword it (prompt 09).
3. **Opening a calculation from History replaces the tool's inputs.** The old inputs survive only while the Undo snackbar is visible. Before replacing them, record them as a recent if they give a result and history is on (prompt 09).
4. **Validity is checked twice.** Each `summarise…` function repeats the screen's checks (for example Split's 100.01% limit and Loan's rate range), so the two can drift apart. The new tools in 09 must have one function that both the screen and the summary use. Moving the old tools over is optional.
5. The doc comment on `ToolSessions.record` says "after the current frame", but the code uses a microtask. Fix the comment.
6. `HistoryController.savedMatch` rebuilds a form for every entry on each keystroke. That is fine at 250 entries. If it ever shows in a profile, cache each entry's identity.
