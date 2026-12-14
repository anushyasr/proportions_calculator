import '../../../core/tools/tool_form.dart';

/// Every input of the Position size tool, separate from the widget.
class PositionSizeForm extends ToolForm {
  PositionSizeForm({
    this.account,
    this.risk,
    this.riskIsPercent = true,
    this.entry,
    this.stop,
    this.target,
    this.fractional = false,
  });

  /// Reads a saved form; anything missing or of the wrong type falls back to
  /// the default for that input.
  factory PositionSizeForm.fromJson(Object? json) {
    if (json is! Map) return PositionSizeForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    return PositionSizeForm(
      account: number('account'),
      risk: number('risk'),
      riskIsPercent: json['riskIsPercent'] is bool
          ? json['riskIsPercent'] as bool
          : true,
      entry: number('entry'),
      stop: number('stop'),
      target: number('target'),
      fractional: json['fractional'] is bool
          ? json['fractional'] as bool
          : false,
    );
  }

  double? account;
  double? risk;
  bool riskIsPercent;
  double? entry;
  double? stop;
  double? target;
  bool fractional;
  int _revision = 0;

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  /// True when "More options" holds something.
  bool get hasMoreOptions => fractional;

  @override
  bool get isDefault =>
      account == null &&
      risk == null &&
      riskIsPercent &&
      entry == null &&
      stop == null &&
      target == null &&
      !fractional;

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  void setAccount(double? v) {
    if (v != account) _set(() => account = v);
  }

  void setRisk(double? v) {
    if (v != risk) _set(() => risk = v);
  }

  void setRiskIsPercent(bool v) {
    if (v != riskIsPercent) _set(() => riskIsPercent = v);
  }

  void setEntry(double? v) {
    if (v != entry) _set(() => entry = v);
  }

  void setStop(double? v) {
    if (v != stop) _set(() => stop = v);
  }

  void setTarget(double? v) {
    if (v != target) _set(() => target = v);
  }

  void setFractional(bool v) {
    if (v != fractional) _set(() => fractional = v);
  }

  @override
  void reset() {
    account = null;
    risk = null;
    riskIsPercent = true;
    entry = null;
    stop = null;
    target = null;
    fractional = false;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'account': account,
    'risk': risk,
    'riskIsPercent': riskIsPercent,
    'entry': entry,
    'stop': stop,
    'target': target,
    'fractional': fractional,
  };
}
