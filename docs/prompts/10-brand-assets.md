# Prompt 10 – Brand assets: launcher icon, label, splash, store graphics

> **To the coder:** you implement this prompt. Write the code, run the checks, and write the report.

Read first:
- `docs/prompts/README.md`
- `docs/prompts/decisions.md`
- `docs/prompts/reviews/09-investing-tools.review.md`

Work on `revamp/v2`, with commits prefixed `[10]`.

**No device run and no screenshots in this prompt.** The reviewer's device review comes right after it and checks the icon, the splash and the label on the phone and the tablet. Instead, check the built APK's resources (section F).

## Goal

The launcher icon and splash still show the old orange "Proportions Calculator" tile. Replace them with the **"Rising chart"** mark the owner picked (Dec 14, 2026, design canvas, "Launcher icon options · Berry"):
- three rising bars;
- a trend line with an arrow;
- Berry palette.

The launcher label becomes **"Stock & Finance"**. The store name and the in-app name stay "Stock & Finance Calculator".

## A. The mark (single source of truth)

This is the mark on the Android adaptive-icon grid (108 × 108; the visible area is the middle 72 × 72):

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108">
  <rect width="108" height="108" fill="#A0185E"/>                       <!-- background layer -->
  <g id="foreground">
    <rect x="33" y="62" width="10" height="14" rx="3" fill="#FFE0EF"/>
    <rect x="49" y="54" width="10" height="22" rx="3" fill="#FFE0EF"/>
    <rect x="65" y="44" width="10" height="32" rx="3" fill="#FFE0EF"/>
    <polyline points="31,52 45,40 55,45 73,29" fill="none" stroke="#FFFFFF"
              stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>
    <polyline points="64,29 73,29 73,38" fill="none" stroke="#FFFFFF"
              stroke-width="4.5" stroke-linecap="round" stroke-linejoin="round"/>
  </g>
</svg>
```

1. **Keep it inside the safe zone.** The arrow tip reaches just past the 66 dp safe circle. Scale the foreground group to **0.92 around (54, 54)**: a `<group android:scaleX/scaleY/pivotX/pivotY>` in the vector drawable, and the same transform in the SVG master. Only the arrow tip can end up near a mask edge, and it must not be clipped under a circle, squircle or rounded-square mask.
2. **Commit the masters** to `assets/brand/` (not bundled into the app, so no `pubspec.yaml` assets entry):
   - `icon.svg`, as above with the scale;
   - `icon_monochrome.svg`, the foreground only, one colour (`#000000`), no background;
   - `feature_graphic.svg` (section D).
3. **Colours** come from the theme tokens: `#A0185E` is the light primary, and `#FFE0EF` is the Berry tile tint used on home. Name the Android colours `ic_launcher_background` and `ic_launcher_foreground_soft`. Don't introduce new colour values.

## B. Launcher icon (Android)

1. **Adaptive icon** (`mipmap-anydpi-v26/ic_launcher.xml` and `ic_launcher_round.xml`):
   - background: `@color/ic_launcher_background`;
   - foreground: `@drawable/ic_launcher_foreground`, a **vector drawable** converted by hand from the SVG (rects become paths with rounded corners; the polylines become stroked paths with round caps and joins);
   - `<monochrome>`: `@drawable/ic_launcher_monochrome`, the same shapes, all one colour, for Android 13+ themed icons. The bars and the line must stay distinct shapes, and they must not overlap.
2. **Legacy PNGs**, for API < 26 (check `minSdk`; if it is ≥ 26, say so in the report and skip them):
   - `ic_launcher.png` and `ic_launcher_round.png` at mdpi 48, hdpi 72, xhdpi 96, xxhdpi 144, xxxhdpi 192 px;
   - the full-bleed square with the platform's usual rounded corners, and a circle for `_round`.

   Render them from `icon.svg` with any local tool (for example `rsvg-convert`, Inkscape, or a Flutter test that paints the mark and saves PNGs). Name the tool in the report. Don't add a package to `pubspec.yaml` just for this. A dev dependency is fine if it is removed again or clearly only for tooling: say which you used.
3. In the manifest, set `android:icon="@mipmap/ic_launcher"` and `android:roundIcon="@mipmap/ic_launcher_round"`.
4. **Delete the old icon PNGs** and `drawable/icon.png`. `git grep` must find no reference to them.

## C. Launcher label and splash

1. **Label.**
   - Move the label into `res/values/strings.xml` as `app_name` = "Stock &amp; Finance", and point `android:label` at `@string/app_name`.
   - `appName` in `lib/core/app_info.dart` stays "Stock & Finance Calculator". It is used for the task switcher title, About and share texts. Add a doc comment there saying the launcher label is set separately in `strings.xml`.
2. **Splash, Android 12+** (`values-v31/styles.xml` and `values-night-v31/styles.xml`), `LaunchTheme`:
   - `android:windowSplashScreenBackground`: `@color/launch_background` (#F5F5F7 light, #141218 dark, as now);
   - `android:windowSplashScreenAnimatedIcon`: `@drawable/ic_launcher_foreground`;
   - `android:windowSplashScreenIconBackgroundColor`: `@color/ic_launcher_background`, so the mark sits on a berry circle in both themes.
3. **Splash, below Android 12** (`drawable/launch_background.xml`):
   - the same page colour;
   - the mark centred, 96 dp: a layer with a berry circle (an oval shape) and `ic_launcher_foreground` on top.

   This needs `drawable-night` (or a colour resource that has a night value) so dark mode isn't a light flash.
4. **`NormalTheme`.** The window background behind the first Flutter frame keeps `@color/launch_background`, so the hand-off from splash to app shows no colour jump.

## D. Store graphics (for prompt 11; produced now)

1. **Play icon:** `assets/brand/play_icon_512.png`, 512 × 512, full-bleed square with no rounding (Play applies its own mask), rendered from `icon.svg`.
2. **Feature graphic:** `assets/brand/feature_graphic.svg` and `feature_graphic.png`, 1024 × 500. The layout:
   - Berry background (`#A0185E`), with at most one subtle, darker shape for depth: no gradients and no stock imagery.
   - On the left, the mark at about 180 px on a `#FFE0EF` rounded square (radius about 40).
   - To the right of the mark, "Stock & Finance Calculator" in Plus Jakarta Sans ExtraBold (800), white, about 56 px, on up to two lines.
   - Under it, the line "11 calculators for stocks, investing and loans" in Plus Jakarta Sans Medium (500), `#FFE0EF`, about 28 px.
   - Nothing important within 60 px of any edge (Play crops on some surfaces).
   - Text must render in the real font: convert the text to paths in the SVG, or render with the bundled font file. Look at the PNG and confirm the font is right before committing.
3. Add the strings "Stock & Finance Calculator" and the line under it to a short `assets/brand/README.md`, which lists every file in the folder, what it is for, and how it was rendered. These strings are store copy, not app strings, so they don't go in the ARB.

## E. In-app

1. **`BrandMark` widget** (`lib/core/widgets/brand_mark.dart`): paints the mark with a `CustomPainter` from the same geometry (no SVG package).
   - It takes a `size`, and has a `monochrome` flag that paints everything in one given colour.
   - Colours come from `AppColors` and the `ColorScheme`, not literals. The background is `heroContainer`, the bars are the home "Berry" tile tint, and the line is `onHero`. In dark mode it must look right with the dark tokens.
2. **Where it is used:**
   - Settings › About: a leading 40 dp `BrandMark` in the app name tile;
   - `showLicensePage` / `showAboutDialog`: `applicationIcon`.
3. Add `BrandMark` to the component gallery, at 40, 96 and monochrome.

## F. Checks (instead of a device run)

1. `flutter build apk --debug`, then run `aapt2 dump badging` (or `apkanalyzer manifest print`) on the APK. Paste the `application-label` and `application-icon-*` lines into the report.
2. Unzip the APK and list `res/mipmap-anydpi-v26/*` and the splash styles that ended up in it. Confirm that `ic_launcher_monochrome` is present.
3. A widget test: `BrandMark` paints, at 40 and 96, in light and dark, with no exceptions. Add a golden test only if the repo already uses golden tests; don't start them here.
4. The usual: `flutter analyze` clean, all tests pass, and the debug APK builds.

## G. Carry-over from review 09

1. **Percentage, subtract mode with X > 100.** Show an inline message instead of a result, e.g. "You can't take off more than 100%". It goes in the ARB, with a test. X = 100 still gives 0, with the reverse stat hidden as today.

## Acceptance criteria

- The old icon and splash are gone. The new adaptive, round, monochrome and legacy icons, the splash (12+ and older, light and dark), the label and the store graphics all exist and come from the one mark.
- `assets/brand/` holds the masters, the exports and a README on how they were made.
- `BrandMark` is used in About and the licence page, and is shown in the gallery.
- The checks in F are in the report, and analyze, test and build pass.
- The report lists what the reviewer should look at first in the device review: icon masks on the launcher, themed icon, splash in light and dark, and the label.
