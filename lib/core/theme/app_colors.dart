import 'package:material_ui/material_ui.dart';

/// Colour tokens that `ColorScheme` has no slot for: gain / loss / warning and
/// the chart palette. Read with `Theme.of(context).extension<AppColors>()` or
/// the `context.appColors` shortcut.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.gain,
    required this.gainContainer,
    required this.loss,
    required this.lossContainer,
    required this.warning,
    required this.warningContainer,
    required this.neutral,
    required this.neutralContainer,
    required this.chart,
  });

  final Color gain;
  final Color gainContainer;
  final Color loss;
  final Color lossContainer;
  final Color warning;
  final Color warningContainer;

  /// Text / container for "no change".
  final Color neutral;
  final Color neutralContainer;

  /// 8-series palette for splits and donuts.
  final List<Color> chart;

  /// Chart colour for series [i] (wraps around).
  Color chartColor(int i) => chart[i % chart.length];

  static const List<Color> chartPalette = [
    Color(0xFF2F54EB),
    Color(0xFF12A3A3),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF10B981),
    Color(0xFFF97316),
    Color(0xFF64748B),
  ];

  static const light = AppColors(
    gain: Color(0xFF117C59),
    gainContainer: Color(0xFFDDF5EA),
    loss: Color(0xFFC5302E),
    lossContainer: Color(0xFFFDE4E3),
    warning: Color(0xFFA15C00),
    warningContainer: Color(0xFFFFF1D6),
    neutral: Color(0xFF5B6478),
    neutralContainer: Color(0xFFEEF1F8),
    chart: chartPalette,
  );

  static const dark = AppColors(
    gain: Color(0xFF4CD69B),
    gainContainer: Color(0xFF123A2C),
    loss: Color(0xFFFF8A80),
    lossContainer: Color(0xFF4A1A1A),
    warning: Color(0xFFFFB74D),
    warningContainer: Color(0xFF3D2A0A),
    neutral: Color(0xFF9AA3B8),
    neutralContainer: Color(0xFF1A2133),
    chart: chartPalette,
  );

  @override
  AppColors copyWith({
    Color? gain,
    Color? gainContainer,
    Color? loss,
    Color? lossContainer,
    Color? warning,
    Color? warningContainer,
    Color? neutral,
    Color? neutralContainer,
    List<Color>? chart,
  }) => AppColors(
    gain: gain ?? this.gain,
    gainContainer: gainContainer ?? this.gainContainer,
    loss: loss ?? this.loss,
    lossContainer: lossContainer ?? this.lossContainer,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    neutral: neutral ?? this.neutral,
    neutralContainer: neutralContainer ?? this.neutralContainer,
    chart: chart ?? this.chart,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      gain: Color.lerp(gain, other.gain, t)!,
      gainContainer: Color.lerp(gainContainer, other.gainContainer, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      lossContainer: Color.lerp(lossContainer, other.lossContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralContainer: Color.lerp(
        neutralContainer,
        other.neutralContainer,
        t,
      )!,
      chart: t < 0.5 ? chart : other.chart,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
