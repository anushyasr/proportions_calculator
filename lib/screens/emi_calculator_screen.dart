import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

class EmiCalculatorScreen extends StatefulWidget {
  const EmiCalculatorScreen({super.key});

  @override
  State<EmiCalculatorScreen> createState() => _EmiCalculatorScreenState();
}

class _EmiCalculatorScreenState extends State<EmiCalculatorScreen> {
  final TextEditingController _principalController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();

  bool _isTenureInYears = true;
  bool _showSchedule = false;

  double? _emi;
  double? _totalInterest;
  double? _totalPayment;
  double? _principalVal;
  List<Map<String, dynamic>> _schedule = [];

  static const Color principalColor = Color(0xFF0284C7); // Sky Blue
  static const Color interestColor = Color(0xFFF59E0B);  // Amber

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
    final double P = double.tryParse(_principalController.text) ?? 0;
    final double R = double.tryParse(_rateController.text) ?? 0;
    final double tenureVal = double.tryParse(_tenureController.text) ?? 0;

    if (P <= 0 || R <= 0 || tenureVal <= 0) {
      setState(() {
        _emi = null;
        _totalInterest = null;
        _totalPayment = null;
        _principalVal = null;
        _schedule = [];
      });
      return;
    }

    final int N = _isTenureInYears ? (tenureVal * 12).round() : tenureVal.round();
    final double monthlyRate = (R / 12) / 100;

    final double emiVal = (P * monthlyRate * pow(1 + monthlyRate, N)) / (pow(1 + monthlyRate, N) - 1);
    final double totalPay = emiVal * N;
    final double totalInt = totalPay - P;

    double balance = P;
    List<Map<String, dynamic>> tempSchedule = [];

    for (int month = 1; month <= N; month++) {
      double interestForMonth = balance * monthlyRate;
      double principalForMonth = emiVal - interestForMonth;
      balance -= principalForMonth;
      if (balance < 0) balance = 0;

      tempSchedule.add({
        'month': month,
        'principal': principalForMonth,
        'interest': interestForMonth,
        'balance': balance,
      });
    }

    setState(() {
      _principalVal = P;
      _emi = emiVal;
      _totalInterest = totalInt;
      _totalPayment = totalPay;
      _schedule = tempSchedule;
    });
  }

  void _reset() {
    _principalController.clear();
    _rateController.clear();
    _tenureController.clear();
    setState(() {
      _emi = null;
      _totalInterest = null;
      _totalPayment = null;
      _principalVal = null;
      _schedule = [];
      _showSchedule = false;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Principal Amount *',
                      prefixIcon: Icon(Icons.attach_money, color: AppTheme.primaryBlue),
                    ),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _rateController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Interest Rate % (per annum) *',
                      prefixIcon: Icon(Icons.percent, color: AppTheme.primaryBlue),
                    ),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tenureController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: _isTenureInYears ? 'Tenure (Years) *' : 'Tenure (Months) *',
                            prefixIcon: const Icon(Icons.calendar_month, color: AppTheme.primaryBlue),
                          ),
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ToggleButtons(
                        isSelected: [_isTenureInYears, !_isTenureInYears],
                        onPressed: (index) {
                          setState(() {
                            _isTenureInYears = index == 0;
                            _calculate();
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        selectedColor: Colors.white,
                        fillColor: AppTheme.primaryBlue,
                        color: AppTheme.primaryBlue,
                        constraints: const BoxConstraints(minHeight: 48, minWidth: 50),
                        children: const [
                          Text('Yr', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Mo', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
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

          // Output Card with Auto-Scaling Numbers
          if (_emi != null && _totalPayment != null && _totalPayment! > 0) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('MONTHLY REPAYMENT (EMI)', style: TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _emi!.toStringAsFixed(2),
                        style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 32, fontWeight: FontWeight.w900),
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
                              principal: _principalVal ?? 0,
                              interest: _totalInterest ?? 0,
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
                                percentage: ((_principalVal! / _totalPayment!) * 100).toStringAsFixed(1),
                                amount: _principalVal!.toStringAsFixed(2),
                              ),
                              const SizedBox(height: 10),
                              _LegendTile(
                                color: interestColor,
                                title: 'Total Interest',
                                percentage: ((_totalInterest! / _totalPayment!) * 100).toStringAsFixed(1),
                                amount: _totalInterest!.toStringAsFixed(2),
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
                        const Text('Total Amount Payable:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(_totalPayment!.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryBlue)),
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
              icon: Icon(_showSchedule ? Icons.keyboard_arrow_up : Icons.table_chart_outlined),
              label: Text(_showSchedule ? 'Hide Repayment Schedule' : 'View Repayment Schedule'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                side: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),

            if (_showSchedule && _schedule.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Repayment Schedule', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryBlue)),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 22,
                          headingRowHeight: 38,
                          columns: const [
                            DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Principal', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Interest', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Balance', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: _schedule.map((row) {
                            return DataRow(cells: [
                              DataCell(Text('M${row['month']}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              DataCell(Text(row['principal'].toStringAsFixed(2))),
                              DataCell(Text(row['interest'].toStringAsFixed(2))),
                              DataCell(Text(row['balance'].toStringAsFixed(2))),
                            ]);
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
              Text('$title ($percentage%)', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(amount, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
              ),
            ],
          ),
        )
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
    return oldDelegate.principal != principal || oldDelegate.interest != interest;
  }
}