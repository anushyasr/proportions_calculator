import '../../../core/tools/tool_form.dart';

/// Which question the Price change tool answers.
enum PriceChangeMode { compare, percent }

/// Every input of the Price change tool, separate from the widget.
///
/// Both modes keep their own value, so switching modes and back restores
/// what was typed. [revision] goes up whenever a value is set from code
/// (reset, chip) so the fields know to show it.
class PriceChangeForm extends ToolForm {
  PriceChangeForm({
    this.mode = PriceChangeMode.compare,
    this.start,
    this.end,
    this.percent,
  });

  /// Reads a saved form. Anything missing or of the wrong type falls back to
  /// the default for that input; non-maps give a default form.
  factory PriceChangeForm.fromJson(Object? json) {
    if (json is! Map) return PriceChangeForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return PriceChangeForm(
      mode:
          PriceChangeMode.values.asNameMap()[json['mode']] ??
          PriceChangeMode.compare,
      start: number('start'),
      end: number('end'),
      percent: number('percent'),
    );
  }

  PriceChangeMode mode;
  double? start;
  double? end;
  double? percent;
  int _revision = 0;

  /// Changes when a value was set from code, not typed.
  int get revision => _revision;

  /// True when nothing differs from a fresh form.
  @override
  bool get isDefault =>
      mode == PriceChangeMode.compare &&
      start == null &&
      end == null &&
      percent == null;

  void setMode(PriceChangeMode value) {
    if (value == mode) return;
    mode = value;
    notifyListeners();
  }

  void setStart(double? value) {
    if (value == start) return;
    start = value;
    notifyListeners();
  }

  void setEnd(double? value) {
    if (value == end) return;
    end = value;
    notifyListeners();
  }

  void setPercent(double? value) {
    if (value == percent) return;
    percent = value;
    notifyListeners();
  }

  /// Sets the % from code (a quick chip), so the field shows it.
  void applyPercent(double value) {
    percent = value;
    _revision++;
    notifyListeners();
  }

  @override
  void reset() {
    mode = PriceChangeMode.compare;
    start = null;
    end = null;
    percent = null;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'start': start,
    'end': end,
    'percent': percent,
  };
}
