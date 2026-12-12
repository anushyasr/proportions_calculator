import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/emi/presentation/loan_form.dart';

void main() {
  test('round-trips through JSON', () {
    final form = LoanForm(
      principal: 1000000,
      rate: 8.5,
      tenure: 2.5,
      startMonth: 10,
      startYear: 2026,
      scheduleView: ScheduleView.monthly,
    );
    final copy = LoanForm.fromJson(form.toJson());
    expect(copy.toJson(), form.toJson());
    expect(copy.tenureMonths, 30);
    expect(copy.hasStart, isTrue);
  });

  test('falls back to defaults on corrupt or partial JSON', () {
    for (final json in <Object?>[null, 7, 'x', [], {}]) {
      final f = LoanForm.fromJson(json);
      expect(f.isDefault, isTrue);
      expect(f.scheduleView, ScheduleView.yearly);
    }
    final f = LoanForm.fromJson({
      'principal': 'a lot',
      'rate': 5,
      'tenure': double.infinity,
      'unit': 'decades',
      'startMonth': 13,
      'startYear': 2026,
      'scheduleView': 3,
    });
    expect(f.principal, isNull);
    expect(f.rate, 5);
    expect(f.tenure, isNull);
    expect(f.unit, TenureUnit.years);
    expect(f.hasStart, isFalse);
    expect(f.scheduleView, ScheduleView.yearly);
  });

  test('a start month needs both month and year', () {
    expect(LoanForm.fromJson({'startMonth': 3}).hasStart, isFalse);
    expect(LoanForm.fromJson({'startYear': 2030}).hasStart, isFalse);
  });

  test('switching unit converts the tenure', () {
    final f = LoanForm(tenure: 2.5);
    f.setUnit(TenureUnit.months);
    expect(f.tenure, 30);
    expect(f.tenureMonths, 30);
    f.setUnit(TenureUnit.years);
    expect(f.tenure, 2.5);
    expect(f.revision, 2);
  });

  test('months → years keeps one decimal, so it can drift by one month', () {
    // 1 decimal of a year is 1.2 months: 3 months = 0.25 years → 0.3 years.
    for (var m = 1; m <= 600; m++) {
      final f = LoanForm(tenure: m.toDouble(), unit: TenureUnit.months)
        ..setUnit(TenureUnit.years);
      expect((f.tenureMonths! - m).abs(), lessThanOrEqualTo(1), reason: '$m');
    }
  });

  test('reset restores defaults but keeps the schedule view', () {
    final f = LoanForm(
      principal: 1,
      rate: 1,
      tenure: 1,
      unit: TenureUnit.months,
      startMonth: 1,
      startYear: 2026,
      scheduleView: ScheduleView.monthly,
    )..reset();
    expect(f.isDefault, isTrue);
    expect(f.unit, TenureUnit.years);
    expect(f.scheduleView, ScheduleView.monthly);
  });
}
