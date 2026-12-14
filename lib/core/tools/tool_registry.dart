import 'package:material_ui/material_ui.dart';

import '../../features/average_price/presentation/average_price_screen.dart';
import '../../features/emi/presentation/loan_screen.dart';
import '../../features/position_size/presentation/position_size_screen.dart';
import '../../features/profit_loss/presentation/profit_loss_screen.dart';
import '../../features/proportion/presentation/rule_of_three_screen.dart';
import '../../features/split/presentation/split_screen.dart';
import '../../features/stock_change/presentation/price_change_screen.dart';
import '../../features/stock_change/presentation/price_change_form.dart';
import '../../features/stock_change/presentation/price_change_summary.dart';
import '../../features/average_price/presentation/average_price_form.dart';
import '../../features/average_price/presentation/average_price_summary.dart';
import '../../features/profit_loss/presentation/profit_loss_form.dart';
import '../../features/profit_loss/presentation/profit_loss_summary.dart';
import '../../features/position_size/presentation/position_size_form.dart';
import '../../features/position_size/presentation/position_size_summary.dart';
import '../../features/split/presentation/split_form.dart';
import '../../features/split/presentation/split_summary.dart';
import '../../features/proportion/presentation/rule_of_three_form.dart';
import '../../features/proportion/presentation/rule_of_three_summary.dart';
import '../../features/emi/presentation/loan_form.dart';
import '../../features/emi/presentation/loan_summary.dart';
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
    createForm: ([json]) => PriceChangeForm.fromJson(json),
    summarise: (form, l, f) =>
        summarisePriceChange(form as PriceChangeForm, l, f),
    builder: (form) => PriceChangeScreen(form: form as PriceChangeForm),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'average-price',
    title: (l) => l.toolAveragePriceTitle,
    description: (l) => l.toolAveragePriceDescription,
    keywords: (l) => l.toolAveragePriceKeywords,
    category: ToolCategory.trading,
    icon: Icons.stacked_line_chart,
    createForm: ([json]) => AveragePriceForm.fromJson(json),
    summarise: (form, l, f) =>
        summariseAveragePrice(form as AveragePriceForm, l, f),
    builder: (form) => AveragePriceScreen(form: form as AveragePriceForm),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'profit-loss',
    title: (l) => l.toolProfitLossTitle,
    description: (l) => l.toolProfitLossDescription,
    keywords: (l) => l.toolProfitLossKeywords,
    category: ToolCategory.trading,
    icon: Icons.account_balance_wallet_outlined,
    createForm: ([json]) => ProfitLossForm.fromJson(json),
    summarise: (form, l, f) =>
        summariseProfitLoss(form as ProfitLossForm, l, f),
    builder: (form) => ProfitLossScreen(form: form as ProfitLossForm),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'position-size',
    title: (l) => l.toolPositionSizeTitle,
    description: (l) => l.toolPositionSizeDescription,
    keywords: (l) => l.toolPositionSizeKeywords,
    category: ToolCategory.trading,
    icon: Icons.straighten,
    createForm: ([json]) => PositionSizeForm.fromJson(json),
    summarise: (form, l, f) =>
        summarisePositionSize(form as PositionSizeForm, l, f),
    builder: (form) => PositionSizeScreen(form: form as PositionSizeForm),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'split',
    title: (l) => l.toolSplitTitle,
    description: (l) => l.toolSplitDescription,
    keywords: (l) => l.toolSplitKeywords,
    category: ToolCategory.everyday,
    icon: Icons.pie_chart_outline,
    createForm: ([json]) => SplitForm.fromJson(json),
    summarise: (form, l, f) => summariseSplit(form as SplitForm, l, f),
    builder: (form) => SplitScreen(form: form as SplitForm),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'rule-of-three',
    title: (l) => l.toolRuleOfThreeTitle,
    description: (l) => l.toolRuleOfThreeDescription,
    keywords: (l) => l.toolRuleOfThreeKeywords,
    category: ToolCategory.everyday,
    icon: Icons.functions,
    createForm: ([json]) => RuleOfThreeForm.fromJson(json),
    summarise: (form, l, f) =>
        summariseRuleOfThree(form as RuleOfThreeForm, l, f),
    builder: (form) => RuleOfThreeScreen(form: form as RuleOfThreeForm),
    maxBodyWidth: 1040,
  ),
  ToolDefinition(
    id: 'loan-emi',
    title: (l) => l.toolLoanEmiTitle,
    description: (l) => l.toolLoanEmiDescription,
    keywords: (l) => l.toolLoanEmiKeywords,
    category: ToolCategory.loans,
    icon: Icons.account_balance_outlined,
    createForm: ([json]) => LoanForm.fromJson(json),
    summarise: (form, l, f) => summariseLoan(form as LoanForm, l, f),
    builder: (form) => LoanScreen(form: form as LoanForm),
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
