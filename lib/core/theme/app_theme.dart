import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Light and dark themes. Calm, flat, neutral surfaces with one accent.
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

  static ThemeData get light => _build(_lightScheme, AppColors.light);
  static ThemeData get dark => _build(_darkScheme, AppColors.dark);

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2F54EB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE5EAFF),
    onPrimaryContainer: Color(0xFF0F2280),
    secondary: Color(0xFF2F54EB),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE5EAFF),
    onSecondaryContainer: Color(0xFF0F2280),
    error: Color(0xFFC5302E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFDE4E3),
    onErrorContainer: Color(0xFFC5302E),
    surface: Color(0xFFF6F7FB),
    onSurface: Color(0xFF0E1525),
    onSurfaceVariant: Color(0xFF5B6478),
    outline: Color(0xFFD9DEEA),
    outlineVariant: Color(0xFFD9DEEA),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFEEF1F8),
    surfaceContainerHigh: Color(0xFFEEF1F8),
    surfaceContainerHighest: Color(0xFFEEF1F8),
    surfaceTint: Colors.transparent,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF0E1525),
    onInverseSurface: Color(0xFFF6F7FB),
    inversePrimary: Color(0xFF8EA6FF),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8EA6FF),
    onPrimary: Color(0xFF0A1A66),
    primaryContainer: Color(0xFF22336F),
    onPrimaryContainer: Color(0xFFDCE3FF),
    secondary: Color(0xFF8EA6FF),
    onSecondary: Color(0xFF0A1A66),
    secondaryContainer: Color(0xFF22336F),
    onSecondaryContainer: Color(0xFFDCE3FF),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF0B0F19),
    errorContainer: Color(0xFF4A1A1A),
    onErrorContainer: Color(0xFFFF8A80),
    surface: Color(0xFF0B0F19),
    onSurface: Color(0xFFE8ECF5),
    onSurfaceVariant: Color(0xFF9AA3B8),
    outline: Color(0xFF2A3247),
    outlineVariant: Color(0xFF2A3247),
    surfaceContainerLowest: Color(0xFF121826),
    surfaceContainerLow: Color(0xFF121826),
    surfaceContainer: Color(0xFF1A2133),
    surfaceContainerHigh: Color(0xFF1A2133),
    surfaceContainerHighest: Color(0xFF1A2133),
    surfaceTint: Colors.transparent,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE8ECF5),
    onInverseSurface: Color(0xFF0B0F19),
    inversePrimary: Color(0xFF2F54EB),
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
        titleTextStyle: text.titleLarge,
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
          side: BorderSide(color: s.outline),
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
          minimumSize: const WidgetStatePropertyAll(Size(64, minTouchTarget)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: WidgetStatePropertyAll(BorderSide(color: s.outline)),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected)
                ? s.primaryContainer
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected)
                ? s.onPrimaryContainer
                : s.onSurface,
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
        side: BorderSide(color: s.outline),
        backgroundColor: Colors.transparent,
        selectedColor: s.primaryContainer,
        labelStyle: text.labelLarge?.copyWith(color: s.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: s.onPrimaryContainer,
        ),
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
          side: BorderSide(color: s.outline),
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
