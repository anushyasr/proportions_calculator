import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/donut_chart.dart';
import 'package:proportions_calculator/features/split/presentation/split_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 1800),
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(const Scaffold(body: SplitScreen())));
}

Future<void> type(WidgetTester t, Finder f, String text) async {
  await t.enterText(f, text);
  await t.pump();
}

Future<void> setTotal(WidgetTester t, String v) =>
    type(t, fieldLabelled('Total amount'), v);

Finder percentFields() => fieldLabelled('Percent');

List<String> fieldTexts(WidgetTester t, Finder f) => [
  for (final e in f.evaluate()) ((e.widget) as TextField).controller!.text,
];

void main() {
  testWidgets('1000 at 50/30/20 shows 500/300/200', (t) async {
    await pumpScreen(t);
    expect(
      find.text('Enter a total amount above 0 to see the split'),
      findsOneWidget,
    );
    await setTotal(t, '1000');
    // Once in the row, once in the legend.
    expect(find.text('\$500.00'), findsNWidgets(2));
    expect(find.text('\$300.00'), findsNWidgets(2));
    expect(find.text('\$200.00'), findsNWidgets(2));
    expect(find.byType(DonutChart), findsOneWidget);
    // Total in the middle of the donut.
    expect(find.text('\$1,000.00'), findsOneWidget);
    expect(find.text('Allocated 100% of 100%'), findsOneWidget);
    expect(find.text('Add to last share'), findsNothing);
  });

  testWidgets('total 0 shows its field error', (t) async {
    await pumpScreen(t);
    await setTotal(t, '0');
    expect(find.text('Total must be greater than 0'), findsOneWidget);
  });

  testWidgets('ratio 1:1:1 on 100 → 33.34 / 33.33 / 33.33', (t) async {
    await pumpScreen(t);
    await t.tap(find.text('By ratio'));
    await t.pump();
    await t.tap(find.text('Split equally'));
    await t.pump();
    expect(fieldTexts(t, fieldLabelled('Ratio part')), ['1', '1', '1']);
    await setTotal(t, '100');
    expect(find.text('\$33.34'), findsNWidgets(2));
    expect(find.text('\$33.33'), findsNWidgets(4));
    expect(find.text('\$100.00'), findsOneWidget);
    // Legend percentages are the ratio shares.
    expect(find.text('33.33%'), findsNWidgets(3));
  });

  testWidgets('ratio → percent converts to 33.34 / 33.33 / 33.33', (t) async {
    await pumpScreen(t);
    await t.tap(find.text('By ratio'));
    await t.pump();
    // Percent → ratio: the numbers stay as they are.
    expect(fieldTexts(t, fieldLabelled('Ratio part')), ['50', '30', '20']);
    await t.tap(find.text('Split equally'));
    await t.pump();
    await t.tap(find.text('By percentage'));
    await t.pump();
    expect(fieldTexts(t, percentFields()), ['33.34', '33.33', '33.33']);
    expect(find.text('Allocated 100% of 100%'), findsOneWidget);
  });

  testWidgets('conversion keeps names and share count', (t) async {
    await pumpScreen(t);
    await type(t, fieldLabelled('Name of share 2'), 'Rent');
    await t.tap(find.text('By ratio'));
    await t.pump();
    expect(textOf(t, 'Name of share 2'), 'Rent');
    expect(fieldLabelled('Ratio part'), findsNWidgets(3));
  });

  testWidgets('Split equally in percent mode with 3 shares', (t) async {
    await pumpScreen(t);
    await type(t, percentFields().first, '70');
    await t.tap(find.text('Split equally'));
    await t.pump();
    expect(fieldTexts(t, percentFields()), ['33.34', '33.33', '33.33']);
  });

  testWidgets('"Add to last share" fixes 90% to 100%', (t) async {
    await pumpScreen(t);
    await type(t, percentFields().last, '10');
    expect(find.text('Allocated 90% of 100%'), findsOneWidget);
    expect(find.text('10% left to allocate'), findsOneWidget);
    await t.tap(find.text('Add to last share'));
    await t.pump();
    expect(textOf(t, 'Percent'), '50');
    expect(fieldTexts(t, percentFields()), ['50', '30', '20']);
    expect(find.text('Allocated 100% of 100%'), findsOneWidget);
    expect(find.textContaining('left to allocate'), findsNothing);
  });

  testWidgets('unbalanced: donut gets an Unallocated slice', (t) async {
    await pumpScreen(t);
    await setTotal(t, '1000');
    await type(t, percentFields().last, '10');
    expect(find.text('Unallocated'), findsOneWidget);
    expect(find.byType(DonutChart), findsOneWidget);
  });

  testWidgets('over 100%: message, no donut, explanation', (t) async {
    await pumpScreen(t);
    await setTotal(t, '1000');
    await type(t, percentFields().first, '55');
    expect(find.text('Over by 5%'), findsOneWidget);
    expect(find.text('Add to last share'), findsNothing);
    expect(find.byType(DonutChart), findsNothing);
    expect(find.textContaining('more than 100%'), findsOneWidget);
  });

  testWidgets('add and remove shares, minimum 2', (t) async {
    await pumpScreen(t);
    await t.tap(find.text('Add share'));
    await t.pump();
    expect(fieldLabelled('Name of share 4'), findsOneWidget);
    expect(textOf(t, 'Name of share 4'), 'Share 4');
    expect(fieldTexts(t, percentFields()).last, '0');

    await t.tap(find.byTooltip('Remove Share 4'));
    await t.pump();
    await t.tap(find.byTooltip('Remove Share 3'));
    await t.pump();
    expect(fieldLabelled('Percent'), findsNWidgets(2));
    final remove = find.widgetWithIcon(IconButton, Icons.remove_circle_outline);
    for (final b in remove.evaluate()) {
      expect((b.widget as IconButton).onPressed, isNull);
    }
  });

  testWidgets('removing a share renumbers the default names', (t) async {
    await pumpScreen(t);
    await t.tap(find.byTooltip('Remove Share 1'));
    await t.pump();
    expect(textOf(t, 'Name of share 1'), 'Share 1');
    expect(textOf(t, 'Name of share 2'), 'Share 2');
    expect(fieldTexts(t, percentFields()), ['30', '20']);
  });

  testWidgets('at most 20 shares', (t) async {
    await pumpScreen(t, size: const Size(412, 6000));
    for (var i = 0; i < 25; i++) {
      final add = find.widgetWithText(OutlinedButton, 'Add share');
      if (t.widget<OutlinedButton>(add).onPressed == null) break;
      await t.tap(add);
      await t.pump();
    }
    expect(fieldLabelled('Percent'), findsNWidgets(20));
    expect(
      t
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Add share'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('renaming a share shows in the legend', (t) async {
    await pumpScreen(t);
    await setTotal(t, '1000');
    await type(t, fieldLabelled('Name of share 1'), 'Savings');
    // The field and the legend.
    expect(find.text('Savings'), findsNWidgets(2));
    expect(find.text('Share 1'), findsNothing);
  });

  testWidgets('names are limited to 24 characters', (t) async {
    await pumpScreen(t);
    await type(t, fieldLabelled('Name of share 1'), 'x' * 40);
    expect(textOf(t, 'Name of share 1').length, 24);
  });

  testWidgets('Reset is only enabled when something changed', (t) async {
    await pumpScreen(t);
    final reset = find.widgetWithText(TextButton, 'Reset');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
    await setTotal(t, '50');
    expect(t.widget<TextButton>(reset).onPressed, isNotNull);
    await t.tap(find.text('By ratio'));
    await t.tap(reset);
    await t.pump();
    expect(textOf(t, 'Total amount'), '');
    expect(fieldTexts(t, percentFields()), ['50', '30', '20']);
    expect(t.widget<TextButton>(reset).onPressed, isNull);
  });

  testWidgets('keyboard actions: next through the fields, last is done', (
    t,
  ) async {
    await pumpScreen(t);
    final values = percentFields();
    expect(
      t.widget<TextField>(fieldLabelled('Total amount')).textInputAction,
      TextInputAction.next,
    );
    expect(
      t.widget<TextField>(values.first).textInputAction,
      TextInputAction.next,
    );
    expect(
      t.widget<TextField>(values.last).textInputAction,
      TextInputAction.done,
    );
  });

  for (final ratio in [false, true]) {
    testWidgets(
      'no overflow at 2.0× on 360×800 (${ratio ? 'ratio' : 'percent'})',
      (t) async {
        await pumpScreen(t, size: const Size(360, 800), textScale: 2);
        if (ratio) {
          await t.tap(find.text('By ratio'));
          await t.pump();
        }
        await setTotal(t, '123456789.5');
        for (var i = 0; i < 2; i++) {
          await t.ensureVisible(find.text('Add share'));
          await t.tap(find.text('Add share'));
          await t.pump();
        }
        await type(
          t,
          fieldLabelled('Name of share 1'),
          'A very long share name',
        );
        await type(
          t,
          fieldLabelled(ratio ? 'Ratio part' : 'Percent').first,
          '7',
        );
        expect(t.takeException(), isNull);
        for (var i = 0; i < 6; i++) {
          await t.drag(
            find.byType(CustomScrollView).first,
            const Offset(0, -700),
          );
          await t.pump();
          expect(t.takeException(), isNull);
        }
      },
    );
  }

  testWidgets('two columns at 1280×800: results beside the inputs', (t) async {
    await pumpShell(t, size: const Size(1280, 800), location: '/tool/split');
    await setTotal(t, '1000');
    final input = t.getTopLeft(fieldLabelled('Total amount'));
    final donut = t.getTopLeft(find.byType(DonutChart));
    expect(donut.dx, greaterThan(input.dx + 300));
    expect(donut.dy, lessThan(500));
  });

  testWidgets('keyboard "next" visits every field in order', (t) async {
    await pumpScreen(t);
    await expectNextChain(t, 'Total amount', [
      'Name of share 1',
      'Percent',
      'Name of share 2',
      'Percent',
      'Name of share 3',
      'Percent',
    ]);
  });

  group('See result pill', () {
    // In the app shell, where the app bar takes part of the 915 dp.
    testWidgets('appears with 3 shares at 412×915 and scrolls to the result', (
      t,
    ) async {
      await pumpShell(t, size: const Size(412, 915), location: '/tool/split');
      await t.pump();
      expect(find.text('See result'), findsOneWidget);
      await t.tap(find.text('See result'));
      await t.pumpAndSettle();
      expect(find.text('See result'), findsNothing);
      // The page can only scroll to its end: the result is now in view.
      expect(t.getRect(find.text('Result')).top, lessThan(915 - 120));
    });

    testWidgets('hides while the keyboard is open', (t) async {
      await pumpShell(t, size: const Size(412, 915), location: '/tool/split');
      await t.pump();
      expect(find.text('See result'), findsOneWidget);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pump();
      await t.pump();
      expect(find.text('See result'), findsNothing);
      t.view.resetViewInsets();
      await t.pump();
      await t.pump();
      expect(find.text('See result'), findsOneWidget);
    });

    testWidgets('is not shown in two columns', (t) async {
      await pumpScreen(t, size: const Size(1280, 800));
      expect(find.text('See result'), findsNothing);
    });
  });
}
