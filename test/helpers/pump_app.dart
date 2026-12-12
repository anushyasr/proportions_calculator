import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/settings/settings_controller.dart';
import 'package:proportions_calculator/core/settings/settings_scope.dart';
import 'package:proportions_calculator/core/theme/app_theme.dart';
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
