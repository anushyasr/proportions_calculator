import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

class StockMovementScreen extends StatefulWidget {
  const StockMovementScreen({super.key});

  @override
  State<StockMovementScreen> createState() => _StockMovementScreenState();
}

class _StockMovementScreenState extends State<StockMovementScreen> {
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

  String _formatSigned(double value) {
    return (value >= 0 ? '+' : '') + value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final v1 = double.tryParse(_v1Controller.text) ?? 0;

    double? absChange;
    double? percentChange;
    double? multiplier;
    double? computedTargetValue;

    if (v1 > 0) {
      if (_targetMode) {
        final pct = double.tryParse(_percentController.text) ?? 0;
        computedTargetValue = v1 * (1 + pct / 100);
        absChange = computedTargetValue - v1;
        percentChange = pct;
        multiplier = computedTargetValue / v1;
      } else {
        final v2 = double.tryParse(_v2Controller.text) ?? 0;
        computedTargetValue = v2;
        absChange = v2 - v1;
        percentChange = v1 != 0 ? (absChange / v1) * 100 : 0;
        multiplier = v1 != 0 ? (v2 / v1) : 0;
      }
    }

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
              setState(() {
                _targetMode = selection.first;
                _reset();
              });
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
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Initial Value (V1)',
                      prefixIcon: Icon(Icons.play_arrow_outlined, color: AppTheme.primaryBlue),
                    ),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                  ),
                  const SizedBox(height: 12),
                  if (!_targetMode)
                    TextField(
                      controller: _v2Controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Target / Current Value (V2)',
                        prefixIcon: Icon(Icons.outlined_flag, color: AppTheme.primaryBlue),
                      ),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                    )
                  else
                    TextField(
                      controller: _percentController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                      decoration: const InputDecoration(
                        labelText: 'Target % (e.g. 25 or -10)',
                        prefixIcon: Icon(Icons.percent, color: AppTheme.primaryBlue),
                      ),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d*'))],
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.clear_all, color: Color(0xFF64748B)),
                      label: const Text('Reset', style: TextStyle(color: Color(0xFF64748B))),
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (percentChange != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    if (_targetMode && computedTargetValue != null) ...[
                      const Text(
                        'CALCULATED TARGET VALUE (V2)',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          computedTargetValue.toStringAsFixed(2),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: percentChange > 0
                            ? AppTheme.accentGreen
                            : (percentChange < 0 ? Colors.red.shade600 : Colors.grey),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_formatSigned(percentChange)}%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    const Divider(height: 24),

                    // Fixed Row: Wrapped in Expanded and FittedBox to prevent overflow with large numbers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: _Tile(title: 'Initial (V1)', value: v1.toStringAsFixed(2)),
                        ),
                        Expanded(
                          child: _Tile(title: 'Abs Change', value: absChange != null ? _formatSigned(absChange) : '--'),
                        ),
                        Expanded(
                          child: _Tile(title: 'Multiplier', value: multiplier != null ? '${multiplier.toStringAsFixed(3)}x' : '--'),
                        ),
                      ],
                    )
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
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textDark),
          ),
        ),
      ],
    );
  }
}