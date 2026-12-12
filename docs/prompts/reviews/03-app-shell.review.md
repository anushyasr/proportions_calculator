# Review 03 – App shell, navigation & responsive layout

**Verdict:** Accepted. This was a light review (report, diff, checks, and the coder's screenshots). The device review comes after 06.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 343/343 pass |
| `flutter build apk --debug` | OK |
| Screenshots: phone home, tablet landscape list-detail, tablet portrait 2-column grid | ✅ clean and consistent with the design system |

Decisions accepted:
- post-frame `onChanged` for values the field sets itself;
- a `GlobalKey` per tool in `ToolPage`;
- phone landscape (~952 dp) uses list-detail;
- `maxBodyWidth` per tool;
- Split header changed to a `Wrap`.

## Notes for later prompts
- **04/05:** tools built on `CalculatorLayout` should set `maxBodyWidth` to 1040.
- **05:** the Loan instalment icon shows a `$` (receipt with a dollar sign). Use a currency-neutral icon instead (global audience).
- **06:** tool input is lost when leaving a tool (home, or another tool in list-detail). This is expected for now: persistence is 06.
- **Device review after 06:** check the cold-start slide on expanded `/`, phone landscape list-detail, and back behaviour in list-detail.
