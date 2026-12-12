import 'package:material_ui/material_ui.dart';

import '../tools/tool_category.dart';

/// Colours of one tool category's tile on the home screen. Title text on a
/// tile is `onSurface`.
@immutable
class ToolTint {
  const ToolTint({
    required this.tile,
    required this.badge,
    required this.onBadge,
    required this.onTileMuted,
  });

  /// Card background.
  final Color tile;

  /// The icon square.
  final Color badge;

  /// The icon colour on [badge].
  final Color onBadge;

  /// Description text on [tile].
  final Color onTileMuted;

  static ToolTint lerp(ToolTint a, ToolTint b, double t) => ToolTint(
    tile: Color.lerp(a.tile, b.tile, t)!,
    badge: Color.lerp(a.badge, b.badge, t)!,
    onBadge: Color.lerp(a.onBadge, b.onBadge, t)!,
    onTileMuted: Color.lerp(a.onTileMuted, b.onTileMuted, t)!,
  );
}

/// Colour tokens that `ColorScheme` has no slot for: the solid result card,
/// tool tints, gain / loss / warning and the chart palette. Read with
/// `Theme.of(context).extension<AppColors>()` or the `context.appColors`
/// shortcut.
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
    required this.heroContainer,
    required this.onHero,
    required this.onHeroMuted,
    required this.heroTrack,
    required this.heroRing,
    required this.loansTint,
    required this.tradingTint,
    required this.everydayTint,
    required this.investingTint,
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

  /// 8-series palette for splits, donuts and bars.
  final List<Color> chart;

  /// The solid result card.
  final Color heroContainer;
  final Color onHero;

  /// Label and sub-line on the hero card.
  final Color onHeroMuted;

  /// Donut track / bar background on the hero card.
  final Color heroTrack;

  /// Donut value on the hero card.
  final Color heroRing;

  final ToolTint loansTint;
  final ToolTint tradingTint;
  final ToolTint everydayTint;
  final ToolTint investingTint;

  /// Chart colour for series [i] (wraps around).
  Color chartColor(int i) => chart[i % chart.length];

  /// Tile colours of [category].
  ToolTint tint(ToolCategory category) => switch (category) {
    ToolCategory.loans => loansTint,
    ToolCategory.trading => tradingTint,
    ToolCategory.everyday => everydayTint,
    ToolCategory.investing => investingTint,
  };

  static const light = AppColors(
    gain: Color(0xFF117C59),
    gainContainer: Color(0xFFDDF5EA),
    loss: Color(0xFFC5302E),
    lossContainer: Color(0xFFFDE4E3),
    warning: Color(0xFFA15C00),
    warningContainer: Color(0xFFFFF1D6),
    neutral: Color(0xFF5B6478),
    neutralContainer: Color(0xFFEEF1F8),
    chart: [
      Color(0xFFA0185E),
      Color(0xFF0F6E5A),
      Color(0xFFD97A0B),
      Color(0xFF3B4FC4),
      Color(0xFF8B5CF6),
      Color(0xFF0E8FA8),
      Color(0xFFD35A49),
      Color(0xFF64748B),
    ],
    heroContainer: Color(0xFFA0185E),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFFFD6EA),
    heroTrack: Color(0xFFD35A97),
    heroRing: Color(0xFFFFFFFF),
    loansTint: ToolTint(
      tile: Color(0xFFFFE0EF),
      badge: Color(0xFFA0185E),
      onBadge: Color(0xFFFFFFFF),
      onTileMuted: Color(0xFF5A2A42),
    ),
    tradingTint: ToolTint(
      tile: Color(0xFFD9F2EC),
      badge: Color(0xFF0F6E5A),
      onBadge: Color(0xFFFFFFFF),
      onTileMuted: Color(0xFF2D5048),
    ),
    everydayTint: ToolTint(
      tile: Color(0xFFFFEACC),
      badge: Color(0xFF9A5208),
      onBadge: Color(0xFFFFFFFF),
      onTileMuted: Color(0xFF5C3A12),
    ),
    investingTint: ToolTint(
      tile: Color(0xFFE0E6FF),
      badge: Color(0xFF3B4FC4),
      onBadge: Color(0xFFFFFFFF),
      onTileMuted: Color(0xFF2F3760),
    ),
  );

  static const dark = AppColors(
    gain: Color(0xFF4CD69B),
    gainContainer: Color(0xFF123A2C),
    loss: Color(0xFFFF8A80),
    lossContainer: Color(0xFF4A1A1A),
    warning: Color(0xFFFFB74D),
    warningContainer: Color(0xFF3D2A0A),
    neutral: Color(0xFF9AA3B8),
    neutralContainer: Color(0xFF2A2630),
    chart: [
      Color(0xFFFF8CC6),
      Color(0xFF5FD3B4),
      Color(0xFFFFB35C),
      Color(0xFF9AABFF),
      Color(0xFFC4A1FF),
      Color(0xFF5CC8E0),
      Color(0xFFF28B6B),
      Color(0xFFA9B4C8),
    ],
    heroContainer: Color(0xFF7D1449),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFFFC9E2),
    heroTrack: Color(0xFFB0457F),
    heroRing: Color(0xFFFFFFFF),
    loansTint: ToolTint(
      tile: Color(0xFF3A1729),
      badge: Color(0xFFFF8CC6),
      onBadge: Color(0xFF3A0A22),
      onTileMuted: Color(0xFFE3C4D4),
    ),
    tradingTint: ToolTint(
      tile: Color(0xFF12302A),
      badge: Color(0xFF5FD3B4),
      onBadge: Color(0xFF04251D),
      onTileMuted: Color(0xFFBFDCD3),
    ),
    everydayTint: ToolTint(
      tile: Color(0xFF3A2814),
      badge: Color(0xFFFFB35C),
      onBadge: Color(0xFF2E1A00),
      onTileMuted: Color(0xFFE6D0B5),
    ),
    investingTint: ToolTint(
      tile: Color(0xFF1E2546),
      badge: Color(0xFF9AABFF),
      onBadge: Color(0xFF101A4D),
      onTileMuted: Color(0xFFC9D0F2),
    ),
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
    Color? heroContainer,
    Color? onHero,
    Color? onHeroMuted,
    Color? heroTrack,
    Color? heroRing,
    ToolTint? loansTint,
    ToolTint? tradingTint,
    ToolTint? everydayTint,
    ToolTint? investingTint,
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
    heroContainer: heroContainer ?? this.heroContainer,
    onHero: onHero ?? this.onHero,
    onHeroMuted: onHeroMuted ?? this.onHeroMuted,
    heroTrack: heroTrack ?? this.heroTrack,
    heroRing: heroRing ?? this.heroRing,
    loansTint: loansTint ?? this.loansTint,
    tradingTint: tradingTint ?? this.tradingTint,
    everydayTint: everydayTint ?? this.everydayTint,
    investingTint: investingTint ?? this.investingTint,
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
      heroContainer: Color.lerp(heroContainer, other.heroContainer, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      onHeroMuted: Color.lerp(onHeroMuted, other.onHeroMuted, t)!,
      heroTrack: Color.lerp(heroTrack, other.heroTrack, t)!,
      heroRing: Color.lerp(heroRing, other.heroRing, t)!,
      loansTint: ToolTint.lerp(loansTint, other.loansTint, t),
      tradingTint: ToolTint.lerp(tradingTint, other.tradingTint, t),
      everydayTint: ToolTint.lerp(everydayTint, other.everydayTint, t),
      investingTint: ToolTint.lerp(investingTint, other.investingTint, t),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
