import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/format/number_style.dart';
import 'package:proportions_calculator/core/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('defaults', () async {
    final c = await memorySettings();
    expect(c.themeMode, ThemeMode.system);
    expect(c.currency, CurrencyChoice.auto);
    expect(c.numberStyle, NumberStyle.auto);
    expect(c.decimals, isNull);
  });

  test('persistence round trip', () async {
    final c = await memorySettings();
    await c.setThemeMode(ThemeMode.dark);
    await c.setCurrency(const CurrencyChoice.code('JPY'));
    await c.setNumberStyle(NumberStyle.indian);
    await c.setDecimals(3);

    final again = await SettingsController.load(
      await SharedPreferences.getInstance(),
    );
    expect(again.themeMode, ThemeMode.dark);
    expect(again.currency, const CurrencyChoice.code('JPY'));
    expect(again.numberStyle, NumberStyle.indian);
    expect(again.decimals, 3);

    await again.setCurrency(CurrencyChoice.none);
    await again.setDecimals(null);
    final third = await SettingsController.load(
      await SharedPreferences.getInstance(),
    );
    expect(third.currency, CurrencyChoice.none);
    expect(third.decimals, isNull);
  });

  test('corrupted stored values fall back to the defaults', () async {
    final c = await memorySettings({
      'settings.theme': 'purple',
      'settings.currency': 'ZZZ',
      'settings.numberStyle': 'klingon',
      'settings.decimals': '99',
    });
    expect(c.themeMode, ThemeMode.system);
    expect(c.currency, CurrencyChoice.auto);
    expect(c.numberStyle, NumberStyle.auto);
    expect(c.decimals, isNull);
  });

  test('wrongly typed stored values do not crash', () async {
    final c = await memorySettings({
      'settings.theme': 5,
      'settings.currency': true,
    });
    expect(c.themeMode, ThemeMode.system);
    expect(c.currency, CurrencyChoice.auto);
  });

  test('notifies listeners and rebuilds the number format', () async {
    final c = await memorySettings();
    var n = 0;
    c.addListener(() => n++);
    final before = c.numberFormatFor('en-US');
    expect(before.amount(1234567.5), '1,234,567.50');
    await c.setNumberStyle(NumberStyle.german);
    expect(n, 1);
    expect(c.numberFormatFor('en-US').amount(1234567.5), '1.234.567,50');
  });
}
