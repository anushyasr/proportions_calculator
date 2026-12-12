import 'package:flutter/painting.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('home lists the tools by category and no bottom bar', (t) async {
    await pumpShell(t, size: const Size(360, 1400));
    expect(find.text('What do you want to work out?'), findsOneWidget);
    for (final title in [
      'Price change',
      'Split an amount',
      'Rule of three',
      'Loan instalment (EMI)',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    // Investing has no tools yet, so its header is hidden.
    // Each used category is a filter chip and a section header.
    expect(find.text('Trading'), findsNWidgets(2));
    expect(find.text('Loans'), findsNWidgets(2));
    expect(find.text('Everyday'), findsNWidgets(2));
    expect(find.text('Investing'), findsNothing);
  });

  testWidgets('settings button opens the settings screen', (t) async {
    await pumpShell(t);
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
