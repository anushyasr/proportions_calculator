import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:proportions_calculator/features/profit_loss/presentation/profit_loss_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(const Scaffold(body: ProfitLossScreen())));
}

Future<void> type(WidgetTester t, String label, String text) async {
  await t.enterText(fieldLabelled(label), text);
  await t.pump();
}

/// Long: 100 units, buy 50, sell 55, 0.1% fees each side.
Future<void> fillLong(WidgetTester t) async {
  await type(t, 'Quantity', '100');
  await type(t, 'Buy price', '50');
  await type(t, 'Sell price', '55');
  await type(t, 'Buy fee', '0.1');
  await type(t, 'Sell fee', '0.1');
}

Future<void> selectShort(WidgetTester t) async {
  await t.tap(find.text('Short (sell → buy back)'));
  await t.pump();
}

/// Short: sell 55, buy back 50, 0.1% fees each side.
Future<void> fillShort(WidgetTester t) async {
  await selectShort(t);
  await type(t, 'Quantity', '100');
  await type(t, 'Sell price (entry)', '55');
  await type(t, 'Buy-back price (exit)', '50');
  await type(t, 'Sell fee', '0.1');
  await type(t, 'Buy fee', '0.1');
}

void main() {
  testWidgets('long: net 489.50, +9.78%, break-even sell 50.10', (t) async {
    await pumpScreen(t);
    expect(find.text('Enter a quantity to see the result'), findsOneWidget);
    await fillLong(t);
    expect(find.text('Net profit'), findsOneWidget);
    expect(find.text('+\$489.50'), findsOneWidget);
    expect(find.text('+9.78%'), findsOneWidget);
    expect(find.text('after \$10.50 fees'), findsOneWidget);
    expect(find.text('Gross P&L'), findsOneWidget);
    expect(find.text('+\$500.00'), findsOneWidget);
    expect(find.text('Total fees'), findsOneWidget);
    expect(find.text('Tax'), findsNothing);
    expect(find.text('Break-even sell price'), findsOneWidget);
    expect(find.text('\$50.10'), findsOneWidget);
    expect(find.text('Entry value'), findsOneWidget);
    expect(find.text('\$5,000.00'), findsOneWidget);
    expect(find.text('\$5,500.00'), findsOneWidget);
  });

  testWidgets('long with 20% tax: net 391.60 and a Tax tile', (t) async {
    await pumpScreen(t);
    await fillLong(t);
    await t.tap(find.text('More options'));
    await t.pumpAndSettle();
    await type(t, 'Tax on profit', '20');
    expect(find.text('+\$391.60'), findsOneWidget);
    expect(find.text('after \$10.50 fees and \$97.90 tax'), findsOneWidget);
    expect(find.text('Tax'), findsOneWidget);
    expect(find.text('\$97.90'), findsOneWidget);
  });

  testWidgets('short: net 489.50, +8.90%, break-even buy-back 54.89', (
    t,
  ) async {
    await pumpScreen(t);
    await fillShort(t);
    expect(find.text('Net profit'), findsOneWidget);
    expect(find.text('+\$489.50'), findsOneWidget);
    expect(find.text('+8.90%'), findsOneWidget);
    expect(find.text('Break-even buy-back price'), findsOneWidget);
    expect(find.text('\$54.89'), findsOneWidget);
  });

  testWidgets('a loss shows "Net loss" with a sign, an arrow and no tax', (
    t,
  ) async {
    await pumpScreen(t);
    await fillLong(t);
    await type(t, 'Sell price', '45');
    await t.tap(find.text('More options'));
    await t.pumpAndSettle();
    await type(t, 'Tax on profit', '20');
    expect(find.text('Net loss'), findsOneWidget);
    expect(find.text('−\$509.50'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward), findsWidgets);
    expect(find.text('Tax'), findsNothing);
    expect(find.text('after \$9.50 fees'), findsOneWidget);
  });

  testWidgets('hero reads naturally', (t) async {
    final handle = t.ensureSemantics();
    await pumpScreen(t);
    await fillLong(t);
    expect(
      find.bySemanticsLabel(RegExp(r'Net profit: \$489\.50, up 9\.78 percent')),
      findsOneWidget,
    );
    await type(t, 'Sell price', '45');
    expect(
      find.bySemanticsLabel(
        RegExp(r'Net loss: \$509\.50, down 10\.18 percent'),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the direction switch relabels the fields and keeps values', (
    t,
  ) async {
    await pumpScreen(t);
    await type(t, 'Buy price', '50');
    await type(t, 'Sell price', '55');
    await selectShort(t);
    expect(fieldLabelled('Buy price'), findsNothing);
    expect(textOf(t, 'Sell price (entry)'), '50');
    expect(textOf(t, 'Buy-back price (exit)'), '55');
    expect(fieldLabelled('Sell fee'), findsOneWidget);
    await t.tap(find.text('Long (buy → sell)'));
    await t.pump();
    expect(textOf(t, 'Buy price'), '50');
  });

  testWidgets('a fixed fee: the toggle switches % to an amount', (t) async {
    await pumpScreen(t);
    await type(t, 'Quantity', '100');
    await type(t, 'Buy price', '50');
    await type(t, 'Sell price', '55');
    await type(t, 'Buy fee', '9.99');
    await t.tap(find.bySemanticsLabel('Fixed amount').first);
    await t.pump();
    expect(find.text('after \$9.99 fees'), findsOneWidget);
    expect(find.text('+\$490.01'), findsOneWidget);
    await type(t, 'Sell fee', '1');
    // The sell fee is still a %: 1% of 5,500.
    expect(find.text('after \$64.99 fees'), findsOneWidget);
  });

  testWidgets('a sell fee of 100% leaves no break-even', (t) async {
    await pumpScreen(t);
    await fillLong(t);
    await type(t, 'Sell fee', '100');
    expect(find.text('–'), findsOneWidget);
    expect(
      find.text('No break-even price exists: the fees take the whole value'),
      findsOneWidget,
    );
  });

  testWidgets('field errors', (t) async {
    await pumpScreen(t);
    await type(t, 'Quantity', '0');
    expect(find.text('Must be greater than 0'), findsOneWidget);
    await type(t, 'Buy price', '0');
    expect(find.text('Must be greater than 0'), findsNWidgets(2));
    await t.tap(find.text('More options'));
    await t.pumpAndSettle();
    await type(t, 'Tax on profit', '150');
    expect(find.text('Tax must be between 0 and 100'), findsOneWidget);
  });

  testWidgets('specific hints while the inputs are incomplete', (t) async {
    await pumpScreen(t);
    await type(t, 'Quantity', '100');
    expect(find.text('Enter the price you bought at'), findsOneWidget);
    await type(t, 'Buy price', '50');
    expect(find.text('Enter the price you sold at'), findsOneWidget);
    await selectShort(t);
    expect(find.text('Enter the price you bought back at'), findsOneWidget);
  });

  testWidgets('Reset is only enabled when something changed', (t) async {
    await pumpScreen(t);
    Finder reset() => find.widgetWithText(TextButton, 'Reset');
    expect(t.widget<TextButton>(reset()).onPressed, isNull);
    await selectShort(t);
    expect(t.widget<TextButton>(reset()).onPressed, isNotNull);
    await type(t, 'Quantity', '5');
    await t.tap(reset());
    await t.pump();
    expect(textOf(t, 'Quantity'), '');
    expect(find.text('Long (buy → sell)'), findsOneWidget);
    expect(fieldLabelled('Buy price'), findsOneWidget);
    expect(t.widget<TextButton>(reset()).onPressed, isNull);
  });

  testWidgets('keyboard: next through every field, done on the last', (
    t,
  ) async {
    await pumpScreen(t);
    await expectNextChain(t, 'Quantity', [
      'Buy price',
      'Sell price',
      'Buy fee',
      'Sell fee',
    ]);
    TextInputAction action(String l) =>
        t.widget<TextField>(fieldLabelled(l)).textInputAction!;
    expect(action('Sell fee'), TextInputAction.done);
    await t.tap(find.text('More options'));
    await t.pumpAndSettle();
    expect(action('Sell fee'), TextInputAction.next);
    await t.tap(fieldLabelled('Sell fee'));
    await pressNext(t);
    expect(focusedLabel(), 'Tax on profit');
    expect(action('Tax on profit'), TextInputAction.done);
  });

  testWidgets('the hero is visible without scrolling on 412×915', (t) async {
    await pumpScreen(t);
    await fillLong(t);
    expect(t.getRect(find.byType(ResultHero)).bottom, lessThanOrEqualTo(915));
    // With "More options" open too.
    await t.tap(find.text('More options'));
    await t.pumpAndSettle();
    expect(t.getRect(find.byType(ResultHero)).top, lessThan(915));
  });

  testWidgets('no overflow at 2.0× on 360×800', (t) async {
    await pumpScreen(t, size: const Size(360, 800), textScale: 2);
    expect(t.takeException(), isNull);
    await fillLong(t);
    await t.ensureVisible(find.text('More options'));
    await t.pumpAndSettle();
    await t.tap(find.text('More options'));
    await t.pump();
    await t.pumpAndSettle();
    await type(t, 'Tax on profit', '20');
    expect(t.takeException(), isNull);
    await t.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await t.pump();
    await selectShort(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('two columns at 1280×800: results beside the inputs', (t) async {
    await pumpScreen(t, size: const Size(1280, 800));
    await fillLong(t);
    final inputs = t.getRect(find.text('Inputs'));
    final hero = t.getRect(find.byType(ResultHero));
    expect(hero.left, greaterThan(inputs.right));
    expect(hero.top, lessThan(200));
  });
}
