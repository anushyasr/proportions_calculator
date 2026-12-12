import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'core/app_info.dart';
import 'core/settings/settings_controller.dart';
import 'core/settings/settings_scope.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/settings_screen.dart';
import 'l10n/app_localizations.dart';
import 'features/emi/presentation/emi_screen.dart';
import 'features/proportion/presentation/proportion_screen.dart';
import 'features/split/presentation/split_screen.dart';
import 'features/stock_change/presentation/stock_change_screen.dart';

class FinancialCalculatorApp extends StatelessWidget {
  const FinancialCalculatorApp({required this.settings, super.key});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: settings,
      child: Builder(
        builder: (context) => MaterialApp(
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
          home: const MainNavigationScreen(),
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // 1. Reordered Pages
  final List<Widget> _pages = const [
    StockChangeScreen(),
    SplitScreen(),
    ProportionScreen(),
    EmiScreen(),
  ];

  // 2. Reordered Titles
  final List<String> _titles = [
    'Stock & Movement',
    'Share Splitter',
    'Rule of Three',
    'EMI Calculator',
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_titles[_currentIndex]),
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context).settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.trending_up_outlined),
              activeIcon: Icon(Icons.trending_up),
              label: 'Stock',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_outline),
              activeIcon: Icon(Icons.pie_chart),
              label: 'Split',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calculate_outlined),
              activeIcon: Icon(Icons.calculate),
              label: 'Proportions',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_outlined),
              activeIcon: Icon(Icons.account_balance),
              label: 'EMI',
            ),
          ],
        ),
      ),
    );
  }
}
