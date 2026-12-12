import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

class ProportionsScreen extends StatefulWidget {
  const ProportionsScreen({super.key});

  @override
  State<ProportionsScreen> createState() => _ProportionsScreenState();
}

class _ProportionsScreenState extends State<ProportionsScreen> {
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  final RegExp _numPattern = RegExp(r'^\d*\.?\d*');

  @override
  void initState() {
    super.initState();
    for (var c in _controllers) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _reset() {
    for (var c in _controllers) {
      c.clear();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final labels = ['A', 'B', 'C', 'D'];
    final values = _controllers.map((c) => double.tryParse(c.text)).toList();
    final filledIndices = <int>[];

    for (int i = 0; i < 4; i++) {
      if (values[i] != null && values[i]! > 0) filledIndices.add(i);
    }

    double? result;
    int? missingIndex;
    String errorMessage = '';

    if (filledIndices.length == 3) {
      final a = values[0] ?? 0;
      final b = values[1] ?? 0;
      final c = values[2] ?? 0;
      final d = values[3] ?? 0;

      missingIndex = [0, 1, 2, 3].firstWhere((i) => !filledIndices.contains(i));
      if (missingIndex == 0) result = (b * c) / d;
      if (missingIndex == 1) result = (a * d) / c;
      if (missingIndex == 2) result = (a * d) / b;
      if (missingIndex == 3) result = (b * c) / a;
    } else if (filledIndices.length == 4) {
      errorMessage = 'Only 3 fields should be populated. Clear 1 field to calculate.';
    } else if (filledIndices.isNotEmpty) {
      errorMessage = 'Please fill in exactly 3 fields to determine the 4th.';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Live Equation Card
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: List.generate(4, (i) {
                    final isMissing = missingIndex == i;
                    final text = _controllers[i].text.isNotEmpty
                        ? _controllers[i].text
                        : (isMissing && result != null ? result.toStringAsFixed(2) : '?');

                    return Row(
                      children: [
                        Container(
                          constraints: const BoxConstraints(minWidth: 50, maxWidth: 100),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          decoration: BoxDecoration(
                            color: isMissing ? AppTheme.primaryBlue : AppTheme.lightBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              text,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isMissing ? Colors.white : AppTheme.textDark,
                              ),
                            ),
                          ),
                        ),
                        if (i == 0 || i == 2) const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text(':', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey))),
                        if (i == 1) const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('=', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Inputs Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildInputField(0, labels[0])),
                      const SizedBox(width: 10),
                      Expanded(child: _buildInputField(1, labels[1])),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _buildInputField(2, labels[2])),
                      const SizedBox(width: 10),
                      Expanded(child: _buildInputField(3, labels[3])),
                    ],
                  ),
                  if (errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.clear_all, size: 18, color: Color(0xFF64748B)),
                      label: const Text('Reset', style: TextStyle(color: Color(0xFF64748B))),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Result Card with FittedBox scaling for large numbers
          if (result != null && missingIndex != null)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RESULT FOR VALUE ${labels[missingIndex]}',
                          style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            result.toStringAsFixed(4).replaceAll(RegExp(r'([.]*0)(?!.*\d)'), ''),
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.check_circle, color: AppTheme.primaryBlue, size: 30),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInputField(int index, String label) {
    return TextField(
      key: ValueKey('prop_$index'),
      controller: _controllers[index],
      focusNode: _focusNodes[index],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(_numPattern)],
      decoration: InputDecoration(
        labelText: 'Value $label',
        prefixIcon: const Icon(Icons.edit, size: 18, color: AppTheme.primaryBlue),
      ),
    );
  }
}