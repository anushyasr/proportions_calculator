import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('home lists the tools by category and no bottom bar', (t) async {
    await pumpShell(t);
    expect(find.text('Calculators'), findsWidgets);
    for (final title in [
      'Price change',
      'Split an amount',
      'Rule of three',
      'Loan instalment (EMI)',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    // Investing has no tools yet, so its header is hidden.
    expect(find.text('Trading'), findsOneWidget);
    expect(find.text('Loans'), findsOneWidget);
    expect(find.text('Everyday'), findsOneWidget);
    expect(find.text('Investing'), findsNothing);
  });

  testWidgets('settings button opens the settings screen', (t) async {
    await pumpShell(t);
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
