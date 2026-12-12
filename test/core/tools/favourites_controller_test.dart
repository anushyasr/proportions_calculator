import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/tools/favourites_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<FavouritesController> load([List<String>? saved]) async {
    SharedPreferences.setMockInitialValues({
      FavouritesController.storageKey: ?saved,
    });
    return FavouritesController.load();
  }

  test('starts empty', () async {
    expect((await load()).ids, isEmpty);
  });

  test('toggle adds at the end, then removes; notifies', () async {
    final f = await load();
    var notified = 0;
    f.addListener(() => notified++);
    await f.toggle('split');
    await f.toggle('loan-emi');
    await f.toggle('price-change');
    expect(f.ids, ['split', 'loan-emi', 'price-change']);
    expect(f.isFavourite('split'), isTrue);
    await f.toggle('loan-emi');
    expect(f.ids, ['split', 'price-change']);
    expect(f.isFavourite('loan-emi'), isFalse);
    expect(notified, 4);
  });

  test('persists and restores in order', () async {
    final f = await load();
    await f.toggle('rule-of-three');
    await f.toggle('split');
    final again = await FavouritesController.load();
    expect(again.ids, ['rule-of-three', 'split']);
  });

  test('unknown ids and duplicates are dropped on load', () async {
    final f = await load(['split', 'gone-tool', 'split', 'loan-emi']);
    expect(f.ids, ['split', 'loan-emi']);
  });

  test('toggling an unknown id does nothing', () async {
    final f = await load();
    await f.toggle('gone-tool');
    expect(f.ids, isEmpty);
  });
}
