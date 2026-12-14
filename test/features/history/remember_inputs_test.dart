import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/history_controller.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';

import '../../helpers/finders.dart';
import '../../helpers/pump_app.dart';

const size = Size(412, 1800);

const cases = <String, (List<(String, String)>, String)>{
  'price-change': ([('Start price', '100'), ('End price', '150')], '+50.00%'),
  'average-price': ([('Quantity', '10'), ('Price', '5')], '\$5.00'),
  'profit-loss': (
    [('Quantity', '10'), ('Buy price', '5'), ('Sell price', '6')],
    '+\$10.00',
  ),
  'position-size': (
    [
      ('Account size', '10000'),
      ('Risk per trade', '1'),
      ('Entry price', '50'),
      ('Stop-loss price', '48'),
    ],
    '50 units',
  ),
  'split': ([('Total amount', '1000')], '\$500.00'),
  'rule-of-three': ([('A', '2'), ('B', '4'), ('C', '5')], '10'),
  'loan-emi': (
    [('Loan amount', '1000000'), ('Interest rate', '8.5'), ('Tenure', '20')],
    '\$8,678.23',
  ),
  'cagr': (
    [('Start value', '10000'), ('End value', '25000'), ('Period', '5')],
    '+20.11%',
  ),
  'compound-interest': (
    [
      ('Amount invested', '10000'),
      ('Annual interest rate', '8'),
      ('Period', '10'),
    ],
    '\$22,196.40',
  ),
  'recurring-investment': (
    [
      ('Monthly amount', '5000'),
      ('Expected annual return', '12'),
      ('Period', '10'),
    ],
    '\$1,161,695.38',
  ),
  'percentage': ([('Percent (X)', '15'), ('Number (Y)', '200')], '30'),
};

Future<void> go(WidgetTester t, String location) async {
  GoRouter.of(t.element(find.byType(Scaffold).last)).go(location);
  await t.pumpAndSettle();
}

Future<void> type(WidgetTester t, String id) async {
  for (final (label, text) in cases[id]!.$1) {
    await t.enterText(fieldLabelled(label).first, text);
    await t.pump();
  }
}

void expectTyped(WidgetTester t, String id) {
  for (final (label, text) in cases[id]!.$1) {
    expect(textOf(t, label).replaceAll(',', ''), text, reason: label);
  }
  expect(find.text(cases[id]!.$2), findsWidgets);
}

Future<void> restart(WidgetTester t) async {
  await t.pump(DebouncedStore.delay);
  await t.pumpWidget(const SizedBox());
}

List<Object?> history(MemoryStore store) =>
    jsonDecode(store.values[HistoryController.storageKey] ?? '[]') as List;

void main() {
  for (final id in cases.keys) {
    testWidgets('$id keeps its inputs across navigation and restart', (
      t,
    ) async {
      final store = MemoryStore();
      await pumpShell(t, size: size, store: store, location: '/tool/$id');
      await type(t, id);
      await go(t, '/');
      await go(t, '/tool/$id');
      expectTyped(t, id);

      await restart(t);
      await pumpShell(t, size: size, store: store, location: '/tool/$id');
      expectTyped(t, id);

      await t.tap(find.text('Reset'));
      await t.pump(DebouncedStore.delay);
      expect(store.values.containsKey('form.$id.v1'), isFalse);
    });
  }

  testWidgets('with the setting off nothing is stored', (t) async {
    final store = MemoryStore();
    await pumpShell(
      t,
      size: size,
      store: store,
      location: '/tool/rule-of-three',
      prefs: {'settings.rememberInputs': false},
    );
    await type(t, 'rule-of-three');
    await t.pump(DebouncedStore.delay);
    expect(store.values.keys.where((k) => k.startsWith('form.')), isEmpty);
  });

  testWidgets('corrupt stored inputs open a fresh tool', (t) async {
    final store = MemoryStore()..values['form.split.v1'] = '{oops';
    await pumpShell(t, size: size, store: store, location: '/tool/split');
    expect(t.takeException(), isNull);
    expect(textOf(t, 'Total amount'), isEmpty);
  });

  testWidgets('a recent is recorded on leaving, only with a result', (t) async {
    final store = MemoryStore();
    await pumpShell(
      t,
      size: size,
      store: store,
      location: '/tool/rule-of-three',
    );
    await t.enterText(fieldLabelled('A'), '2');
    await go(t, '/');
    await t.pump(DebouncedStore.delay);
    expect(history(store), isEmpty);

    await go(t, '/tool/rule-of-three');
    await type(t, 'rule-of-three');
    await t.pump(DebouncedStore.delay);
    expect(history(store), isEmpty, reason: 'typing records nothing');
    await go(t, '/');
    await go(t, '/tool/rule-of-three');
    await go(t, '/');
    await t.pump(DebouncedStore.delay);
    expect(history(store), hasLength(1));
  });

  testWidgets('copy and share record a recent; share sends the text', (
    t,
  ) async {
    final store = MemoryStore();
    final shared = <String>[];
    await pumpShell(
      t,
      size: size,
      store: store,
      location: '/tool/rule-of-three',
      share: (text) async => shared.add(text),
    );
    await type(t, 'rule-of-three');
    await t.tap(find.byTooltip('Share'));
    await t.pump(DebouncedStore.delay);
    expect(shared.single, startsWith('Rule of three\nA: 2'));
    expect(history(store), hasLength(1));

    await t.enterText(fieldLabelled('C'), '6');
    await t.pump();
    await t.tap(find.byTooltip('Copy D ='));
    await t.pump(DebouncedStore.delay);
    expect(history(store), hasLength(2));
  });

  testWidgets('going to the background records and writes at once', (t) async {
    final store = MemoryStore();
    await pumpShell(
      t,
      size: size,
      store: store,
      location: '/tool/rule-of-three',
    );
    await type(t, 'rule-of-three');
    void send(List<AppLifecycleState> states) =>
        states.forEach(t.binding.handleAppLifecycleStateChanged);
    send([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await t.pump();
    expect(history(store), hasLength(1));
    expect(store.values.containsKey('form.rule-of-three.v1'), isTrue);
    send([
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
  });

  testWidgets('nothing is recorded with Keep history off', (t) async {
    final store = MemoryStore();
    await pumpShell(
      t,
      size: size,
      store: store,
      location: '/tool/rule-of-three',
      prefs: {'settings.keepHistory': false},
    );
    await type(t, 'rule-of-three');
    await go(t, '/');
    await t.pump(DebouncedStore.delay);
    expect(history(store), isEmpty);
  });

  testWidgets('expanded width: picking another tool records the old one', (
    t,
  ) async {
    final store = MemoryStore();
    await pumpShell(
      t,
      size: const Size(1280, 900),
      store: store,
      location: '/tool/rule-of-three',
    );
    await type(t, 'rule-of-three');
    await go(t, '/tool/split');
    await t.pump(DebouncedStore.delay);
    expect(history(store), hasLength(1));
  });

  testWidgets('save with a name, then remove from saved', (t) async {
    final store = MemoryStore();
    await pumpShell(
      t,
      size: size,
      store: store,
      location: '/tool/rule-of-three',
    );
    await type(t, 'rule-of-three');
    await t.tap(find.byTooltip('Save calculation'));
    await t.pumpAndSettle();
    expect(find.text('Rule of three · D = 10'), findsOneWidget);
    await t.enterText(fieldLabelled('Name (optional)'), 'My ratio');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    await t.pump(DebouncedStore.delay);
    expect((history(store).single as Map)['name'], 'My ratio');

    await t.tap(find.byTooltip('Remove from saved'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ListTile, 'Remove from saved'));
    await t.pumpAndSettle();
    expect(find.byTooltip('Save calculation'), findsOneWidget);
  });
}
