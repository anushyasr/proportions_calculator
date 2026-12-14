import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/data/history_controller.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';

Map<String, Object?> rule(int a) => {
  'a': a.toDouble(),
  'b': 4.0,
  'c': 5.0,
  'd': null,
};

void main() {
  late MemoryStore store;
  var clock = DateTime.utc(2026, 1, 1);
  HistoryController make() => HistoryController(
    store,
    now: () => clock = clock.add(const Duration(minutes: 1)),
  );

  setUp(() => store = MemoryStore());

  test('round-trips recents and saved names, newest first', () {
    final a = make()
      ..record('rule-of-three', rule(1))
      ..save('rule-of-three', rule(2), name: '  mine  ');
    final b = make();
    expect(b.recent.single.form['a'], 1);
    expect(b.saved.single.name, 'mine');
    expect(b.saved.single.createdAt, a.saved.single.createdAt);
    final json =
        jsonDecode(store.values[HistoryController.storageKey]!) as List;
    expect((json.first as Map)['schema'], 1);
  });

  test('corrupt JSON gives an empty history', () {
    for (final raw in ['{nope', '{"a":1}', '42']) {
      store.values[HistoryController.storageKey] = raw;
      expect(make().recent, isEmpty);
    }
  });

  test('unknown tools and bad entries are skipped, the rest stay', () {
    Map<String, Object?> entry(String id, {String? tool, Object? form}) => {
      'schema': 1,
      'id': id,
      'toolId': tool ?? 'rule-of-three',
      'createdAt': '2026-01-01T00:00:00Z',
      'form': form ?? rule(1),
    };
    store.values[HistoryController.storageKey] = jsonEncode([
      entry('ok'),
      entry('tool', tool: 'gone'),
      entry('form', form: 'text'),
      {...entry('date'), 'createdAt': 'yesterday'},
      {...entry('new'), 'schema': 99},
      7,
    ]);
    expect(make().recent.map((e) => e.id), ['ok']);
  });

  test('no duplicate of the latest; an older one moves up', () {
    final h = make()
      ..record('rule-of-three', rule(1))
      ..record('rule-of-three', rule(1));
    expect(h.recent, hasLength(1));
    h
      ..record('rule-of-three', rule(2))
      ..record('rule-of-three', rule(1));
    expect(h.recent.map((e) => e.form['a']), [1, 2]);
  });

  test('50 recents; saved entries are never dropped', () {
    final h = make()..save('rule-of-three', rule(1000));
    for (var i = 0; i < 60; i++) {
      h.record('rule-of-three', rule(i));
    }
    expect(h.recent, hasLength(HistoryController.maxRecent));
    expect(h.recent.last.form['a'], 10);
    expect(h.saved, hasLength(1));
  });

  test('at most 200 saved', () {
    final h = make();
    for (var i = 0; i < 200; i++) {
      expect(h.save('rule-of-three', rule(i)), isTrue);
    }
    expect(h.save('rule-of-three', rule(500)), isFalse);
    h.record('rule-of-three', rule(501));
    expect(h.saveEntry(h.recent.single.id), isFalse);
    expect(h.saved, hasLength(200));
  });

  testWidgets('writes are debounced and can be flushed', (t) async {
    final debounced = DebouncedStore(store);
    await debounced.write('k', '1');
    await debounced.write('k', '2');
    expect(store.values, isEmpty);
    expect(debounced.read('k'), '2');
    await t.pump(const Duration(milliseconds: 399));
    expect(store.values, isEmpty);
    await t.pump(const Duration(milliseconds: 1));
    expect(store.values['k'], '2');
    await debounced.write('k', '3');
    await debounced.flush();
    expect(store.values['k'], '3');
  });
}
