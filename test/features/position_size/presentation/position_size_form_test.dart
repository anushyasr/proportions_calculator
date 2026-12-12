import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/position_size/presentation/position_size_form.dart';

void main() {
  test('a fresh form is the default', () {
    expect(PositionSizeForm().isDefault, isTrue);
  });

  test('isDefault turns false on any change and true again on reset', () {
    final changes = <void Function(PositionSizeForm)>[
      (f) => f.setAccount(1),
      (f) => f.setRisk(1),
      (f) => f.setRiskIsPercent(false),
      (f) => f.setEntry(1),
      (f) => f.setStop(1),
      (f) => f.setTarget(1),
      (f) => f.setFractional(true),
    ];
    for (final change in changes) {
      final f = PositionSizeForm();
      change(f);
      expect(f.isDefault, isFalse);
      f.reset();
      expect(f.isDefault, isTrue);
    }
  });

  test('JSON round trip keeps everything', () {
    final f = PositionSizeForm(
      account: 10000,
      risk: 100,
      riskIsPercent: false,
      entry: 50,
      stop: 48,
      target: 56,
      fractional: true,
    );
    final copy = PositionSizeForm.fromJson(jsonDecode(jsonEncode(f.toJson())));
    expect(copy.toJson(), f.toJson());
  });

  test('corrupt or partial JSON falls back to defaults', () {
    for (final bad in <Object?>[
      null,
      3,
      'x',
      [],
      <String, Object?>{},
      {
        'account': 'a lot',
        'riskIsPercent': 1,
        'fractional': 'yes',
        'stop': double.nan,
      },
    ]) {
      expect(PositionSizeForm.fromJson(bad).isDefault, isTrue, reason: '$bad');
    }
    final partial = PositionSizeForm.fromJson({'entry': 50, 'stop': 'x'});
    expect(partial.entry, 50);
    expect(partial.stop, isNull);
  });
}
