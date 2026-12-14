# Brand assets

The "Rising chart" mark. Not bundled into the app.

| File | What it is for | Made how |
|------|----------------|----------|
| `icon.svg` | Master: the adaptive-icon grid (108 × 108) | by hand |
| `icon_monochrome.svg` | Master: foreground only, one colour | by hand |
| `feature_graphic.svg` | Master: Play feature graphic, 1024 × 500 | by hand; loads `../fonts/PlusJakartaSans-Variable.ttf` |
| `feature_graphic.png` | Play store listing | rendered from `feature_graphic.svg` |
| `play_icon_512.png` | Play store icon, full-bleed square (Play masks it) | rendered from `icon.svg`, middle 72 of 108 |

## Rendering

`python3 tool/render_brand.py` (from the repository root) renders the PNGs with
headless Google Chrome, including the legacy launcher icons in
`android/app/src/main/res/mipmap-*`. No packages needed.

The Android vector drawables (`drawable/ic_launcher_foreground.xml` and
`ic_launcher_monochrome.xml`) and `lib/core/widgets/brand_mark.dart` repeat the
geometry of `icon.svg`: change them together.

## Labels

The launcher label is "Finance Calc" (`app_name` in
`android/app/src/main/res/values/strings.xml`); the store title and in-app name
are the full one.

## Store copy

- Title: "Stock & Finance Calculator"
- Line: "11 calculators for stocks, investing and loans"
