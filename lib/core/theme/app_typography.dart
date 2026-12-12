import 'package:material_ui/material_ui.dart';

/// Bundled font family (see `assets/fonts/`).
const String appFontFamily = 'Inter';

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

TextStyle _style(double size, double line, int weight) => TextStyle(
  fontFamily: appFontFamily,
  fontSize: size,
  height: line / size,
  fontWeight: FontWeight.values[(weight ~/ 100) - 1],
  // Inter is a variable font: the weight axis must be set explicitly.
  fontVariations: [FontVariation('wght', weight.toDouble())],
  // Every number in the app uses tabular figures.
  fontFeatures: const [FontFeature.tabularFigures()],
  letterSpacing: 0,
);

/// The M3 text theme mapped onto Inter. Colours are applied by the caller.
TextTheme buildTextTheme() => TextTheme(
  displayLarge: _style(48, 56, 600),
  displayMedium: _style(40, 48, 600),
  displaySmall: _style(36, 44, 600),
  headlineLarge: _style(32, 40, 600),
  headlineMedium: _style(28, 36, 600),
  headlineSmall: _style(24, 32, 600),
  titleLarge: _style(20, 28, 600),
  titleMedium: _style(16, 24, 600),
  titleSmall: _style(14, 20, 600),
  bodyLarge: _style(16, 24, 400),
  bodyMedium: _style(14, 20, 400),
  bodySmall: _style(12, 16, 400),
  labelLarge: _style(14, 20, 500),
  labelMedium: _style(12, 16, 500),
  labelSmall: _style(11, 16, 500),
);
