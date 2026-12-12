import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/features/stock_change/presentation/price_change_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(const Scaffold(body: PriceChangeScreen())));
}

Future<void> type(WidgetTester t, String label, String text) async {
  await t.enterText(fieldLabelled(label), text);
  await t.pump();
}

void main() {
  testWidgets('compare 100 → 87.5 shows −12.50% and +14.29% to get back', (
    t,
  ) async {
    await pumpScreen(t);
    expect(find.text('Enter a start price above 0 to begin'), findsOneWidget);
    await type(t, 'Start price', '100');
    expect(find.text('Enter an end price to see the change'), findsOneWidget);
    await type(t, 'End price', '87.5');
    expect(find.text('−12.50%'), findsOneWidget);
    expect(find.text('To get back to start'), findsOneWidget);
    expect(find.text('+14.29%'), findsOneWidget);
    expect(find.text('0.875×'), findsOneWidget);
    expect(find.textContaining('from \$100.00 to \$87.50'), findsOneWidget);
  });

  testWidgets('hero reads naturally', (t) async {
    final handle = t.ensureSemantics();
    await pumpScreen(t);
    await type(t, 'Start price', '100');
    await type(t, 'End price', '112.5');
    expect(
      find.bySemanticsLabel(RegExp('Change: up 12.5 percent')),
      findsOneWidget,
    );
    await type(t, 'End price', '90');
    expect(
      find.bySemanticsLabel(RegExp('Change: down 10 percent')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('end price 0 shows "–" for the way back', (t) async {
    await pumpScreen(t);
    await type(t, 'Start price', '100');
    await type(t, 'End price', '0');
    expect(find.text('−100.00%'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('switching modes keeps start and restores the other value', (
    t,
  ) async {
    await pumpScreen(t);
    await type(t, 'Start price', '80');
    await type(t, 'End price', '70');
    await t.tap(find.text('Apply a % change'));
    await t.pump();
    expect(textOf(t, 'Start price'), '80');
    expect(fieldLabelled('End price'), findsNothing);
    await type(t, '% change', '10');
    await t.tap(find.text('Compare prices'));
    await t.pump();
    expect(textOf(t, 'Start price'), '80');
    expect(textOf(t, 'End price'), '70');
    await t.tap(find.text('Apply a % change'));
    await t.pump();
    expect(textOf(t, '% change'), '10');
  });

  testWidgets('the +10% chip gives a new price of 110.00', (t) async {
    await pumpScreen(t);
    await type(t, 'Start price', '100');
    await t.tap(find.text('Apply a % change'));
    await t.pump();
    await t.tap(find.widgetWithText(ActionChip, '+10%'));
    await t.pump();
    expect(textOf(t, '% change'), '10');
    expect(find.text('New price'), findsOneWidget);
    expect(find.textContaining('110.00'), findsOneWidget);
    expect(find.text('+10.00%'), findsOneWidget);
    await t.tap(find.widgetWithText(ActionChip, '−5%'));
    await t.pump();
    expect(textOf(t, '% change'), '-5');
    expect(find.textContaining('95.00'), findsOneWidget);
  });

  testWidgets('field errors sit on their fields', (t) async {
    await pumpScreen(t);
    await type(t, 'Start price', '0');
    expect(find.text('Start price must be greater than 0'), findsOneWidget);
    await t.tap(find.text('Apply a % change'));
    await t.pump();
    await type(t, '% change', '-150');
    expect(find.text('% can\'t be below −100'), findsOneWidget);
  });

  testWidgets('Reset is only enabled when something changed', (t) async {
    await pumpScreen(t);
    final reset = find.widgetWithText(TextButton, 'Reset');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
    await type(t, 'Start price', '100');
    expect(t.widget<TextButton>(reset).onPressed, isNotNull);
    await t.tap(reset);
    await t.pump();
    expect(textOf(t, 'Start price'), '');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
  });

  testWidgets('keyboard actions: next, then done', (t) async {
    await pumpScreen(t);
    TextInputAction action(String label) =>
        t.widget<TextField>(fieldLabelled(label)).textInputAction!;
    expect(action('Start price'), TextInputAction.next);
    expect(action('End price'), TextInputAction.done);
  });

  testWidgets('hero is visible without scrolling on 412×915', (t) async {
    await pumpScreen(t);
    await type(t, 'Start price', '100');
    await type(t, 'End price', '125');
    expect(t.getBottomLeft(find.text('Change')).dy, lessThan(915));
    expect(find.text('+25.00%').hitTestable(), findsOneWidget);
  });

  for (final mode in ['Compare prices', 'Apply a % change']) {
    testWidgets('no overflow at 2.0× on 360×800 ($mode)', (t) async {
      await pumpScreen(t, size: const Size(360, 800), textScale: 2);
      await t.tap(find.text(mode));
      await t.pump();
      await type(t, 'Start price', '123456789.5');
      await type(t, mode == 'Compare prices' ? 'End price' : '% change', '9');
      expect(t.takeException(), isNull);
      await t.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await t.pump();
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('two columns at 1280×800: results beside the inputs', (t) async {
    await pumpShell(
      t,
      size: const Size(1280, 800),
      location: '/tool/price-change',
    );
    await type(t, 'Start price', '100');
    await type(t, 'End price', '125');
    final input = t.getTopLeft(fieldLabelled('Start price'));
    final hero = t.getTopLeft(find.text('+25.00%'));
    expect(hero.dx, greaterThan(input.dx + 300));
    expect(hero.dy, lessThan(500));
  });

  testWidgets('the five quick chips share one line at 412 dp', (t) async {
    // Tests draw with a square test font unless the real one is loaded; the
    // chips only fit with real glyph widths.
    final font = FontLoader('PlusJakartaSans')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Variable.ttf'));
    await t.runAsync(() async {
      await font.load();
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await t.pump();
    await pumpScreen(t);
    await t.tap(find.text('Apply a % change'));
    await t.pump();
    final tops = {
      for (final c in t.widgetList(find.byType(ActionChip)))
        t.getTopLeft(find.byWidget(c)).dy,
    };
    expect(find.byType(ActionChip), findsNWidgets(5));
    expect(tops, hasLength(1));
    await t.pumpAndSettle();
  });

  testWidgets('keyboard "next" visits every field in order', (t) async {
    await pumpScreen(t);
    await expectNextChain(t, 'Start price', ['End price']);
    await t.tap(find.text('Apply a % change'));
    await t.pump();
    await expectNextChain(t, 'Start price', ['% change']);
  });
}
