import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/app.dart';
import 'package:proportions_calculator/core/settings/settings_controller.dart';
import 'package:proportions_calculator/core/settings/settings_scope.dart';
import 'package:proportions_calculator/core/theme/app_theme.dart';
import 'package:proportions_calculator/core/tools/favourites_controller.dart';
import 'package:proportions_calculator/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A [MaterialApp] with the app's themes and localisation delegates.
Widget testApp(Widget home, {ThemeMode mode = ThemeMode.light}) => MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: mode,
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// Settings with an in-memory store.
Future<SettingsController> memorySettings([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SettingsController.load();
}

/// [testApp] wrapped in a [SettingsScope].
Widget scopedApp(SettingsController c, Widget home) => SettingsScope(
  controller: c,
  child: Builder(
    builder: (context) => testApp(home, mode: context.settings.themeMode),
  ),
);

/// Sets the test window size (logical px, ratio 1) and optional text scale.
void setScreen(WidgetTester t, Size size, {double textScale = 1}) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    t.view.reset();
    t.platformDispatcher.clearAllTestValues();
  });
}

/// The whole app (router and shell) with in-memory stores.
Future<void> pumpShell(
  WidgetTester t, {
  Size size = const Size(360, 800),
  String location = '/',
  List<String> favourites = const [],
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  SharedPreferences.setMockInitialValues({
    FavouritesController.storageKey: favourites,
  });
  final settings = await SettingsController.load();
  final favs = await FavouritesController.load();
  await t.pumpWidget(
    FinancialCalculatorApp(
      settings: settings,
      favourites: favs,
      initialLocation: location,
    ),
  );
  await t.pumpAndSettle();
}

/// Loads the bundled font, so text has real glyph widths. Tests otherwise
/// draw with a square test font, which makes wrapping checks meaningless.
Future<void> loadAppFont(WidgetTester t) async {
  final font = FontLoader('PlusJakartaSans')
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Variable.ttf'));
  await t.runAsync(() async {
    await font.load();
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await t.pump();
}
