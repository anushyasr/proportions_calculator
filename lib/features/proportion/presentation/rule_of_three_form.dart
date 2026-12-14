import '../../../core/tools/tool_form.dart';

import '../domain/proportion.dart';

/// Every input of the Rule of three tool, separate from the widget.
///
/// [revision] goes up whenever values are set from code (reset), so the
/// fields know to show them.
class RuleOfThreeForm extends ToolForm {
  RuleOfThreeForm({this.a, this.b, this.c, this.d});

  /// Reads a saved form. Anything missing or of the wrong type falls back to
  /// empty; non-maps give a default form.
  factory RuleOfThreeForm.fromJson(Object? json) {
    if (json is! Map) return RuleOfThreeForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite && v >= 0 ? v.toDouble() : null;
    }

    return RuleOfThreeForm(
      a: number('a'),
      b: number('b'),
      c: number('c'),
      d: number('d'),
    );
  }

  double? a;
  double? b;
  double? c;
  double? d;
  int _revision = 0;

  /// Changes when values were set from code, not typed.
  int get revision => _revision;

  /// True when nothing differs from a fresh form.
  @override
  bool get isDefault => a == null && b == null && c == null && d == null;

  double? valueOf(ProportionTerm term) => switch (term) {
    ProportionTerm.a => a,
    ProportionTerm.b => b,
    ProportionTerm.c => c,
    ProportionTerm.d => d,
  };

  void setTerm(ProportionTerm term, double? value) {
    if (value == valueOf(term)) return;
    switch (term) {
      case ProportionTerm.a:
        a = value;
      case ProportionTerm.b:
        b = value;
      case ProportionTerm.c:
        c = value;
      case ProportionTerm.d:
        d = value;
    }
    notifyListeners();
  }

  @override
  void reset() {
    a = b = c = d = null;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {'a': a, 'b': b, 'c': c, 'd': d};
}
