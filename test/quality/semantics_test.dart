import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';
import 'package:proportions_calculator/core/data/tool_sessions.dart';
import 'package:proportions_calculator/core/tools/tool_registry.dart';
import 'package:proportions_calculator/core/widgets/donut_chart.dart';
import 'package:proportions_calculator/core/widgets/result_hero.dart';

import '../features/history/summaries_test.dart' show valid;
import '../helpers/pump_app.dart';

void main() {
  Future<void> open(WidgetTester t, String id, {Size? size}) async {
    final store = MemoryStore()
      ..values[ToolSessions.storageKey(id)] = jsonEncode({
        'schema': ToolSessions.schema,
        ...valid[id]!,
      });
    // Tall, so the whole tool is built.
    await pumpShell(
      t,
      size: size ?? const Size(412, 2400),
      location: '/tool/$id',
      store: store,
    );
  }

  for (final tool in toolRegistry) {
    testWidgets('${tool.id}: the result and every button are labelled', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await open(t, tool.id);

      final heroes = find.byType(ResultHero);
      if (tool.id == 'split') {
        // No hero: the chart and its legend are the result.
        expect(find.byType(DonutChart), findsOneWidget);
        expect(
          find.bySemanticsLabel('Share 1: 50.00%, \$500.00'),
          findsOneWidget,
        );
      } else {
        expect(heroes, findsOneWidget);
        final hero = t.widget<ResultHero>(heroes);
        final number = find.descendant(
          of: heroes,
          matching: find.byType(FittedBox),
        );
        expect(
          t.getSemantics(number.first).label,
          hero.semanticsLabel ?? '${hero.label}: ${hero.value}',
        );
        expect(find.byTooltip('Copy ${hero.label}'), findsOneWidget);
        expect(find.byTooltip('Save calculation'), findsOneWidget);
        expect(find.byTooltip('Share'), findsOneWidget);
      }
      expect(find.byTooltip('Add to favourites'), findsOneWidget);
      expect(find.byTooltip('More actions'), findsWidgets);
      expect(find.byTooltip('Settings'), findsOneWidget);
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  for (final location in ['/', '/history', '/settings']) {
    testWidgets('$location: every button is labelled', (t) async {
      final handle = t.ensureSemantics();
      await pumpShell(t, size: const Size(412, 2400), location: location);
      if (location == '/') {
        expect(find.byTooltip('History'), findsOneWidget);
        expect(find.byTooltip('Settings'), findsOneWidget);
      }
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }
}
