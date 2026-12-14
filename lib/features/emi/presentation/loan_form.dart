import '../../../core/tools/tool_form.dart';

import '../domain/emi.dart';

/// The unit of the tenure input.
enum TenureUnit { years, months }

/// Which view of the repayment schedule is shown.
enum ScheduleView { yearly, monthly }

/// Longest tenure the tool accepts, in years.
const int maxTenureYears = maxEmiMonths ~/ 12;

/// Every input of the Loan instalment tool, separate from the widget.
///
/// [revision] goes up whenever a value is set from code (reset, unit switch),
/// so the fields know to show it.
class LoanForm extends ToolForm {
  LoanForm({
    this.principal,
    this.rate,
    this.tenure,
    this.unit = TenureUnit.years,
    this.startMonth,
    this.startYear,
    this.scheduleView = ScheduleView.yearly,
  });

  /// Reads a saved form. Anything missing or of the wrong type falls back to
  /// the default for that input; non-maps give a default form.
  factory LoanForm.fromJson(Object? json) {
    if (json is! Map) return LoanForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    final month = json['startMonth'];
    final year = json['startYear'];
    final hasStart =
        month is int && month >= 1 && month <= 12 && year is int && year > 0;
    return LoanForm(
      principal: number('principal'),
      rate: number('rate'),
      tenure: number('tenure'),
      unit: TenureUnit.values.asNameMap()[json['unit']] ?? TenureUnit.years,
      startMonth: hasStart ? month : null,
      startYear: hasStart ? year : null,
      scheduleView:
          ScheduleView.values.asNameMap()[json['scheduleView']] ??
          ScheduleView.yearly,
    );
  }

  double? principal;
  double? rate;
  double? tenure;
  TenureUnit unit;

  /// 1–12 and a year, or both `null` when real dates are off.
  int? startMonth;
  int? startYear;
  ScheduleView scheduleView;
  int _revision = 0;

  /// Changes when a value was set from code, not typed.
  int get revision => _revision;

  bool get hasStart => startMonth != null && startYear != null;

  /// Tenure in whole months (years are rounded), or `null` when empty.
  int? get tenureMonths {
    final t = tenure;
    if (t == null) return null;
    return unit == TenureUnit.years ? (t * 12).round() : t.round();
  }

  /// True when nothing differs from a fresh form.
  @override
  bool get isDefault =>
      principal == null &&
      rate == null &&
      tenure == null &&
      unit == TenureUnit.years &&
      !hasStart;

  void setPrincipal(double? value) {
    if (value == principal) return;
    principal = value;
    notifyListeners();
  }

  void setRate(double? value) {
    if (value == rate) return;
    rate = value;
    notifyListeners();
  }

  void setTenure(double? value) {
    if (value == tenure) return;
    tenure = value;
    notifyListeners();
  }

  /// Switches the unit and converts the value: 2.5 years ↔ 30 months.
  void setUnit(TenureUnit value) {
    if (value == unit) return;
    final t = tenure;
    if (t != null) {
      tenure = value == TenureUnit.months
          ? (t * 12).roundToDouble()
          : (t / 12 * 10).round() / 10;
    }
    unit = value;
    _revision++;
    notifyListeners();
  }

  void setStart(int month, int year) {
    if (month == startMonth && year == startYear) return;
    startMonth = month;
    startYear = year;
    notifyListeners();
  }

  void clearStart() {
    if (!hasStart) return;
    startMonth = null;
    startYear = null;
    notifyListeners();
  }

  void setScheduleView(ScheduleView value) {
    if (value == scheduleView) return;
    scheduleView = value;
    notifyListeners();
  }

  @override
  void reset() {
    principal = null;
    rate = null;
    tenure = null;
    unit = TenureUnit.years;
    startMonth = null;
    startYear = null;
    _revision++;
    notifyListeners();
  }

  /// The schedule view is how the result is looked at, not an input.
  @override
  Map<String, Object?> get identity => toJson()..remove('scheduleView');

  @override
  Map<String, Object?> toJson() => {
    'principal': principal,
    'rate': rate,
    'tenure': tenure,
    'unit': unit.name,
    'startMonth': startMonth,
    'startYear': startYear,
    'scheduleView': scheduleView.name,
  };
}
