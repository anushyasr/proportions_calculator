import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Title of the settings screen and its entry-point button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section heading for theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings section heading.
  ///
  /// In en, this message translates to:
  /// **'Numbers & currency'**
  String get settingsNumbersCurrency;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;

  /// No description provided for @currencyAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get currencyAuto;

  /// No description provided for @currencyNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get currencyNone;

  /// Currency setting when it follows the device region.
  ///
  /// In en, this message translates to:
  /// **'Auto ({code})'**
  String currencyAutoValue(String code);

  /// No description provided for @currencyNoneValue.
  ///
  /// In en, this message translates to:
  /// **'None (no symbol)'**
  String get currencyNoneValue;

  /// No description provided for @currencySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search currency'**
  String get currencySearchHint;

  /// No description provided for @currencyNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching currency'**
  String get currencyNoResults;

  /// No description provided for @settingsNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Number format'**
  String get settingsNumberFormat;

  /// No description provided for @numberFormatAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (device)'**
  String get numberFormatAuto;

  /// Number format setting when it follows the device locale.
  ///
  /// In en, this message translates to:
  /// **'Auto ({example})'**
  String numberFormatAutoValue(String example);

  /// No description provided for @settingsDecimals.
  ///
  /// In en, this message translates to:
  /// **'Decimal places'**
  String get settingsDecimals;

  /// No description provided for @decimalsAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (currency standard)'**
  String get decimalsAuto;

  /// Decimal places setting when it follows the currency.
  ///
  /// In en, this message translates to:
  /// **'Auto ({count})'**
  String decimalsAutoValue(int count);

  /// Live preview line under the number settings.
  ///
  /// In en, this message translates to:
  /// **'Preview: {sample}'**
  String settingsPreview(String sample);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// App version line in About.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicences;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'All calculations happen on your device. No data is collected.'**
  String get aboutPrivacy;

  /// Debug-only entry in settings.
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get settingsGallery;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get actionCopied;

  /// Accessibility label of a copy button.
  ///
  /// In en, this message translates to:
  /// **'Copy {label}'**
  String actionCopyValue(String label);

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @errorMin.
  ///
  /// In en, this message translates to:
  /// **'Must be at least {min}'**
  String errorMin(String min);

  /// No description provided for @errorMax.
  ///
  /// In en, this message translates to:
  /// **'Must be at most {max}'**
  String errorMax(String max);

  /// Shown when pasted text contains no number.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a number'**
  String get errorNotNumber;

  /// No description provided for @emptyStateHint.
  ///
  /// In en, this message translates to:
  /// **'Enter values to see the result'**
  String get emptyStateHint;

  /// Accessibility label of the arrow in a gain badge.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get changeUp;

  /// Accessibility label of the arrow in a loss badge.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get changeDown;

  /// Accessibility label of a zero-change badge.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get changeFlat;

  /// No description provided for @messageInfo.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get messageInfo;

  /// No description provided for @messageWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get messageWarning;

  /// No description provided for @messageError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get messageError;

  /// Accessibility label of a donut chart segment.
  ///
  /// In en, this message translates to:
  /// **'{label}: {percent}'**
  String chartShare(String label, String percent);

  /// Title of the home screen. The brand name is decided later.
  ///
  /// In en, this message translates to:
  /// **'Calculators'**
  String get homeTitle;

  /// Large headline at the top of the home screen.
  ///
  /// In en, this message translates to:
  /// **'What do you want to work out?'**
  String get homeHeadline;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search calculators'**
  String get searchHint;

  /// Shown when the search finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No calculators match \"{query}\"'**
  String searchNoMatches(String query);

  /// Section of favourite tools on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get favouritesTitle;

  /// Home filter chip that shows every category.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @favouriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get favouriteAdd;

  /// No description provided for @favouriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get favouriteRemove;

  /// No description provided for @categoryTrading.
  ///
  /// In en, this message translates to:
  /// **'Trading'**
  String get categoryTrading;

  /// No description provided for @categoryInvesting.
  ///
  /// In en, this message translates to:
  /// **'Investing'**
  String get categoryInvesting;

  /// No description provided for @categoryLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get categoryLoans;

  /// No description provided for @categoryEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get categoryEveryday;

  /// No description provided for @toolPriceChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Price change'**
  String get toolPriceChangeTitle;

  /// No description provided for @toolPriceChangeDescription.
  ///
  /// In en, this message translates to:
  /// **'% change between two prices, or the price after a % move'**
  String get toolPriceChangeDescription;

  /// Extra search words, separated by spaces.
  ///
  /// In en, this message translates to:
  /// **'percent percentage stock gain loss return increase decrease target'**
  String get toolPriceChangeKeywords;

  /// No description provided for @toolSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split an amount'**
  String get toolSplitTitle;

  /// No description provided for @toolSplitDescription.
  ///
  /// In en, this message translates to:
  /// **'Divide a total by percentages or ratios'**
  String get toolSplitDescription;

  /// No description provided for @toolSplitKeywords.
  ///
  /// In en, this message translates to:
  /// **'share divide allocate ratio percentage portion'**
  String get toolSplitKeywords;

  /// No description provided for @toolRuleOfThreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule of three'**
  String get toolRuleOfThreeTitle;

  /// No description provided for @toolRuleOfThreeDescription.
  ///
  /// In en, this message translates to:
  /// **'Solve A : B = C : D for the missing value'**
  String get toolRuleOfThreeDescription;

  /// No description provided for @toolRuleOfThreeKeywords.
  ///
  /// In en, this message translates to:
  /// **'proportion ratio cross multiply direct inverse'**
  String get toolRuleOfThreeKeywords;

  /// No description provided for @toolLoanEmiTitle.
  ///
  /// In en, this message translates to:
  /// **'Loan instalment (EMI)'**
  String get toolLoanEmiTitle;

  /// No description provided for @toolLoanEmiDescription.
  ///
  /// In en, this message translates to:
  /// **'Monthly payment, total interest and repayment schedule'**
  String get toolLoanEmiDescription;

  /// No description provided for @toolLoanEmiKeywords.
  ///
  /// In en, this message translates to:
  /// **'emi mortgage payment interest amortisation amortization schedule'**
  String get toolLoanEmiKeywords;

  /// No description provided for @toolAveragePriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Average price'**
  String get toolAveragePriceTitle;

  /// No description provided for @toolAveragePriceDescription.
  ///
  /// In en, this message translates to:
  /// **'Average cost of several buys, or how much to buy to reach a target average'**
  String get toolAveragePriceDescription;

  /// Extra search words, separated by spaces.
  ///
  /// In en, this message translates to:
  /// **'average down up cost basis dca buy more shares units'**
  String get toolAveragePriceKeywords;

  /// No description provided for @toolProfitLossTitle.
  ///
  /// In en, this message translates to:
  /// **'Profit & loss'**
  String get toolProfitLossTitle;

  /// No description provided for @toolProfitLossDescription.
  ///
  /// In en, this message translates to:
  /// **'Net profit after fees and tax, return %, and break-even price'**
  String get toolProfitLossDescription;

  /// Extra search words, separated by spaces.
  ///
  /// In en, this message translates to:
  /// **'profit loss pnl p&l gain return brokerage commission fees break even breakeven trade'**
  String get toolProfitLossKeywords;

  /// No description provided for @toolPositionSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Position size'**
  String get toolPositionSizeTitle;

  /// No description provided for @toolPositionSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'How many units to buy for a set risk, with risk/reward'**
  String get toolPositionSizeDescription;

  /// Extra search words, separated by spaces.
  ///
  /// In en, this message translates to:
  /// **'position size sizing risk reward stop loss r multiple money management lot'**
  String get toolPositionSizeKeywords;

  /// No description provided for @numberStyleAuto.
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get numberStyleAuto;

  /// No description provided for @numberStyleUs.
  ///
  /// In en, this message translates to:
  /// **'US / UK'**
  String get numberStyleUs;

  /// No description provided for @numberStyleIndian.
  ///
  /// In en, this message translates to:
  /// **'Indian'**
  String get numberStyleIndian;

  /// No description provided for @numberStyleGerman.
  ///
  /// In en, this message translates to:
  /// **'German / European'**
  String get numberStyleGerman;

  /// No description provided for @numberStyleFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get numberStyleFrench;

  /// No description provided for @numberStyleSwiss.
  ///
  /// In en, this message translates to:
  /// **'Swiss'**
  String get numberStyleSwiss;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @inputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get inputsTitle;

  /// No description provided for @priceChangeModeCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare prices'**
  String get priceChangeModeCompare;

  /// No description provided for @priceChangeModePercent.
  ///
  /// In en, this message translates to:
  /// **'Apply a % change'**
  String get priceChangeModePercent;

  /// No description provided for @priceChangeStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start price'**
  String get priceChangeStartLabel;

  /// No description provided for @priceChangeEndLabel.
  ///
  /// In en, this message translates to:
  /// **'End price'**
  String get priceChangeEndLabel;

  /// No description provided for @priceChangePercentLabel.
  ///
  /// In en, this message translates to:
  /// **'% change'**
  String get priceChangePercentLabel;

  /// No description provided for @priceChangeStartError.
  ///
  /// In en, this message translates to:
  /// **'Start price must be greater than 0'**
  String get priceChangeStartError;

  /// No description provided for @priceChangeEndError.
  ///
  /// In en, this message translates to:
  /// **'End price can\'t be below 0'**
  String get priceChangeEndError;

  /// No description provided for @priceChangePercentError.
  ///
  /// In en, this message translates to:
  /// **'% can\'t be below −100'**
  String get priceChangePercentError;

  /// No description provided for @priceChangeHeroChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get priceChangeHeroChange;

  /// No description provided for @priceChangeHeroNewPrice.
  ///
  /// In en, this message translates to:
  /// **'New price'**
  String get priceChangeHeroNewPrice;

  /// No description provided for @priceChangeFromTo.
  ///
  /// In en, this message translates to:
  /// **'from {start} to {end}'**
  String priceChangeFromTo(String start, String end);

  /// No description provided for @priceChangeStatChange.
  ///
  /// In en, this message translates to:
  /// **'Change in price'**
  String get priceChangeStatChange;

  /// No description provided for @priceChangeStatMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Multiplier'**
  String get priceChangeStatMultiplier;

  /// No description provided for @priceChangeStatRecovery.
  ///
  /// In en, this message translates to:
  /// **'To get back to start'**
  String get priceChangeStatRecovery;

  /// Screen-reader text of the hero result.
  ///
  /// In en, this message translates to:
  /// **'Change: up {percent} percent'**
  String priceChangeSemanticsUp(String percent);

  /// No description provided for @priceChangeSemanticsDown.
  ///
  /// In en, this message translates to:
  /// **'Change: down {percent} percent'**
  String priceChangeSemanticsDown(String percent);

  /// No description provided for @priceChangeSemanticsFlat.
  ///
  /// In en, this message translates to:
  /// **'Change: no change'**
  String get priceChangeSemanticsFlat;

  /// No description provided for @priceChangeSemanticsNewPrice.
  ///
  /// In en, this message translates to:
  /// **'New price: {price}, {direction}'**
  String priceChangeSemanticsNewPrice(String price, String direction);

  /// No description provided for @priceChangeDirectionUp.
  ///
  /// In en, this message translates to:
  /// **'up {percent} percent'**
  String priceChangeDirectionUp(String percent);

  /// No description provided for @priceChangeDirectionDown.
  ///
  /// In en, this message translates to:
  /// **'down {percent} percent'**
  String priceChangeDirectionDown(String percent);

  /// No description provided for @priceChangeDirectionFlat.
  ///
  /// In en, this message translates to:
  /// **'unchanged'**
  String get priceChangeDirectionFlat;

  /// No description provided for @priceChangeEmptyStart.
  ///
  /// In en, this message translates to:
  /// **'Enter a start price above 0 to begin'**
  String get priceChangeEmptyStart;

  /// No description provided for @priceChangeEmptyEnd.
  ///
  /// In en, this message translates to:
  /// **'Enter an end price to see the change'**
  String get priceChangeEmptyEnd;

  /// No description provided for @priceChangeEmptyPercent.
  ///
  /// In en, this message translates to:
  /// **'Enter a % change (−100 or more) to see the new price'**
  String get priceChangeEmptyPercent;

  /// No description provided for @splitModePercent.
  ///
  /// In en, this message translates to:
  /// **'By percentage'**
  String get splitModePercent;

  /// No description provided for @splitModeRatio.
  ///
  /// In en, this message translates to:
  /// **'By ratio'**
  String get splitModeRatio;

  /// No description provided for @splitTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get splitTotalLabel;

  /// No description provided for @splitTotalError.
  ///
  /// In en, this message translates to:
  /// **'Total must be greater than 0'**
  String get splitTotalError;

  /// No description provided for @splitSharesTitle.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get splitSharesTitle;

  /// No description provided for @splitShareDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Share {number}'**
  String splitShareDefaultName(int number);

  /// No description provided for @splitShareNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name of share {number}'**
  String splitShareNameLabel(int number);

  /// No description provided for @splitPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get splitPercentLabel;

  /// No description provided for @splitRatioLabel.
  ///
  /// In en, this message translates to:
  /// **'Ratio part'**
  String get splitRatioLabel;

  /// No description provided for @splitPartsSuffix.
  ///
  /// In en, this message translates to:
  /// **'parts'**
  String get splitPartsSuffix;

  /// Accessibility label of the remove button of a share.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String splitRemoveShare(String name);

  /// No description provided for @splitAddShare.
  ///
  /// In en, this message translates to:
  /// **'Add share'**
  String get splitAddShare;

  /// No description provided for @splitEqually.
  ///
  /// In en, this message translates to:
  /// **'Split equally'**
  String get splitEqually;

  /// No description provided for @splitAllocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated {allocated} of 100%'**
  String splitAllocated(String allocated);

  /// No description provided for @splitLeft.
  ///
  /// In en, this message translates to:
  /// **'{percent} left to allocate'**
  String splitLeft(String percent);

  /// No description provided for @splitOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {percent}'**
  String splitOver(String percent);

  /// No description provided for @splitAddToLast.
  ///
  /// In en, this message translates to:
  /// **'Add to last share'**
  String get splitAddToLast;

  /// No description provided for @splitUnallocated.
  ///
  /// In en, this message translates to:
  /// **'Unallocated'**
  String get splitUnallocated;

  /// No description provided for @splitResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get splitResultTitle;

  /// No description provided for @splitEmptyTotal.
  ///
  /// In en, this message translates to:
  /// **'Enter a total amount above 0 to see the split'**
  String get splitEmptyTotal;

  /// No description provided for @splitEmptyShares.
  ///
  /// In en, this message translates to:
  /// **'Enter a value for at least one share'**
  String get splitEmptyShares;

  /// No description provided for @splitEmptyOver.
  ///
  /// In en, this message translates to:
  /// **'Your shares add up to more than 100%. Reduce them to see the chart.'**
  String get splitEmptyOver;

  /// No description provided for @splitChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Split of {total} into {count} shares'**
  String splitChartSemantics(String total, int count);

  /// Accessibility label of a computed share amount.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}'**
  String splitShareAmount(String name, String amount);

  /// No description provided for @ruleHelp.
  ///
  /// In en, this message translates to:
  /// **'Fill in any three values. The empty one is calculated.'**
  String get ruleHelp;

  /// No description provided for @ruleTermA.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get ruleTermA;

  /// No description provided for @ruleTermB.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get ruleTermB;

  /// No description provided for @ruleTermC.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get ruleTermC;

  /// No description provided for @ruleTermD.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get ruleTermD;

  /// No description provided for @ruleTermSolved.
  ///
  /// In en, this message translates to:
  /// **'{term} (solved)'**
  String ruleTermSolved(String term);

  /// No description provided for @ruleHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'{term} ='**
  String ruleHeroLabel(String term);

  /// No description provided for @ruleHeroSemantics.
  ///
  /// In en, this message translates to:
  /// **'{term} equals {value}'**
  String ruleHeroSemantics(String term, String value);

  /// No description provided for @ruleProportion.
  ///
  /// In en, this message translates to:
  /// **'{a} : {b} = {c} : {d}'**
  String ruleProportion(String a, String b, String c, String d);

  /// No description provided for @ruleHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it\'s solved'**
  String get ruleHowTitle;

  /// No description provided for @ruleSolvedLine.
  ///
  /// In en, this message translates to:
  /// **'{term} = {x} × {y} ÷ {z} = {xv} × {yv} ÷ {zv}'**
  String ruleSolvedLine(
    String term,
    String x,
    String y,
    String z,
    String xv,
    String yv,
    String zv,
  );

  /// No description provided for @ruleStatRatio.
  ///
  /// In en, this message translates to:
  /// **'Ratio A : B'**
  String get ruleStatRatio;

  /// No description provided for @ruleStatScale.
  ///
  /// In en, this message translates to:
  /// **'Scale factor'**
  String get ruleStatScale;

  /// No description provided for @ruleRatioValue.
  ///
  /// In en, this message translates to:
  /// **'{a} : {b}'**
  String ruleRatioValue(String a, String b);

  /// No description provided for @ruleAllFilled.
  ///
  /// In en, this message translates to:
  /// **'All four values are filled. Clear one to solve for it.'**
  String get ruleAllFilled;

  /// No description provided for @ruleDivideByZero.
  ///
  /// In en, this message translates to:
  /// **'Can\'t solve: this would divide by zero. {term} is 0.'**
  String ruleDivideByZero(String term);

  /// No description provided for @ruleEmptyMore.
  ///
  /// In en, this message translates to:
  /// **'Fill in {count, plural, =1{one more value} other{{count} more values}} to solve'**
  String ruleEmptyMore(int count);

  /// No description provided for @loanPrincipalLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan amount'**
  String get loanPrincipalLabel;

  /// No description provided for @loanPrincipalError.
  ///
  /// In en, this message translates to:
  /// **'Loan amount must be greater than 0'**
  String get loanPrincipalError;

  /// No description provided for @loanRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest rate'**
  String get loanRateLabel;

  /// No description provided for @loanRateSuffix.
  ///
  /// In en, this message translates to:
  /// **'% per year'**
  String get loanRateSuffix;

  /// No description provided for @loanRateError.
  ///
  /// In en, this message translates to:
  /// **'Rate can\'t be more than 100%'**
  String get loanRateError;

  /// No description provided for @loanTenureLabel.
  ///
  /// In en, this message translates to:
  /// **'Tenure'**
  String get loanTenureLabel;

  /// No description provided for @loanUnitYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get loanUnitYears;

  /// No description provided for @loanUnitMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get loanUnitMonths;

  /// No description provided for @loanTenureAsMonths.
  ///
  /// In en, this message translates to:
  /// **'= {count, plural, =1{1 month} other{{count} months}}'**
  String loanTenureAsMonths(int count);

  /// No description provided for @loanTenureAsYears.
  ///
  /// In en, this message translates to:
  /// **'= {years} years'**
  String loanTenureAsYears(String years);

  /// No description provided for @loanTenureErrorMin.
  ///
  /// In en, this message translates to:
  /// **'Tenure must be at least 1 month'**
  String get loanTenureErrorMin;

  /// No description provided for @loanTenureErrorMaxYears.
  ///
  /// In en, this message translates to:
  /// **'Tenure can\'t be more than 50 years'**
  String get loanTenureErrorMaxYears;

  /// No description provided for @loanTenureErrorMaxMonths.
  ///
  /// In en, this message translates to:
  /// **'Tenure can\'t be more than 600 months'**
  String get loanTenureErrorMaxMonths;

  /// No description provided for @loanMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get loanMoreOptions;

  /// No description provided for @loanStartToggle.
  ///
  /// In en, this message translates to:
  /// **'Show real dates in the schedule'**
  String get loanStartToggle;

  /// No description provided for @loanStartMonth.
  ///
  /// In en, this message translates to:
  /// **'Start month'**
  String get loanStartMonth;

  /// No description provided for @loanStartYear.
  ///
  /// In en, this message translates to:
  /// **'Start year'**
  String get loanStartYear;

  /// No description provided for @loanStartHelp.
  ///
  /// In en, this message translates to:
  /// **'The month of the first instalment.'**
  String get loanStartHelp;

  /// No description provided for @loanEmptyPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Enter a loan amount above 0 to begin'**
  String get loanEmptyPrincipal;

  /// No description provided for @loanEmptyRate.
  ///
  /// In en, this message translates to:
  /// **'Enter an interest rate (0 to 100) to continue'**
  String get loanEmptyRate;

  /// No description provided for @loanEmptyTenure.
  ///
  /// In en, this message translates to:
  /// **'Enter a tenure to see the instalment'**
  String get loanEmptyTenure;

  /// No description provided for @loanHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly instalment'**
  String get loanHeroLabel;

  /// First line of the Loan hero sub-line; the total goes on its own line.
  ///
  /// In en, this message translates to:
  /// **'for {count, plural, =1{1 month} other{{count} months}}'**
  String loanHeroSub(int count);

  /// Second line of the Loan hero sub-line.
  ///
  /// In en, this message translates to:
  /// **'total {total}'**
  String loanHeroSubTotal(String total);

  /// No description provided for @loanDonutSemantics.
  ///
  /// In en, this message translates to:
  /// **'Principal {principal} percent, interest {interest} percent'**
  String loanDonutSemantics(String principal, String interest);

  /// No description provided for @loanBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance over time'**
  String get loanBalanceTitle;

  /// No description provided for @loanBalanceStart.
  ///
  /// In en, this message translates to:
  /// **'Year 1'**
  String get loanBalanceStart;

  /// No description provided for @loanBalanceEnd.
  ///
  /// In en, this message translates to:
  /// **'Year {count}'**
  String loanBalanceEnd(int count);

  /// No description provided for @loanBalanceSemantics.
  ///
  /// In en, this message translates to:
  /// **'Balance over time: {start} at the start, {end} after year {count}'**
  String loanBalanceSemantics(String start, String end, int count);

  /// No description provided for @loanChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Principal {principal}, interest {interest}'**
  String loanChartSemantics(String principal, String interest);

  /// No description provided for @loanLegendPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get loanLegendPrincipal;

  /// No description provided for @loanLegendInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get loanLegendInterest;

  /// No description provided for @loanStatInterest.
  ///
  /// In en, this message translates to:
  /// **'Total interest'**
  String get loanStatInterest;

  /// No description provided for @loanStatPayable.
  ///
  /// In en, this message translates to:
  /// **'Total payable'**
  String get loanStatPayable;

  /// No description provided for @loanStatRatio.
  ///
  /// In en, this message translates to:
  /// **'Interest as % of loan'**
  String get loanStatRatio;

  /// No description provided for @loanLastInstalment.
  ///
  /// In en, this message translates to:
  /// **'Last instalment: {amount}'**
  String loanLastInstalment(String amount);

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Repayment schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get scheduleYearly;

  /// No description provided for @scheduleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get scheduleMonthly;

  /// No description provided for @scheduleColYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get scheduleColYear;

  /// No description provided for @scheduleColMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get scheduleColMonth;

  /// No description provided for @scheduleColPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get scheduleColPrincipal;

  /// No description provided for @scheduleColInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get scheduleColInterest;

  /// No description provided for @scheduleColBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get scheduleColBalance;

  /// No description provided for @scheduleMonthCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String scheduleMonthCount(int count);

  /// No description provided for @schedulePrincipalValue.
  ///
  /// In en, this message translates to:
  /// **'Principal {amount}'**
  String schedulePrincipalValue(String amount);

  /// No description provided for @scheduleInterestValue.
  ///
  /// In en, this message translates to:
  /// **'Interest {amount}'**
  String scheduleInterestValue(String amount);

  /// No description provided for @scheduleBalanceValue.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String scheduleBalanceValue(String amount);

  /// No description provided for @scheduleRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}: principal {principal}, interest {interest}, balance {balance}'**
  String scheduleRowSemantics(
    String label,
    String principal,
    String interest,
    String balance,
  );

  /// No description provided for @scheduleShowMonths.
  ///
  /// In en, this message translates to:
  /// **'Show months'**
  String get scheduleShowMonths;

  /// No description provided for @scheduleHideMonths.
  ///
  /// In en, this message translates to:
  /// **'Hide months'**
  String get scheduleHideMonths;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// Pill that scrolls down to the result.
  ///
  /// In en, this message translates to:
  /// **'See result'**
  String get jumpToResult;

  /// No description provided for @jumpToResultValue.
  ///
  /// In en, this message translates to:
  /// **'See result · {value}'**
  String jumpToResultValue(String value);

  /// A quantity of units; [formatted] is the number as shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} unit} other{{formatted} units}}'**
  String unitsCount(num count, String formatted);

  /// Screen-reader name of the % side of a unit toggle.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get unitTogglePercent;

  /// Screen-reader name of the amount side of a unit toggle.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get unitToggleAmount;

  /// Short label of the amount side of a unit toggle when no currency symbol is set.
  ///
  /// In en, this message translates to:
  /// **'Amt'**
  String get unitToggleAmountShort;

  /// No description provided for @errorGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than 0'**
  String get errorGreaterThanZero;

  /// No description provided for @errorNotNegative.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be below 0'**
  String get errorNotNegative;

  /// No description provided for @errorQuantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity'**
  String get errorQuantityRequired;

  /// No description provided for @errorPriceRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a price'**
  String get errorPriceRequired;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @averageModeBuys.
  ///
  /// In en, this message translates to:
  /// **'Average of buys'**
  String get averageModeBuys;

  /// No description provided for @averageModeTarget.
  ///
  /// In en, this message translates to:
  /// **'Reach a target average'**
  String get averageModeTarget;

  /// No description provided for @averageBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {number}'**
  String averageBuyTitle(int number);

  /// No description provided for @averagePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get averagePriceLabel;

  /// No description provided for @averageAddBuy.
  ///
  /// In en, this message translates to:
  /// **'Add buy'**
  String get averageAddBuy;

  /// No description provided for @averageRemoveBuy.
  ///
  /// In en, this message translates to:
  /// **'Remove buy {number}'**
  String averageRemoveBuy(int number);

  /// No description provided for @averageFeesLabel.
  ///
  /// In en, this message translates to:
  /// **'Total fees'**
  String get averageFeesLabel;

  /// No description provided for @averageFeesHelper.
  ///
  /// In en, this message translates to:
  /// **'Added to the cost'**
  String get averageFeesHelper;

  /// No description provided for @averageHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Average price'**
  String get averageHeroLabel;

  /// No description provided for @averageHeroSub.
  ///
  /// In en, this message translates to:
  /// **'{quantity} · cost {cost}'**
  String averageHeroSub(String quantity, String cost);

  /// No description provided for @averageStatQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total quantity'**
  String get averageStatQuantity;

  /// No description provided for @averageStatCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost (fees included)'**
  String get averageStatCost;

  /// No description provided for @averageStatRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get averageStatRange;

  /// No description provided for @averageRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{low} – {high}'**
  String averageRangeValue(String low, String high);

  /// No description provided for @averageSemantics.
  ///
  /// In en, this message translates to:
  /// **'Average price: {price}, {quantity}, cost {cost}'**
  String averageSemantics(String price, String quantity, String cost);

  /// No description provided for @averageEmptyBuys.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity and a price for at least one buy'**
  String get averageEmptyBuys;

  /// No description provided for @averageHeldQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity you hold'**
  String get averageHeldQuantityLabel;

  /// No description provided for @averageHeldAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Your average price'**
  String get averageHeldAverageLabel;

  /// No description provided for @averageNewPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price of the new buy'**
  String get averageNewPriceLabel;

  /// No description provided for @averageTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target average'**
  String get averageTargetLabel;

  /// No description provided for @averageErrTargetDown.
  ///
  /// In en, this message translates to:
  /// **'To average down, the target must be between {low} and {high}'**
  String averageErrTargetDown(String low, String high);

  /// No description provided for @averageErrTargetUp.
  ///
  /// In en, this message translates to:
  /// **'To average up, the target must be between {low} and {high}'**
  String averageErrTargetUp(String low, String high);

  /// No description provided for @averageErrSamePrice.
  ///
  /// In en, this message translates to:
  /// **'The new price equals your average, so it can\'t change'**
  String get averageErrSamePrice;

  /// No description provided for @averageEmptyHeld.
  ///
  /// In en, this message translates to:
  /// **'Enter the quantity you hold'**
  String get averageEmptyHeld;

  /// No description provided for @averageEmptyAverage.
  ///
  /// In en, this message translates to:
  /// **'Enter your average price'**
  String get averageEmptyAverage;

  /// No description provided for @averageEmptyNewPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter the price of the new buy'**
  String get averageEmptyNewPrice;

  /// No description provided for @averageEmptyTarget.
  ///
  /// In en, this message translates to:
  /// **'Enter the average you want to reach'**
  String get averageEmptyTarget;

  /// No description provided for @averageTargetHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'To reach your target'**
  String get averageTargetHeroLabel;

  /// No description provided for @averageTargetHeroValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Buy {formatted} unit} other{Buy {formatted} units}}'**
  String averageTargetHeroValue(num count, String formatted);

  /// No description provided for @averageTargetHeroSub.
  ///
  /// In en, this message translates to:
  /// **'costs {cost}'**
  String averageTargetHeroSub(String cost);

  /// No description provided for @averageTargetSemantics.
  ///
  /// In en, this message translates to:
  /// **'To reach your target: {quantity}, {cost}'**
  String averageTargetSemantics(String quantity, String cost);

  /// Heading of the results rounded up to whole units.
  ///
  /// In en, this message translates to:
  /// **'In whole units'**
  String get averageWholeTitle;

  /// No description provided for @averageWholeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get averageWholeBuy;

  /// No description provided for @averageWholeCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get averageWholeCost;

  /// No description provided for @averageWholeAverage.
  ///
  /// In en, this message translates to:
  /// **'New average'**
  String get averageWholeAverage;

  /// No description provided for @averageStatNewQuantity.
  ///
  /// In en, this message translates to:
  /// **'New total quantity'**
  String get averageStatNewQuantity;

  /// No description provided for @averageStatNewCost.
  ///
  /// In en, this message translates to:
  /// **'New total cost'**
  String get averageStatNewCost;

  /// No description provided for @plDirectionLong.
  ///
  /// In en, this message translates to:
  /// **'Long (buy → sell)'**
  String get plDirectionLong;

  /// No description provided for @plDirectionShort.
  ///
  /// In en, this message translates to:
  /// **'Short (sell → buy back)'**
  String get plDirectionShort;

  /// No description provided for @plBuyPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Buy price'**
  String get plBuyPriceLabel;

  /// No description provided for @plSellPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Sell price'**
  String get plSellPriceLabel;

  /// No description provided for @plSellEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Sell price (entry)'**
  String get plSellEntryLabel;

  /// No description provided for @plBuyBackLabel.
  ///
  /// In en, this message translates to:
  /// **'Buy-back price (exit)'**
  String get plBuyBackLabel;

  /// No description provided for @plBuyFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Buy fee'**
  String get plBuyFeeLabel;

  /// No description provided for @plSellFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sell fee'**
  String get plSellFeeLabel;

  /// No description provided for @plTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax on profit'**
  String get plTaxLabel;

  /// No description provided for @plTaxHelper.
  ///
  /// In en, this message translates to:
  /// **'Applied only when there is a profit'**
  String get plTaxHelper;

  /// No description provided for @plTaxError.
  ///
  /// In en, this message translates to:
  /// **'Tax must be between 0 and 100'**
  String get plTaxError;

  /// No description provided for @plHeroProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get plHeroProfit;

  /// No description provided for @plHeroLoss.
  ///
  /// In en, this message translates to:
  /// **'Net loss'**
  String get plHeroLoss;

  /// No description provided for @plHeroSub.
  ///
  /// In en, this message translates to:
  /// **'after {fees} fees'**
  String plHeroSub(String fees);

  /// No description provided for @plHeroSubTax.
  ///
  /// In en, this message translates to:
  /// **'after {fees} fees and {tax} tax'**
  String plHeroSubTax(String fees, String tax);

  /// No description provided for @plSemanticsProfit.
  ///
  /// In en, this message translates to:
  /// **'Net profit: {amount}, up {percent} percent'**
  String plSemanticsProfit(String amount, String percent);

  /// No description provided for @plSemanticsLoss.
  ///
  /// In en, this message translates to:
  /// **'Net loss: {amount}, down {percent} percent'**
  String plSemanticsLoss(String amount, String percent);

  /// No description provided for @plSemanticsFlat.
  ///
  /// In en, this message translates to:
  /// **'Net result: no profit and no loss'**
  String get plSemanticsFlat;

  /// No description provided for @plStatGross.
  ///
  /// In en, this message translates to:
  /// **'Gross P&L'**
  String get plStatGross;

  /// No description provided for @plStatFees.
  ///
  /// In en, this message translates to:
  /// **'Total fees'**
  String get plStatFees;

  /// No description provided for @plStatTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get plStatTax;

  /// No description provided for @plStatBreakEvenSell.
  ///
  /// In en, this message translates to:
  /// **'Break-even sell price'**
  String get plStatBreakEvenSell;

  /// No description provided for @plStatBreakEvenBuyBack.
  ///
  /// In en, this message translates to:
  /// **'Break-even buy-back price'**
  String get plStatBreakEvenBuyBack;

  /// No description provided for @plStatEntryValue.
  ///
  /// In en, this message translates to:
  /// **'Entry value'**
  String get plStatEntryValue;

  /// No description provided for @plStatExitValue.
  ///
  /// In en, this message translates to:
  /// **'Exit value'**
  String get plStatExitValue;

  /// No description provided for @plNoBreakEven.
  ///
  /// In en, this message translates to:
  /// **'No break-even price exists: the fees take the whole value'**
  String get plNoBreakEven;

  /// No description provided for @plEmptyQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity to see the result'**
  String get plEmptyQuantity;

  /// No description provided for @plEmptyBuy.
  ///
  /// In en, this message translates to:
  /// **'Enter the price you bought at'**
  String get plEmptyBuy;

  /// No description provided for @plEmptySell.
  ///
  /// In en, this message translates to:
  /// **'Enter the price you sold at'**
  String get plEmptySell;

  /// No description provided for @plEmptyBuyBack.
  ///
  /// In en, this message translates to:
  /// **'Enter the price you bought back at'**
  String get plEmptyBuyBack;

  /// No description provided for @psAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account size'**
  String get psAccountLabel;

  /// No description provided for @psRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'Risk per trade'**
  String get psRiskLabel;

  /// Screen-reader name of the % side of the risk toggle.
  ///
  /// In en, this message translates to:
  /// **'% of account'**
  String get psRiskPercentName;

  /// Screen-reader name of the amount side of the risk toggle.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get psRiskAmountName;

  /// No description provided for @psEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Entry price'**
  String get psEntryLabel;

  /// No description provided for @psStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop-loss price'**
  String get psStopLabel;

  /// No description provided for @psTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target price (optional)'**
  String get psTargetLabel;

  /// No description provided for @psFractionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Allow fractional units'**
  String get psFractionalLabel;

  /// No description provided for @psFractionalHelper.
  ///
  /// In en, this message translates to:
  /// **'Turn on for crypto and forex'**
  String get psFractionalHelper;

  /// No description provided for @psNote.
  ///
  /// In en, this message translates to:
  /// **'Fees and slippage are not included.'**
  String get psNote;

  /// No description provided for @psDirectionLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get psDirectionLong;

  /// No description provided for @psDirectionShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get psDirectionShort;

  /// No description provided for @psDirectionHelper.
  ///
  /// In en, this message translates to:
  /// **'Direction: {direction}'**
  String psDirectionHelper(String direction);

  /// No description provided for @psRiskPercentError.
  ///
  /// In en, this message translates to:
  /// **'Risk can\'t be more than 100%'**
  String get psRiskPercentError;

  /// No description provided for @psStopEqualsEntry.
  ///
  /// In en, this message translates to:
  /// **'The stop-loss can\'t equal the entry price'**
  String get psStopEqualsEntry;

  /// No description provided for @psTargetWrongLong.
  ///
  /// In en, this message translates to:
  /// **'For a long position the target must be above the entry price'**
  String get psTargetWrongLong;

  /// No description provided for @psTargetWrongShort.
  ///
  /// In en, this message translates to:
  /// **'For a short position the target must be below the entry price'**
  String get psTargetWrongShort;

  /// No description provided for @psHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Position size'**
  String get psHeroLabel;

  /// No description provided for @psHeroSub.
  ///
  /// In en, this message translates to:
  /// **'position {value} · risk {risk}'**
  String psHeroSub(String value, String risk);

  /// No description provided for @psSemantics.
  ///
  /// In en, this message translates to:
  /// **'Position size: {units}, position {value}, risk {risk}'**
  String psSemantics(String units, String value, String risk);

  /// No description provided for @psStatValue.
  ///
  /// In en, this message translates to:
  /// **'Position value'**
  String get psStatValue;

  /// No description provided for @psStatPercent.
  ///
  /// In en, this message translates to:
  /// **'% of account'**
  String get psStatPercent;

  /// No description provided for @psStatRisk.
  ///
  /// In en, this message translates to:
  /// **'Actual risk'**
  String get psStatRisk;

  /// No description provided for @psStatRewardRisk.
  ///
  /// In en, this message translates to:
  /// **'Risk : reward'**
  String get psStatRewardRisk;

  /// No description provided for @psRewardRiskValue.
  ///
  /// In en, this message translates to:
  /// **'1 : {ratio}'**
  String psRewardRiskValue(String ratio);

  /// No description provided for @psStatProfit.
  ///
  /// In en, this message translates to:
  /// **'Potential profit'**
  String get psStatProfit;

  /// No description provided for @psWarnLeverage.
  ///
  /// In en, this message translates to:
  /// **'Needs more than your account: margin or leverage'**
  String get psWarnLeverage;

  /// No description provided for @psZeroUnits.
  ///
  /// In en, this message translates to:
  /// **'Your risk is smaller than one unit\'s risk'**
  String get psZeroUnits;

  /// No description provided for @psEmptyAccount.
  ///
  /// In en, this message translates to:
  /// **'Enter your account size to begin'**
  String get psEmptyAccount;

  /// No description provided for @psEmptyRisk.
  ///
  /// In en, this message translates to:
  /// **'Enter how much you will risk per trade'**
  String get psEmptyRisk;

  /// No description provided for @psEmptyEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter the entry price'**
  String get psEmptyEntry;

  /// No description provided for @psEmptyStop.
  ///
  /// In en, this message translates to:
  /// **'Enter the stop-loss price'**
  String get psEmptyStop;

  /// No description provided for @shareLine.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String shareLine(String label, String value);

  /// No description provided for @shareFooter.
  ///
  /// In en, this message translates to:
  /// **'— {app}'**
  String shareFooter(String app);

  /// No description provided for @summaryArrow.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String summaryArrow(String from, String to);

  /// No description provided for @summaryPair.
  ///
  /// In en, this message translates to:
  /// **'{first} · {second}'**
  String summaryPair(String first, String second);

  /// No description provided for @summaryAverage.
  ///
  /// In en, this message translates to:
  /// **'{price} average'**
  String summaryAverage(String price);

  /// No description provided for @summaryTimes.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String summaryTimes(String quantity, String price);

  /// No description provided for @summaryTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {target} · buying at {price}'**
  String summaryTarget(String target, String price);

  /// No description provided for @summaryWithPercent.
  ///
  /// In en, this message translates to:
  /// **'{amount} ({percent})'**
  String summaryWithPercent(String amount, String percent);

  /// No description provided for @summaryTrade.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {entry} → {exit}'**
  String summaryTrade(String quantity, String entry, String exit);

  /// No description provided for @summaryDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get summaryDirection;

  /// No description provided for @summaryReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get summaryReturn;

  /// No description provided for @summaryTargetPrice.
  ///
  /// In en, this message translates to:
  /// **'Target price'**
  String get summaryTargetPrice;

  /// No description provided for @summaryPosition.
  ///
  /// In en, this message translates to:
  /// **'{account} account · {risk} risk · {entry}, stop {stop}'**
  String summaryPosition(
    String account,
    String risk,
    String entry,
    String stop,
  );

  /// No description provided for @summarySplit.
  ///
  /// In en, this message translates to:
  /// **'{total} in {count} shares'**
  String summarySplit(String total, int count);

  /// No description provided for @summaryShare.
  ///
  /// In en, this message translates to:
  /// **'{name} ({percent})'**
  String summaryShare(String name, String percent);

  /// No description provided for @summaryEquals.
  ///
  /// In en, this message translates to:
  /// **'{term} = {value}'**
  String summaryEquals(String term, String value);

  /// No description provided for @summaryPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String summaryPerMonth(String amount);

  /// No description provided for @summaryLoan.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {rate} · {tenure}'**
  String summaryLoan(String amount, String rate, String tenure);

  /// No description provided for @summaryRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}% per year'**
  String summaryRate(String rate);

  /// No description provided for @summaryYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{formatted} year} other{{formatted} years}}'**
  String summaryYears(num count, String formatted);

  /// No description provided for @loanHeroSubMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String loanHeroSubMonths(int count);

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get actionRename;

  /// No description provided for @actionMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get actionMoreActions;

  /// No description provided for @actionCopySummary.
  ///
  /// In en, this message translates to:
  /// **'Copy summary'**
  String get actionCopySummary;

  /// No description provided for @actionSaveCalculation.
  ///
  /// In en, this message translates to:
  /// **'Save calculation'**
  String get actionSaveCalculation;

  /// No description provided for @actionRemoveSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get actionRemoveSaved;

  /// No description provided for @saveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save calculation'**
  String get saveTitle;

  /// No description provided for @saveNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get saveNameLabel;

  /// No description provided for @saveHint.
  ///
  /// In en, this message translates to:
  /// **'{title} · {headline}'**
  String saveHint(String title, String headline);

  /// No description provided for @saveLimit.
  ///
  /// In en, this message translates to:
  /// **'You have {count} saved calculations. Remove one to save another.'**
  String saveLimit(int count);

  /// No description provided for @snackSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get snackSaved;

  /// No description provided for @snackDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get snackDeleted;

  /// No description provided for @snackReplaced.
  ///
  /// In en, this message translates to:
  /// **'Inputs replaced'**
  String get snackReplaced;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get historyRecent;

  /// No description provided for @historySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get historySaved;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get historySearchHint;

  /// No description provided for @historyNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\"'**
  String historyNoMatches(String query);

  /// No description provided for @historyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// No description provided for @historyYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// No description provided for @historySeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get historySeeAll;

  /// No description provided for @historyEmptyRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent calculations yet'**
  String get historyEmptyRecent;

  /// No description provided for @historyEmptyRecentHint.
  ///
  /// In en, this message translates to:
  /// **'Results appear here when you leave a tool'**
  String get historyEmptyRecentHint;

  /// No description provided for @historyEmptySaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get historyEmptySaved;

  /// No description provided for @historyEmptySavedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on a result to keep it'**
  String get historyEmptySavedHint;

  /// No description provided for @historyClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent'**
  String get historyClearRecent;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear recent calculations?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In en, this message translates to:
  /// **'Saved items are kept.'**
  String get historyClearBody;

  /// No description provided for @dataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get dataTitle;

  /// No description provided for @dataRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember inputs'**
  String get dataRemember;

  /// No description provided for @dataRememberHint.
  ///
  /// In en, this message translates to:
  /// **'Each tool opens with what you last typed'**
  String get dataRememberHint;

  /// No description provided for @dataRememberOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop remembering inputs?'**
  String get dataRememberOffTitle;

  /// No description provided for @dataRememberOffBody.
  ///
  /// In en, this message translates to:
  /// **'The inputs stored for every tool will be deleted.'**
  String get dataRememberOffBody;

  /// No description provided for @dataRememberOffAction.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get dataRememberOffAction;

  /// No description provided for @dataKeepHistory.
  ///
  /// In en, this message translates to:
  /// **'Keep history'**
  String get dataKeepHistory;

  /// No description provided for @dataKeepHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Off stops recording. Use “Clear recent” to delete what is there'**
  String get dataKeepHistoryHint;

  /// No description provided for @dataClearRecent.
  ///
  /// In en, this message translates to:
  /// **'Clear recent calculations'**
  String get dataClearRecent;

  /// No description provided for @dataDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all app data'**
  String get dataDeleteAll;

  /// No description provided for @dataDeleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all app data?'**
  String get dataDeleteAllTitle;

  /// No description provided for @dataDeleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your settings, pinned tools, saved and recent calculations, and remembered inputs.'**
  String get dataDeleteAllBody;

  /// No description provided for @dataOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Stored on this device. Android may include it in your device backup.'**
  String get dataOnDevice;

  /// No description provided for @errorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'These numbers are too large to calculate'**
  String get errorTooLarge;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @periodErrorMin.
  ///
  /// In en, this message translates to:
  /// **'Period must be at least 1 month'**
  String get periodErrorMin;

  /// No description provided for @periodErrorMaxYears.
  ///
  /// In en, this message translates to:
  /// **'Period can\'t be more than 100 years'**
  String get periodErrorMaxYears;

  /// No description provided for @periodErrorMaxMonths.
  ///
  /// In en, this message translates to:
  /// **'Period can\'t be more than 1,200 months'**
  String get periodErrorMaxMonths;

  /// No description provided for @errorRateRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between 0 and 100'**
  String get errorRateRange;

  /// No description provided for @growthTitle.
  ///
  /// In en, this message translates to:
  /// **'Growth over time'**
  String get growthTitle;

  /// No description provided for @growthSemantics.
  ///
  /// In en, this message translates to:
  /// **'Growth over time: {first} after year 1, {last} after year {count}'**
  String growthSemantics(String first, String last, int count);

  /// No description provided for @growthInvested.
  ///
  /// In en, this message translates to:
  /// **'Invested'**
  String get growthInvested;

  /// No description provided for @growthGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get growthGrowth;

  /// No description provided for @investedDonutSemantics.
  ///
  /// In en, this message translates to:
  /// **'Invested {invested} percent, growth {growth} percent'**
  String investedDonutSemantics(String invested, String growth);

  /// No description provided for @toolCagrTitle.
  ///
  /// In en, this message translates to:
  /// **'CAGR'**
  String get toolCagrTitle;

  /// No description provided for @toolCagrDescription.
  ///
  /// In en, this message translates to:
  /// **'Compound annual growth rate between a start and an end value'**
  String get toolCagrDescription;

  /// No description provided for @toolCagrKeywords.
  ///
  /// In en, this message translates to:
  /// **'growth rate annual return annualised annualized compound annual investment'**
  String get toolCagrKeywords;

  /// No description provided for @cagrStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start value'**
  String get cagrStartLabel;

  /// No description provided for @cagrEndLabel.
  ///
  /// In en, this message translates to:
  /// **'End value'**
  String get cagrEndLabel;

  /// No description provided for @cagrHeroSub.
  ///
  /// In en, this message translates to:
  /// **'per year over {period}'**
  String cagrHeroSub(String period);

  /// No description provided for @cagrSemantics.
  ///
  /// In en, this message translates to:
  /// **'CAGR: {value} per year over {period}'**
  String cagrSemantics(String value, String period);

  /// No description provided for @cagrStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total growth'**
  String get cagrStatTotal;

  /// No description provided for @cagrStatChange.
  ///
  /// In en, this message translates to:
  /// **'Absolute change'**
  String get cagrStatChange;

  /// No description provided for @cagrStatMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple'**
  String get cagrStatMultiple;

  /// No description provided for @cagrEmptyStart.
  ///
  /// In en, this message translates to:
  /// **'Enter a start value above 0 to begin'**
  String get cagrEmptyStart;

  /// No description provided for @cagrEmptyEnd.
  ///
  /// In en, this message translates to:
  /// **'Enter an end value'**
  String get cagrEmptyEnd;

  /// No description provided for @cagrEmptyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Enter a period of 1 month to 100 years'**
  String get cagrEmptyPeriod;

  /// No description provided for @cagrHeadline.
  ///
  /// In en, this message translates to:
  /// **'{value} CAGR'**
  String cagrHeadline(String value);

  /// No description provided for @toolCompoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Compound interest'**
  String get toolCompoundTitle;

  /// No description provided for @toolCompoundDescription.
  ///
  /// In en, this message translates to:
  /// **'What a one-off amount grows to, with interest on interest'**
  String get toolCompoundDescription;

  /// No description provided for @toolCompoundKeywords.
  ///
  /// In en, this message translates to:
  /// **'savings deposit fd fixed deposit future value interest compounding investment'**
  String get toolCompoundKeywords;

  /// No description provided for @compoundAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount invested'**
  String get compoundAmountLabel;

  /// No description provided for @compoundRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Annual interest rate'**
  String get compoundRateLabel;

  /// No description provided for @compoundFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Compounding'**
  String get compoundFrequencyLabel;

  /// No description provided for @compoundYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get compoundYearly;

  /// No description provided for @compoundHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'Half-yearly'**
  String get compoundHalfYearly;

  /// No description provided for @compoundQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get compoundQuarterly;

  /// No description provided for @compoundMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get compoundMonthly;

  /// No description provided for @compoundDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily (365 a year)'**
  String get compoundDaily;

  /// No description provided for @compoundHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Future value'**
  String get compoundHeroLabel;

  /// No description provided for @compoundHeroSub.
  ///
  /// In en, this message translates to:
  /// **'after {period} at {rate}% compounded {frequency}'**
  String compoundHeroSub(String period, String rate, String frequency);

  /// No description provided for @compoundEveryYearly.
  ///
  /// In en, this message translates to:
  /// **'yearly'**
  String get compoundEveryYearly;

  /// No description provided for @compoundEveryHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'half-yearly'**
  String get compoundEveryHalfYearly;

  /// No description provided for @compoundEveryQuarterly.
  ///
  /// In en, this message translates to:
  /// **'quarterly'**
  String get compoundEveryQuarterly;

  /// No description provided for @compoundEveryMonthly.
  ///
  /// In en, this message translates to:
  /// **'monthly'**
  String get compoundEveryMonthly;

  /// No description provided for @compoundEveryDaily.
  ///
  /// In en, this message translates to:
  /// **'daily'**
  String get compoundEveryDaily;

  /// No description provided for @compoundStatInterest.
  ///
  /// In en, this message translates to:
  /// **'Total interest'**
  String get compoundStatInterest;

  /// No description provided for @compoundStatEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective annual rate'**
  String get compoundStatEffective;

  /// No description provided for @compoundEmptyAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above 0 to begin'**
  String get compoundEmptyAmount;

  /// No description provided for @compoundEmptyRate.
  ///
  /// In en, this message translates to:
  /// **'Enter an interest rate (0 to 100) to continue'**
  String get compoundEmptyRate;

  /// No description provided for @compoundEmptyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Enter a period of 1 month to 100 years'**
  String get compoundEmptyPeriod;

  /// No description provided for @toolSipTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring investment (SIP)'**
  String get toolSipTitle;

  /// No description provided for @toolSipDescription.
  ///
  /// In en, this message translates to:
  /// **'What a monthly investment could grow to, with optional yearly step-up'**
  String get toolSipDescription;

  /// No description provided for @toolSipKeywords.
  ///
  /// In en, this message translates to:
  /// **'sip monthly investment step-up stepup mutual fund savings plan recurring'**
  String get toolSipKeywords;

  /// No description provided for @sipMonthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly amount'**
  String get sipMonthlyLabel;

  /// No description provided for @sipRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected annual return'**
  String get sipRateLabel;

  /// No description provided for @sipStepUpLabel.
  ///
  /// In en, this message translates to:
  /// **'Annual step-up'**
  String get sipStepUpLabel;

  /// No description provided for @sipStepUpHelper.
  ///
  /// In en, this message translates to:
  /// **'The monthly amount grows by this every 12 months'**
  String get sipStepUpHelper;

  /// No description provided for @sipLumpLabel.
  ///
  /// In en, this message translates to:
  /// **'One-off amount at the start'**
  String get sipLumpLabel;

  /// No description provided for @sipTimingStart.
  ///
  /// In en, this message translates to:
  /// **'Start of each month'**
  String get sipTimingStart;

  /// No description provided for @sipTimingEnd.
  ///
  /// In en, this message translates to:
  /// **'End of each month'**
  String get sipTimingEnd;

  /// No description provided for @sipTimingLabel.
  ///
  /// In en, this message translates to:
  /// **'When you invest'**
  String get sipTimingLabel;

  /// No description provided for @sipNote.
  ///
  /// In en, this message translates to:
  /// **'Returns are compounded monthly (annual rate ÷ 12) and are not guaranteed.'**
  String get sipNote;

  /// No description provided for @sipHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Future value'**
  String get sipHeroLabel;

  /// No description provided for @sipHeroSub.
  ///
  /// In en, this message translates to:
  /// **'after {period}'**
  String sipHeroSub(String period);

  /// No description provided for @sipStatInvested.
  ///
  /// In en, this message translates to:
  /// **'Total invested'**
  String get sipStatInvested;

  /// No description provided for @sipStatGains.
  ///
  /// In en, this message translates to:
  /// **'Estimated gains'**
  String get sipStatGains;

  /// No description provided for @sipStatFinal.
  ///
  /// In en, this message translates to:
  /// **'Final monthly amount'**
  String get sipStatFinal;

  /// No description provided for @sipEmptyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Enter a monthly amount above 0 to begin'**
  String get sipEmptyMonthly;

  /// No description provided for @sipEmptyRate.
  ///
  /// In en, this message translates to:
  /// **'Enter an expected return (0 to 100) to continue'**
  String get sipEmptyRate;

  /// No description provided for @sipEmptyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Enter a period of 1 month to 100 years'**
  String get sipEmptyPeriod;

  /// No description provided for @sipEmptyOptions.
  ///
  /// In en, this message translates to:
  /// **'Check the step-up and one-off amount under More options'**
  String get sipEmptyOptions;

  /// No description provided for @sipPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String sipPerMonth(String amount);

  /// No description provided for @toolPercentageTitle.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get toolPercentageTitle;

  /// No description provided for @toolPercentageDescription.
  ///
  /// In en, this message translates to:
  /// **'X% of a number, what % one is of another, or add and take off a %'**
  String get toolPercentageDescription;

  /// No description provided for @toolPercentageKeywords.
  ///
  /// In en, this message translates to:
  /// **'percent discount tax vat gst tip markup sale'**
  String get toolPercentageKeywords;

  /// No description provided for @pctModeOf.
  ///
  /// In en, this message translates to:
  /// **'X% of Y'**
  String get pctModeOf;

  /// No description provided for @pctModeAs.
  ///
  /// In en, this message translates to:
  /// **'X as % of Y'**
  String get pctModeAs;

  /// No description provided for @pctModeChangeName.
  ///
  /// In en, this message translates to:
  /// **'Add or subtract X%'**
  String get pctModeChangeName;

  /// No description provided for @pctModeChange.
  ///
  /// In en, this message translates to:
  /// **'Y ± X%'**
  String get pctModeChange;

  /// No description provided for @pctAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get pctAdd;

  /// No description provided for @pctSubtract.
  ///
  /// In en, this message translates to:
  /// **'− Subtract'**
  String get pctSubtract;

  /// No description provided for @pctPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Percent (X)'**
  String get pctPercentLabel;

  /// No description provided for @pctNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Number (Y)'**
  String get pctNumberLabel;

  /// No description provided for @pctPartLabel.
  ///
  /// In en, this message translates to:
  /// **'Number (X)'**
  String get pctPartLabel;

  /// No description provided for @pctWholeLabel.
  ///
  /// In en, this message translates to:
  /// **'Of number (Y)'**
  String get pctWholeLabel;

  /// No description provided for @pctBaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (Y)'**
  String get pctBaseLabel;

  /// No description provided for @pctResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get pctResultLabel;

  /// No description provided for @pctPercentResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get pctPercentResultLabel;

  /// No description provided for @pctSentenceOf.
  ///
  /// In en, this message translates to:
  /// **'{x}% of {y} is {result}'**
  String pctSentenceOf(String x, String y, String result);

  /// No description provided for @pctSentenceAs.
  ///
  /// In en, this message translates to:
  /// **'{x} is {result} of {y}'**
  String pctSentenceAs(String x, String y, String result);

  /// No description provided for @pctSentenceAdd.
  ///
  /// In en, this message translates to:
  /// **'{y} plus {x}% is {result}'**
  String pctSentenceAdd(String x, String y, String result);

  /// No description provided for @pctSentenceSubtract.
  ///
  /// In en, this message translates to:
  /// **'{y} minus {x}% is {result}'**
  String pctSentenceSubtract(String x, String y, String result);

  /// No description provided for @pctStatAdded.
  ///
  /// In en, this message translates to:
  /// **'Amount added'**
  String get pctStatAdded;

  /// No description provided for @pctStatTaken.
  ///
  /// In en, this message translates to:
  /// **'Amount taken off'**
  String get pctStatTaken;

  /// No description provided for @pctReverseAdd.
  ///
  /// In en, this message translates to:
  /// **'If {y} already includes +{x}%'**
  String pctReverseAdd(String x, String y);

  /// No description provided for @pctReverseSubtract.
  ///
  /// In en, this message translates to:
  /// **'If {y} is after −{x}%'**
  String pctReverseSubtract(String x, String y);

  /// No description provided for @pctReverseValue.
  ///
  /// In en, this message translates to:
  /// **'before was {value}'**
  String pctReverseValue(String value);

  /// No description provided for @pctEmptyPercent.
  ///
  /// In en, this message translates to:
  /// **'Enter a percent (X)'**
  String get pctEmptyPercent;

  /// No description provided for @pctEmptyNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number (Y)'**
  String get pctEmptyNumber;

  /// No description provided for @pctEmptyPart.
  ///
  /// In en, this message translates to:
  /// **'Enter a number (X)'**
  String get pctEmptyPart;

  /// No description provided for @pctEmptyWhole.
  ///
  /// In en, this message translates to:
  /// **'Enter a number (Y) to compare with'**
  String get pctEmptyWhole;

  /// No description provided for @pctEmptyAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount (Y)'**
  String get pctEmptyAmount;

  /// No description provided for @pctZeroWhole.
  ///
  /// In en, this message translates to:
  /// **'Y can\'t be 0: nothing is a percentage of zero'**
  String get pctZeroWhole;

  /// No description provided for @pctOverHundred.
  ///
  /// In en, this message translates to:
  /// **'You can\'t take off more than 100%'**
  String get pctOverHundred;

  /// No description provided for @pctEmptyNegative.
  ///
  /// In en, this message translates to:
  /// **'Amount and percent can\'t be below 0 here'**
  String get pctEmptyNegative;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyTitle;

  /// No description provided for @privacyEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective date: 14 December 2026'**
  String get privacyEffective;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'This policy covers the Stock & Finance Calculator app for Android. In short: your data stays on your device, and the developer does not receive any of it.'**
  String get privacyIntro;

  /// No description provided for @privacyCollectHeading.
  ///
  /// In en, this message translates to:
  /// **'What the app collects'**
  String get privacyCollectHeading;

  /// No description provided for @privacyCollectBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is collected by the developer. There is no account, no advertising and no analytics. The app has no network access: it does not ask for the internet permission.'**
  String get privacyCollectBody;

  /// No description provided for @privacyStoreHeading.
  ///
  /// In en, this message translates to:
  /// **'What is stored on your device'**
  String get privacyStoreHeading;

  /// No description provided for @privacyStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Your inputs, calculation history, saved calculations, favourites and settings are stored on your device, so the app can show them again.'**
  String get privacyStoreBody;

  /// No description provided for @privacyBackupHeading.
  ///
  /// In en, this message translates to:
  /// **'Android backup'**
  String get privacyBackupHeading;

  /// No description provided for @privacyBackupBody.
  ///
  /// In en, this message translates to:
  /// **'If backup is turned on for your device, Android Auto Backup may copy this data to your Google account. Google handles that copy under its own terms, and the developer cannot read it.'**
  String get privacyBackupBody;

  /// No description provided for @privacyShareHeading.
  ///
  /// In en, this message translates to:
  /// **'Sharing and copying'**
  String get privacyShareHeading;

  /// No description provided for @privacyShareBody.
  ///
  /// In en, this message translates to:
  /// **'A result leaves the app only when you tap Share or Copy. Share opens the Android share sheet and you choose where it goes. Copy puts the text on your clipboard.'**
  String get privacyShareBody;

  /// No description provided for @privacyDeleteHeading.
  ///
  /// In en, this message translates to:
  /// **'Deleting your data'**
  String get privacyDeleteHeading;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'In the app, open Settings, then Your data, then Delete all app data. Uninstalling the app also removes it from your device. A copy in an Android backup is managed in your Google account.'**
  String get privacyDeleteBody;

  /// No description provided for @privacyChangesHeading.
  ///
  /// In en, this message translates to:
  /// **'Changes to this policy'**
  String get privacyChangesHeading;

  /// No description provided for @privacyChangesBody.
  ///
  /// In en, this message translates to:
  /// **'If the app changes how it handles data, this policy will be updated with a new effective date.'**
  String get privacyChangesBody;

  /// No description provided for @privacyContactHeading.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyContactHeading;

  /// No description provided for @privacyContactBody.
  ///
  /// In en, this message translates to:
  /// **'Questions about this policy: [OWNER CONTACT EMAIL]'**
  String get privacyContactBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
