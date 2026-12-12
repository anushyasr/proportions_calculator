import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/profit_loss/domain/profit_loss.dart';
import 'package:proportions_calculator/features/profit_loss/presentation/profit_loss_form.dart';

void main() {
  test('a fresh form is the default', () {
    expect(ProfitLossForm().isDefault, isTrue);
  });

  test('isDefault turns false on any change and true again on reset', () {
    final changes = <void Function(ProfitLossForm)>[
      (f) => f.setDirection(TradeDirection.short),
      (f) => f.setQuantity(1),
      (f) => f.setEntryPrice(1),
      (f) => f.setExitPrice(1),
      (f) => f.setEntryFee(1),
      (f) => f.setExitFee(1),
      (f) => f.setEntryFeeIsPercent(false),
      (f) => f.setExitFeeIsPercent(false),
      (f) => f.setTax(1),
    ];
    for (final change in changes) {
      final f = ProfitLossForm();
      change(f);
      expect(f.isDefault, isFalse);
      f.reset();
      expect(f.isDefault, isTrue);
    }
  });

  test('fee specs follow the unit toggle', () {
    final f = ProfitLossForm(
      entryFee: 0.1,
      exitFee: 2,
      exitFeeIsPercent: false,
    );
    expect(f.entryFeeSpec.isPercent, isTrue);
    expect(f.entryFeeSpec.rate, closeTo(0.001, 1e-12));
    expect(f.exitFeeSpec.isPercent, isFalse);
    expect(f.exitFeeSpec.fixed, 2);
  });

  test('JSON round trip keeps everything', () {
    final f = ProfitLossForm(
      direction: TradeDirection.short,
      quantity: 100,
      entryPrice: 55,
      exitPrice: 50,
      entryFee: 0.1,
      exitFee: 4.5,
      exitFeeIsPercent: false,
      tax: 20,
    );
    final copy = ProfitLossForm.fromJson(jsonDecode(jsonEncode(f.toJson())));
    expect(copy.toJson(), f.toJson());
    expect(copy.exitFeeIsPercent, isFalse);
    expect(copy.direction, TradeDirection.short);
  });

  test('corrupt or partial JSON falls back to defaults', () {
    for (final bad in <Object?>[
      null,
      7,
      'x',
      [],
      <String, Object?>{},
      {
        'direction': 'sideways',
        'quantity': 'many',
        'entryPrice': double.infinity,
        'entryFeeIsPercent': 'yes',
        'tax': [],
      },
    ]) {
      expect(ProfitLossForm.fromJson(bad).isDefault, isTrue, reason: '$bad');
    }
    final partial = ProfitLossForm.fromJson({'quantity': 5, 'tax': 'x'});
    expect(partial.quantity, 5);
    expect(partial.tax, isNull);
  });
}
