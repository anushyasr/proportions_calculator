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

  /// No description provided for @favouritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favouritesTitle;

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
