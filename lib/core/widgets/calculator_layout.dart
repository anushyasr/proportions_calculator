import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// The shared layout of a calculator: an optional mode selector, the inputs
/// and the results.
///
/// Below [twoColumnFrom] of available width: one scrolling column (mode,
/// inputs, results). From there: inputs on the left (at most
/// [maxInputsWidth]) and results on the right. Each column scrolls on its
/// own, so the results stay in view while the inputs scroll.
class CalculatorLayout extends StatelessWidget {
  const CalculatorLayout({
    required this.inputs,
    required this.results,
    super.key,
    this.mode,
    this.padding = const EdgeInsets.all(Gap.l),
  });

  static const double twoColumnFrom = 720;
  static const double maxInputsWidth = 440;

  final Widget? mode;
  final Widget inputs;
  final Widget results;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < twoColumnFrom) {
          return SingleChildScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mode != null) ...[mode!, const SizedBox(height: Gap.l)],
                inputs,
                const SizedBox(height: Gap.l),
                results,
              ],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxInputsWidth),
              child: SizedBox(
                width: (c.maxWidth * 0.5).clamp(0, maxInputsWidth),
                height: c.maxHeight,
                child: SingleChildScrollView(
                  padding: padding.copyWith(right: Gap.s),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (mode != null) ...[
                        mode!,
                        const SizedBox(height: Gap.l),
                      ],
                      inputs,
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: c.maxHeight,
                child: SingleChildScrollView(
                  padding: padding.copyWith(left: Gap.s),
                  child: results,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
