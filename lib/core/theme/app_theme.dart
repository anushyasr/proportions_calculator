import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Light and dark themes. "Soft · Berry": a grey page, borderless cards, one berry accent.
abstract final class AppTheme {
  /// Transparent status and navigation bars with icons that contrast with
  /// the theme's surface.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final darkIcons = brightness == Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: darkIcons ? Brightness.dark : Brightness.light,
      statusBarBrightness: darkIcons ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: darkIcons
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// Chip and icon-button fill: the card colour in light, a step up in dark.
  static Color chipBackground(ColorScheme s) => s.brightness == Brightness.light
      ? s.surfaceContainerLowest
      : s.surfaceContainer;

  static ThemeData get light => _build(_lightScheme, AppColors.light);
  static ThemeData get dark => _build(_darkScheme, AppColors.dark);

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFA0185E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFE0EF),
    onPrimaryContainer: Color(0xFF6E0F40),
    secondary: Color(0xFFA0185E),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFE0EF),
    onSecondaryContainer: Color(0xFF6E0F40),
    error: Color(0xFFC5302E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFDE4E3),
    onErrorContainer: Color(0xFFC5302E),
    surface: Color(0xFFF5F5F7),
    onSurface: Color(0xFF16151F),
    onSurfaceVariant: Color(0xFF6B6880),
    outline: Color(0xFFE4E2EA),
    outlineVariant: Color(0xFFE4E2EA),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFF0EFF4),
    surfaceContainerHigh: Color(0xFFF0EFF4),
    surfaceContainerHighest: Color(0xFFE9E7EF),
    surfaceTint: Colors.transparent,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF16151F),
    onInverseSurface: Color(0xFFF5F5F7),
    inversePrimary: Color(0xFFFF8CC6),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFF8CC6),
    onPrimary: Color(0xFF4D0A2E),
    primaryContainer: Color(0xFF5C1238),
    onPrimaryContainer: Color(0xFFFFD9EB),
    secondary: Color(0xFFFF8CC6),
    onSecondary: Color(0xFF4D0A2E),
    secondaryContainer: Color(0xFF5C1238),
    onSecondaryContainer: Color(0xFFFFD9EB),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF0B0F19),
    errorContainer: Color(0xFF4A1A1A),
    onErrorContainer: Color(0xFFFF8A80),
    surface: Color(0xFF141218),
    onSurface: Color(0xFFF3EFF6),
    onSurfaceVariant: Color(0xFFB4ADC0),
    outline: Color(0xFF3A3542),
    outlineVariant: Color(0xFF3A3542),
    surfaceContainerLowest: Color(0xFF1E1B23),
    surfaceContainerLow: Color(0xFF1E1B23),
    surfaceContainer: Color(0xFF2A2630),
    surfaceContainerHigh: Color(0xFF2A2630),
    surfaceContainerHighest: Color(0xFF332E3A),
    surfaceTint: Colors.transparent,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFF3EFF6),
    onInverseSurface: Color(0xFF141218),
    inversePrimary: Color(0xFFA0185E),
  );

  static ThemeData _build(ColorScheme s, AppColors colors) {
    final text = buildTextTheme().apply(
      bodyColor: s.onSurface,
      displayColor: s.onSurface,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.button),
    );
    const buttonSize = Size(64, minTouchTarget);
    const buttonPadding = EdgeInsets.symmetric(horizontal: Gap.xl);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.input),
      borderSide: c == Colors.transparent
          ? BorderSide.none
          : BorderSide(color: c, width: w),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: s.brightness,
      colorScheme: s,
      extensions: [colors],
      fontFamily: appFontFamily,
      textTheme: text,
      primaryTextTheme: text,
      scaffoldBackgroundColor: s.surface,
      canvasColor: s.surface,
      dividerColor: s.outline,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: s.surface,
        foregroundColor: s.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontVariations: const [FontVariation('wght', 800)],
          color: s.onSurface,
        ),
        systemOverlayStyle: overlayStyle(s.brightness),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        color: s.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: s.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.l,
          vertical: Gap.m,
        ),
        labelStyle: text.bodyLarge?.copyWith(color: s.onSurfaceVariant),
        floatingLabelStyle: text.labelLarge?.copyWith(color: s.primary),
        hintStyle: text.bodyLarge?.copyWith(color: s.onSurfaceVariant),
        helperStyle: text.labelMedium?.copyWith(color: s.onSurfaceVariant),
        errorStyle: text.labelMedium?.copyWith(color: s.error),
        prefixStyle: text.bodyLarge?.copyWith(color: s.onSurfaceVariant),
        suffixStyle: text.bodyLarge?.copyWith(color: s.onSurfaceVariant),
        border: border(Colors.transparent),
        enabledBorder: border(Colors.transparent),
        disabledBorder: border(Colors.transparent),
        focusedBorder: border(s.primary, 2),
        errorBorder: border(s.error),
        focusedErrorBorder: border(s.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: s.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: const WidgetStatePropertyAll(BorderSide.none),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected)
                ? s.primary
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (st) =>
                st.contains(WidgetState.selected) ? s.onPrimary : s.onSurface,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: s.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: s.primaryContainer,
        height: 72,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
        iconTheme: WidgetStateProperty.resolveWith(
          (st) => IconThemeData(
            color: st.contains(WidgetState.selected)
                ? s.onPrimaryContainer
                : s.onSurfaceVariant,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide.none,
        backgroundColor: chipBackground(s),
        selectedColor: s.primary,
        checkmarkColor: s.onPrimary,
        labelStyle: text.labelLarge?.copyWith(color: s.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: s.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: Gap.s),
      ),
      dividerTheme: DividerThemeData(color: s.outline, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: s.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: s.onInverseSurface),
        actionTextColor: s.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.input),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: s.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: s.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: minTouchTarget,
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.l),
        iconColor: s.onSurfaceVariant,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodyMedium?.copyWith(color: s.onSurfaceVariant),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected)
              ? s.onPrimary
              : s.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected)
              ? s.primary
              : s.surfaceContainer,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? s.primary : s.outline,
        ),
      ),
    );
  }
}
