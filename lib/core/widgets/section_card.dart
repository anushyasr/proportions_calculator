import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// A card with an optional title and trailing action.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.child,
    super.key,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(Gap.l),
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null || trailing != null) ...[
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: padding.horizontal == 0 ? Gap.l : 0,
                ),
                child: Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(title!, style: text.titleMedium),
                        ),
                      )
                    else
                      const Spacer(),
                    ?trailing,
                  ],
                ),
              ),
              const SizedBox(height: Gap.m),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
