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
  String get toolAveragePriceTitle => 'Average price';

  @override
  String get toolAveragePriceDescription =>
      'Average cost of several buys, or how much to buy to reach a target average';

  @override
  String get toolAveragePriceKeywords =>
      'average down up cost basis dca buy more shares units';

  @override
  String get toolProfitLossTitle => 'Profit & loss';

  @override
  String get toolProfitLossDescription =>
      'Net profit after fees and tax, return %, and break-even price';

  @override
  String get toolProfitLossKeywords =>
      'profit loss pnl p&l gain return brokerage commission fees break even breakeven trade';

  @override
  String get toolPositionSizeTitle => 'Position size';

  @override
  String get toolPositionSizeDescription =>
      'How many units to buy for a set risk, with risk/reward';

  @override
  String get toolPositionSizeKeywords =>
      'position size sizing risk reward stop loss r multiple money management lot';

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
  String loanHeroSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return 'for $_temp0';
  }

  @override
  String loanHeroSubTotal(String total) {
    return 'total $total';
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
  String get loanStatRatio => 'Interest as % of loan';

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

  @override
  String get moreOptions => 'More options';

  @override
  String get jumpToResult => 'See result';

  @override
  String jumpToResultValue(String value) {
    return 'See result · $value';
  }

  @override
  String unitsCount(num count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted units',
      one: '$formatted unit',
    );
    return '$_temp0';
  }

  @override
  String get unitTogglePercent => 'Percent';

  @override
  String get unitToggleAmount => 'Fixed amount';

  @override
  String get unitToggleAmountShort => 'Amt';

  @override
  String get errorGreaterThanZero => 'Must be greater than 0';

  @override
  String get errorNotNegative => 'Can\'t be below 0';

  @override
  String get errorQuantityRequired => 'Enter a quantity';

  @override
  String get errorPriceRequired => 'Enter a price';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get averageModeBuys => 'Average of buys';

  @override
  String get averageModeTarget => 'Reach a target average';

  @override
  String averageBuyTitle(int number) {
    return 'Buy $number';
  }

  @override
  String get averagePriceLabel => 'Price';

  @override
  String get averageAddBuy => 'Add buy';

  @override
  String averageRemoveBuy(int number) {
    return 'Remove buy $number';
  }

  @override
  String get averageFeesLabel => 'Total fees';

  @override
  String get averageFeesHelper => 'Added to the cost';

  @override
  String get averageHeroLabel => 'Average price';

  @override
  String averageHeroSub(String quantity, String cost) {
    return '$quantity · cost $cost';
  }

  @override
  String get averageStatQuantity => 'Total quantity';

  @override
  String get averageStatCost => 'Total cost (fees included)';

  @override
  String get averageStatRange => 'Price range';

  @override
  String averageRangeValue(String low, String high) {
    return '$low – $high';
  }

  @override
  String averageSemantics(String price, String quantity, String cost) {
    return 'Average price: $price, $quantity, cost $cost';
  }

  @override
  String get averageEmptyBuys =>
      'Enter a quantity and a price for at least one buy';

  @override
  String get averageHeldQuantityLabel => 'Quantity you hold';

  @override
  String get averageHeldAverageLabel => 'Your average price';

  @override
  String get averageNewPriceLabel => 'Price of the new buy';

  @override
  String get averageTargetLabel => 'Target average';

  @override
  String averageErrTargetDown(String low, String high) {
    return 'To average down, the target must be between $low and $high';
  }

  @override
  String averageErrTargetUp(String low, String high) {
    return 'To average up, the target must be between $low and $high';
  }

  @override
  String get averageErrSamePrice =>
      'The new price equals your average, so it can\'t change';

  @override
  String get averageEmptyHeld => 'Enter the quantity you hold';

  @override
  String get averageEmptyAverage => 'Enter your average price';

  @override
  String get averageEmptyNewPrice => 'Enter the price of the new buy';

  @override
  String get averageEmptyTarget => 'Enter the average you want to reach';

  @override
  String get averageTargetHeroLabel => 'To reach your target';

  @override
  String averageTargetHeroValue(num count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buy $formatted units',
      one: 'Buy $formatted unit',
    );
    return '$_temp0';
  }

  @override
  String averageTargetHeroSub(String cost) {
    return 'costs $cost';
  }

  @override
  String averageTargetSemantics(String quantity, String cost) {
    return 'To reach your target: $quantity, $cost';
  }

  @override
  String get averageWholeTitle => 'In whole units';

  @override
  String get averageWholeBuy => 'Buy';

  @override
  String get averageWholeCost => 'Cost';

  @override
  String get averageWholeAverage => 'New average';

  @override
  String get averageStatNewQuantity => 'New total quantity';

  @override
  String get averageStatNewCost => 'New total cost';

  @override
  String get plDirectionLong => 'Long (buy → sell)';

  @override
  String get plDirectionShort => 'Short (sell → buy back)';

  @override
  String get plBuyPriceLabel => 'Buy price';

  @override
  String get plSellPriceLabel => 'Sell price';

  @override
  String get plSellEntryLabel => 'Sell price (entry)';

  @override
  String get plBuyBackLabel => 'Buy-back price (exit)';

  @override
  String get plBuyFeeLabel => 'Buy fee';

  @override
  String get plSellFeeLabel => 'Sell fee';

  @override
  String get plTaxLabel => 'Tax on profit';

  @override
  String get plTaxHelper => 'Applied only when there is a profit';

  @override
  String get plTaxError => 'Tax must be between 0 and 100';

  @override
  String get plHeroProfit => 'Net profit';

  @override
  String get plHeroLoss => 'Net loss';

  @override
  String plHeroSub(String fees) {
    return 'after $fees fees';
  }

  @override
  String plHeroSubTax(String fees, String tax) {
    return 'after $fees fees and $tax tax';
  }

  @override
  String plSemanticsProfit(String amount, String percent) {
    return 'Net profit: $amount, up $percent percent';
  }

  @override
  String plSemanticsLoss(String amount, String percent) {
    return 'Net loss: $amount, down $percent percent';
  }

  @override
  String get plSemanticsFlat => 'Net result: no profit and no loss';

  @override
  String get plStatGross => 'Gross P&L';

  @override
  String get plStatFees => 'Total fees';

  @override
  String get plStatTax => 'Tax';

  @override
  String get plStatBreakEvenSell => 'Break-even sell price';

  @override
  String get plStatBreakEvenBuyBack => 'Break-even buy-back price';

  @override
  String get plStatEntryValue => 'Entry value';

  @override
  String get plStatExitValue => 'Exit value';

  @override
  String get plNoBreakEven =>
      'No break-even price exists: the fees take the whole value';

  @override
  String get plEmptyQuantity => 'Enter a quantity to see the result';

  @override
  String get plEmptyBuy => 'Enter the price you bought at';

  @override
  String get plEmptySell => 'Enter the price you sold at';

  @override
  String get plEmptyBuyBack => 'Enter the price you bought back at';

  @override
  String get psAccountLabel => 'Account size';

  @override
  String get psRiskLabel => 'Risk per trade';

  @override
  String get psRiskPercentName => '% of account';

  @override
  String get psRiskAmountName => 'Amount';

  @override
  String get psEntryLabel => 'Entry price';

  @override
  String get psStopLabel => 'Stop-loss price';

  @override
  String get psTargetLabel => 'Target price (optional)';

  @override
  String get psFractionalLabel => 'Allow fractional units';

  @override
  String get psFractionalHelper => 'Turn on for crypto and forex';

  @override
  String get psNote => 'Fees and slippage are not included.';

  @override
  String get psDirectionLong => 'Long';

  @override
  String get psDirectionShort => 'Short';

  @override
  String psDirectionHelper(String direction) {
    return 'Direction: $direction';
  }

  @override
  String get psRiskPercentError => 'Risk can\'t be more than 100%';

  @override
  String get psStopEqualsEntry => 'The stop-loss can\'t equal the entry price';

  @override
  String get psTargetWrongLong =>
      'For a long position the target must be above the entry price';

  @override
  String get psTargetWrongShort =>
      'For a short position the target must be below the entry price';

  @override
  String get psHeroLabel => 'Position size';

  @override
  String psHeroSub(String value, String risk) {
    return 'position $value · risk $risk';
  }

  @override
  String psSemantics(String units, String value, String risk) {
    return 'Position size: $units, position $value, risk $risk';
  }

  @override
  String get psStatValue => 'Position value';

  @override
  String get psStatPercent => '% of account';

  @override
  String get psStatRisk => 'Actual risk';

  @override
  String get psStatRewardRisk => 'Risk : reward';

  @override
  String psRewardRiskValue(String ratio) {
    return '1 : $ratio';
  }

  @override
  String get psStatProfit => 'Potential profit';

  @override
  String get psWarnLeverage =>
      'Needs more than your account: margin or leverage';

  @override
  String get psZeroUnits => 'Your risk is smaller than one unit\'s risk';

  @override
  String get psEmptyAccount => 'Enter your account size to begin';

  @override
  String get psEmptyRisk => 'Enter how much you will risk per trade';

  @override
  String get psEmptyEntry => 'Enter the entry price';

  @override
  String get psEmptyStop => 'Enter the stop-loss price';

  @override
  String shareLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String shareFooter(String app) {
    return '— $app';
  }

  @override
  String summaryArrow(String from, String to) {
    return '$from → $to';
  }

  @override
  String summaryPair(String first, String second) {
    return '$first · $second';
  }

  @override
  String summaryAverage(String price) {
    return '$price average';
  }

  @override
  String summaryTimes(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String summaryTarget(String target, String price) {
    return 'Target $target · buying at $price';
  }

  @override
  String summaryWithPercent(String amount, String percent) {
    return '$amount ($percent)';
  }

  @override
  String summaryTrade(String quantity, String entry, String exit) {
    return '$quantity × $entry → $exit';
  }

  @override
  String get summaryDirection => 'Direction';

  @override
  String get summaryReturn => 'Return';

  @override
  String get summaryTargetPrice => 'Target price';

  @override
  String summaryPosition(
    String account,
    String risk,
    String entry,
    String stop,
  ) {
    return '$account account · $risk risk · $entry, stop $stop';
  }

  @override
  String summarySplit(String total, int count) {
    return '$total in $count shares';
  }

  @override
  String summaryShare(String name, String percent) {
    return '$name ($percent)';
  }

  @override
  String summaryEquals(String term, String value) {
    return '$term = $value';
  }

  @override
  String summaryPerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String summaryLoan(String amount, String rate, String tenure) {
    return '$amount · $rate · $tenure';
  }

  @override
  String summaryRate(String rate) {
    return '$rate% per year';
  }

  @override
  String summaryYears(num count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted years',
      one: '$formatted year',
    );
    return '$_temp0';
  }

  @override
  String loanHeroSubMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get actionShare => 'Share';

  @override
  String get actionSave => 'Save';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRename => 'Rename';

  @override
  String get actionMoreActions => 'More actions';

  @override
  String get actionCopySummary => 'Copy summary';

  @override
  String get actionSaveCalculation => 'Save calculation';

  @override
  String get actionRemoveSaved => 'Remove from saved';

  @override
  String get saveTitle => 'Save calculation';

  @override
  String get saveNameLabel => 'Name (optional)';

  @override
  String saveHint(String title, String headline) {
    return '$title · $headline';
  }

  @override
  String saveLimit(int count) {
    return 'You have $count saved calculations. Remove one to save another.';
  }

  @override
  String get snackSaved => 'Saved';

  @override
  String get snackDeleted => 'Deleted';

  @override
  String get snackReplaced => 'Inputs replaced';

  @override
  String get historyTitle => 'History';

  @override
  String get historyRecent => 'Recent';

  @override
  String get historySaved => 'Saved';

  @override
  String get historySearchHint => 'Search history';

  @override
  String historyNoMatches(String query) {
    return 'Nothing matches \"$query\"';
  }

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historySeeAll => 'See all';

  @override
  String get historyEmptyRecent => 'No recent calculations yet';

  @override
  String get historyEmptyRecentHint =>
      'Results appear here when you leave a tool';

  @override
  String get historyEmptySaved => 'Nothing saved yet';

  @override
  String get historyEmptySavedHint => 'Tap the bookmark on a result to keep it';

  @override
  String get historyClearRecent => 'Clear recent';

  @override
  String get historyClearTitle => 'Clear recent calculations?';

  @override
  String get historyClearBody => 'Saved items are kept.';

  @override
  String get dataTitle => 'Your data';

  @override
  String get dataRemember => 'Remember inputs';

  @override
  String get dataRememberHint => 'Each tool opens with what you last typed';

  @override
  String get dataRememberOffTitle => 'Stop remembering inputs?';

  @override
  String get dataRememberOffBody =>
      'The inputs stored for every tool will be deleted.';

  @override
  String get dataRememberOffAction => 'Turn off';

  @override
  String get dataKeepHistory => 'Keep history';

  @override
  String get dataKeepHistoryHint =>
      'Off stops recording. Use “Clear recent” to delete what is there';

  @override
  String get dataClearRecent => 'Clear recent calculations';

  @override
  String get dataDeleteAll => 'Delete all app data';

  @override
  String get dataDeleteAllTitle => 'Delete all app data?';

  @override
  String get dataDeleteAllBody =>
      'This removes your settings, pinned tools, saved and recent calculations, and remembered inputs.';

  @override
  String get dataOnDevice =>
      'Stored on this device. Android may include it in your device backup.';

  @override
  String get errorTooLarge => 'These numbers are too large to calculate';

  @override
  String get periodLabel => 'Period';

  @override
  String get periodErrorMin => 'Period must be at least 1 month';

  @override
  String get periodErrorMaxYears => 'Period can\'t be more than 100 years';

  @override
  String get periodErrorMaxMonths => 'Period can\'t be more than 1,200 months';

  @override
  String get errorRateRange => 'Must be between 0 and 100';

  @override
  String get growthTitle => 'Growth over time';

  @override
  String growthSemantics(String first, String last, int count) {
    return 'Growth over time: $first after year 1, $last after year $count';
  }

  @override
  String get growthInvested => 'Invested';

  @override
  String get growthGrowth => 'Growth';

  @override
  String investedDonutSemantics(String invested, String growth) {
    return 'Invested $invested percent, growth $growth percent';
  }

  @override
  String get toolCagrTitle => 'CAGR';

  @override
  String get toolCagrDescription =>
      'Compound annual growth rate between a start and an end value';

  @override
  String get toolCagrKeywords =>
      'growth rate annual return annualised annualized compound annual investment';

  @override
  String get cagrStartLabel => 'Start value';

  @override
  String get cagrEndLabel => 'End value';

  @override
  String cagrHeroSub(String period) {
    return 'per year over $period';
  }

  @override
  String cagrSemantics(String value, String period) {
    return 'CAGR: $value per year over $period';
  }

  @override
  String get cagrStatTotal => 'Total growth';

  @override
  String get cagrStatChange => 'Absolute change';

  @override
  String get cagrStatMultiple => 'Multiple';

  @override
  String get cagrEmptyStart => 'Enter a start value above 0 to begin';

  @override
  String get cagrEmptyEnd => 'Enter an end value';

  @override
  String get cagrEmptyPeriod => 'Enter a period of 1 month to 100 years';

  @override
  String cagrHeadline(String value) {
    return '$value CAGR';
  }

  @override
  String get toolCompoundTitle => 'Compound interest';

  @override
  String get toolCompoundDescription =>
      'What a one-off amount grows to, with interest on interest';

  @override
  String get toolCompoundKeywords =>
      'savings deposit fd fixed deposit future value interest compounding investment';

  @override
  String get compoundAmountLabel => 'Amount invested';

  @override
  String get compoundRateLabel => 'Annual interest rate';

  @override
  String get compoundFrequencyLabel => 'Compounding';

  @override
  String get compoundYearly => 'Yearly';

  @override
  String get compoundHalfYearly => 'Half-yearly';

  @override
  String get compoundQuarterly => 'Quarterly';

  @override
  String get compoundMonthly => 'Monthly';

  @override
  String get compoundDaily => 'Daily (365 a year)';

  @override
  String get compoundHeroLabel => 'Future value';

  @override
  String compoundHeroSub(String period, String rate, String frequency) {
    return 'after $period at $rate% compounded $frequency';
  }

  @override
  String get compoundEveryYearly => 'yearly';

  @override
  String get compoundEveryHalfYearly => 'half-yearly';

  @override
  String get compoundEveryQuarterly => 'quarterly';

  @override
  String get compoundEveryMonthly => 'monthly';

  @override
  String get compoundEveryDaily => 'daily';

  @override
  String get compoundStatInterest => 'Total interest';

  @override
  String get compoundStatEffective => 'Effective annual rate';

  @override
  String get compoundEmptyAmount => 'Enter an amount above 0 to begin';

  @override
  String get compoundEmptyRate =>
      'Enter an interest rate (0 to 100) to continue';

  @override
  String get compoundEmptyPeriod => 'Enter a period of 1 month to 100 years';

  @override
  String get toolSipTitle => 'Recurring investment (SIP)';

  @override
  String get toolSipDescription =>
      'What a monthly investment could grow to, with optional yearly step-up';

  @override
  String get toolSipKeywords =>
      'sip monthly investment step-up stepup mutual fund savings plan recurring';

  @override
  String get sipMonthlyLabel => 'Monthly amount';

  @override
  String get sipRateLabel => 'Expected annual return';

  @override
  String get sipStepUpLabel => 'Annual step-up';

  @override
  String get sipStepUpHelper =>
      'The monthly amount grows by this every 12 months';

  @override
  String get sipLumpLabel => 'One-off amount at the start';

  @override
  String get sipTimingStart => 'Start of each month';

  @override
  String get sipTimingEnd => 'End of each month';

  @override
  String get sipTimingLabel => 'When you invest';

  @override
  String get sipNote =>
      'Returns are compounded monthly (annual rate ÷ 12) and are not guaranteed.';

  @override
  String get sipHeroLabel => 'Future value';

  @override
  String sipHeroSub(String period) {
    return 'after $period';
  }

  @override
  String get sipStatInvested => 'Total invested';

  @override
  String get sipStatGains => 'Estimated gains';

  @override
  String get sipStatFinal => 'Final monthly amount';

  @override
  String get sipEmptyMonthly => 'Enter a monthly amount above 0 to begin';

  @override
  String get sipEmptyRate => 'Enter an expected return (0 to 100) to continue';

  @override
  String get sipEmptyPeriod => 'Enter a period of 1 month to 100 years';

  @override
  String get sipEmptyOptions =>
      'Check the step-up and one-off amount under More options';

  @override
  String sipPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String get toolPercentageTitle => 'Percentage';

  @override
  String get toolPercentageDescription =>
      'X% of a number, what % one is of another, or add and take off a %';

  @override
  String get toolPercentageKeywords =>
      'percent discount tax vat gst tip markup sale';

  @override
  String get pctModeOf => 'X% of Y';

  @override
  String get pctModeAs => 'X as % of Y';

  @override
  String get pctModeChangeName => 'Add or subtract X%';

  @override
  String get pctModeChange => 'Y ± X%';

  @override
  String get pctAdd => '+ Add';

  @override
  String get pctSubtract => '− Subtract';

  @override
  String get pctPercentLabel => 'Percent (X)';

  @override
  String get pctNumberLabel => 'Number (Y)';

  @override
  String get pctPartLabel => 'Number (X)';

  @override
  String get pctWholeLabel => 'Of number (Y)';

  @override
  String get pctBaseLabel => 'Amount (Y)';

  @override
  String get pctResultLabel => 'Result';

  @override
  String get pctPercentResultLabel => 'Percentage';

  @override
  String pctSentenceOf(String x, String y, String result) {
    return '$x% of $y is $result';
  }

  @override
  String pctSentenceAs(String x, String y, String result) {
    return '$x is $result of $y';
  }

  @override
  String pctSentenceAdd(String x, String y, String result) {
    return '$y plus $x% is $result';
  }

  @override
  String pctSentenceSubtract(String x, String y, String result) {
    return '$y minus $x% is $result';
  }

  @override
  String get pctStatAdded => 'Amount added';

  @override
  String get pctStatTaken => 'Amount taken off';

  @override
  String pctReverseAdd(String x, String y) {
    return 'If $y already includes +$x%';
  }

  @override
  String pctReverseSubtract(String x, String y) {
    return 'If $y is after −$x%';
  }

  @override
  String pctReverseValue(String value) {
    return 'before was $value';
  }

  @override
  String get pctEmptyPercent => 'Enter a percent (X)';

  @override
  String get pctEmptyNumber => 'Enter a number (Y)';

  @override
  String get pctEmptyPart => 'Enter a number (X)';

  @override
  String get pctEmptyWhole => 'Enter a number (Y) to compare with';

  @override
  String get pctEmptyAmount => 'Enter an amount (Y)';

  @override
  String get pctZeroWhole => 'Y can\'t be 0: nothing is a percentage of zero';

  @override
  String get pctOverHundred => 'You can\'t take off more than 100%';

  @override
  String get pctEmptyNegative => 'Amount and percent can\'t be below 0 here';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get privacyEffective => 'Effective date: 14 December 2026';

  @override
  String get privacyIntro =>
      'This policy covers the Stock & Finance Calculator app for Android. In short: your data stays on your device, and the developer does not receive any of it.';

  @override
  String get privacyCollectHeading => 'What the app collects';

  @override
  String get privacyCollectBody =>
      'Nothing is collected by the developer. There is no account, no advertising and no analytics. The app has no network access: it does not ask for the internet permission.';

  @override
  String get privacyStoreHeading => 'What is stored on your device';

  @override
  String get privacyStoreBody =>
      'Your inputs, calculation history, saved calculations, favourites and settings are stored on your device, so the app can show them again.';

  @override
  String get privacyBackupHeading => 'Android backup';

  @override
  String get privacyBackupBody =>
      'If backup is turned on for your device, Android Auto Backup may copy this data to your Google account. Google handles that copy under its own terms, and the developer cannot read it.';

  @override
  String get privacyShareHeading => 'Sharing and copying';

  @override
  String get privacyShareBody =>
      'A result leaves the app only when you tap Share or Copy. Share opens the Android share sheet and you choose where it goes. Copy puts the text on your clipboard.';

  @override
  String get privacyDeleteHeading => 'Deleting your data';

  @override
  String get privacyDeleteBody =>
      'In the app, open Settings, then Your data, then Delete all app data. Uninstalling the app also removes it from your device. A copy in an Android backup is managed in your Google account.';

  @override
  String get privacyChangesHeading => 'Changes to this policy';

  @override
  String get privacyChangesBody =>
      'If the app changes how it handles data, this policy will be updated with a new effective date.';

  @override
  String get privacyContactHeading => 'Contact';

  @override
  String get privacyContactBody =>
      'Questions about this policy: [OWNER CONTACT EMAIL]';
}
