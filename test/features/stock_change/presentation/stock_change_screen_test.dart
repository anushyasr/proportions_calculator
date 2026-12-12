import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/features/stock_change/presentation/stock_change_screen.dart';

void main() {
  testWidgets('entering only V1 shows no % result', (t) async {
    await t.pumpWidget(
      const MaterialApp(home: Scaffold(body: StockChangeScreen())),
    );

    await t.enterText(find.byType(TextField).first, '100');
    await t.pump();

    expect(find.textContaining('100.00%'), findsNothing);
    expect(find.text('Abs Change'), findsNothing);

    await t.enterText(find.byType(TextField).last, '125');
    await t.pump();
    expect(find.text('+25.00%'), findsOneWidget);
  });

  testWidgets('switching mode keeps V1', (t) async {
    await t.pumpWidget(
      const MaterialApp(home: Scaffold(body: StockChangeScreen())),
    );
    await t.enterText(find.byType(TextField).first, '80');
    await t.tap(find.text('Target % Mode'));
    await t.pump();
    expect(find.widgetWithText(TextField, '80'), findsOneWidget);
  });
}
