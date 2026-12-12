import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/format/number_format.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/split.dart' as domain;

class SplitScreen extends StatefulWidget {
  const SplitScreen({super.key});

  @override
  State<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  final TextEditingController _totalController = TextEditingController();
  final List<TextEditingController> _partControllers = [];
  final RegExp _numPattern = RegExp(r'^\d*\.?\d*');

  // Mode state: true = Percentage (Default), false = Parts/Ratios
  bool _isPercentageMode = true;

  @override
  void initState() {
    super.initState();
    _totalController.addListener(() => setState(() {}));
    _initDefaultParts();
  }

  void _initDefaultParts() {
    _disposePartControllers();
    if (_isPercentageMode) {
      _partControllers.addAll([
        TextEditingController(text: '50'),
        TextEditingController(text: '30'),
        TextEditingController(text: '20'),
      ]);
    } else {
      _partControllers.addAll([
        TextEditingController(text: '2'),
        TextEditingController(text: '3'),
        TextEditingController(text: '5'),
      ]);
    }
    for (var c in _partControllers) {
      c.addListener(() => setState(() {}));
    }
  }

  void _disposePartControllers() {
    for (var c in _partControllers) {
      c.dispose();
    }
    _partControllers.clear();
  }

  @override
  void dispose() {
    _totalController.dispose();
    _disposePartControllers();
    super.dispose();
  }

  void _addPart() {
    final c = TextEditingController(text: _isPercentageMode ? '10' : '1');
    c.addListener(() => setState(() {}));
    setState(() => _partControllers.add(c));
  }

  void _removePart(int index) {
    if (_partControllers.length <= 2) return;
    setState(() {
      _partControllers[index].dispose();
      _partControllers.removeAt(index);
    });
  }

  void _reset() {
    _totalController.clear();
    _initDefaultParts();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = double.tryParse(_totalController.text) ?? 0;
    final inputs = _partControllers
        .map((c) => double.tryParse(c.text) ?? 0)
        .toList();

    final outcome = _isPercentageMode
        ? domain.byPercent(total, inputs)
        : domain.byRatio(total, inputs);
    final result = outcome is domain.SplitResult ? outcome : null;
    var warningMessage = '';
    if (result != null && !result.isBalanced) {
      warningMessage =
          'Total is ${formatPlain(result.percentSum, maxDecimals: 2)}%. Adjust values to equal 100%.';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Segmented Toggle Button (Percentage vs Parts)
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: true,
                label: Text('Percentage %'),
                icon: Icon(Icons.percent, size: 18),
              ),
              ButtonSegment<bool>(
                value: false,
                label: Text('Parts / Ratio'),
                icon: Icon(Icons.pie_chart_outline, size: 18),
              ),
            ],
            selected: {_isPercentageMode},
            onSelectionChanged: (Set<bool> selection) {
              setState(() {
                _isPercentageMode = selection.first;
                _initDefaultParts();
              });
            },
          ),
          const SizedBox(height: 12),

          // Total Pool Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _totalController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Total Pool / Amount to Split',
                  hintText: 'e.g. 1000.00',
                  prefixIcon: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(_numPattern),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Allocations List Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isPercentageMode
                            ? 'Percentage Breakdown'
                            : 'Share Weights / Ratios',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _addPart,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Share'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Dynamic Shares List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _partControllers.length,
                    itemBuilder: (context, i) {
                      final valText =
                          (result != null && i < result.shares.length)
                          ? formatAmount(result.shares[i].amount)
                          : '--';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _partControllers[i],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: _isPercentageMode
                                      ? 'Share ${i + 1} (%)'
                                      : 'Part ${i + 1}',
                                  isDense: true,
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    _numPattern,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.lightBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    valText,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: _partControllers.length <= 2
                                    ? Colors.grey
                                    : Colors.redAccent,
                              ),
                              onPressed: _partControllers.length <= 2
                                  ? null
                                  : () => _removePart(i),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Validation Warning for Percentage Mode
                  if (_isPercentageMode && warningMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        warningMessage,
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  const SizedBox(height: 8),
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
        ],
      ),
    );
  }
}
