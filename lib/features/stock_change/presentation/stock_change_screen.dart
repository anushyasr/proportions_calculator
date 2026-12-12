import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/format/number_format.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/stock_change.dart' as domain;

class StockChangeScreen extends StatefulWidget {
  const StockChangeScreen({super.key});

  @override
  State<StockChangeScreen> createState() => _StockChangeScreenState();
}

class _StockChangeScreenState extends State<StockChangeScreen> {
  final TextEditingController _v1Controller = TextEditingController();
  final TextEditingController _v2Controller = TextEditingController();
  final TextEditingController _percentController = TextEditingController();

  bool _targetMode = false;

  @override
  void initState() {
    super.initState();
    _v1Controller.addListener(() => setState(() {}));
    _v2Controller.addListener(() => setState(() {}));
    _percentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _v1Controller.dispose();
    _v2Controller.dispose();
    _percentController.dispose();
    super.dispose();
  }

  void _reset() {
    _v1Controller.clear();
    _v2Controller.clear();
    _percentController.clear();
    setState(() {});
  }

  /// Switches mode but keeps V1.
  void _setMode(bool targetMode) {
    _v2Controller.clear();
    _percentController.clear();
    setState(() => _targetMode = targetMode);
  }

  @override
  Widget build(BuildContext context) {
    final v1 = double.tryParse(_v1Controller.text);
    final outcome = _targetMode
        ? domain.fromTargetPercent(v1, double.tryParse(_percentController.text))
        : domain.compare(v1, double.tryParse(_v2Controller.text));
    final result = outcome is domain.StockChange ? outcome : null;
    final belowMinus100 =
        outcome is domain.StockChangeFailure &&
        outcome.error == domain.StockChangeError.percentBelowMinus100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Compare Values')),
              ButtonSegment(value: true, label: Text('Target % Mode')),
            ],
            selected: {_targetMode},
            onSelectionChanged: (Set<bool> selection) {
              _setMode(selection.first);
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _v1Controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Initial Value (V1)',
                      prefixIcon: Icon(
                        Icons.play_arrow_outlined,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (!_targetMode)
                    TextField(
                      controller: _v2Controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Target / Current Value (V2)',
                        prefixIcon: Icon(
                          Icons.outlined_flag,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                    )
                  else
                    TextField(
                      controller: _percentController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Target % (e.g. 25 or -10)',
                        prefixIcon: Icon(
                          Icons.percent,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^-?\d*\.?\d*'),
                        ),
                      ],
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(
                        Icons.clear_all,
                        color: Color(0xFF64748B),
                      ),
                      label: const Text(
                        'Reset',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (belowMinus100)
            const Text(
              'Target % can\u2019t be below \u2212100%.',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (result != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if (_targetMode) ...[
                      const Text(
                        'CALCULATED TARGET VALUE (V2)',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatAmount(result.current),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: result.percentChange > 0
                            ? AppTheme.accentGreen
                            : (result.percentChange < 0
                                  ? Colors.red.shade600
                                  : Colors.grey),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        formatSignedPercent(result.percentChange),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Divider(height: 24),

                    // Fixed Row: Wrapped in Expanded and FittedBox to prevent overflow with large numbers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: _Tile(
                            title: 'Initial (V1)',
                            value: formatAmount(result.initial),
                          ),
                        ),
                        Expanded(
                          child: _Tile(
                            title: 'Abs Change',
                            value: formatSignedAmount(result.absoluteChange),
                          ),
                        ),
                        Expanded(
                          child: _Tile(
                            title: 'Multiplier',
                            value: formatMultiplier(result.multiplier),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String title;
  final String value;
  const _Tile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
