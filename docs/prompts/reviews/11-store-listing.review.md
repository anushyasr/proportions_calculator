# Review 11 – Fixes from the device review, and the store listing

**Verdict:** Accepted. I did a light review (report, diff, checks, every framed screenshot, the texts). The final device review runs on the release build after 12.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 824/824 pass |
| `flutter build apk --debug` | OK |
| A1 label | `app_name` = "Finance Calc" ✅ (seen on the launcher in the final review) |
| A2 keyboard | One `dismissKeyboard()` helper, called before sheets, menus, share and dialogs; tests ✅ |
| A3 stat values | `FittedBox` scale-down, one line; labels up to 2 lines; tests at 360 dp ✅ |
| A4 save sheet title | ✅ |
| Phone frames (8, 1080 × 1920) | Captions readable; values match the worked examples (Loan 8,678.23; P&L +391.60 / +7.82%; SIP 1,687,163.13; Position 50 units, 1 : 3.00; Compound 22,196.40, 8.30%; Percentage 236 / 169.49) ✅ |
| Tablet frames (3 at 1920 × 1080, 1 at 1080 × 1920) | ✅ |
| Listing texts | Within limits (26 / 78 / 1,580 / 330); wording is neutral and global, and no promises beyond what the app does ✅ |
| Release manifest | No `INTERNET` permission ✅. "No data collected" holds |
| README | Accurate; no secrets; points at the brand and store docs ✅ |
| Signing files | None tracked in git ✅ |

These decisions are accepted:
- "daily maths" in the short description;
- the corrected captions ("year by year");
- `tool/seed_demo.py` so the shots can be retaken;
- the "not financial advice" line and the backup note in the full description;
- the 20 px tablet corner radius.

## Notes
1. **The Data safety draft is for the owner.** It must be entered in Play Console by hand. "No data collected or shared" is right for this app. Auto Backup goes to the user's own Google account, and Play doesn't count it as collection.
2. The tablet captures include the Pixel Tablet's window handle at the top. That's system UI, and fine.
3. The raw captures in `assets/store/raw/` add about 3 MB to the repo. Keep them: they're the sources for the frames.
