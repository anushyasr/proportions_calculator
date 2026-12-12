# Review 05 – Redesign: Rule of three & Loan instalment (EMI)

**Verdict:** Accepted. I did a light review (report, diff and checks); the device review is after 06.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 452/452 pass |
| Coder's run on Pixel_10_Pro | EMI 1,000,000 @ 8.5% over 20 years = 8,678.23 (matches the 01 baseline); Rule of three 2 : 4 = 5 : 10 |

The decisions the coder made are accepted:
- the schedule goes in the right column on two-column layouts;
- `CalculatorLayout` moves to slivers;
- the scale factor is C ÷ A;
- months → years rounds to 1 decimal;
- "start month" means the first instalment.

## Notes
1. **The owner picked a new visual direction, "Soft · Berry".** Prompt 06 is now the visual refresh. Persistence moves to 07, and every later prompt moves down by one.
2. **Expanded month rows lose the card's side border.** Handled in 06 (borderless cards, rows inside the card shape).
3. **Checks left for the device review after 06:**
   - scroll the 30-year *monthly* view fast to the end;
   - Rule of three in dark mode;
   - the "11 months" partial-year label wrapping.
4. **`ruleTooLarge` is reused as a generic "too large" message.** Rename it to a shared string when the next tool needs it (prompt 08).
