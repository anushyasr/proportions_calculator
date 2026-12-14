import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/finders.dart';
import '../helpers/pump_app.dart';

/// Layout choices for large text: clipping and mid-word breaks throw no
/// error, so the sweeps cannot see them.
void main() {
  Offset at(WidgetTester t, String text) => t.getTopLeft(find.text(text).first);

  for (final scale in const [1.0, 2.0]) {
    testWidgets('segments stack only at large text (×$scale)', (t) async {
      await loadAppFont(t);
      await pumpShell(t, textScale: scale, location: '/tool/profit-loss');
      final long = at(t, 'Long (buy → sell)');
      final short = at(t, 'Short (sell → buy back)');
      expect(short.dy > long.dy + 20, scale > 1);
    });
  }

  testWidgets('a long tool title gets its own lines, not a tiny size', (
    t,
  ) async {
    await loadAppFont(t);
    await pumpShell(t, textScale: 2, location: '/tool/recurring-investment');
    final title = find.text('Recurring investment (SIP)');
    expect(lineCount(t, title), 2);
    expect(
      find.ancestor(of: title, matching: find.byType(FittedBox)),
      findsNothing,
    );
  });

  testWidgets('home shows one tile per row at large text', (t) async {
    await loadAppFont(t);
    await pumpShell(t, size: const Size(360, 2400), textScale: 2);
    expect(at(t, 'Average price').dx, at(t, 'Price change').dx);
  });
}
