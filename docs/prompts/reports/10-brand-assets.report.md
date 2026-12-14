# Report 10 – Brand assets: launcher icon, label, splash, store graphics

## Summary
The launcher icon, splash and store graphics now come from the "Rising chart" mark, and the launcher label is "Stock & Finance". `BrandMark` is used in About, the licence page and the gallery. Taking more than 100% off in Percentage now shows a message. No device run, as the prompt asked.

## Checklist
- A. ✅ Masters in `assets/brand/`, foreground scaled 0.92; colours `ic_launcher_background` / `ic_launcher_foreground_soft`.
- B1. ✅ Adaptive and round icons with vector foreground and monochrome layers; bars and line don't overlap.
- B2. ✅ Legacy PNGs (`minSdk` is 24, so they are needed), rendered with headless Google Chrome by `tool/render_brand.py`.
- B3–4. ✅ Manifest `icon` / `roundIcon`; old PNGs replaced, `drawable/icon.png` deleted (`git grep` finds it only in the prompt).
- C. ✅ `app_name` label, v31 splash styles (light and night), pre-12 `launch_background`, `NormalTheme` on the plain page colour.
- D. ✅ Play icon, feature graphic (SVG and PNG, font checked in the PNG), README.
- E. ✅ `BrandMark` in the About tile, licence page and gallery.
- F. ✅ See below. No golden tests (the repo has none).
- G. ✅ Subtract with X > 100 shows "You can't take off more than 100%", with domain and widget tests.

## Commits
461f2b0 [10] Add Rising chart brand assets, launcher label, splash and BrandMark
(plus this report)

## Verification
- flutter analyze: no issues
- flutter test: 820 passed
- flutter build apk --debug: ok
- Manual run: none, by instruction. Only the rendered PNGs were looked at. `BrandMark` and the splash have not been seen on screen.

`aapt2 dump badging` (the label repeats identically for every locale; lines omitted):
```
application-label:'Stock & Finance'
application-icon-160:'res/mipmap-anydpi-v26/ic_launcher.xml'
application-icon-240:'res/mipmap-anydpi-v26/ic_launcher.xml'
application-icon-320:'res/mipmap-anydpi-v26/ic_launcher.xml'
application-icon-480:'res/mipmap-anydpi-v26/ic_launcher.xml'
application-icon-640:'res/mipmap-anydpi-v26/ic_launcher.xml'
application-icon-65534:'res/mipmap-anydpi-v26/ic_launcher.xml'
```

APK contents:
- `res/mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_round.xml`; both point `<monochrome>` at `drawable/ic_launcher_monochrome`, which is present.
- `style/LaunchTheme` in `v31` and `night-v31`: splash background `@color/launch_background`, icon `@drawable/ic_launcher_foreground`, icon background `@color/ic_launcher_background`.
- `style/NormalTheme`: `@color/launch_background`.

## Decisions & deviations
- **Feature graphic mark:** its bars are `#FFE0EF` and would vanish on the `#FFE0EF` square, so on that square the whole mark is berry `#A0185E`.
- **Feature graphic depth:** one circle in `#7D1449` (the dark hero token). Text is live, loading the bundled font; the SVG renders correctly only from inside the repo.
- **`BrandMark` in dark mode:** bars use `onHeroMuted`, because the dark Berry tile (`#3A1729`) is too dim on the dark hero (`#7D1449`). Light mode uses the tile tint as specified.
- **Crop:** the legacy PNGs, the Play icon and `BrandMark` show the middle 72 of the 108 grid, matching the adaptive icon. Legacy icons fill the whole PNG, with no keyline padding.
- **Tooling:** `tool/render_brand.py` is new (Python standard library and Chrome; no packages).

## Look at first in the device review
1. Launcher icon under the circle, squircle and rounded-square masks (arrow tip).
2. Themed icon (Android 13+).
3. Splash in light and dark, and the hand-off to the first frame.
4. Label "Stock & Finance" (whether it truncates).
5. `BrandMark` in Settings › About and the licence page, both themes.

## Known issues / follow-ups
- Below Android 12 the splash keeps the dark parent theme it already had (status bar icons).
- iOS icons and launch screen are unchanged.
