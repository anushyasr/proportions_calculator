import '../../../core/tools/tool_form.dart';
import '../../../core/widgets/tenure_field.dart';
import '../domain/recurring_investment.dart';

/// Every input of the Recurring investment tool.
class RecurringInvestmentForm extends ToolForm {
  RecurringInvestmentForm({
    this.monthly,
    this.annualReturn,
    this.period,
    this.unit = TenureUnit.years,
    this.stepUp,
    this.lumpSum,
    this.timing = PaymentTiming.start,
  });

  factory RecurringInvestmentForm.fromJson(Object? json) {
    if (json is! Map) return RecurringInvestmentForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return RecurringInvestmentForm(
      monthly: number('monthly'),
      annualReturn: number('annualReturn'),
      period: number('period'),
      unit: TenureUnit.values.asNameMap()[json['unit']] ?? TenureUnit.years,
      stepUp: number('stepUp'),
      lumpSum: number('lumpSum'),
      timing:
          PaymentTiming.values.asNameMap()[json['timing']] ??
          PaymentTiming.start,
    );
  }

  double? monthly;
  double? annualReturn;
  double? period;
  TenureUnit unit;
  double? stepUp;
  double? lumpSum;
  PaymentTiming timing;
  int _revision = 0;

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  int? get months => tenureInMonths(period, unit);

  /// True when "More options" holds something.
  bool get hasMoreOptions =>
      stepUp != null || lumpSum != null || timing != PaymentTiming.start;

  @override
  bool get isDefault =>
      monthly == null &&
      annualReturn == null &&
      period == null &&
      unit == TenureUnit.years &&
      !hasMoreOptions;

  void setMonthly(double? v) {
    if (v == monthly) return;
    monthly = v;
    notifyListeners();
  }

  void setAnnualReturn(double? v) {
    if (v == annualReturn) return;
    annualReturn = v;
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

  void setStepUp(double? v) {
    if (v == stepUp) return;
    stepUp = v;
    notifyListeners();
  }

  void setLumpSum(double? v) {
    if (v == lumpSum) return;
    lumpSum = v;
    notifyListeners();
  }

  void setTiming(PaymentTiming v) {
    if (v == timing) return;
    timing = v;
    notifyListeners();
  }

  @override
  void reset() {
    monthly = null;
    annualReturn = null;
    period = null;
    unit = TenureUnit.years;
    stepUp = null;
    lumpSum = null;
    timing = PaymentTiming.start;
    _revision++;
    notifyListeners();
  }

  /// An empty option and a 0 are the same calculation.
  @override
  Map<String, Object?> get identity => toJson()
    ..['stepUp'] = stepUp ?? 0.0
    ..['lumpSum'] = lumpSum ?? 0.0;

  @override
  Map<String, Object?> toJson() => {
    'monthly': monthly,
    'annualReturn': annualReturn,
    'period': period,
    'unit': unit.name,
    'stepUp': stepUp,
    'lumpSum': lumpSum,
    'timing': timing.name,
  };
}

/// The one validity check of the tool, for the screen and the summary.
RecurringOutcome evaluateRecurring(RecurringInvestmentForm form) =>
    calculateRecurring(
      monthly: form.monthly,
      annualReturn: form.annualReturn,
      months: form.months,
      stepUp: form.stepUp ?? 0,
      lumpSum: form.lumpSum ?? 0,
      timing: form.timing,
    );
