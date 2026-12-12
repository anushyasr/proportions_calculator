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
  String get searchHint => 'Search calculators';

  @override
  String searchNoMatches(String query) {
    return 'No calculators match \"$query\"';
  }

  @override
  String get favouritesTitle => 'Favourites';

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
}
