import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/history_controller.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';
import 'package:proportions_calculator/core/data/tool_sessions.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';

import '../features/history/summaries_test.dart' show valid;
import '../helpers/pump_app.dart';
import '../helpers/sweep.dart';

/// The screens around the tools, at 360 × 800 and 2.0× text.
void main() {
  Map<String, Object?> entry(String id, String tool, {String? name}) => {
    'schema': 1,
    'id': id,
    'toolId': tool,
    'createdAt': '2026-12-01T10:00:00Z',
    'form': valid[tool],
    'saved': name != null,
    'name': ?name,
  };

  MemoryStore filledStore() => MemoryStore()
    ..values[HistoryController.storageKey] = jsonEncode([
      entry('a', 'cagr'),
      entry('b', 'loan-emi', name: 'A rather long name for the home loan'),
    ])
    ..values[ToolSessions.storageKey('cagr')] = jsonEncode({
      'schema': ToolSessions.schema,
      ...valid['cagr']!,
    });

  for (final theme in const ['light', 'dark']) {
    Future<void> open(WidgetTester t, String location) async {
      await loadAppFont(t);
      await pumpShell(
        t,
        textScale: 2,
        location: location,
        store: filledStore(),
        favourites: ['loan-emi'],
        prefs: {'settings.theme': theme},
      );
    }

    for (final location in [
      '/',
      '/history',
      '/settings',
      '/settings/privacy',
    ]) {
      testWidgets('$location $theme', (t) async {
        final errors = await collectErrors(() async {
          await open(t, location);
          await scrollThrough(t);
        });
        expect(errors, isEmpty);
      });
    }

    testWidgets('saved history $theme', (t) async {
      final errors = await collectErrors(() async {
        await open(t, '/history');
        await t.tap(find.text('Saved'));
        await t.pumpAndSettle();
      });
      expect(errors, isEmpty);
    });

    testWidgets('save sheet $theme', (t) async {
      final errors = await collectErrors(() async {
        await open(t, '/tool/cagr');
        final more = find.descendant(
          of: find.byType(ResultHero),
          matching: find.byTooltip('More actions'),
        );
        await t.scrollUntilVisible(
          more,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.pumpAndSettle();
        await t.tap(more);
        await t.pumpAndSettle();
        await t.tap(find.text('Save calculation'));
        await t.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
      });
      expect(errors, isEmpty);
    });
  }
}
