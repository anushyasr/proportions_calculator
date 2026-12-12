import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:proportions_calculator/features/average_price/presentation/average_price_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(const Scaffold(body: AveragePriceScreen())));
}

Future<void> type(
  WidgetTester t,
  String label,
  String text, {
  int at = 0,
}) async {
  await t.enterText(fieldLabelled(label).at(at), text);
  await t.pump();
}

/// 100 @ 50 and 50 @ 40.
Future<void> fillExample(WidgetTester t) async {
  await type(t, 'Quantity', '100');
  await type(t, 'Price', '50');
  await type(t, 'Quantity', '50', at: 1);
  await type(t, 'Price', '40', at: 1);
}

Future<void> openTarget(WidgetTester t) async {
  await t.tap(find.text('Reach a target average'));
  await t.pump();
}

void main() {
  group('average of buys', () {
    testWidgets('100 @ 50 and 50 @ 40 → 46.67, 150 units, cost 7,000.00', (
      t,
    ) async {
      await pumpScreen(t);
      expect(
        find.text('Enter a quantity and a price for at least one buy'),
        findsOneWidget,
      );
      await fillExample(t);
      expect(find.text('\$46.67'), findsOneWidget);
      expect(find.text('150 units · cost \$7,000.00'), findsOneWidget);
      expect(find.text('Total quantity'), findsOneWidget);
      expect(find.text('150'), findsOneWidget);
      expect(find.text('Total cost (fees included)'), findsOneWidget);
      expect(find.text('Price range'), findsOneWidget);
      expect(find.text('\$40.00 – \$50.00'), findsOneWidget);
    });

    testWidgets('starts with 2 rows labelled Buy 1 and Buy 2', (t) async {
      final handle = t.ensureSemantics();
      await pumpScreen(t);
      expect(find.text('Buy 1'), findsOneWidget);
      expect(find.text('Buy 2'), findsOneWidget);
      expect(fieldLabelled('Quantity'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Buy 2'), findsWidgets);
      handle.dispose();
    });

    testWidgets('the hero is visible without scrolling on 412×915', (t) async {
      await pumpScreen(t);
      await fillExample(t);
      final hero = t.getRect(find.byType(ResultHero));
      expect(hero.bottom, lessThanOrEqualTo(915));
      // Nothing to jump to: the pill stays away.
      expect(find.text('See result'), findsNothing);
    });

    testWidgets('hero reads naturally', (t) async {
      final handle = t.ensureSemantics();
      await pumpScreen(t);
      await fillExample(t);
      expect(
        find.bySemanticsLabel(
          RegExp(r'Average price: \$46\.67, 150 units, cost \$7,000\.00'),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('empty rows are ignored; a half-filled row has a field error', (
      t,
    ) async {
      await pumpScreen(t);
      await type(t, 'Quantity', '10');
      expect(find.text('Enter a price'), findsOneWidget);
      expect(
        find.text('Enter a quantity and a price for at least one buy'),
        findsOneWidget,
      );
      await type(t, 'Price', '5');
      expect(find.text('Enter a price'), findsNothing);
      expect(find.text('\$5.00'), findsWidgets);
      await type(t, 'Price', '3', at: 1);
      expect(find.text('Enter a quantity'), findsOneWidget);
      await type(t, 'Price', '0');
      expect(find.text('Must be greater than 0'), findsOneWidget);
    });

    testWidgets('rows can be added to 20 and removed down to 1', (t) async {
      await pumpScreen(t, size: const Size(412, 3000));
      expect(find.byTooltip('Remove buy 1'), findsOneWidget);
      for (var i = 0; i < 18; i++) {
        await t.tap(find.text('Add buy'));
        await t.pump();
      }
      expect(find.text('Buy 20'), findsOneWidget);
      expect(
        t
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Add buy'),
            )
            .onPressed,
        isNull,
      );
      for (var i = 0; i < 19; i++) {
        await t.tap(find.byTooltip('Remove buy 1'));
        await t.pump();
      }
      expect(find.text('Buy 2'), findsNothing);
      expect(find.byTooltip('Remove buy 1'), findsNothing);
    });

    testWidgets('removing a row keeps the others', (t) async {
      await pumpScreen(t);
      await fillExample(t);
      await t.tap(find.byTooltip('Remove buy 1'));
      await t.pump();
      expect(find.text('\$40.00'), findsWidgets);
      expect(textOf(t, 'Quantity'), '50');
      expect(textOf(t, 'Price'), '40');
    });

    testWidgets('total fees are added to the cost', (t) async {
      await pumpScreen(t);
      await fillExample(t);
      await t.tap(find.text('More options'));
      await t.pumpAndSettle();
      await type(t, 'Total fees', '30');
      expect(find.text('150 units · cost \$7,030.00'), findsOneWidget);
      expect(find.text('\$46.87'), findsOneWidget);
    });

    testWidgets('Reset is only enabled when something changed', (t) async {
      await pumpScreen(t);
      Finder reset() => find.widgetWithText(TextButton, 'Reset');
      expect(t.widget<TextButton>(reset()).onPressed, isNull);
      await fillExample(t);
      expect(t.widget<TextButton>(reset()).onPressed, isNotNull);
      await t.tap(reset());
      await t.pump();
      expect(textOf(t, 'Quantity'), '');
      expect(t.widget<TextButton>(reset()).onPressed, isNull);
    });

    testWidgets('keyboard: next through every field, done on the last', (
      t,
    ) async {
      await pumpScreen(t);
      await expectNextChain(t, 'Quantity', ['Price', 'Quantity', 'Price']);
      TextInputAction action(int i) =>
          t.widget<TextField>(fieldLabelled('Price').at(i)).textInputAction!;
      expect(action(0), TextInputAction.next);
      expect(action(1), TextInputAction.done);

      // With "More options" open, fees is the last field.
      await t.tap(find.text('More options'));
      await t.pumpAndSettle();
      expect(action(1), TextInputAction.next);
      await t.tap(fieldLabelled('Price').at(1));
      await pressNext(t);
      expect(focusedLabel(), 'Total fees');
      expect(
        t.widget<TextField>(fieldLabelled('Total fees')).textInputAction,
        TextInputAction.done,
      );
    });

    testWidgets('no overflow at 2.0× on 360×800', (t) async {
      await pumpScreen(t, size: const Size(360, 800), textScale: 2);
      expect(t.takeException(), isNull);
      await fillExample(t);
      expect(t.takeException(), isNull);
      await t.tap(find.text('More options'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    testWidgets('two columns at 1280×800: results beside the inputs', (
      t,
    ) async {
      await pumpScreen(t, size: const Size(1280, 800));
      await fillExample(t);
      final inputs = t.getRect(find.text('Inputs'));
      final hero = t.getRect(find.byType(ResultHero));
      expect(hero.left, greaterThan(inputs.right));
      expect(hero.top, lessThan(200));
    });

    testWidgets('"See result" appears with many rows and scrolls to the hero', (
      t,
    ) async {
      await pumpScreen(t);
      await fillExample(t);
      expect(find.text('See result'), findsNothing);
      for (var i = 0; i < 4; i++) {
        await t.tap(find.text('Add buy'));
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.text('See result · \$46.67'), findsOneWidget);
      await t.tap(find.text('See result · \$46.67'));
      await t.pumpAndSettle();
      expect(find.textContaining('See result'), findsNothing);
      expect(t.getRect(find.byType(ResultHero)).top, lessThan(915));
    });
  });

  group('reach a target average', () {
    Future<void> fill(WidgetTester t, {String target = '45'}) async {
      await openTarget(t);
      await type(t, 'Quantity you hold', '100');
      await type(t, 'Your average price', '50');
      await type(t, 'Price of the new buy', '40');
      await type(t, 'Target average', target);
    }

    testWidgets('100 @ 50, buy at 40, target 45 → buy 100, costs 4,000.00', (
      t,
    ) async {
      await pumpScreen(t);
      await openTarget(t);
      expect(find.text('Enter the quantity you hold'), findsOneWidget);
      await fill(t);
      expect(find.text('Buy 100 units'), findsOneWidget);
      expect(find.text('costs \$4,000.00'), findsOneWidget);
      expect(find.text('In whole units'), findsOneWidget);
      expect(find.text('100 units'), findsOneWidget);
      expect(find.text('\$45.00'), findsOneWidget);
      expect(find.text('New total quantity'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
      expect(find.text('\$9,000.00'), findsOneWidget);
    });

    testWidgets('target 46 → 66.6667 exact, 67 whole, average 45.99', (
      t,
    ) async {
      await pumpScreen(t);
      await fill(t, target: '46');
      expect(find.text('Buy 66.6667 units'), findsOneWidget);
      expect(find.text('67 units'), findsOneWidget);
      expect(find.text('\$2,680.00'), findsOneWidget);
      expect(find.text('\$45.99'), findsOneWidget);
    });

    testWidgets('averaging up works and says so on a bad target', (t) async {
      await pumpScreen(t);
      await fill(t);
      await type(t, 'Price of the new buy', '60');
      expect(
        find.text(
          'To average up, the target must be between \$50.00 and \$60.00',
        ),
        findsOneWidget,
      );
      await type(t, 'Target average', '55');
      expect(find.text('Buy 100 units'), findsOneWidget);
    });

    testWidgets('a target outside the range is a field error', (t) async {
      await pumpScreen(t);
      await fill(t, target: '55');
      expect(
        find.text(
          'To average down, the target must be between \$40.00 and \$50.00',
        ),
        findsOneWidget,
      );
      expect(find.byType(ResultHero), findsNothing);
    });

    testWidgets('a new price equal to the average cannot change it', (t) async {
      await pumpScreen(t);
      await fill(t);
      await type(t, 'Price of the new buy', '50');
      expect(
        find.text("The new price equals your average, so it can't change"),
        findsOneWidget,
      );
    });

    testWidgets('switching modes keeps what was typed in each', (t) async {
      await pumpScreen(t);
      await fillExample(t);
      await fill(t);
      await t.tap(find.text('Average of buys'));
      await t.pump();
      expect(textOf(t, 'Quantity'), '100');
      expect(find.text('\$46.67'), findsOneWidget);
      await openTarget(t);
      expect(textOf(t, 'Target average'), '45');
    });

    testWidgets('keyboard: next through the four fields, done on the last', (
      t,
    ) async {
      await pumpScreen(t);
      await openTarget(t);
      await expectNextChain(t, 'Quantity you hold', [
        'Your average price',
        'Price of the new buy',
        'Target average',
      ]);
      expect(
        t.widget<TextField>(fieldLabelled('Target average')).textInputAction,
        TextInputAction.done,
      );
    });

    testWidgets('hero is visible on 412×915 and no overflow at 2.0×', (
      t,
    ) async {
      await pumpScreen(t);
      await fill(t);
      expect(t.getRect(find.byType(ResultHero)).bottom, lessThanOrEqualTo(915));
    });

    testWidgets('no overflow at 2.0× on 360×800', (t) async {
      await pumpScreen(t, size: const Size(360, 800), textScale: 2);
      await fill(t, target: '46');
      expect(t.takeException(), isNull);
    });

    testWidgets('two columns at 1280×800', (t) async {
      await pumpScreen(t, size: const Size(1280, 800));
      await fill(t);
      final inputs = t.getRect(find.text('Inputs'));
      expect(
        t.getRect(find.byType(ResultHero)).left,
        greaterThan(inputs.right),
      );
    });
  });
}
