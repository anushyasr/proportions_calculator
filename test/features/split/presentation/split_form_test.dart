import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/split/presentation/split_form.dart';

void main() {
  test('default form: percent mode, 50/30/20', () {
    final f = SplitForm();
    expect(f.mode, SplitMode.percent);
    expect(f.values, [50, 30, 20]);
    expect(f.isDefault, isTrue);
  });

  test('toJson / fromJson round-trip keeps names and values', () {
    final f = SplitForm()
      ..setTotal(1234.5)
      ..setName(1, 'Rent')
      ..setValue(2, null)
      ..addShare();
    final back = SplitForm.fromJson(f.toJson());
    expect(back.total, 1234.5);
    expect(back.shares.length, 4);
    expect(back.shares[1].name, 'Rent');
    expect(back.shares[0].name, isNull);
    expect(back.shares[2].value, isNull);
    expect(back.values, f.values);
    expect(back.isDefault, isFalse);
  });

  test('ratio mode round-trips', () {
    final f = SplitForm()..setMode(SplitMode.ratio);
    expect(SplitForm.fromJson(f.toJson()).mode, SplitMode.ratio);
  });

  test('corrupt or partial JSON falls back to defaults', () {
    for (final bad in <Object?>[null, 'x', 7, [], <String, Object?>{}]) {
      expect(SplitForm.fromJson(bad).isDefault, isTrue, reason: '$bad');
    }
    final f = SplitForm.fromJson({
      'mode': 'weird',
      'total': 'lots',
      'shares': [1, 2, 3],
    });
    expect(f.isDefault, isTrue);
    expect(SplitForm.fromJson({'shares': []}).shares.length, 3);
    expect(
      SplitForm.fromJson({
        'shares': [
          {'name': 'A', 'value': 1},
        ],
      }).shares.length,
      3,
    );
  });

  test('long names are cut to 24 characters', () {
    final f = SplitForm.fromJson({
      'shares': [
        {'name': 'x' * 40, 'value': 1},
        {'value': 2},
      ],
    });
    expect(f.shares[0].name!.length, SplitForm.maxNameLength);
  });

  test('percent → ratio keeps values; ratio → percent adds to 100.00', () {
    final f = SplitForm()..setMode(SplitMode.ratio);
    expect(f.values, [50, 30, 20]);
    f.splitEqually();
    expect(f.values, [1, 1, 1]);
    f.setMode(SplitMode.percent);
    expect(f.values, [33.34, 33.33, 33.33]);
  });

  test('add / remove respect the limits', () {
    final f = SplitForm();
    f.addShare();
    expect(f.shares.last.value, 0);
    while (f.canAdd) {
      f.addShare();
    }
    expect(f.shares.length, SplitForm.maxShares);
    while (f.canRemove) {
      f.removeShare(0);
    }
    expect(f.shares.length, SplitForm.minShares);
    f.setMode(SplitMode.ratio);
    f.addShare();
    expect(f.shares.last.value, 1);
  });

  test('addRemainderToLast completes 100%', () {
    final f = SplitForm()..setValue(0, 40);
    f.addRemainderToLast();
    expect(f.percentSum, closeTo(100, 1e-9));
    expect(f.values.last, 30);
  });
}
