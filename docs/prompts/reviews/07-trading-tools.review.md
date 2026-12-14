# Review 07 – New tools, set 1 (trading)

**Verdict:** Accepted. I did a light review (report, diff, checks, screenshots, and my own probes of the domain maths). The device review is after 10.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 708/708 pass |
| P&L formulas (fees, tax only on a positive result, return on entry cost, long and short break-even) | Match the prompt ✅ |
| Probe: position size, account 3, 10% risk, entry 1.1, stop 1.0 (0.3 ÷ 0.1 floating-point trap) | 3 units ✅ (epsilon floor) |
| Probe: short position size, entry 50, stop 52, target 44 | 50 units, R:R 3.0 ✅; target 56 is flagged as the wrong side ✅ |
| Probe: averaging **up**, 100 @ 50, buy at 60, target 55 | buy 100 ✅ |
| Screenshots | P&L long with 20% tax: +391.60, +7.82% after tax, break-even 50.10 ✅; Position size: 50 units, 25.00%, 1 : 3.00 ✅ |

These decisions are accepted:
- 4-decimal inputs;
- P&L stores entry and exit prices, so switching direction keeps the trade order;
- tax shows only when it is charged;
- the "See result" pill measures the first 120 dp;
- `IntrinsicHeight` in `StatRow`.

Both root-cause write-ups are good:
- **D1:** the expanded header height equalled the collapsed height.
- **D5:** the clear buttons were stealing focus.

The **%/amount toggle** shows the currency symbol from Settings, with a fallback when the currency is set to None. Good.

## Notes
1. **The tablet wasn't run.** Recheck D1 (home headline) and the new tools in list-detail at the device review after 10. Prompt 08 asks the coder to look at the tablet too, after shutting the phone down.
2. **New shared widgets** (`MoreOptions`, `UnitNumberField`, the "See result" pill) need adding to the component gallery. Added to prompt 08.
3. **P&L with "More options" open:** the hero drops below the fold. That's acceptable, since the pill covers it if enabled. Prompt 08 turns the pill on for P&L too.
