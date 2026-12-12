import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/features/proportion/presentation/rule_of_three_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 915),
  double textScale = 1,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(const Scaffold(body: RuleOfThreeScreen())));
}

Future<void> type(WidgetTester t, String label, String text) async {
  await t.enterText(fieldLabelled(label), text);
  await t.pump();
}

void main() {
  testWidgets('2, 4, 5 → D = 10, with the solved slot styled', (t) async {
    await pumpScreen(t);
    expect(find.text('Fill in 3 more values to solve'), findsOneWidget);
    await type(t, 'A', '2');
    await type(t, 'B', '4');
    expect(find.text('Fill in one more value to solve'), findsOneWidget);
    await type(t, 'C', '5');

    expect(find.text('D ='), findsOneWidget);
    // The hero, and the hint of the solved field.
    expect(find.text('10'), findsNWidgets(2));
    expect(find.text('2 : 4 = 5 : 10'), findsOneWidget);
    expect(find.text('D = B × C ÷ A = 4 × 5 ÷ 2'), findsOneWidget);

    final d = t.widget<TextField>(fieldLabelled('D (solved)'));
    expect(d.decoration!.hintText, '10');
    expect(
      d.decoration!.fillColor,
      Theme.of(t.element(find.byType(Scaffold))).colorScheme.primaryContainer,
    );
    expect(d.controller!.text, isEmpty);
    // The other fields are not styled as solved.
    expect(
      t.widget<TextField>(fieldLabelled('A')).decoration!.hintText,
      isNull,
    );
  });

  testWidgets('typing into the solved slot makes it an input', (t) async {
    await pumpScreen(t);
    await type(t, 'A', '2');
    await type(t, 'B', '4');
    await type(t, 'C', '5');
    await type(t, 'D (solved)', '12');
    expect(
      find.text('All four values are filled. Clear one to solve for it.'),
      findsOneWidget,
    );
    expect(fieldLabelled('D'), findsOneWidget);
    expect(fieldLabelled('D (solved)'), findsNothing);
  });

  group('solving each position', () {
    // 2 : 4 = 5 : 10
    const all = {'A': '2', 'B': '4', 'C': '5', 'D': '10'};
    for (final missing in all.keys) {
      testWidgets('solves $missing', (t) async {
        await pumpScreen(t);
        for (final e in all.entries) {
          if (e.key != missing) await type(t, e.key, e.value);
        }
        expect(find.text('$missing ='), findsOneWidget);
        expect(find.text(all[missing]!), findsWidgets);
        expect(find.text('2 : 4 = 5 : 10'), findsOneWidget);
        expect(fieldLabelled('$missing (solved)'), findsOneWidget);
      });
    }
  });

  testWidgets('the formula names the right terms for B', (t) async {
    await pumpScreen(t);
    await type(t, 'A', '2');
    await type(t, 'C', '5');
    await type(t, 'D', '10');
    expect(find.text('B = A × D ÷ C = 2 × 10 ÷ 5'), findsOneWidget);
  });

  testWidgets('0 in a divisor position says it would divide by zero', (
    t,
  ) async {
    await pumpScreen(t);
    await type(t, 'A', '0');
    await type(t, 'B', '4');
    await type(t, 'C', '5');
    expect(
      find.text("Can't solve: this would divide by zero. A is 0."),
      findsOneWidget,
    );
    // 0 in a non-divisor position is fine.
    await type(t, 'A', '2');
    await type(t, 'B', '0');
    expect(find.text('D ='), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('the ratio simplifies, and falls back to 1 : x', (t) async {
    await pumpScreen(t);
    await type(t, 'A', '2');
    await type(t, 'B', '4');
    await type(t, 'C', '5');
    expect(find.text('Ratio A : B'), findsOneWidget);
    expect(find.text('1 : 2'), findsOneWidget);
    expect(find.text('2.500×'), findsOneWidget);
    await type(t, 'B', '5.5');
    expect(find.text('1 : 2.75'), findsOneWidget);
    await type(t, 'B', '5');
    expect(find.text('2 : 5'), findsOneWidget);
  });

  testWidgets('up to 6 decimals, no trailing zeros', (t) async {
    await pumpScreen(t);
    await type(t, 'A', '3');
    await type(t, 'B', '1');
    await type(t, 'C', '1');
    expect(find.text('0.333333'), findsWidgets);
  });

  testWidgets('hero reads naturally', (t) async {
    final handle = t.ensureSemantics();
    await pumpScreen(t);
    await type(t, 'A', '2');
    await type(t, 'B', '4');
    await type(t, 'C', '5');
    expect(find.bySemanticsLabel(RegExp('D equals 10')), findsOneWidget);
    // The ":" and "=" symbols are hidden from screen readers.
    expect(find.bySemanticsLabel(':'), findsNothing);
    handle.dispose();
  });

  testWidgets('Reset is only enabled when something changed', (t) async {
    await pumpScreen(t);
    final reset = find.widgetWithText(TextButton, 'Reset');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
    await type(t, 'A', '2');
    expect(t.widget<TextButton>(reset).onPressed, isNotNull);
    await t.tap(reset);
    await t.pump();
    expect(textOf(t, 'A'), '');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
  });

  testWidgets('keyboard actions: next, next, next, then done', (t) async {
    await pumpScreen(t);
    TextInputAction action(String label) =>
        t.widget<TextField>(fieldLabelled(label)).textInputAction!;
    expect(action('A'), TextInputAction.next);
    expect(action('B'), TextInputAction.next);
    expect(action('C'), TextInputAction.next);
    expect(action('D'), TextInputAction.done);
  });

  testWidgets('hero is visible without scrolling on 412×915', (t) async {
    await pumpScreen(t);
    await type(t, 'A', '2');
    await type(t, 'B', '4');
    await type(t, 'C', '5');
    expect(find.text('D =').hitTestable(), findsOneWidget);
    expect(t.getBottomLeft(find.text('D =')).dy, lessThan(915));
  });

  testWidgets('compact: two lines with "=" between; wide: one line', (t) async {
    await pumpScreen(t);
    final a = t.getTopLeft(fieldLabelled('A'));
    final b = t.getTopLeft(fieldLabelled('B'));
    final c = t.getTopLeft(fieldLabelled('C'));
    final d = t.getTopLeft(fieldLabelled('D'));
    expect(a.dy, b.dy);
    expect(c.dy, d.dy);
    expect(c.dy, greaterThan(a.dy + 56));
    expect(a.dx, c.dx);
  });

  testWidgets('wide layout: A : B = C : D on one line', (t) async {
    await pumpScreen(t, size: const Size(700, 900));
    final tops = {
      for (final l in ['A', 'B', 'C', 'D']) t.getTopLeft(fieldLabelled(l)).dy,
    };
    expect(tops, hasLength(1));
  });

  testWidgets('no overflow at 2.0× on 360×800', (t) async {
    await pumpScreen(t, size: const Size(360, 800), textScale: 2);
    await type(t, 'A', '123456789.123456');
    await type(t, 'B', '987654321.654321');
    await type(t, 'C', '555555.5');
    expect(t.takeException(), isNull);
    await t.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await t.pump();
    expect(t.takeException(), isNull);
  });

  testWidgets('two columns at 1280×800: results beside the inputs', (t) async {
    await pumpShell(
      t,
      size: const Size(1280, 800),
      location: '/tool/rule-of-three',
    );
    await type(t, 'A', '2');
    await type(t, 'B', '4');
    await type(t, 'C', '5');
    final input = t.getTopLeft(fieldLabelled('A'));
    final hero = t.getTopLeft(find.text('D ='));
    expect(hero.dx, greaterThan(input.dx + 300));
    expect(hero.dy, lessThan(500));
  });

  testWidgets('keyboard "next" visits A, B, C, D in order', (t) async {
    await pumpScreen(t);
    await expectNextChain(t, 'A', ['B', 'C', 'D']);
  });
}
