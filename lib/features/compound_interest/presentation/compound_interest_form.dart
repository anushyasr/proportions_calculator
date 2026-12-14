import '../../../core/tools/tool_form.dart';
import '../../../core/widgets/tenure_field.dart';
import '../domain/compound_interest.dart';

/// Every input of the Compound interest tool.
class CompoundInterestForm extends ToolForm {
  CompoundInterestForm({
    this.amount,
    this.rate,
    this.period,
    this.unit = TenureUnit.years,
    this.compounding = Compounding.monthly,
  });

  factory CompoundInterestForm.fromJson(Object? json) {
    if (json is! Map) return CompoundInterestForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return CompoundInterestForm(
      amount: number('amount'),
      rate: number('rate'),
      period: number('period'),
      unit: TenureUnit.values.asNameMap()[json['unit']] ?? TenureUnit.years,
      compounding:
          Compounding.values.asNameMap()[json['compounding']] ??
          Compounding.monthly,
    );
  }

  double? amount;
  double? rate;
  double? period;
  TenureUnit unit;
  Compounding compounding;
  int _revision = 0;

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  int? get months => tenureInMonths(period, unit);

  @override
  bool get isDefault =>
      amount == null &&
      rate == null &&
      period == null &&
      unit == TenureUnit.years &&
      compounding == Compounding.monthly;

  void setAmount(double? v) {
    if (v == amount) return;
    amount = v;
    notifyListeners();
  }

  void setRate(double? v) {
    if (v == rate) return;
    rate = v;
    notifyListeners();
  }

  void setPeriod(double? v) {
    if (v == period) return;
    period = v;
    notifyListeners();
  }

  void setUnit(TenureUnit v) {
    if (v == unit) return;
    period = convertTenure(period, v);
    unit = v;
    _revision++;
    notifyListeners();
  }

  void setCompounding(Compounding v) {
    if (v == compounding) return;
    compounding = v;
    notifyListeners();
  }

  @override
  void reset() {
    amount = null;
    rate = null;
    period = null;
    unit = TenureUnit.years;
    compounding = Compounding.monthly;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'amount': amount,
    'rate': rate,
    'period': period,
    'unit': unit.name,
    'compounding': compounding.name,
  };
}

/// The one validity check of the tool, for the screen and the summary.
CompoundOutcome evaluateCompound(CompoundInterestForm form) =>
    calculateCompound(
      amount: form.amount,
      rate: form.rate,
      months: form.months,
      compounding: form.compounding,
    );
