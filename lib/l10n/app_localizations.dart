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

  /// No description provided for @priceChangeEmptyHuge.
  ///
  /// In en, this message translates to:
  /// **'These numbers are too large to calculate'**
  String get priceChangeEmptyHuge;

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

  /// No description provided for @ruleTooLarge.
  ///
  /// In en, this message translates to:
  /// **'These numbers are too large to calculate'**
  String get ruleTooLarge;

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

  /// No description provided for @loanHeroSub.
  ///
  /// In en, this message translates to:
  /// **'for {count, plural, =1{1 month} other{{count} months}} · total {total}'**
  String loanHeroSub(int count, String total);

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
  /// **'Interest vs loan'**
  String get loanStatRatio;

  /// No description provided for @loanStatRatioValue.
  ///
  /// In en, this message translates to:
  /// **'{percent} of the loan amount'**
  String loanStatRatioValue(String percent);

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
