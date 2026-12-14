import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/brand_mark.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('paints at 40 and 96, ${mode.name}', (t) async {
      await t.pumpWidget(
        testApp(
          const Column(
            children: [
              BrandMark(size: 40),
              BrandMark(size: 96),
              BrandMark(size: 96, monochrome: true),
            ],
          ),
          mode: mode,
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(t.getSize(find.byType(BrandMark).first), const Size(40, 40));
      expect(t.getSize(find.byType(BrandMark).at(1)), const Size(96, 96));
    });
  }
}
