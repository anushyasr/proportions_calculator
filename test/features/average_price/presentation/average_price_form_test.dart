import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/average_price/presentation/average_price_form.dart';

void main() {
  test('a fresh form is the default: 2 empty rows, buys mode', () {
    final f = AveragePriceForm();
    expect(f.isDefault, isTrue);
    expect(f.buys, hasLength(2));
    expect(f.mode, AveragePriceMode.buys);
  });

  test('rows can be added up to 20 and removed down to 1', () {
    final f = AveragePriceForm();
    for (var i = 0; i < 30; i++) {
      f.addBuy();
    }
    expect(f.buys, hasLength(20));
    expect(f.canAdd, isFalse);
    for (var i = 0; i < 30; i++) {
      f.removeBuy(0);
    }
    expect(f.buys, hasLength(1));
    expect(f.canRemove, isFalse);
    expect(f.isDefault, isFalse);
  });

  test('isDefault turns false on any change and true again on reset', () {
    final f = AveragePriceForm();
    f.setQuantity(0, 5);
    expect(f.isDefault, isFalse);
    f.reset();
    expect(f.isDefault, isTrue);
    f.setMode(AveragePriceMode.target);
    expect(f.isDefault, isFalse);
    f.reset();
    f.setFees(3);
    expect(f.isDefault, isFalse);
  });

  test('JSON round trip keeps everything', () {
    final f = AveragePriceForm(
      mode: AveragePriceMode.target,
      buys: [
        BuyEntry(id: 0, quantity: 100, price: 50),
        BuyEntry(id: 1, quantity: 50),
        BuyEntry(id: 2),
      ],
      fees: 12.5,
      heldQuantity: 100,
      heldAverage: 50,
      newPrice: 40,
      target: 45,
    );
    final copy = AveragePriceForm.fromJson(jsonDecode(jsonEncode(f.toJson())));
    expect(copy.toJson(), f.toJson());
    expect(copy.buys, hasLength(3));
    expect(copy.buys[1].price, isNull);
  });

  test('corrupt or partial JSON falls back to defaults', () {
    for (final bad in <Object?>[
      null,
      42,
      'x',
      [],
      <String, Object?>{},
      {'mode': 'nope', 'buys': 'x', 'fees': 'x', 'target': double.nan},
      {'buys': []},
      {'buys': List.filled(21, {})},
      {
        'buys': [1, 2],
      },
    ]) {
      final f = AveragePriceForm.fromJson(bad);
      expect(f.isDefault, isTrue, reason: '$bad');
    }
  });

  test('partial JSON keeps the good parts', () {
    final f = AveragePriceForm.fromJson({
      'mode': 'target',
      'heldQuantity': 10,
      'newPrice': 'oops',
      'buys': [
        {'quantity': 1, 'price': 'bad'},
      ],
    });
    expect(f.mode, AveragePriceMode.target);
    expect(f.heldQuantity, 10);
    expect(f.newPrice, isNull);
    expect(f.buys.single.quantity, 1);
    expect(f.buys.single.price, isNull);
  });
}
