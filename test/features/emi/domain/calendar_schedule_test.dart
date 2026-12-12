import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/emi/domain/emi.dart';

void main() {
  final loan = calculate(100000, 8, 30) as EmiResult;

  test('loan years: 30 months = 12 + 12 + 6', () {
    final years = scheduleByYear(loan.schedule);
    expect([for (final y in years) y.year], [1, 2, 3]);
    expect([for (final y in years) y.monthCount], [12, 12, 6]);
    expect([for (final y in years) y.firstMonth], [1, 13, 25]);
  });

  test('start in October: the first calendar year has 3 months', () {
    final years = scheduleByCalendarYear(
      loan.schedule,
      startYear: 2026,
      startMonth: 10,
    );
    expect([for (final y in years) y.year], [2026, 2027, 2028, 2029]);
    expect([for (final y in years) y.monthCount], [3, 12, 12, 3]);
    expect(years.first.firstMonth, 1);
    expect(years[1].firstMonth, 4);
  });

  test('start in January: whole calendar years', () {
    final years = scheduleByCalendarYear(
      loan.schedule,
      startYear: 2027,
      startMonth: 1,
    );
    expect([for (final y in years) y.monthCount], [12, 12, 6]);
  });

  test('totals add up and the balance ends at 0', () {
    final years = scheduleByCalendarYear(
      loan.schedule,
      startYear: 2026,
      startMonth: 10,
    );
    final principal = years.fold<double>(0, (a, y) => a + y.principalPaid);
    final interest = years.fold<double>(0, (a, y) => a + y.interestPaid);
    expect(principal, closeTo(100000, 1e-6));
    expect(interest, closeTo(loan.totalInterest, 1e-6));
    expect(years.last.closingBalance, 0);
  });
}
