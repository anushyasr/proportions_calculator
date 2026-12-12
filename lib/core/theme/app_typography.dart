import 'package:material_ui/material_ui.dart';

/// Bundled font family (see `assets/fonts/`).
const String appFontFamily = 'PlusJakartaSans';

/// Tabular figures for numeric text.
extension NumericTextStyle on TextStyle {
  /// This style with tabular (fixed-width) digits. Idempotent.
  TextStyle get tabular {
    final features = [...?fontFeatures];
    if (!features.any((f) => f.feature == 'tnum')) {
      features.add(const FontFeature.tabularFigures());
    }
    return copyWith(fontFeatures: features);
  }
}

TextStyle _style(
  double size,
  double line,
  int weight, {
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: appFontFamily,
  fontSize: size,
  height: line / size,
  fontWeight: FontWeight.values[(weight ~/ 100) - 1],
  // A variable font: the weight axis must be set explicitly.
  fontVariations: [FontVariation('wght', weight.toDouble())],
  // Every number in the app uses tabular figures.
  fontFeatures: const [FontFeature.tabularFigures()],
  letterSpacing: letterSpacing,
);

/// Letter spacing of the hero value.
const double heroLetterSpacing = -0.8;

/// The M3 text theme mapped onto Plus Jakarta Sans. Display and headline are
/// 800, title 700, label 600, body 400 / 500. Colours are applied by the
/// caller.
TextTheme buildTextTheme() => TextTheme(
  displayLarge: _style(48, 56, 800, letterSpacing: -0.6),
  displayMedium: _style(40, 48, 800, letterSpacing: -0.6),
  displaySmall: _style(36, 44, 800, letterSpacing: -0.6),
  headlineLarge: _style(32, 40, 800, letterSpacing: -0.6),
  headlineMedium: _style(28, 36, 800, letterSpacing: -0.6),
  headlineSmall: _style(24, 32, 800),
  titleLarge: _style(20, 28, 700),
  titleMedium: _style(16, 24, 700),
  titleSmall: _style(14, 20, 700),
  bodyLarge: _style(16, 24, 500),
  bodyMedium: _style(14, 20, 400),
  bodySmall: _style(12, 16, 400),
  labelLarge: _style(14, 20, 600),
  labelMedium: _style(12, 16, 600),
  labelSmall: _style(11, 16, 600),
);
