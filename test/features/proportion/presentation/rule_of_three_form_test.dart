import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/proportion/domain/proportion.dart';
import 'package:proportions_calculator/features/proportion/presentation/rule_of_three_form.dart';

void main() {
  test('round-trips through JSON', () {
    final form = RuleOfThreeForm(a: 2, b: 4, c: 5);
    final copy = RuleOfThreeForm.fromJson(form.toJson());
    expect(copy.toJson(), form.toJson());
    expect(copy.a, 2);
    expect(copy.d, isNull);
  });

  test('falls back to empty on corrupt or partial JSON', () {
    for (final json in <Object?>[null, 42, 'x', [], {}]) {
      expect(RuleOfThreeForm.fromJson(json).isDefault, isTrue);
    }
    final partial = RuleOfThreeForm.fromJson({
      'a': 'two',
      'b': -3,
      'c': double.nan,
      'd': 7,
    });
    expect(partial.a, isNull);
    expect(partial.b, isNull);
    expect(partial.c, isNull);
    expect(partial.d, 7);
  });

  test('reset clears everything, bumps revision, and notifies', () {
    final form = RuleOfThreeForm(a: 1, b: 2)..setTerm(ProportionTerm.c, 3);
    var calls = 0;
    form.addListener(() => calls++);
    expect(form.isDefault, isFalse);
    form.reset();
    expect(form.isDefault, isTrue);
    expect(form.revision, 1);
    expect(calls, 1);
  });

  test('setting the same value does not notify', () {
    final form = RuleOfThreeForm(a: 1);
    var calls = 0;
    form.addListener(() => calls++);
    form.setTerm(ProportionTerm.a, 1);
    expect(calls, 0);
  });
}
