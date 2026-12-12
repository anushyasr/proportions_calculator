import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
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
    this.belowSlivers = const [],
    this.padding = const EdgeInsets.all(Gap.l),
    this.jumpToResult = false,
    this.jumpValue,
  });

  static const double twoColumnFrom = 720;
  static const double maxInputsWidth = 440;

  final Widget? mode;
  final Widget inputs;
  final Widget results;

  /// Long content under the results (e.g. a schedule), as slivers so rows
  /// are built only when visible. One column: after the results. Two columns:
  /// under the results in the right-hand column.
  final List<Widget> belowSlivers;
  final EdgeInsets padding;

  /// One column only: when the results are below the fold, shows a "See
  /// result ↓" pill at the bottom that scrolls them into view. It hides
  /// when the results are visible or the keyboard is open. For tools with a
  /// long list of inputs.
  final bool jumpToResult;

  /// The main answer, shown in the pill (`See result · 46.67`), or `null`.
  final String? jumpValue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < twoColumnFrom) {
          return _OneColumn(layout: this);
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
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: padding.copyWith(
                        left: Gap.s,
                        bottom: belowSlivers.isEmpty ? padding.bottom : 0,
                      ),
                      sliver: SliverToBoxAdapter(child: results),
                    ),
                    if (belowSlivers.isNotEmpty)
                      SliverPadding(
                        padding: padding.copyWith(left: Gap.s, top: Gap.l),
                        sliver: SliverMainAxisGroup(slivers: belowSlivers),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The one-column layout: a single scroll view, with the optional "See
/// result" pill.
class _OneColumn extends StatefulWidget {
  const _OneColumn({required this.layout});

  final CalculatorLayout layout;

  @override
  State<_OneColumn> createState() => _OneColumnState();
}

class _OneColumnState extends State<_OneColumn> {
  final GlobalKey _resultsKey = GlobalKey();
  final ScrollController _scroll = ScrollController();
  bool _below = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_measure);
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_measure)
      ..dispose();
    super.dispose();
  }

  /// Is the start of the results block (its first [_headExtent] dp, where
  /// the hero is) not fully on screen?
  void _measure() {
    if (!mounted || !widget.layout.jumpToResult) return;
    final target = _resultsKey.currentContext?.findRenderObject();
    final self = context.findRenderObject();
    var below = false;
    if (target is RenderBox &&
        target.attached &&
        self is RenderBox &&
        self.hasSize) {
      final top = target.localToGlobal(Offset.zero, ancestor: self).dy;
      below =
          top + math.min(target.size.height, _headExtent) > self.size.height;
    }
    if (below != _below) setState(() => _below = below);
  }

  static const double _headExtent = 120;

  Future<void> _jump() async {
    final target = _resultsKey.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      alignment: 0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.layout;
    // Layout changes (typing adds rows or results) move the results: measure
    // again after this frame.
    if (l.jumpToResult) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
    // The window's own insets: a Scaffold removes them from the body's
    // MediaQuery once it has made room for the keyboard.
    final keyboard = View.of(context).viewInsets.bottom > 0;
    final showPill = l.jumpToResult && _below && !keyboard;
    final scrollView = CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: l.padding.copyWith(
            bottom: l.belowSlivers.isEmpty ? l.padding.bottom : 0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (l.mode != null) ...[l.mode!, const SizedBox(height: Gap.l)],
                l.inputs,
                const SizedBox(height: Gap.l),
                KeyedSubtree(key: _resultsKey, child: l.results),
              ],
            ),
          ),
        ),
        if (l.belowSlivers.isNotEmpty)
          SliverPadding(
            padding: l.padding.copyWith(top: Gap.l),
            sliver: SliverMainAxisGroup(slivers: l.belowSlivers),
          ),
      ],
    );
    if (!l.jumpToResult) return scrollView;
    return Stack(
      children: [
        Positioned.fill(child: scrollView),
        if (showPill)
          Positioned(
            left: Gap.l,
            right: Gap.l,
            bottom: Gap.l + MediaQuery.paddingOf(context).bottom,
            child: Center(
              child: _JumpPill(value: l.jumpValue, onPressed: _jump),
            ),
          ),
      ],
    );
  }
}

class _JumpPill extends StatelessWidget {
  const _JumpPill({required this.value, required this.onPressed});

  final String? value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = value == null
        ? l10n.jumpToResult
        : l10n.jumpToResultValue(value!);
    return Material(
      color: scheme.primary,
      elevation: 3,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.l),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: scheme.onPrimary),
                  ),
                ),
                const SizedBox(width: Gap.xs),
                Icon(Icons.arrow_downward, size: 18, color: scheme.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
