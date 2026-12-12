// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsNumbersCurrency => 'Numbers & currency';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String get currencyAuto => 'Auto';

  @override
  String get currencyNone => 'None';

  @override
  String currencyAutoValue(String code) {
    return 'Auto ($code)';
  }

  @override
  String get currencyNoneValue => 'None (no symbol)';

  @override
  String get currencySearchHint => 'Search currency';

  @override
  String get currencyNoResults => 'No matching currency';

  @override
  String get settingsNumberFormat => 'Number format';

  @override
  String get numberFormatAuto => 'Auto (device)';

  @override
  String numberFormatAutoValue(String example) {
    return 'Auto ($example)';
  }

  @override
  String get settingsDecimals => 'Decimal places';

  @override
  String get decimalsAuto => 'Auto (currency standard)';

  @override
  String decimalsAutoValue(int count) {
    return 'Auto ($count)';
  }

  @override
  String settingsPreview(String sample) {
    return 'Preview: $sample';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicences => 'Open-source licences';

  @override
  String get aboutPrivacy =>
      'All calculations happen on your device. No data is collected.';

  @override
  String get settingsGallery => 'Component gallery';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCopied => 'Copied';

  @override
  String actionCopyValue(String label) {
    return 'Copy $label';
  }

  @override
  String get actionClear => 'Clear';

  @override
  String get actionClose => 'Close';

  @override
  String errorMin(String min) {
    return 'Must be at least $min';
  }

  @override
  String errorMax(String max) {
    return 'Must be at most $max';
  }

  @override
  String get errorNotNumber => 'That isn\'t a number';

  @override
  String get emptyStateHint => 'Enter values to see the result';

  @override
  String get changeUp => 'Up';

  @override
  String get changeDown => 'Down';

  @override
  String get changeFlat => 'No change';

  @override
  String get messageInfo => 'Information';

  @override
  String get messageWarning => 'Warning';

  @override
  String get messageError => 'Error';

  @override
  String chartShare(String label, String percent) {
    return '$label: $percent';
  }

  @override
  String get homeTitle => 'Calculators';

  @override
  String get homeHeadline => 'What do you want to work out?';

  @override
  String get searchHint => 'Search calculators';

  @override
  String searchNoMatches(String query) {
    return 'No calculators match \"$query\"';
  }

  @override
  String get favouritesTitle => 'Pinned';

  @override
  String get categoryAll => 'All';

  @override
  String get favouriteAdd => 'Add to favourites';

  @override
  String get favouriteRemove => 'Remove from favourites';

  @override
  String get categoryTrading => 'Trading';

  @override
  String get categoryInvesting => 'Investing';

  @override
  String get categoryLoans => 'Loans';

  @override
  String get categoryEveryday => 'Everyday';

  @override
  String get toolPriceChangeTitle => 'Price change';

  @override
  String get toolPriceChangeDescription =>
      '% change between two prices, or the price after a % move';

  @override
  String get toolPriceChangeKeywords =>
      'percent percentage stock gain loss return increase decrease target';

  @override
  String get toolSplitTitle => 'Split an amount';

  @override
  String get toolSplitDescription => 'Divide a total by percentages or ratios';

  @override
  String get toolSplitKeywords =>
      'share divide allocate ratio percentage portion';

  @override
  String get toolRuleOfThreeTitle => 'Rule of three';

  @override
  String get toolRuleOfThreeDescription =>
      'Solve A : B = C : D for the missing value';

  @override
  String get toolRuleOfThreeKeywords =>
      'proportion ratio cross multiply direct inverse';

  @override
  String get toolLoanEmiTitle => 'Loan instalment (EMI)';

  @override
  String get toolLoanEmiDescription =>
      'Monthly payment, total interest and repayment schedule';

  @override
  String get toolLoanEmiKeywords =>
      'emi mortgage payment interest amortisation amortization schedule';

  @override
  String get numberStyleAuto => 'Device default';

  @override
  String get numberStyleUs => 'US / UK';

  @override
  String get numberStyleIndian => 'Indian';

  @override
  String get numberStyleGerman => 'German / European';

  @override
  String get numberStyleFrench => 'French';

  @override
  String get numberStyleSwiss => 'Swiss';

  @override
  String get actionReset => 'Reset';

  @override
  String get inputsTitle => 'Inputs';

  @override
  String get priceChangeModeCompare => 'Compare prices';

  @override
  String get priceChangeModePercent => 'Apply a % change';

  @override
  String get priceChangeStartLabel => 'Start price';

  @override
  String get priceChangeEndLabel => 'End price';

  @override
  String get priceChangePercentLabel => '% change';

  @override
  String get priceChangeStartError => 'Start price must be greater than 0';

  @override
  String get priceChangeEndError => 'End price can\'t be below 0';

  @override
  String get priceChangePercentError => '% can\'t be below −100';

  @override
  String get priceChangeHeroChange => 'Change';

  @override
  String get priceChangeHeroNewPrice => 'New price';

  @override
  String priceChangeFromTo(String start, String end) {
    return 'from $start to $end';
  }

  @override
  String get priceChangeStatChange => 'Change in price';

  @override
  String get priceChangeStatMultiplier => 'Multiplier';

  @override
  String get priceChangeStatRecovery => 'To get back to start';

  @override
  String priceChangeSemanticsUp(String percent) {
    return 'Change: up $percent percent';
  }

  @override
  String priceChangeSemanticsDown(String percent) {
    return 'Change: down $percent percent';
  }

  @override
  String get priceChangeSemanticsFlat => 'Change: no change';

  @override
  String priceChangeSemanticsNewPrice(String price, String direction) {
    return 'New price: $price, $direction';
  }

  @override
  String priceChangeDirectionUp(String percent) {
    return 'up $percent percent';
  }

  @override
  String priceChangeDirectionDown(String percent) {
    return 'down $percent percent';
  }

  @override
  String get priceChangeDirectionFlat => 'unchanged';

  @override
  String get priceChangeEmptyStart => 'Enter a start price above 0 to begin';

  @override
  String get priceChangeEmptyEnd => 'Enter an end price to see the change';

  @override
  String get priceChangeEmptyPercent =>
      'Enter a % change (−100 or more) to see the new price';

  @override
  String get priceChangeEmptyHuge => 'These numbers are too large to calculate';

  @override
  String get splitModePercent => 'By percentage';

  @override
  String get splitModeRatio => 'By ratio';

  @override
  String get splitTotalLabel => 'Total amount';

  @override
  String get splitTotalError => 'Total must be greater than 0';

  @override
  String get splitSharesTitle => 'Shares';

  @override
  String splitShareDefaultName(int number) {
    return 'Share $number';
  }

  @override
  String splitShareNameLabel(int number) {
    return 'Name of share $number';
  }

  @override
  String get splitPercentLabel => 'Percent';

  @override
  String get splitRatioLabel => 'Ratio part';

  @override
  String get splitPartsSuffix => 'parts';

  @override
  String splitRemoveShare(String name) {
    return 'Remove $name';
  }

  @override
  String get splitAddShare => 'Add share';

  @override
  String get splitEqually => 'Split equally';

  @override
  String splitAllocated(String allocated) {
    return 'Allocated $allocated of 100%';
  }

  @override
  String splitLeft(String percent) {
    return '$percent left to allocate';
  }

  @override
  String splitOver(String percent) {
    return 'Over by $percent';
  }

  @override
  String get splitAddToLast => 'Add to last share';

  @override
  String get splitUnallocated => 'Unallocated';

  @override
  String get splitResultTitle => 'Result';

  @override
  String get splitEmptyTotal => 'Enter a total amount above 0 to see the split';

  @override
  String get splitEmptyShares => 'Enter a value for at least one share';

  @override
  String get splitEmptyOver =>
      'Your shares add up to more than 100%. Reduce them to see the chart.';

  @override
  String splitChartSemantics(String total, int count) {
    return 'Split of $total into $count shares';
  }

  @override
  String splitShareAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String get ruleHelp =>
      'Fill in any three values. The empty one is calculated.';

  @override
  String get ruleTermA => 'A';

  @override
  String get ruleTermB => 'B';

  @override
  String get ruleTermC => 'C';

  @override
  String get ruleTermD => 'D';

  @override
  String ruleTermSolved(String term) {
    return '$term (solved)';
  }

  @override
  String ruleHeroLabel(String term) {
    return '$term =';
  }

  @override
  String ruleHeroSemantics(String term, String value) {
    return '$term equals $value';
  }

  @override
  String ruleProportion(String a, String b, String c, String d) {
    return '$a : $b = $c : $d';
  }

  @override
  String get ruleHowTitle => 'How it\'s solved';

  @override
  String ruleSolvedLine(
    String term,
    String x,
    String y,
    String z,
    String xv,
    String yv,
    String zv,
  ) {
    return '$term = $x × $y ÷ $z = $xv × $yv ÷ $zv';
  }

  @override
  String get ruleStatRatio => 'Ratio A : B';

  @override
  String get ruleStatScale => 'Scale factor';

  @override
  String ruleRatioValue(String a, String b) {
    return '$a : $b';
  }

  @override
  String get ruleAllFilled =>
      'All four values are filled. Clear one to solve for it.';

  @override
  String ruleDivideByZero(String term) {
    return 'Can\'t solve: this would divide by zero. $term is 0.';
  }

  @override
  String get ruleTooLarge => 'These numbers are too large to calculate';

  @override
  String ruleEmptyMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more values',
      one: 'one more value',
    );
    return 'Fill in $_temp0 to solve';
  }

  @override
  String get loanPrincipalLabel => 'Loan amount';

  @override
  String get loanPrincipalError => 'Loan amount must be greater than 0';

  @override
  String get loanRateLabel => 'Interest rate';

  @override
  String get loanRateSuffix => '% per year';

  @override
  String get loanRateError => 'Rate can\'t be more than 100%';

  @override
  String get loanTenureLabel => 'Tenure';

  @override
  String get loanUnitYears => 'Years';

  @override
  String get loanUnitMonths => 'Months';

  @override
  String loanTenureAsMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '= $_temp0';
  }

  @override
  String loanTenureAsYears(String years) {
    return '= $years years';
  }

  @override
  String get loanTenureErrorMin => 'Tenure must be at least 1 month';

  @override
  String get loanTenureErrorMaxYears => 'Tenure can\'t be more than 50 years';

  @override
  String get loanTenureErrorMaxMonths =>
      'Tenure can\'t be more than 600 months';

  @override
  String get loanMoreOptions => 'More options';

  @override
  String get loanStartToggle => 'Show real dates in the schedule';

  @override
  String get loanStartMonth => 'Start month';

  @override
  String get loanStartYear => 'Start year';

  @override
  String get loanStartHelp => 'The month of the first instalment.';

  @override
  String get loanEmptyPrincipal => 'Enter a loan amount above 0 to begin';

  @override
  String get loanEmptyRate => 'Enter an interest rate (0 to 100) to continue';

  @override
  String get loanEmptyTenure => 'Enter a tenure to see the instalment';

  @override
  String get loanHeroLabel => 'Monthly instalment';

  @override
  String loanHeroSub(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return 'for $_temp0 · total $total';
  }

  @override
  String loanDonutSemantics(String principal, String interest) {
    return 'Principal $principal percent, interest $interest percent';
  }

  @override
  String get loanBalanceTitle => 'Balance over time';

  @override
  String get loanBalanceStart => 'Year 1';

  @override
  String loanBalanceEnd(int count) {
    return 'Year $count';
  }

  @override
  String loanBalanceSemantics(String start, String end, int count) {
    return 'Balance over time: $start at the start, $end after year $count';
  }

  @override
  String loanChartSemantics(String principal, String interest) {
    return 'Principal $principal, interest $interest';
  }

  @override
  String get loanLegendPrincipal => 'Principal';

  @override
  String get loanLegendInterest => 'Interest';

  @override
  String get loanStatInterest => 'Total interest';

  @override
  String get loanStatPayable => 'Total payable';

  @override
  String get loanStatRatio => 'Interest vs loan';

  @override
  String loanStatRatioValue(String percent) {
    return '$percent of the loan amount';
  }

  @override
  String loanLastInstalment(String amount) {
    return 'Last instalment: $amount';
  }

  @override
  String get scheduleTitle => 'Repayment schedule';

  @override
  String get scheduleYearly => 'Yearly';

  @override
  String get scheduleMonthly => 'Monthly';

  @override
  String get scheduleColYear => 'Year';

  @override
  String get scheduleColMonth => 'Month';

  @override
  String get scheduleColPrincipal => 'Principal';

  @override
  String get scheduleColInterest => 'Interest';

  @override
  String get scheduleColBalance => 'Balance';

  @override
  String scheduleMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String schedulePrincipalValue(String amount) {
    return 'Principal $amount';
  }

  @override
  String scheduleInterestValue(String amount) {
    return 'Interest $amount';
  }

  @override
  String scheduleBalanceValue(String amount) {
    return 'Balance $amount';
  }

  @override
  String scheduleRowSemantics(
    String label,
    String principal,
    String interest,
    String balance,
  ) {
    return '$label: principal $principal, interest $interest, balance $balance';
  }

  @override
  String get scheduleShowMonths => 'Show months';

  @override
  String get scheduleHideMonths => 'Hide months';
}
