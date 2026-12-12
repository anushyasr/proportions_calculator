import 'package:material_ui/material_ui.dart';

import '../../features/emi/presentation/loan_screen.dart';
import '../../features/proportion/presentation/rule_of_three_screen.dart';
import '../../features/split/presentation/split_screen.dart';
import '../../features/stock_change/presentation/price_change_screen.dart';
import 'tool_category.dart';
import 'tool_definition.dart';

/// Every tool, in display order. Add a tool here and nowhere else.
final List<ToolDefinition> toolRegistry = [
  ToolDefinition(
    id: 'price-change',
    title: (l) => l.toolPriceChangeTitle,
    description: (l) => l.toolPriceChangeDescription,
    keywords: (l) => l.toolPriceChangeKeywords,
    category: ToolCategory.trading,
    icon: Icons.trending_up,
    builder: (_) => const PriceChangeScreen(),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'split',
    title: (l) => l.toolSplitTitle,
    description: (l) => l.toolSplitDescription,
    keywords: (l) => l.toolSplitKeywords,
    category: ToolCategory.everyday,
    icon: Icons.pie_chart_outline,
    builder: (_) => const SplitScreen(),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'rule-of-three',
    title: (l) => l.toolRuleOfThreeTitle,
    description: (l) => l.toolRuleOfThreeDescription,
    keywords: (l) => l.toolRuleOfThreeKeywords,
    category: ToolCategory.everyday,
    icon: Icons.functions,
    builder: (_) => const RuleOfThreeScreen(),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'loan-emi',
    title: (l) => l.toolLoanEmiTitle,
    description: (l) => l.toolLoanEmiDescription,
    keywords: (l) => l.toolLoanEmiKeywords,
    category: ToolCategory.loans,
    icon: Icons.account_balance_outlined,
    builder: (_) => const LoanScreen(),
    maxBodyWidth: 1040,
  ),
];

/// The tool with [id], or `null`.
ToolDefinition? toolById(String? id) {
  for (final t in toolRegistry) {
    if (t.id == id) return t;
  }
  return null;
}

/// Categories that have at least one tool, in display order.
List<ToolCategory> get usedCategories => [
  for (final c in ToolCategory.values)
    if (toolRegistry.any((t) => t.category == c)) c,
];
