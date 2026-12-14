import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('home lists the tools by category and no bottom bar', (t) async {
    await pumpShell(t, size: const Size(360, 2400));
    expect(find.text('What do you want to work out?'), findsOneWidget);
    for (final title in [
      'Price change',
      'Split an amount',
      'Rule of three',
      'Loan instalment (EMI)',
      'CAGR',
      'Compound interest',
      'Recurring investment (SIP)',
      'Percentage',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    // Each used category is a filter chip and a section header.
    for (final category in ['Trading', 'Investing', 'Loans', 'Everyday']) {
      expect(find.text(category), findsNWidgets(2));
    }
  });

  testWidgets('settings button opens the settings screen', (t) async {
    await pumpShell(t);
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
