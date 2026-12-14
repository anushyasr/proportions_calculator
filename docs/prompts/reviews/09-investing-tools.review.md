# Review 09 – New tools, set 2 (investing & everyday)

**Verdict:** Accepted. I did a light review (report, diff, checks, and my own probes of the domain maths). The device review is after 10.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 816/816 pass |
| `flutter build apk --debug` | OK |
| Formulas (CAGR, FV = P(1 + r/n)^(nt), the monthly SIP simulation, percentage modes) | Match the prompt ✅ |
| One `evaluate…` per new tool, shared by the screen and the summary (review 08, note 4) | ✅ |
| `errorTooLarge` merged; 1e15 limit | ✅ |
| Probe: CAGR 1 → 1e12 in 1 month | too large ✅ |
| Probe: compound daily, 10,000 at 8% for 30 months | 12,213.76; year values 10,832.78 / 11,734.90 / 12,213.76 (the last year is partial) ✅ |
| Probe: 1 month of 1,000 at 12% | start of month 1,010.00; end of month 1,000.00 ✅ |
| Probe: 13 months of 1,000, 10% step-up, 0% return | invested 13,100; final monthly 1,100; 2 chart points ✅ |
| Probe: −30 as a % of 200 | −15% ✅ |

These decisions are accepted:
- gains and interest are shown as the difference of the two figures as displayed, so the numbers on screen add up;
- the "Y ± X%" label;
- percentage results drop trailing zeros;
- the sentence is the hero's sub-line;
- the "See result" pill is on for all four tools;
- the Period strings are separate from Loan's Tenure strings;
- Loan keeps its 50-year limit.

The report's list of screens to look at first is useful. It goes into the device review after 10.

## Notes
1. **Percentage, subtract mode with X > 100:** 200 − 150% shows −100. Taking off more than everything isn't meaningful for a price. Show an inline message ("Can't take off more than 100%") instead of a result when X > 100 in subtract mode (prompt 10, small fix).
2. **Home chip row at 412 dp:** with 5 chips the row scrolls and "Loans" starts off screen. Check this in the device review. If it looks cut off rather than scrollable, fade the trailing edge.
3. Layout tests cover each new screen with a valid result only. Empty and error states at 360 dp are left for the device review.
