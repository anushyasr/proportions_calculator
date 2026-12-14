import '../../../core/tools/tool_form.dart';
import '../../../core/widgets/tenure_field.dart';
import '../domain/cagr.dart';

/// Every input of the CAGR tool.
class CagrForm extends ToolForm {
  CagrForm({this.start, this.end, this.period, this.unit = TenureUnit.years});

  factory CagrForm.fromJson(Object? json) {
    if (json is! Map) return CagrForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return CagrForm(
      start: number('start'),
      end: number('end'),
      period: number('period'),
      unit: TenureUnit.values.asNameMap()[json['unit']] ?? TenureUnit.years,
    );
  }

  double? start;
  double? end;
  double? period;
  TenureUnit unit;
  int _revision = 0;

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  int? get months => tenureInMonths(period, unit);

  @override
  bool get isDefault =>
      start == null &&
      end == null &&
      period == null &&
      unit == TenureUnit.years;

  void setStart(double? v) {
    if (v == start) return;
    start = v;
    notifyListeners();
  }

  void setEnd(double? v) {
    if (v == end) return;
    end = v;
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

  @override
  void reset() {
    start = null;
    end = null;
    period = null;
    unit = TenureUnit.years;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'start': start,
    'end': end,
    'period': period,
    'unit': unit.name,
  };
}

/// The one validity check of the tool, for the screen and the summary.
CagrOutcome evaluateCagr(CagrForm form) =>
    calculateCagr(start: form.start, end: form.end, months: form.months);
