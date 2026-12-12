import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/gallery/component_gallery.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets(
      'gallery builds without overflow at 2.0x text on 360x800 ($mode)',
      (t) async {
        t.view.physicalSize = const Size(360, 800);
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(() {
          t.view.reset();
          t.platformDispatcher.clearAllTestValues();
        });

        final settings = await memorySettings();
        await t.pumpWidget(scopedApp(settings, const ComponentGallery()));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);

        // Scroll through the whole list so every section is laid out.
        for (var i = 0; i < 80; i++) {
          await t.drag(find.byType(Scrollable).first, const Offset(0, -500));
          await t.pump();
          expect(t.takeException(), isNull, reason: 'after scroll $i');
        }
      },
    );
  }
}
