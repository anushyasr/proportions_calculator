import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/app_info.dart';

import '../../helpers/pump_app.dart';

/// Opacity of the widget showing [text] (product of its Opacity ancestors).
double _opacityOf(WidgetTester t, String text) {
  var o = 1.0;
  t.element(find.text(text).first).visitAncestorElements((e) {
    final w = e.widget;
    if (w is Opacity) o *= w.opacity;
    return true;
  });
  return o;
}

void main() {
  const headline = 'What do you want to work out?';

  for (final size in const [Size(412, 915), Size(800, 1280)]) {
    testWidgets('headline shows after opening a tool and going back '
        '(${size.width.toInt()}×${size.height.toInt()})', (t) async {
      await pumpShell(t, size: size);
      t.view.padding = const FakeViewPadding(top: 48, bottom: 24);
      await t.pumpAndSettle();
      expect(_opacityOf(t, headline), 1);
      // The expanded header is always taller than the collapsed bar, even
      // when the headline fits one line.
      final bar = t.widget<SliverAppBar>(find.byType(SliverAppBar));
      expect(bar.expandedHeight, greaterThan(bar.collapsedHeight!));

      await t.tap(find.text('Price change').first);
      await t.pumpAndSettle();
      expect(find.byTooltip('Back'), findsOneWidget);
      await t.tap(find.byTooltip('Back'));
      await t.pumpAndSettle();

      expect(_opacityOf(t, headline), 1);
      expect(_opacityOf(t, appName), 0);
    });
  }

  testWidgets('headline shows after rotating to landscape and back', (t) async {
    await pumpShell(t, size: const Size(412, 915));
    t.view.padding = const FakeViewPadding(top: 48, bottom: 24);
    await t.pumpAndSettle();
    // Landscape is the list-detail layout: home forwards to the first tool.
    t.view.physicalSize = const Size(915, 412);
    await t.pumpAndSettle();
    t.view.physicalSize = const Size(412, 915);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    expect(_opacityOf(t, headline), 1);
    expect(_opacityOf(t, appName), 0);
  });
}
