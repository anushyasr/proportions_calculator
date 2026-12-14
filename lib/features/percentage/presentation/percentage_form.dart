import '../../../core/tools/tool_form.dart';
import '../domain/percentage.dart';

/// Every input of the Percentage tool. [x] and [y] are shared by the modes.
class PercentageForm extends ToolForm {
  PercentageForm({
    this.mode = PercentageMode.of,
    this.x,
    this.y,
    this.subtract = false,
  });

  factory PercentageForm.fromJson(Object? json) {
    if (json is! Map) return PercentageForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return PercentageForm(
      mode:
          PercentageMode.values.asNameMap()[json['mode']] ?? PercentageMode.of,
      x: number('x'),
      y: number('y'),
      subtract: json['subtract'] == true,
    );
  }

  PercentageMode mode;
  double? x;
  double? y;
  bool subtract;
  int _revision = 0;

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  @override
  bool get isDefault =>
      mode == PercentageMode.of && x == null && y == null && !subtract;

  void setMode(PercentageMode v) {
    if (v == mode) return;
    mode = v;
    notifyListeners();
  }

  void setX(double? v) {
    if (v == x) return;
    x = v;
    notifyListeners();
  }

  void setY(double? v) {
    if (v == y) return;
    y = v;
    notifyListeners();
  }

  void setSubtract(bool v) {
    if (v == subtract) return;
    subtract = v;
    notifyListeners();
  }

  @override
  void reset() {
    mode = PercentageMode.of;
    x = null;
    y = null;
    subtract = false;
    _revision++;
    notifyListeners();
  }

  /// The +/− choice only counts in the mode that uses it.
  @override
  Map<String, Object?> get identity =>
      toJson()..['subtract'] = mode == PercentageMode.change && subtract;

  @override
  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'x': x,
    'y': y,
    'subtract': subtract,
  };
}

/// The one validity check of the tool, for the screen and the summary.
PercentageOutcome evaluatePercentage(PercentageForm form) =>
    calculatePercentage(
      mode: form.mode,
      x: form.x,
      y: form.y,
      subtract: form.subtract,
    );
