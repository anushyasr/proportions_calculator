import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/features/settings/privacy_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('opens from Settings › About', (t) async {
    await pumpShell(t, size: const Size(412, 2400), location: '/settings');
    await t.tap(find.text('Privacy policy'));
    await t.pumpAndSettle();
    expect(find.byType(PrivacyScreen), findsOneWidget);
    expect(find.textContaining('[OWNER CONTACT EMAIL]'), findsOneWidget);
  });

  testWidgets('every paragraph is also in docs/privacy-policy.md', (t) async {
    final doc = File('docs/privacy-policy.md').readAsStringSync();
    await pumpShell(
      t,
      size: const Size(412, 2400),
      location: '/settings/privacy',
    );
    final texts = t
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Text),
          ),
        )
        .map((w) => w.data!)
        .toList();
    expect(texts, hasLength(16));
    for (final text in texts) {
      expect(doc, contains(text));
    }
  });
}
