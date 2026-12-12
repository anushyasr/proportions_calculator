import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/theme/app_typography.dart';

Future<void> _loadFont(WidgetTester t) async {
  final font = FontLoader(appFontFamily)
    ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-Variable.ttf'));
  await t.runAsync(() async {
    await font.load();
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
}

double _width(String text, TextStyle style) {
  final p = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final w = p.width;
  p.dispose();
  return w;
}

void main() {
  testWidgets('Plus Jakarta Sans has tabular figures: 1111 and 8888 are '
      'equally wide', (t) async {
    await _loadFont(t);
    for (final weight in [400, 600, 700, 800]) {
      final style = TextStyle(
        fontFamily: appFontFamily,
        fontSize: 32,
        fontWeight: FontWeight.values[weight ~/ 100 - 1],
        fontVariations: [FontVariation('wght', weight.toDouble())],
      ).tabular;
      final ones = _width('1111', style);
      final eights = _width('8888', style);
      // The real font is loaded, not the square test font (4 × 32 = 128).
      expect(ones, lessThan(120), reason: 'real glyphs at $weight');
      expect(ones, closeTo(eights, 0.01), reason: 'weight $weight');
    }
  });

  test('weights and letter spacing follow the spec', () {
    final text = buildTextTheme();
    expect(text.displayLarge!.fontWeight, FontWeight.w800);
    expect(text.headlineMedium!.fontWeight, FontWeight.w800);
    expect(text.titleLarge!.fontWeight, FontWeight.w700);
    expect(text.titleMedium!.fontWeight, FontWeight.w700);
    expect(text.labelLarge!.fontWeight, FontWeight.w600);
    expect(text.bodyMedium!.fontWeight, FontWeight.w400);
    expect(text.headlineMedium!.letterSpacing, -0.6);
    expect(text.headlineLarge!.letterSpacing, -0.6);
    expect(text.headlineSmall!.letterSpacing, 0);
    expect(text.bodyLarge!.letterSpacing, 0);
    expect(text.headlineMedium!.fontSize, 28);
  });
}
