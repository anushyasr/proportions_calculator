import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/settings/settings_controller.dart';
import 'core/theme/font_license.dart';
import 'core/tools/favourites_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Load settings first so the first frame already has the right theme.
  final settings = await SettingsController.load();
  final favourites = await FavouritesController.load();
  runApp(FinancialCalculatorApp(settings: settings, favourites: favourites));
}
