import 'package:material_ui/material_ui.dart';

import '../../features/average_price/presentation/average_price_screen.dart';
import '../../features/emi/presentation/loan_screen.dart';
import '../../features/position_size/presentation/position_size_screen.dart';
import '../../features/profit_loss/presentation/profit_loss_screen.dart';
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
    id: 'average-price',
    title: (l) => l.toolAveragePriceTitle,
    description: (l) => l.toolAveragePriceDescription,
    keywords: (l) => l.toolAveragePriceKeywords,
    category: ToolCategory.trading,
    icon: Icons.stacked_line_chart,
    builder: (_) => const AveragePriceScreen(),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'profit-loss',
    title: (l) => l.toolProfitLossTitle,
    description: (l) => l.toolProfitLossDescription,
    keywords: (l) => l.toolProfitLossKeywords,
    category: ToolCategory.trading,
    icon: Icons.account_balance_wallet_outlined,
    builder: (_) => const ProfitLossScreen(),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'position-size',
    title: (l) => l.toolPositionSizeTitle,
    description: (l) => l.toolPositionSizeDescription,
    keywords: (l) => l.toolPositionSizeKeywords,
    category: ToolCategory.trading,
    icon: Icons.straighten,
    builder: (_) => const PositionSizeScreen(),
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
