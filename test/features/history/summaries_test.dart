import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/format/app_number_format.dart';
import 'package:proportions_calculator/core/tools/tool_registry.dart';
import 'package:proportions_calculator/l10n/app_localizations.dart';

final l10n = lookupAppLocalizations(const Locale('en'));
final us = AppNumberFormat.resolve(deviceLocale: 'en-US');

const valid = <String, Map<String, Object>>{
  'price-change': {'start': 100, 'end': 150},
  'average-price': {
    'buys': [
      {'quantity': 100, 'price': 50},
      {'quantity': 50, 'price': 40},
    ],
  },
  'profit-loss': {
    'quantity': 100,
    'entryPrice': 50,
    'exitPrice': 55,
    'tax': 20,
  },
  'position-size': {'account': 10000, 'risk': 1, 'entry': 50, 'stop': 48},
  'split': {'total': 1000},
  'rule-of-three': {'a': 2, 'b': 4, 'c': 5},
  'loan-emi': {'principal': 1000000, 'rate': 8.5, 'tenure': 20},
  'cagr': {'start': 10000, 'end': 25000, 'period': 5},
  'compound-interest': {'amount': 10000, 'rate': 8, 'period': 10},
  'recurring-investment': {
    'monthly': 5000,
    'annualReturn': 12,
    'period': 10,
    'stepUp': 10,
  },
  'percentage': {'mode': 'change', 'x': 18, 'y': 200},
};

const headlines = {
  'price-change': '+50.00%',
  'average-price': '\$46.67 average',
  'profit-loss': '+\$400.00 (+8.00%)',
  'position-size': '50 units',
  'split': '\$1,000 in 3 shares',
  'rule-of-three': 'D = 10',
  'loan-emi': '\$8,678.23 / month',
  'cagr': '+20.11% CAGR',
  'compound-interest': '\$22,196.40',
  'recurring-investment': '\$1,687,163.13',
  'percentage': '236',
};

void main() {
  for (final tool in toolRegistry) {
    test('${tool.id}: a headline when valid, null otherwise', () {
      final s = tool.summarise(tool.createForm(valid[tool.id]), l10n, us);
      expect(s!.headline, headlines[tool.id]);
      expect(s.shareText, endsWith('— Stock & Finance Calculator'));
      expect(tool.summarise(tool.createForm(), l10n, us), isNull);
    });
  }

  String share(String id) {
    final t = toolById(id)!;
    return t.summarise(t.createForm(valid[id]), l10n, us)!.shareText;
  }

  test('loan share text', () {
    expect(share('loan-emi'), '''
Loan instalment (EMI)
Loan amount: \$1,000,000.00
Interest rate: 8.5% per year
Tenure: 20 years
Monthly instalment: \$8,678.23
Total interest: \$1,082,775.76
— Stock & Finance Calculator''');
  });

  test('profit and loss share text', () {
    expect(share('profit-loss'), '''
Profit & loss
Direction: Long (buy → sell)
Quantity: 100
Buy price: \$50.00
Sell price: \$55.00
Total fees: \$0.00
Tax: \$100.00
Net profit: +\$400.00
Return: +8.00%
Break-even sell price: \$50.00
— Stock & Finance Calculator''');
  });

  test('every tool has a case', () {
    expect(valid.keys.toSet(), toolRegistry.map((t) => t.id).toSet());
  });

  test('recurring investment share text with step-up', () {
    expect(share('recurring-investment'), '''
Recurring investment (SIP)
Monthly amount: \$5,000.00
Expected annual return: 12% per year
Period: 10 years
Annual step-up: 10%
When you invest: Start of each month
Future value: \$1,687,163.13
Total invested: \$956,245.48
Estimated gains: \$730,917.65
Final monthly amount: \$11,789.74
— Stock & Finance Calculator''');
  });

  test('percentage add / subtract share text', () {
    expect(share('percentage'), '''
Percentage
Result: 200 plus 18% is 236
Amount added: 36
If 200 already includes +18%: before was 169.49
— Stock & Finance Calculator''');
  });
}
