# Review 04 – Redesign: Price change & Split an amount

**Verdict:** Accepted. Light review: report, diff, checks, and the coder's 4 screenshots. The device review is after 06.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 396/396 pass |
| `flutter build apk --debug` | OK |
| Price change: 12,500 → 10,000 = −20.00%, "To get back to start" +25.00%; % mode +10% → 13,750.00, back −9.09% | ✅ correct |
| Split ratio, 5 shares: amounts add up to exactly 1,000.00; rename "Rent" shows in the legend | ✅ |
| Split percent at 90%: warning, "Add to last share", "Unallocated" slice | ✅ |

The form-state objects with `toJson`/`fromJson` are a good basis for prompt 06. The `ResultHero` additions and the `revision`-keyed fields are accepted.

## Notes
1. **Quick chips wrap onto 2 lines** on the phone, with a lot of space between the arrow and the label. Fixed in prompt 05: a tighter chip style.
2. **Split on a phone is long.** Each share takes two lines, so the donut sits about 1.1 screens down with 3 shares. I'll judge this in the device review after 06. A sticky allocation/total summary may follow.
3. The coder edited the roadmap status in `README.md` ("Report ready for review"). That's fine, but the reviewer owns status changes; coders should leave the README alone.
