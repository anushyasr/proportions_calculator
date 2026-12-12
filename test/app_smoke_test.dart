import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/app.dart';

void main() {
  testWidgets('app starts with 4 tabs and each shows its screen', (t) async {
    await t.pumpWidget(const FinancialCalculatorApp());

    for (final label in ['Stock', 'Split', 'Proportions', 'EMI']) {
      expect(find.widgetWithText(BottomNavigationBar, label), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Stock & Movement'),
      ),
      findsOneWidget,
    );

    final tabs = {
      'Split': 'Share Splitter',
      'Proportions': 'Rule of Three',
      'EMI': 'EMI Calculator',
      'Stock': 'Stock & Movement',
    };
    for (final MapEntry(key: tab, value: title) in tabs.entries) {
      await t.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text(tab),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );
    }
  });
}
