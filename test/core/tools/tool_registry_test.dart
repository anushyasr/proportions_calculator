import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/tools/tool_registry.dart';
import 'package:proportions_calculator/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('ids are unique, stable and URL-safe', () {
    final ids = toolRegistry.map((t) => t.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(ids, [
      'price-change',
      'average-price',
      'profit-loss',
      'position-size',
      'cagr',
      'compound-interest',
      'recurring-investment',
      'split',
      'rule-of-three',
      'loan-emi',
      'percentage',
    ]);
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[a-z0-9-]+$')));
    }
  });

  test('every tool has a localised title, description and keywords', () {
    for (final t in toolRegistry) {
      expect(t.title(l10n).trim(), isNotEmpty, reason: t.id);
      expect(t.description(l10n).trim(), isNotEmpty, reason: t.id);
      expect(t.keywords(l10n).trim(), isNotEmpty, reason: t.id);
      expect(t.icon, isNotNull);
    }
  });

  test('every category has a name and an icon; empty ones are hidden', () {
    for (final c in usedCategories) {
      expect(c.title(l10n), isNotEmpty);
      expect(c.icon, isNotNull);
    }
    expect(usedCategories.map((c) => c.name), [
      'trading',
      'investing',
      'loans',
      'everyday',
    ]);
  });

  test('toolById finds a tool and returns null for unknown ids', () {
    expect(toolById('loan-emi')?.id, 'loan-emi');
    expect(toolById('nope'), isNull);
    expect(toolById(null), isNull);
  });

  test('search matches title, description and keywords', () {
    final emi = toolById('loan-emi')!;
    expect(emi.matches(l10n, 'instalment'), isTrue);
    expect(emi.matches(l10n, 'repayment'), isTrue);
    expect(emi.matches(l10n, 'mortgage'), isTrue);
    expect(emi.matches(l10n, 'zzz'), isFalse);
    expect(emi.matches(l10n, ''), isTrue);
  });

  test('the new tools are found by their search words', () {
    for (final (id, query) in [
      ('cagr', 'annualised'),
      ('compound-interest', 'fd'),
      ('recurring-investment', 'sip'),
      ('recurring-investment', 'step-up'),
      ('percentage', 'gst'),
    ]) {
      expect(toolById(id)!.matches(l10n, query), isTrue, reason: query);
    }
  });
}
