import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:proportions_calculator/features/position_size/presentation/position_size_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(const Scaffold(body: PositionSizeScreen())));
}

Future<void> type(WidgetTester t, String label, String text) async {
  await t.enterText(fieldLabelled(label), text);
  await t.pump();
}

/// Account 10,000, risk 1%, entry 50, stop 48.
Future<void> fillBasic(WidgetTester t) async {
  await type(t, 'Account size', '10000');
  await type(t, 'Risk per trade', '1');
  await type(t, 'Entry price', '50');
  await type(t, 'Stop-loss price', '48');
}

Future<void> openMore(WidgetTester t) async {
  await t.ensureVisible(find.text('More options'));
  await t.pumpAndSettle();
  await t.tap(find.text('More options'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('example: 50 units, 2,500.00 (25%), risk 100.00, 1 : 3.00', (
    t,
  ) async {
    await pumpScreen(t);
    expect(find.text('Enter your account size to begin'), findsOneWidget);
    await fillBasic(t);
    await type(t, 'Target price (optional)', '56');
    expect(find.text('50 units'), findsOneWidget);
    expect(find.text('position \$2,500.00 · risk \$100.00'), findsOneWidget);
    expect(find.text('Position value'), findsOneWidget);
    expect(find.text('% of account'), findsOneWidget);
    expect(find.text('25.00%'), findsOneWidget);
    expect(find.text('Actual risk'), findsOneWidget);
    expect(find.text('Risk : reward'), findsOneWidget);
    expect(find.text('1 : 3.00'), findsOneWidget);
    expect(find.text('Potential profit'), findsOneWidget);
    expect(find.text('\$300.00'), findsOneWidget);
    expect(find.text('Direction: Long'), findsOneWidget);
    expect(find.text('Fees and slippage are not included.'), findsOneWidget);
  });

  testWidgets('without a target there is no reward or ratio', (t) async {
    await pumpScreen(t);
    await fillBasic(t);
    expect(find.text('Risk : reward'), findsNothing);
    expect(find.text('Potential profit'), findsNothing);
  });

  testWidgets('hero reads naturally', (t) async {
    final handle = t.ensureSemantics();
    await pumpScreen(t);
    await fillBasic(t);
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'Position size: 50 units, position \$2,500\.00, risk \$100\.00',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a stop above the entry is a short position', (t) async {
    await pumpScreen(t);
    await fillBasic(t);
    await type(t, 'Stop-loss price', '52');
    expect(find.text('Direction: Short'), findsOneWidget);
    expect(find.text('50 units'), findsOneWidget);
    await type(t, 'Target price (optional)', '44');
    expect(find.text('1 : 3.00'), findsOneWidget);
  });

  testWidgets('a fixed risk amount', (t) async {
    await pumpScreen(t);
    await fillBasic(t);
    await t.tap(find.bySemanticsLabel('Amount').first);
    await t.pump();
    await type(t, 'Risk per trade', '250');
    expect(find.text('125 units'), findsOneWidget);
  });

  testWidgets('field errors: stop = entry, wrong-side target, risk > 100%', (
    t,
  ) async {
    await pumpScreen(t);
    await fillBasic(t);
    await type(t, 'Stop-loss price', '50');
    expect(
      find.text("The stop-loss can't equal the entry price"),
      findsOneWidget,
    );
    await type(t, 'Stop-loss price', '48');
    await type(t, 'Target price (optional)', '45');
    expect(
      find.text('For a long position the target must be above the entry price'),
      findsOneWidget,
    );
    // The size is still shown.
    expect(find.text('50 units'), findsOneWidget);
    expect(find.text('Risk : reward'), findsNothing);
    await type(t, 'Risk per trade', '150');
    expect(find.text("Risk can't be more than 100%"), findsOneWidget);
  });

  testWidgets('units are rounded down; 0 units says why', (t) async {
    await pumpScreen(t);
    await fillBasic(t);
    await type(t, 'Risk per trade', '0.01'); // 1 account unit of risk < 2
    expect(find.text('0 units'), findsOneWidget);
    expect(
      find.text("Your risk is smaller than one unit's risk"),
      findsOneWidget,
    );
  });

  testWidgets('fractional units are floored to 4 decimals', (t) async {
    await pumpScreen(t);
    await type(t, 'Account size', '1000');
    await type(t, 'Risk per trade', '1');
    await type(t, 'Entry price', '3');
    await type(t, 'Stop-loss price', '2.7');
    expect(find.text('33 units'), findsOneWidget);
    await openMore(t);
    await t.tap(find.byType(Switch));
    await t.pump();
    expect(find.text('33.3333 units'), findsOneWidget);
  });

  testWidgets('more than the account shows the leverage warning', (t) async {
    await pumpScreen(t);
    await type(t, 'Account size', '1000');
    await type(t, 'Risk per trade', '10');
    await type(t, 'Entry price', '50');
    await type(t, 'Stop-loss price', '49.5');
    expect(find.text('1,000.00%'), findsOneWidget);
    expect(
      find.text('Needs more than your account: margin or leverage'),
      findsOneWidget,
    );
  });

  testWidgets('specific hints while the inputs are incomplete', (t) async {
    await pumpScreen(t);
    await type(t, 'Account size', '10000');
    expect(find.text('Enter how much you will risk per trade'), findsOneWidget);
    await type(t, 'Risk per trade', '1');
    expect(find.text('Enter the entry price'), findsOneWidget);
    await type(t, 'Entry price', '50');
    expect(find.text('Enter the stop-loss price'), findsOneWidget);
  });

  testWidgets('Reset is only enabled when something changed', (t) async {
    await pumpScreen(t);
    Finder reset() => find.widgetWithText(TextButton, 'Reset');
    expect(t.widget<TextButton>(reset()).onPressed, isNull);
    await fillBasic(t);
    expect(t.widget<TextButton>(reset()).onPressed, isNotNull);
    await t.tap(reset());
    await t.pump();
    expect(textOf(t, 'Account size'), '');
    expect(t.widget<TextButton>(reset()).onPressed, isNull);
  });

  testWidgets('keyboard: next through every field, done on the last', (
    t,
  ) async {
    await pumpScreen(t);
    await expectNextChain(t, 'Account size', [
      'Risk per trade',
      'Entry price',
      'Stop-loss price',
      'Target price (optional)',
    ]);
    expect(
      t
          .widget<TextField>(fieldLabelled('Target price (optional)'))
          .textInputAction,
      TextInputAction.done,
    );
  });

  testWidgets('the hero is visible without scrolling on 412×915', (t) async {
    await pumpScreen(t);
    await fillBasic(t);
    await type(t, 'Target price (optional)', '56');
    expect(t.getRect(find.byType(ResultHero)).bottom, lessThanOrEqualTo(915));
  });

  testWidgets('no overflow at 2.0× on 360×800', (t) async {
    await pumpScreen(t, size: const Size(360, 800), textScale: 2);
    expect(t.takeException(), isNull);
    await fillBasic(t);
    await type(t, 'Target price (optional)', '56');
    await openMore(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('two columns at 1280×800: results beside the inputs', (t) async {
    await pumpScreen(t, size: const Size(1280, 800));
    await fillBasic(t);
    final inputs = t.getRect(find.text('Inputs'));
    final hero = t.getRect(find.byType(ResultHero));
    expect(hero.left, greaterThan(inputs.right));
    expect(hero.top, lessThan(200));
  });
}
