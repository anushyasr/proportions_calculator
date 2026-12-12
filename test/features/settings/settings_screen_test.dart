import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/format/number_style.dart';
import 'package:proportions_calculator/core/widgets/choice_segment.dart';
import 'package:proportions_calculator/features/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

Brightness brightness(WidgetTester t) =>
    Theme.of(t.element(find.byType(SettingsScreen))).brightness;

void main() {
  polishTests();
  testWidgets('changing the theme switches the brightness', (t) async {
    final settings = await memorySettings();
    await t.pumpWidget(scopedApp(settings, const SettingsScreen()));
    // System mode in tests is light.
    expect(brightness(t), Brightness.light);

    await t.tap(find.text('Dark'));
    await t.pumpAndSettle();
    expect(brightness(t), Brightness.dark);
    expect(settings.themeMode, ThemeMode.dark);
    expect(
      (await SharedPreferences.getInstance()).getString('settings.theme'),
      'dark',
    );

    await t.tap(find.text('Light'));
    await t.pumpAndSettle();
    expect(brightness(t), Brightness.light);
  });

  testWidgets('live preview follows the number format and currency', (t) async {
    final settings = await memorySettings();
    await settings.setNumberStyle(NumberStyle.us);
    await settings.setCurrency(const CurrencyChoice.code('USD'));
    await t.pumpWidget(scopedApp(settings, const SettingsScreen()));
    expect(find.text(r'Preview: $1,234,567.89 · +12.50%'), findsOneWidget);
    await settings.setNumberStyle(NumberStyle.german);
    await t.pump();
    expect(find.text('Preview: 1.234.567,89 \$ · +12,50%'), findsOneWidget);
    await settings.setDecimals(0);
    await t.pump();
    expect(find.text('Preview: 1.234.568 \$ · +12,50%'), findsOneWidget);
  });

  testWidgets('currency picker searches and selects', (t) async {
    final settings = await memorySettings();
    await t.pumpWidget(scopedApp(settings, const SettingsScreen()));
    await t.tap(find.text('Currency'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'yen');
    await t.pumpAndSettle();
    expect(find.text('Japanese Yen'), findsOneWidget);
    expect(find.text('Euro'), findsNothing);
    await t.tap(find.text('Japanese Yen'));
    await t.pumpAndSettle();
    expect(settings.currency, const CurrencyChoice.code('JPY'));
  });

  testWidgets('shows the privacy line and the debug gallery entry', (t) async {
    final settings = await memorySettings();
    await t.pumpWidget(scopedApp(settings, const SettingsScreen()));
    await t.scrollUntilVisible(
      find.text('Component gallery'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text(
        'All calculations happen on your device. No data is collected.',
      ),
      findsOneWidget,
    );
    expect(find.text('Component gallery'), findsOneWidget);
  });
}

void polishTests() {
  testWidgets('decimals options sit on one line at 360 dp', (t) async {
    setScreen(t, const Size(360, 800));
    final settings = await memorySettings();
    await t.pumpWidget(scopedApp(settings, const SettingsScreen()));
    final ys = {
      for (final label in ['Auto', '0', '1', '2', '3', '4'])
        t
            .getCenter(
              find.descendant(
                of: find.byType(ChoiceSegment<int?>),
                matching: find.text(label),
              ),
            )
            .dy,
    };
    expect(ys.length, 1, reason: 'all options share one y');
    // Aligned with the rows above (same left padding).
    final row = t.getTopLeft(find.text('Number format')).dx;
    expect(t.getTopLeft(find.text('Decimal places')).dx, row);
    await t.tap(find.text('3'));
    await t.pump();
    expect(settings.decimals, 3);
  });

  testWidgets('number-format picker shows names and examples', (t) async {
    final settings = await memorySettings();
    await t.pumpWidget(scopedApp(settings, const SettingsScreen()));
    await t.tap(find.text('Number format'));
    await t.pumpAndSettle();
    for (final name in [
      'Device default',
      'US / UK',
      'Indian',
      'German / European',
      'French',
      'Swiss',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('12,34,567.89'), findsOneWidget);
    await t.tap(find.text('German / European'));
    await t.pumpAndSettle();
    expect(settings.numberStyle, NumberStyle.german);
  });
}
