import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/emi.dart' as domain;

class EmiScreen extends StatefulWidget {
  const EmiScreen({super.key});

  @override
  State<EmiScreen> createState() => _EmiScreenState();
}

class _EmiScreenState extends State<EmiScreen> {
  final TextEditingController _principalController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();

  bool _isTenureInYears = true;
  bool _showSchedule = false;

  domain.EmiOutcome? _outcome;

  @override
  void initState() {
    super.initState();
    _principalController.addListener(_calculate);
    _rateController.addListener(_calculate);
    _tenureController.addListener(_calculate);
  }

  @override
  void dispose() {
    _principalController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  void _calculate() {
    final principal = double.tryParse(_principalController.text);
    final rate = double.tryParse(_rateController.text);
    final tenure = int.tryParse(_tenureController.text);

    domain.EmiOutcome? outcome;
    if (principal != null && rate != null && tenure != null) {
      final months = _isTenureInYears ? tenure * 12 : tenure;
      outcome = domain.calculate(principal, rate, months);
    }
    setState(() => _outcome = outcome);
  }

  void _reset() {
    _principalController.clear();
    _rateController.clear();
    _tenureController.clear();
    setState(() {
      _outcome = null;
      _showSchedule = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _outcome;
    final result = outcome is domain.EmiResult ? outcome : null;
    final tooLong =
        outcome is domain.EmiFailure &&
        outcome.error == domain.EmiError.monthsTooMany;
    final schedule = result?.schedule ?? const <domain.EmiInstalment>[];
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colors = context.appColors;
    final f = context.numberFormat;
    final principalColor = colors.chartColor(0);
    final interestColor = colors.chartColor(2);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Input Form Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _principalController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Principal Amount *',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _rateController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Interest Rate % (per annum) *',
                      prefixIcon: Icon(Icons.percent),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tenureController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: _isTenureInYears
                                ? 'Tenure (Years) *'
                                : 'Tenure (Months) *',
                            prefixIcon: const Icon(Icons.calendar_month),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ToggleButtons(
                        isSelected: [_isTenureInYears, !_isTenureInYears],
                        onPressed: (index) {
                          _isTenureInYears = index == 0;
                          _calculate();
                        },
                        borderRadius: BorderRadius.circular(12),
                        selectedColor: cs.onPrimaryContainer,
                        fillColor: cs.primaryContainer,
                        color: cs.onSurface,
                        borderColor: cs.outline,
                        selectedBorderColor: cs.outline,
                        constraints: const BoxConstraints(
                          minHeight: 48,
                          minWidth: 50,
                        ),
                        children: [
                          Text('Yr', style: theme.textTheme.labelLarge),
                          Text('Mo', style: theme.textTheme.labelLarge),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Reset'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (tooLong)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Tenure can be at most 600 months (50 years).',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(color: colors.loss),
              ),
            ),
          const SizedBox(height: 14),

          // Output Card with Auto-Scaling Numbers
          if (result != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'MONTHLY REPAYMENT (EMI)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        f.currencyAmount(result.emi),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: cs.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Pie Chart & Legend Row
                    Row(
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CustomPaint(
                            painter: _EmiPieChartPainter(
                              principal: result.principal,
                              interest: result.totalInterest,
                              principalColor: principalColor,
                              interestColor: interestColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _LegendTile(
                                color: principalColor,
                                title: 'Principal Amount',
                                percentage: f.plain(
                                  result.principal / result.totalPayment * 100,
                                  maxDecimals: 1,
                                ),
                                amount: f.currencyAmount(result.principal),
                              ),
                              const SizedBox(height: 10),
                              _LegendTile(
                                color: interestColor,
                                title: 'Total Interest',
                                percentage: f.plain(
                                  result.totalInterest /
                                      result.totalPayment *
                                      100,
                                  maxDecimals: 1,
                                ),
                                amount: f.currencyAmount(result.totalInterest),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // Total Payment Summary
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Amount Payable:',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              f.currencyAmount(result.totalPayment),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Repayment Schedule Toggle
            OutlinedButton.icon(
              onPressed: () => setState(() => _showSchedule = !_showSchedule),
              icon: Icon(
                _showSchedule
                    ? Icons.keyboard_arrow_up
                    : Icons.table_chart_outlined,
              ),
              label: Text(
                _showSchedule
                    ? 'Hide Repayment Schedule'
                    : 'View Repayment Schedule',
              ),
            ),
            const SizedBox(height: 12),

            if (_showSchedule && schedule.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Repayment Schedule',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 22,
                          headingRowHeight: 38,
                          columns: [
                            DataColumn(
                              label: Text(
                                '#',
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Principal',
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Interest',
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'Balance',
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                          rows: schedule.map((row) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    'M${row.month}',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ),
                                DataCell(
                                  Text(f.currencyAmount(row.principalPart)),
                                ),
                                DataCell(
                                  Text(f.currencyAmount(row.interestPart)),
                                ),
                                DataCell(
                                  Text(f.currencyAmount(row.closingBalance)),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _LegendTile extends StatelessWidget {
  final Color color;
  final String title;
  final String percentage;
  final String amount;

  const _LegendTile({
    required this.color,
    required this.title,
    required this.percentage,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$title ($percentage%)',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(amount, style: theme.textTheme.labelLarge),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmiPieChartPainter extends CustomPainter {
  final double principal;
  final double interest;
  final Color principalColor;
  final Color interestColor;

  _EmiPieChartPainter({
    required this.principal,
    required this.interest,
    required this.principalColor,
    required this.interestColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double total = principal + interest;
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final Paint paint = Paint()..style = PaintingStyle.fill;

    final double principalAngle = (principal / total) * 2 * pi;
    paint.color = principalColor;
    canvas.drawArc(rect, -pi / 2, principalAngle, true, paint);

    final double interestAngle = (interest / total) * 2 * pi;
    paint.color = interestColor;
    canvas.drawArc(rect, -pi / 2 + principalAngle, interestAngle, true, paint);
  }

  @override
  bool shouldRepaint(covariant _EmiPieChartPainter oldDelegate) {
    return oldDelegate.principal != principal ||
        oldDelegate.interest != interest;
  }
}
