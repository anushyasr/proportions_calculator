# Review 10 – Brand assets (and the device review for 07–10)

**Verdict:** Accepted, with a few fixes that go into prompt 11. This was the device review planned after 10: first `Pixel_10_Pro`, then `Pixel_Tablet`, one at a time, with emulator windows open.

## Checks
| Check | Result |
|-------|--------|
| `flutter analyze` | No issues |
| `flutter test` | 820/820 pass |
| `flutter build apk --debug` | OK |
| `assets/brand/` | Play icon 512 and feature graphic look right; the real font renders in the PNG ✅ |

## Phone (`Pixel_10_Pro`, 412 dp, Android 17)
| Area | Result |
|------|--------|
| Launcher icon (circle mask) | ✅ Clear at launcher size; the arrow tip is not clipped |
| Launcher label | ❌ Shown as "Stock & Finan…" (finding 1) |
| Themed icon | Not seen: the launcher's "Minimal" icon style didn't apply on the emulator. The APK contains `ic_launcher_monochrome` (report F2) |
| Splash, light and dark | ✅ Berry circle on `#F5F5F7` / `#141218`; no colour jump into the first frame |
| Settings › About `BrandMark` (dark) | ✅ |
| "Your data" footnote | ✅ New wording |
| P&L hero with Copy, Save and Share at 412 dp | ✅ Fits; the value isn't squeezed |
| Save sheet + keyboard | ✅ The sheet rises above the keyboard |
| After saving | ❌ The keyboard opens again over the result (finding 2) |
| Share | ✅ System sheet with the plain-text summary; no keyboard afterwards |
| History, Saved tab with a name; home Recent (3 rows, See all) | ✅ |
| Restart: recents kept; an invalid Percentage isn't recorded | ✅ |
| Compound interest 10,000 at 8% for 10 years, monthly | ✅ 22,196.40, interest 12,196.40, effective 8.30%; dropdown matches the fields; chart and legend fine |
| Recurring investment 5,000, 12%, 10 years, 10% step-up | ✅ 1,687,163.13 / 956,245.48 / 730,917.65 / final 11,789.74; More options and timing labels fit |
| CAGR 10,000 → 25,000 over 5 years | ✅ +20.11%, +150.00%, 2.50×; ❌ "+$15,000.00" wraps after the "+" (finding 3) |
| Percentage 200 + 18% | ✅ 236, added 36, "before was 169.49"; − 150% shows the new message |
| Home chips | Acceptable: "Everyday" is cut at the edge, which reads as scrollable |
| Dark home | ✅ |

## Tablet (`Pixel_Tablet`, 1280 × 800 dp)
| Area | Result |
|------|--------|
| Splash | ✅ |
| Landscape list-detail with all 11 tools; SIP two columns (inputs, then hero, stats and chart) | ✅ 1,161,695.38 |
| Picking another tool in the list records a recent; History opens in the detail pane; tapping an entry reopens SIP with its inputs | ✅ |
| Portrait home after leaving a tool (D1 from review 06) | ✅ The headline is full size; Recent and 3-column grid fine |

The tablet was rotated back to auto-rotate and shut down afterwards.

## Findings (fixed in prompt 11)
1. **Launcher label truncates.** "Stock & Finance" doesn't fit the Pixel launcher (about 13 characters fit). The owner chose **"Finance Calc"** (Dec 14, 2026).
2. **Keyboard returns after the save sheet.** When the sheet closes, focus goes back to the last text field and the keyboard covers the result. Clear focus before opening any sheet, dialog or menu from the result actions and the app bar overflow.
3. **Stat values break inside a number.** In CAGR's three-column stat row at 412 dp, "+$15,000.00" shows "+" on one line and "$15,000.00" on the next. A value in `StatTile` must stay on one line and scale down to fit. The label may wrap to two lines.
4. **Save sheet has no title.** Add "Save calculation" above the name field (minor).
5. **Long tool titles get small.** "Recurring investment (SIP)" scales down to about 13 sp in the phone app bar. Acceptable for now, so no change.
