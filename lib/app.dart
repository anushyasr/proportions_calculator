import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'core/app_info.dart';
import 'core/data/app_data.dart';
import 'core/settings/settings_controller.dart';
import 'core/settings/settings_scope.dart';
import 'core/theme/app_theme.dart';
import 'core/tools/favourites_controller.dart';
import 'l10n/app_localizations.dart';

class FinancialCalculatorApp extends StatefulWidget {
  const FinancialCalculatorApp({
    required this.settings,
    required this.favourites,
    required this.data,
    super.key,
    this.initialLocation = '/',
  });

  final SettingsController settings;
  final FavouritesController favourites;
  final AppData data;
  final String initialLocation;

  @override
  State<FinancialCalculatorApp> createState() => _FinancialCalculatorAppState();
}

class _FinancialCalculatorAppState extends State<FinancialCalculatorApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) widget.data.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.data.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDataScope(
      data: widget.data,
      child: SettingsScope(
        controller: widget.settings,
        child: FavouritesScope(
          controller: widget.favourites,
          child: Builder(
            builder: (context) => MaterialApp.router(
              onGenerateTitle: (_) => appName,
              title: appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: context.settings.themeMode,
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router,
              builder: (context, child) =>
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    // Transparent bars; icon brightness follows the theme.
                    value: AppTheme.overlayStyle(Theme.of(context).brightness),
                    // Tapping outside a field hides the keyboard, everywhere.
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      // Not a control: screen readers would announce the
                      // whole screen as an unnamed button.
                      excludeFromSemantics: true,
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      child: child,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
