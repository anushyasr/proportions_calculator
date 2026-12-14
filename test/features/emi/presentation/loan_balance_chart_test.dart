import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/donut_chart.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';
import 'package:proportions_calculator/features/emi/domain/emi.dart' as domain;
import 'package:proportions_calculator/features/emi/presentation/loan_balance_chart.dart';
import 'package:proportions_calculator/features/emi/presentation/loan_screen.dart';

import '../../../helpers/finders.dart';
import '../../../helpers/pump_app.dart';

domain.EmiResult loan(double p, double r, int months) =>
    domain.calculate(p, r, months) as domain.EmiResult;

Future<void> pumpLoan(
  WidgetTester t, {
  required String amount,
  required String rate,
  required String years,
  ThemeMode mode = ThemeMode.light,
}) async {
  setScreen(t, const Size(412, 915));
  await t.pumpWidget(testApp(const Scaffold(body: LoanScreen()), mode: mode));
  for (final (label, text) in [
    ('Loan amount', amount),
    ('Interest rate', rate),
    ('Tenure', years),
  ]) {
    await t.enterText(fieldLabelled(label), text);
    await t.pump();
  }
}

void main() {
  group('yearEndBalances', () {
    test('one bar per year, ending at 0', () {
      final r = loan(1000000, 8.5, 240);
      final b = yearEndBalances(r.schedule);
      expect(b, hasLength(20));
      expect(b.first, r.schedule[11].closingBalance);
      expect(b.last, 0);
      for (var i = 1; i < b.length; i++) {
        expect(b[i], lessThanOrEqualTo(b[i - 1]));
      }
    });

    test('a partial last year still gets a bar', () {
      final r = loan(1000, 5, 30); // 2.5 years
      expect(yearEndBalances(r.schedule), hasLength(3));
    });

    test('50 years are grouped into at most 30 bars, evenly', () {
      final r = loan(5000000, 7, 600);
      final b = yearEndBalances(r.schedule);
      expect(b, hasLength(30));
      expect(b.last, 0);
      for (var i = 1; i < b.length; i++) {
        expect(b[i], lessThan(b[i - 1]));
      }
    });

    test('30 years or fewer is never grouped', () {
      expect(yearEndBalances(loan(1, 1, 360).schedule), hasLength(30));
      expect(yearEndBalances(loan(1, 1, 12).schedule), hasLength(1));
    });
  });

  group('Loan results', () {
    testWidgets('the hero donut announces principal and interest', (t) async {
      final handle = t.ensureSemantics();
      await pumpLoan(t, amount: '1000000', rate: '8.5', years: '20');
      expect(
        find.descendant(
          of: find.byType(ResultHero),
          matching: find.byType(DonutChart),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Principal 48 percent, interest 52 percent'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('50 years draws at most 30 bars', (t) async {
      await pumpLoan(t, amount: '1000000', rate: '8.5', years: '50');
      final chart = find.byType(BalanceOverTime);
      await t.scrollUntilVisible(
        chart,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      final bars = find.descendant(
        of: chart,
        matching: find.byType(FractionallySizedBox),
      );
      expect(bars, findsNWidgets(30));
      expect(find.text('Year 1'), findsOneWidget);
      expect(find.text('Year 50'), findsOneWidget);
    });

    testWidgets('the bars are one semantics node: the summary', (t) async {
      final handle = t.ensureSemantics();
      await pumpLoan(t, amount: '1000000', rate: '8.5', years: '20');
      final chart = find.byType(BalanceOverTime);
      await t.scrollUntilVisible(
        chart,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'Balance over time: \$1,000,000\.00 at the start'),
        ),
        findsOneWidget,
      );
      // Neither the bars nor the "Year 1" / "Year 20" captions are separate
      // nodes.
      expect(find.bySemanticsLabel('Year 1'), findsNothing);
      expect(find.bySemanticsLabel('Year 20'), findsNothing);
      handle.dispose();
    });

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('principal and interest tiles show % and a dot '
          '(${mode.name})', (t) async {
        await pumpLoan(
          t,
          amount: '1000000',
          rate: '8.5',
          years: '20',
          mode: mode,
        );
        expect(find.text('Principal · 48%'), findsOneWidget);
        expect(find.text('Interest · 52%'), findsOneWidget);
        expect(find.text('Total payable'), findsOneWidget);
        expect(find.text('Interest as % of loan'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('the hero is visible without scrolling on 412×915', (t) async {
      await pumpLoan(t, amount: '1000000', rate: '8.5', years: '20');
      final hero = t.getRect(find.byType(ResultHero));
      expect(hero.bottom, lessThan(915));
    });

    testWidgets('expanded month rows sit inside the card shape', (t) async {
      await pumpLoan(t, amount: '1000000', rate: '8.5', years: '20');
      final year = find.byKey(const ValueKey('schedule-year-1'));
      await t.scrollUntilVisible(
        year,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      // Clear of the bottom edge, so the first month row gets built.
      await Scrollable.ensureVisible(t.element(year), alignment: 0.3);
      await t.pump();
      final cardLeft = t.getTopLeft(year).dx;
      await t.tap(year);
      await t.pump();
      final month = find.byKey(const ValueKey('schedule-month-1'));
      expect(month, findsOneWidget);
      // Same left edge and width as the year row: no side borders to lose.
      expect(t.getTopLeft(month).dx, cardLeft);
      expect(t.getSize(month).width, t.getSize(year).width);
    });
  });
}
