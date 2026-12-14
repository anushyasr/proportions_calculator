import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/data/key_value_store.dart';
import 'package:proportions_calculator/core/data/tool_sessions.dart';
import 'package:proportions_calculator/core/tools/tool_registry.dart';

import '../features/history/summaries_test.dart' show valid;
import '../helpers/pump_app.dart';
import '../helpers/sweep.dart';

/// Every tool in the registry, at every size, theme, text scale and state.
void main() {
  for (final tool in toolRegistry) {
    for (final size in const [Size(360, 800), Size(1280, 800)]) {
      for (final theme in const [ThemeMode.light, ThemeMode.dark]) {
        for (final scale in const [1.0, 2.0]) {
          for (final filled in const [false, true]) {
            final name =
                '${tool.id} ${size.width.toInt()} ${theme.name} ×$scale '
                '${filled ? 'valid' : 'fresh'}';
            testWidgets(name, (t) async {
              await loadAppFont(t);
              final store = MemoryStore();
              if (filled) {
                store.values[ToolSessions.storageKey(tool.id)] = jsonEncode({
                  'schema': ToolSessions.schema,
                  ...valid[tool.id]!,
                });
              }
              final errors = await collectErrors(() async {
                await pumpShell(
                  t,
                  size: size,
                  textScale: scale,
                  location: '/tool/${tool.id}',
                  store: store,
                  prefs: {'settings.theme': theme.name},
                );
                await scrollThrough(t);
              });
              expect(errors, isEmpty);
              expect(t.takeException(), isNull);
            });
          }
        }
      }
    }
  }
}
