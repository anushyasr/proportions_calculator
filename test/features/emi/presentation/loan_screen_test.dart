import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/features/emi/presentation/loan_form.dart';
import 'package:proportions_calculator/features/emi/presentation/loan_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester t, {
  Size size = const Size(412, 915),
  double textScale = 1,
  LoanForm? form,
}) async {
  setScreen(t, size, textScale: textScale);
  await t.pumpWidget(testApp(Scaffold(body: LoanScreen(form: form))));
}

Future<void> type(WidgetTester t, String label, String text) async {
  await t.enterText(fieldLabelled(label), text);
  await t.pump();
}

Future<void> fillReference(WidgetTester t) async {
  await type(t, 'Loan amount', '1000000');
  await type(t, 'Interest rate', '8.5');
  await type(t, 'Tenure', '20');
}

/// Scrolls the lazy schedule header into view and picks [view].
Future<void> pickView(WidgetTester t, String view) async {
  await t.scrollUntilVisible(
    find.text(view),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await t.tap(find.text(view));
  await t.pump();
}

Finder yearRows() => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('schedule-year-'),
);

Finder monthRows() => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('schedule-month-'),
);

void main() {
  testWidgets('1,000,000 at 8.5% for 20 years → 8,678.23', (t) async {
    await pumpScreen(t);
    expect(find.text('Enter a loan amount above 0 to begin'), findsOneWidget);
    await type(t, 'Loan amount', '1000000');
    expect(
      find.text('Enter an interest rate (0 to 100) to continue'),
      findsOneWidget,
    );
    await type(t, 'Interest rate', '8.5');
    expect(find.text('Enter a tenure to see the instalment'), findsOneWidget);
    await type(t, 'Tenure', '20');

    expect(find.text('Monthly instalment'), findsOneWidget);
    expect(find.text('\$8,678.23'), findsOneWidget);
    expect(find.text('for 240 months\ntotal \$2,082,775.76'), findsOneWidget);
    expect(find.text('Interest · 52%'), findsOneWidget);
    expect(find.text('Principal · 48%'), findsOneWidget);
    expect(find.text('\$1,082,775.76'), findsWidgets);
    expect(find.text('Interest as % of loan'), findsOneWidget);
    expect(find.text('108%'), findsOneWidget);
    // The last instalment equals the regular one, so no note.
    expect(find.textContaining('Last instalment'), findsNothing);
  });

  testWidgets('0% interest → principal ÷ months', (t) async {
    await pumpScreen(t);
    await type(t, 'Loan amount', '12000');
    await type(t, 'Interest rate', '0');
    await type(t, 'Tenure', '1');
    expect(find.text('\$1,000.00'), findsOneWidget);
    expect(find.text('for 12 months\ntotal \$12,000.00'), findsOneWidget);
    expect(find.text('Interest as % of loan'), findsOneWidget);
    expect(find.text('0%'), findsWidgets);
  });

  testWidgets('switching years ↔ months converts 2.5 years to 30 months', (
    t,
  ) async {
    await pumpScreen(t);
    await type(t, 'Tenure', '2.5');
    expect(find.text('= 30 months'), findsOneWidget);
    await t.tap(find.text('Months'));
    await t.pump();
    expect(textOf(t, 'Tenure'), '30');
    expect(find.text('= 2.5 years'), findsOneWidget);
    await t.tap(find.text('Years'));
    await t.pump();
    expect(textOf(t, 'Tenure'), '2.5');
  });

  testWidgets('years take one decimal, months none', (t) async {
    await pumpScreen(t);
    await type(t, 'Tenure', '2.55');
    expect(textOf(t, 'Tenure'), isNot('2.55'));
    await t.tap(find.text('Months'));
    await t.pump();
    await type(t, 'Tenure', '30.5');
    expect(textOf(t, 'Tenure'), isNot(contains('.')));
  });

  testWidgets('field errors sit on their fields', (t) async {
    await pumpScreen(t);
    await type(t, 'Loan amount', '0');
    expect(find.text('Loan amount must be greater than 0'), findsOneWidget);
    await type(t, 'Interest rate', '120');
    expect(find.text("Rate can't be more than 100%"), findsOneWidget);
    await type(t, 'Tenure', '51');
    expect(find.text("Tenure can't be more than 50 years"), findsOneWidget);
    await t.tap(find.text('Months'));
    await t.pump();
    await type(t, 'Tenure', '601');
    expect(find.text("Tenure can't be more than 600 months"), findsOneWidget);
  });

  testWidgets('the yearly schedule has 20 rows; a year expands to 12 months', (
    t,
  ) async {
    await pumpScreen(t, size: const Size(412, 6000));
    await fillReference(t);
    expect(find.text('Repayment schedule'), findsOneWidget);
    expect(yearRows(), findsNWidgets(20));
    expect(monthRows(), findsNothing);

    await t.tap(find.byKey(const ValueKey('schedule-year-2')));
    await t.pump();
    expect(yearRows(), findsNWidgets(20));
    expect(monthRows(), findsNWidgets(12));
    expect(find.byKey(const ValueKey('schedule-month-13')), findsOneWidget);
    expect(find.byKey(const ValueKey('schedule-month-24')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('schedule-year-2')));
    await t.pump();
    expect(monthRows(), findsNothing);
  });

  testWidgets('a 600-month monthly view builds far fewer than 600 rows', (
    t,
  ) async {
    await pumpScreen(t);
    await type(t, 'Loan amount', '1000000');
    await type(t, 'Interest rate', '8.5');
    await t.tap(find.text('Months'));
    await t.pump();
    await type(t, 'Tenure', '600');
    await pickView(t, 'Monthly');
    expect(monthRows(), findsWidgets);
    expect(monthRows().evaluate().length, lessThan(40));

    // Scroll to the very end: the last row is built, the first is not.
    await t.fling(find.byType(CustomScrollView), const Offset(0, -20000), 8000);
    await t.pumpAndSettle();
    await t.fling(find.byType(CustomScrollView), const Offset(0, -20000), 8000);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('schedule-month-600')), findsOneWidget);
    expect(find.byKey(const ValueKey('schedule-month-1')), findsNothing);
    expect(monthRows().evaluate().length, lessThan(40));
  });

  testWidgets('start month October 2026: first yearly row is 2026, 3 months', (
    t,
  ) async {
    final form = LoanForm(
      principal: 100000,
      rate: 8,
      tenure: 2.5,
      startMonth: 10,
      startYear: 2026,
    );
    await pumpScreen(t, size: const Size(412, 3000), form: form);
    expect(yearRows(), findsNWidgets(4));
    final first = find.byKey(const ValueKey('schedule-year-2026'));
    expect(first, findsOneWidget);
    expect(
      find.descendant(of: first, matching: find.text('2026')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('3 months')),
      findsOneWidget,
    );
    // Monthly rows show real dates.
    await pickView(t, 'Monthly');
    expect(find.text('Oct 2026'), findsOneWidget);
    expect(find.text('Jan 2027'), findsOneWidget);
  });

  testWidgets('the start month is set from the More options section', (
    t,
  ) async {
    await pumpScreen(t, size: const Size(412, 3000));
    await fillReference(t);
    expect(find.text('Show real dates in the schedule'), findsNothing);
    await t.tap(find.text('More options'));
    await t.pumpAndSettle();
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    final now = DateTime.now();
    expect(find.text('Start month'), findsOneWidget);
    expect(find.text('Start year'), findsOneWidget);
    expect(find.byKey(ValueKey('schedule-year-${now.year}')), findsOneWidget);
  });

  testWidgets('Reset is only enabled when something changed', (t) async {
    await pumpScreen(t);
    final reset = find.widgetWithText(TextButton, 'Reset');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
    await type(t, 'Loan amount', '100');
    expect(t.widget<TextButton>(reset).onPressed, isNotNull);
    await t.tap(reset);
    await t.pump();
    expect(textOf(t, 'Loan amount'), '');
    expect(t.widget<TextButton>(reset).onPressed, isNull);
  });

  testWidgets('keyboard actions: next, next, then done', (t) async {
    await pumpScreen(t);
    TextInputAction action(String label) =>
        t.widget<TextField>(fieldLabelled(label)).textInputAction!;
    expect(action('Loan amount'), TextInputAction.next);
    expect(action('Interest rate'), TextInputAction.next);
    expect(action('Tenure'), TextInputAction.done);
  });

  testWidgets('hero is visible without scrolling on 412×915', (t) async {
    await pumpScreen(t);
    await fillReference(t);
    expect(find.text('\$8,678.23').hitTestable(), findsOneWidget);
    expect(t.getBottomLeft(find.text('Monthly instalment')).dy, lessThan(915));
  });

  testWidgets('hero reads naturally', (t) async {
    final handle = t.ensureSemantics();
    await pumpScreen(t);
    await fillReference(t);
    expect(
      find.bySemanticsLabel(RegExp(r'Monthly instalment: \$8,678.23')),
      findsOneWidget,
    );
    handle.dispose();
  });

  for (final view in ['Yearly', 'Monthly']) {
    testWidgets('no overflow at 2.0× on 360×800 ($view)', (t) async {
      await pumpScreen(t, size: const Size(360, 800), textScale: 2);
      await type(t, 'Loan amount', '123456789.5');
      await type(t, 'Interest rate', '12.345');
      await type(t, 'Tenure', '25');
      await pickView(t, view);
      expect(t.takeException(), isNull);
      for (var i = 0; i < 4; i++) {
        await t.drag(find.byType(CustomScrollView), const Offset(0, -700));
        await t.pump();
        expect(t.takeException(), isNull);
      }
    });
  }

  testWidgets('columns fit 360 dp at 1.0× text', (t) async {
    await pumpScreen(t, size: const Size(360, 800));
    await type(t, 'Loan amount', '123456789.5');
    await type(t, 'Interest rate', '12.345');
    await type(t, 'Tenure', '25');
    await t.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await t.pump();
    expect(t.takeException(), isNull);
  });

  testWidgets('two columns at 1280×800: results beside the inputs', (t) async {
    await pumpShell(t, size: const Size(1280, 800), location: '/tool/loan-emi');
    await fillReference(t);
    final input = t.getTopLeft(fieldLabelled('Loan amount'));
    final hero = t.getTopLeft(find.text('\$8,678.23'));
    expect(hero.dx, greaterThan(input.dx + 300));
    expect(hero.dy, lessThan(500));
    expect(find.text('Repayment schedule'), findsOneWidget);
  });

  testWidgets('keyboard "next" moves from amount to rate to tenure', (t) async {
    await pumpScreen(t);
    // Filled fields have a clear button; "next" must still skip it.
    await type(t, 'Loan amount', '1000000');
    await type(t, 'Interest rate', '8.5');
    await type(t, 'Tenure', '20');
    await expectNextChain(t, 'Loan amount', ['Interest rate', 'Tenure']);
    expect(
      t.widget<TextField>(fieldLabelled('Tenure')).textInputAction,
      TextInputAction.done,
    );
  });

  group('hero and tiles at 412 dp', () {
    testWidgets('the sub-line breaks between the two facts, not mid-phrase', (
      t,
    ) async {
      await loadAppFont(t);
      await pumpScreen(t);
      await fillReference(t);
      final sub = find.text('for 240 months\ntotal \$2,082,775.76');
      expect(sub, findsOneWidget);
      // Two lines: one per fact; neither wraps again.
      expect(lineCount(t, sub), 2);
    });

    testWidgets('"Interest as % of loan" does not wrap; tiles share a height', (
      t,
    ) async {
      await loadAppFont(t);
      await pumpScreen(t);
      await fillReference(t);
      expect(find.text('108%'), findsOneWidget);
      expect(lineCount(t, find.text('Interest as % of loan')), 1);
      expect(lineCount(t, find.text('108%')), 1);
      double height(String label) => t
          .getSize(
            find
                .ancestor(
                  of: find.textContaining(label),
                  matching: find.byType(Container),
                )
                .first,
          )
          .height;
      expect(height('Total payable'), height('Interest as % of loan'));
      expect(height('Principal'), height('Interest ·'));
    });
  });
}
