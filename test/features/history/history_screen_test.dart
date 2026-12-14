import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/history_controller.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';
import 'package:proportions_calculator/features/history/history_row.dart';
import 'package:proportions_calculator/features/shell/tool_item.dart';

import '../../helpers/finders.dart';
import '../../helpers/pump_app.dart';
import 'remember_inputs_test.dart' show go;

final now = DateTime(2026, 6, 10, 12);

Map<String, Object?> entry(
  String id,
  int a,
  DateTime at, {
  bool saved = false,
  String? name,
}) => {
  'schema': 1,
  'id': id,
  'toolId': 'rule-of-three',
  'createdAt': at.toUtc().toIso8601String(),
  'form': {'a': a, 'b': 4, 'c': 5, 'd': null},
  'saved': saved,
  'name': ?name,
};

MemoryStore seeded() =>
    MemoryStore()
      ..values[HistoryController.storageKey] = jsonEncode([
        entry('today', 2, now.subtract(const Duration(hours: 1))),
        entry('yesterday', 4, now.subtract(const Duration(days: 1))),
        entry('old', 5, DateTime(2026, 3, 1)),
        entry('kept', 10, DateTime(2026, 2, 1), saved: true, name: 'Flour'),
      ]);

Future<void> open(
  WidgetTester t, {
  MemoryStore? store,
  String location = '/history',
  Size size = const Size(412, 1400),
  double textScale = 1,
}) => pumpShell(
  t,
  size: size,
  store: store ?? seeded(),
  location: location,
  now: () => now,
  textScale: textScale,
);

void main() {
  testWidgets('recent is grouped by day; saved has its own tab', (t) async {
    await open(t);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.textContaining('Mar 1'), findsOneWidget);
    expect(find.byType(HistoryRow), findsNWidgets(3));
    await t.tap(find.text('Saved'));
    await t.pumpAndSettle();
    expect(find.text('Flour'), findsOneWidget);
    expect(find.byType(HistoryRow), findsOneWidget);
  });

  testWidgets('search matches headline and name', (t) async {
    await open(t);
    await t.enterText(find.byType(TextField), 'd = 5');
    await t.pump();
    expect(find.byType(HistoryRow), findsOneWidget);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pump();
    expect(find.text('Nothing matches "zzz"'), findsOneWidget);
  });

  testWidgets('tap opens the tool; Undo restores the other inputs', (t) async {
    await open(t, location: '/tool/rule-of-three');
    await t.enterText(fieldLabelled('A'), '7');
    await go(t, '/history');
    await t.tap(find.text('D = 10'));
    await t.pumpAndSettle();
    expect(textOf(t, 'A'), '2');
    expect(find.text('Inputs replaced'), findsOneWidget);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(textOf(t, 'A'), '7');
  });

  testWidgets('no snackbar when nothing is replaced', (t) async {
    await open(t);
    await t.tap(find.text('D = 10'));
    await t.pumpAndSettle();
    expect(textOf(t, 'A'), '2');
    expect(find.text('Inputs replaced'), findsNothing);
  });

  testWidgets('swipe deletes; Undo brings it back', (t) async {
    await open(t);
    await t.drag(find.text('D = 10'), const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(find.byType(HistoryRow), findsNWidgets(2));
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(find.byType(HistoryRow), findsNWidgets(3));
  });

  testWidgets('rename a saved entry', (t) async {
    await open(t);
    await t.tap(find.text('Saved'));
    await t.pumpAndSettle();
    await t.longPress(find.text('Flour'));
    await t.pumpAndSettle();
    await t.tap(find.text('Rename'));
    await t.pumpAndSettle();
    await t.enterText(fieldLabelled('Name (optional)'), 'Sugar');
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await t.pumpAndSettle();
    expect(find.text('Sugar'), findsOneWidget);
  });

  testWidgets('Clear recent asks first and keeps saved', (t) async {
    await open(t);
    await t.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('More actions'),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Clear recent'));
    await t.pumpAndSettle();
    expect(find.text('Saved items are kept.'), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Clear recent'));
    await t.pumpAndSettle();
    expect(find.text('No recent calculations yet'), findsOneWidget);
    await t.tap(find.text('Saved'));
    await t.pumpAndSettle();
    expect(find.text('Flour'), findsOneWidget);
  });

  testWidgets('summaries follow the currency without re-saving', (t) async {
    final store = MemoryStore();
    await pumpShell(t, store: store, location: '/tool/price-change');
    await t.enterText(fieldLabelled('Start price'), '100');
    await t.enterText(fieldLabelled('End price'), '150');
    await go(t, '/history');
    expect(find.text('\$100 → \$150'), findsOneWidget);
    await t.pump(DebouncedStore.delay);
    final raw = store.values[HistoryController.storageKey]!;
    expect(raw, isNot(contains('\$')));
    await t.pumpWidget(const SizedBox());
    await pumpShell(
      t,
      store: store,
      location: '/history',
      prefs: {'settings.currency': 'EUR'},
    );
    expect(find.textContaining('€'), findsOneWidget);
  });

  testWidgets('home shows 3 recents and See all', (t) async {
    await open(t, location: '/');
    expect(find.byType(HistoryRow), findsNWidgets(3));
    await t.tap(find.text('See all'));
    await t.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('home hides recents with history off', (t) async {
    await pumpShell(
      t,
      size: const Size(412, 1400),
      store: seeded(),
      prefs: {'settings.keepHistory': false},
    );
    expect(find.byType(HistoryRow), findsNothing);
  });

  testWidgets('expanded: history is in the detail pane', (t) async {
    await open(t, location: '/tool/split', size: const Size(1280, 800));
    await t.tap(find.byTooltip('History'));
    await t.pumpAndSettle();
    expect(find.byType(ToolRow), findsWidgets);
    expect(t.getTopLeft(find.byType(HistoryRow).first).dx, greaterThan(360));
    await t.tap(find.byType(HistoryRow).first);
    await t.pumpAndSettle();
    final selected = t
        .widgetList<ToolRow>(find.byType(ToolRow))
        .singleWhere((r) => r.selected);
    expect(selected.tool.id, 'rule-of-three');
  });

  testWidgets('no overflow at 2.0× on 360×800', (t) async {
    await loadAppFont(t);
    await open(t, size: const Size(360, 800), textScale: 2);
    expect(t.takeException(), isNull);
  });
}
