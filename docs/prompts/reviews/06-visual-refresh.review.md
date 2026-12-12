# Review 06 – Visual refresh: "Soft · Berry"

**Verdict:** Accepted. This was the planned device review: `Pixel_10_Pro`, then `Pixel_Tablet`, one at a time.

| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 575/575 pass |
| `flutter build apk --debug` | OK |
| Light colours sampled from a phone screenshot | Page `#F5F5F7`, search and chips `#FFFFFF`, tiles `#D9F2EC` / `#FFE0EF` / `#FFEACC`, accent `#A0185E`: exactly the spec |
| Loan 1,000,000 @ 8.5% over 30 years (phone) | 7,689.13, interest 1,768,088.54 ✅ |
| Loan, 20 years (tablet) | 8,678.23 ✅ (matches the 01 baseline) |
| 30-year **monthly** schedule, 25 fast flings to the end (carried over from 05) | Reached month 360 with balance 0.00; smooth to the eye ✅ |
| Rule of three in dark mode (carried over from 05) | 2 : 4 = 5 : 10, solved slot and hero correct ✅ |
| Split, 1,000 at 50/30/20 | 500 / 300 / 200, donut and legend correct ✅ |
| Settings (light) | Grouped cards, pill segments ✅ |
| Tablet landscape (list-detail) | Tinted rows, selected pill, two-column Loan with hero, tiles, balance chart and schedule ✅ |
| Tablet portrait | Two-column Loan ✅; 3-column tile grid ✅ |

**The owner's "pages look darker" concern.**
- **Cause:** the theme follows the system by default. On a phone in dark mode the app is dark, and 3 of the 8 screenshots are dark.
- **Light-mode colours** were measured on the emulator and match the spec.
- **Decision:** the owner confirmed it was dark mode. No change.

**Splash and icon:** unchanged, as the prompt required. Only the launch background colour changed, from the template's red to the page colour.

The coder's decisions are accepted:
- results go straight on the page;
- custom `ChoiceSegment`;
- no badge in compare mode;
- the big donut card is dropped;
- `valueColor` is removed.

## Findings (fix in the next prompt)
1. **The home header looks collapsed at the top of the list.**
   - On the tablet in portrait (medium width), after coming back from a tool, the home showed the small app bar ("Stock & Finance Calculator", with a divider) although the list was at the top.
   - The big "What do you want to work out?" headline was missing.
   - Check the phone too: go back from a tool, and rotate.
   - The header must match the scroll position.
2. **The Loan hero sub-line wraps** on the phone ("for 360 months · total" / "$2,768,088.54").
   - Put the total on its own line on purpose, or shrink the donut to 72 dp below 400 dp of card width.
   - It should not break in the middle of a phrase.
3. **"Interest vs loan" wraps** ("177% of the loan / amount"), so the two tiles in that row have different heights.
   - Show the value as "177%" and put the meaning in the label ("Interest as % of loan").
   - Tiles in a row should have equal height.
4. **Two settings buttons on expanded width:** one in the list pane header and one in the tool app bar. Keep only the list pane's.
5. **Keyboard "next" on Loan, to check.**
   - On the phone, tapping the keyboard's next key in Loan amount closed the keyboard instead of moving to Interest rate.
   - I drove the emulator with adb taps, so this may be my tap position.
   - Check it by hand on the device and add a widget test that `TextInputAction.next` moves focus across all fields in each tool.
6. **Split is long on a phone** (also in review 04): the result starts about 1.2 screens down with 3 shares.
   - Add a compact sticky summary (allocated %, total) or a "jump to result" affordance.
   - It is a design task; it can go with the history work.

## Notes
- Fast `adb input text` bursts garbled the amount field ("$0"). Typing one key at a time works, so it's an automation artefact, not a user bug.
- The floating label sitting on the top edge of filled fields looks fine on the device. Keep it.
