import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Agri Net'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm records'**
  String get homeTitle;

  /// No description provided for @emptyRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet. Everything you add stays on this device and works with no connection.'**
  String get emptyRecords;

  /// No description provided for @addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get addRecord;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Crop or field note'**
  String get noteHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @savedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get savedLocally;

  /// No description provided for @pendingSync.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get pendingSync;

  /// No description provided for @pendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting to sync'**
  String pendingCount(int count);

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncing;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline. Every feature still works.'**
  String get offlineStatus;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Online. Sync runs in the background.'**
  String get onlineStatus;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync paused. Records stay saved on this device.'**
  String get syncFailed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @amharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get amharic;

  /// No description provided for @englishShort.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get englishShort;

  /// No description provided for @amharicShort.
  ///
  /// In en, this message translates to:
  /// **'አማ'**
  String get amharicShort;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @storageError.
  ///
  /// In en, this message translates to:
  /// **'Local storage could not be opened. Restart the app and try again.'**
  String get storageError;

  /// No description provided for @noteRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a note before saving.'**
  String get noteRequired;

  /// No description provided for @noteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Notes are limited to 500 characters.'**
  String get noteTooLong;

  /// No description provided for @savedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get savedOnDevice;

  /// No description provided for @awaitingSync.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get awaitingSync;

  /// No description provided for @syncingState.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncingState;

  /// No description provided for @syncedValidated.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncedValidated;

  /// No description provided for @needsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Needs correction'**
  String get needsCorrection;

  /// No description provided for @conflictNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Conflict needs review'**
  String get conflictNeedsReview;

  /// No description provided for @keepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get keepMine;

  /// No description provided for @keepServer.
  ///
  /// In en, this message translates to:
  /// **'Keep server'**
  String get keepServer;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @brandTitle.
  ///
  /// In en, this message translates to:
  /// **'Ethiopia OAN'**
  String get brandTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, Abebe!'**
  String get welcomeBack;

  /// No description provided for @welcomeBackNamed.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String welcomeBackNamed(String name);

  /// No description provided for @woredaLine.
  ///
  /// In en, this message translates to:
  /// **'Woreda: Akaki Kality, Addis Ababa'**
  String get woredaLine;

  /// No description provided for @liveWeather.
  ///
  /// In en, this message translates to:
  /// **'LIVE WEATHER'**
  String get liveWeather;

  /// No description provided for @weatherClock.
  ///
  /// In en, this message translates to:
  /// **'09:20 PM'**
  String get weatherClock;

  /// No description provided for @weatherCity.
  ///
  /// In en, this message translates to:
  /// **'Addis Ababa'**
  String get weatherCity;

  /// No description provided for @weatherTemp.
  ///
  /// In en, this message translates to:
  /// **'18°C'**
  String get weatherTemp;

  /// No description provided for @weatherCondition.
  ///
  /// In en, this message translates to:
  /// **'Partly Cloudy'**
  String get weatherCondition;

  /// No description provided for @humidityLine.
  ///
  /// In en, this message translates to:
  /// **'Humidity: 40%'**
  String get humidityLine;

  /// No description provided for @rainChanceLine.
  ///
  /// In en, this message translates to:
  /// **'Rain: 0%'**
  String get rainChanceLine;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get quickActions;

  /// No description provided for @weatherForecast.
  ///
  /// In en, this message translates to:
  /// **'Weather Forecast'**
  String get weatherForecast;

  /// No description provided for @pestId.
  ///
  /// In en, this message translates to:
  /// **'Pest ID'**
  String get pestId;

  /// No description provided for @marketAction.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get marketAction;

  /// No description provided for @assistantAction.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistantAction;

  /// No description provided for @dataConsents.
  ///
  /// In en, this message translates to:
  /// **'Data Consents'**
  String get dataConsents;

  /// No description provided for @grievances.
  ///
  /// In en, this message translates to:
  /// **'Grievances'**
  String get grievances;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @reviewDataSharing.
  ///
  /// In en, this message translates to:
  /// **'Review your data sharing settings'**
  String get reviewDataSharing;

  /// No description provided for @checkCreditEligibility.
  ///
  /// In en, this message translates to:
  /// **'Check your credit eligibility'**
  String get checkCreditEligibility;

  /// No description provided for @trendingPrices.
  ///
  /// In en, this message translates to:
  /// **'Trending Prices'**
  String get trendingPrices;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @priceUnit.
  ///
  /// In en, this message translates to:
  /// **'ETB/qt'**
  String get priceUnit;

  /// No description provided for @priceTeffTitle.
  ///
  /// In en, this message translates to:
  /// **'Teff'**
  String get priceTeffTitle;

  /// No description provided for @priceTeffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'White · Addis Ababa (NMIS)'**
  String get priceTeffSubtitle;

  /// No description provided for @priceTeffAmount.
  ///
  /// In en, this message translates to:
  /// **'7,800'**
  String get priceTeffAmount;

  /// No description provided for @priceTeffChange.
  ///
  /// In en, this message translates to:
  /// **'+2.4%'**
  String get priceTeffChange;

  /// No description provided for @priceMaizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get priceMaizeTitle;

  /// No description provided for @priceMaizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'White · Adama'**
  String get priceMaizeSubtitle;

  /// No description provided for @priceMaizeAmount.
  ///
  /// In en, this message translates to:
  /// **'3,150'**
  String get priceMaizeAmount;

  /// No description provided for @priceMaizeChange.
  ///
  /// In en, this message translates to:
  /// **'-1.1%'**
  String get priceMaizeChange;

  /// No description provided for @priceWheatTitle.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get priceWheatTitle;

  /// No description provided for @priceWheatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bread · Bahir Dar'**
  String get priceWheatSubtitle;

  /// No description provided for @priceWheatAmount.
  ///
  /// In en, this message translates to:
  /// **'4,600'**
  String get priceWheatAmount;

  /// No description provided for @priceWheatChange.
  ///
  /// In en, this message translates to:
  /// **'+0.8%'**
  String get priceWheatChange;

  /// No description provided for @marketPrices.
  ///
  /// In en, this message translates to:
  /// **'Market Prices'**
  String get marketPrices;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @pricesAsOf.
  ///
  /// In en, this message translates to:
  /// **'Prices as of 5 Oct 2026 · NMIS feed'**
  String get pricesAsOf;

  /// No description provided for @pricesFeedLine.
  ///
  /// In en, this message translates to:
  /// **'NMIS · prices as of 5 Oct 2026'**
  String get pricesFeedLine;

  /// No description provided for @regionAll.
  ///
  /// In en, this message translates to:
  /// **'All regions'**
  String get regionAll;

  /// No description provided for @regionAddisAbaba.
  ///
  /// In en, this message translates to:
  /// **'Addis Ababa'**
  String get regionAddisAbaba;

  /// No description provided for @regionOromia.
  ///
  /// In en, this message translates to:
  /// **'Oromia'**
  String get regionOromia;

  /// No description provided for @regionAmhara.
  ///
  /// In en, this message translates to:
  /// **'Amhara'**
  String get regionAmhara;

  /// No description provided for @regionTigray.
  ///
  /// In en, this message translates to:
  /// **'Tigray'**
  String get regionTigray;

  /// No description provided for @regionSidama.
  ///
  /// In en, this message translates to:
  /// **'Sidama'**
  String get regionSidama;

  /// No description provided for @regionDireDawa.
  ///
  /// In en, this message translates to:
  /// **'Dire Dawa'**
  String get regionDireDawa;

  /// No description provided for @sellCrop.
  ///
  /// In en, this message translates to:
  /// **'Sell Crop'**
  String get sellCrop;

  /// No description provided for @cropField.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropField;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @postListing.
  ///
  /// In en, this message translates to:
  /// **'Post listing'**
  String get postListing;

  /// No description provided for @selectCrop.
  ///
  /// In en, this message translates to:
  /// **'Select Crop'**
  String get selectCrop;

  /// No description provided for @selectMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Select Marketplace'**
  String get selectMarketplace;

  /// No description provided for @varietyGrade.
  ///
  /// In en, this message translates to:
  /// **'Variety / grade'**
  String get varietyGrade;

  /// No description provided for @quantityQt.
  ///
  /// In en, this message translates to:
  /// **'Quantity (qt)'**
  String get quantityQt;

  /// No description provided for @pricePerQt.
  ///
  /// In en, this message translates to:
  /// **'Price per qt (ETB)'**
  String get pricePerQt;

  /// No description provided for @marketplaceField.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplaceField;

  /// No description provided for @selectCropHint.
  ///
  /// In en, this message translates to:
  /// **'Select crop'**
  String get selectCropHint;

  /// No description provided for @selectMarketplaceHint.
  ///
  /// In en, this message translates to:
  /// **'Select marketplace'**
  String get selectMarketplaceHint;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @setPriceAlert.
  ///
  /// In en, this message translates to:
  /// **'Set price alert'**
  String get setPriceAlert;

  /// No description provided for @priceAlertSaved.
  ///
  /// In en, this message translates to:
  /// **'Price alert saved on this phone'**
  String get priceAlertSaved;

  /// No description provided for @nearbyMarkets.
  ///
  /// In en, this message translates to:
  /// **'Nearby markets'**
  String get nearbyMarkets;

  /// No description provided for @marketField.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get marketField;

  /// No description provided for @priceField.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceField;

  /// No description provided for @weeklyChange.
  ///
  /// In en, this message translates to:
  /// **'Weekly change'**
  String get weeklyChange;

  /// No description provided for @regionField.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get regionField;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @browseMarkets.
  ///
  /// In en, this message translates to:
  /// **'Browse by region, woreda & kebele'**
  String get browseMarkets;

  /// No description provided for @hintQuantity.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get hintQuantity;

  /// No description provided for @hintPrice.
  ///
  /// In en, this message translates to:
  /// **'e.g. 7,800'**
  String get hintPrice;

  /// No description provided for @cartLineDetail.
  ///
  /// In en, this message translates to:
  /// **'{qty} qt × {price}'**
  String cartLineDetail(int qty, String price);

  /// No description provided for @totalWithUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} ETB'**
  String totalWithUnit(String amount);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get navCredit;

  /// No description provided for @needLoans.
  ///
  /// In en, this message translates to:
  /// **'Need Loans?'**
  String get needLoans;

  /// No description provided for @creditIntro.
  ///
  /// In en, this message translates to:
  /// **'Agricultural loans from Commercial Bank of Ethiopia. Explore loans, check eligibility and manage application'**
  String get creditIntro;

  /// No description provided for @browseLoanOffers.
  ///
  /// In en, this message translates to:
  /// **'Browse loan offers'**
  String get browseLoanOffers;

  /// No description provided for @browseLoanOffersHint.
  ///
  /// In en, this message translates to:
  /// **'3 CBE products'**
  String get browseLoanOffersHint;

  /// No description provided for @checkEligibility.
  ///
  /// In en, this message translates to:
  /// **'Check eligibility'**
  String get checkEligibility;

  /// No description provided for @creditScoreLine.
  ///
  /// In en, this message translates to:
  /// **'Your credit score: 682'**
  String get creditScoreLine;

  /// No description provided for @startApplication.
  ///
  /// In en, this message translates to:
  /// **'Start application'**
  String get startApplication;

  /// No description provided for @applyInSteps.
  ///
  /// In en, this message translates to:
  /// **'Apply in 3 steps'**
  String get applyInSteps;

  /// No description provided for @manageDataSharing.
  ///
  /// In en, this message translates to:
  /// **'Manage data sharing'**
  String get manageDataSharing;

  /// No description provided for @lendersNeed.
  ///
  /// In en, this message translates to:
  /// **'Lenders need these to score you'**
  String get lendersNeed;

  /// No description provided for @yourApplications.
  ///
  /// In en, this message translates to:
  /// **'Your applications'**
  String get yourApplications;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get viewHistory;

  /// No description provided for @loanOffers.
  ///
  /// In en, this message translates to:
  /// **'Loan Offers'**
  String get loanOffers;

  /// No description provided for @loanFilterSeed.
  ///
  /// In en, this message translates to:
  /// **'Seed'**
  String get loanFilterSeed;

  /// No description provided for @loanFilterInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get loanFilterInput;

  /// No description provided for @loanEligible.
  ///
  /// In en, this message translates to:
  /// **'Eligible'**
  String get loanEligible;

  /// No description provided for @consentNeeded.
  ///
  /// In en, this message translates to:
  /// **'Consent needed'**
  String get consentNeeded;

  /// No description provided for @creditScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit score 682'**
  String get creditScoreTitle;

  /// No description provided for @eligibleCount.
  ///
  /// In en, this message translates to:
  /// **'You\'re eligible for {count} of {total} products'**
  String eligibleCount(int count, int total);

  /// No description provided for @eligibleForYou.
  ///
  /// In en, this message translates to:
  /// **'Eligible for you'**
  String get eligibleForYou;

  /// No description provided for @incomeConsentBanner.
  ///
  /// In en, this message translates to:
  /// **'CBE Agri Input Finance needs your income-data consent.'**
  String get incomeConsentBanner;

  /// No description provided for @grantIncomeConsent.
  ///
  /// In en, this message translates to:
  /// **'Grant income consent'**
  String get grantIncomeConsent;

  /// No description provided for @browseOffers.
  ///
  /// In en, this message translates to:
  /// **'Browse offers'**
  String get browseOffers;

  /// No description provided for @requirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get requirements;

  /// No description provided for @cropDataConsent.
  ///
  /// In en, this message translates to:
  /// **'Crop data consent (CBO)'**
  String get cropDataConsent;

  /// No description provided for @landRegistryConsent.
  ///
  /// In en, this message translates to:
  /// **'Land registry consent'**
  String get landRegistryConsent;

  /// No description provided for @faydaVerified.
  ///
  /// In en, this message translates to:
  /// **'Fayda ID verified'**
  String get faydaVerified;

  /// No description provided for @eligibleBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re eligible — credit score 682.'**
  String get eligibleBanner;

  /// No description provided for @applyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get applyNow;

  /// No description provided for @loanAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get loanAmount;

  /// No description provided for @loanInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get loanInterest;

  /// No description provided for @loanTenure.
  ///
  /// In en, this message translates to:
  /// **'Tenure'**
  String get loanTenure;

  /// No description provided for @loanProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get loanProvider;

  /// No description provided for @loanCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get loanCategory;

  /// No description provided for @loanBank.
  ///
  /// In en, this message translates to:
  /// **'Comm. Bank of Ethiopia'**
  String get loanBank;

  /// No description provided for @applicationStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Application · Step {step} of 3'**
  String applicationStepTitle(int step);

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stepDetails;

  /// No description provided for @stepLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get stepLoan;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stepReview;

  /// No description provided for @prefilledFayda.
  ///
  /// In en, this message translates to:
  /// **'Prefilled from your Fayda profile.'**
  String get prefilledFayda;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldFullName;

  /// No description provided for @fieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldPhone;

  /// No description provided for @fieldWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda / kebele'**
  String get fieldWoreda;

  /// No description provided for @fieldLandSize.
  ///
  /// In en, this message translates to:
  /// **'Land size'**
  String get fieldLandSize;

  /// No description provided for @fieldId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get fieldId;

  /// No description provided for @fieldLoanProduct.
  ///
  /// In en, this message translates to:
  /// **'Loan product'**
  String get fieldLoanProduct;

  /// No description provided for @fieldAmountEtb.
  ///
  /// In en, this message translates to:
  /// **'Amount (ETB)'**
  String get fieldAmountEtb;

  /// No description provided for @fieldPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get fieldPurpose;

  /// No description provided for @fieldDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get fieldDuration;

  /// No description provided for @fieldPrimaryCrop.
  ///
  /// In en, this message translates to:
  /// **'Primary crop'**
  String get fieldPrimaryCrop;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @reviewApplication.
  ///
  /// In en, this message translates to:
  /// **'Review application'**
  String get reviewApplication;

  /// No description provided for @submitApplicationAction.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get submitApplicationAction;

  /// No description provided for @loanPurpose.
  ///
  /// In en, this message translates to:
  /// **'Loan Purpose'**
  String get loanPurpose;

  /// No description provided for @purposeSeeds.
  ///
  /// In en, this message translates to:
  /// **'Seeds'**
  String get purposeSeeds;

  /// No description provided for @purposeFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get purposeFertilizer;

  /// No description provided for @purposeEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get purposeEquipment;

  /// No description provided for @purposeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get purposeOther;

  /// No description provided for @applicantName.
  ///
  /// In en, this message translates to:
  /// **'Abebe Bekele Tadesse'**
  String get applicantName;

  /// No description provided for @applicantPhone.
  ///
  /// In en, this message translates to:
  /// **'+251 987 654 3210'**
  String get applicantPhone;

  /// No description provided for @applicantPlace.
  ///
  /// In en, this message translates to:
  /// **'Bishoftu · Bishoftu 03'**
  String get applicantPlace;

  /// No description provided for @applicantLand.
  ///
  /// In en, this message translates to:
  /// **'12 acres'**
  String get applicantLand;

  /// No description provided for @applicantFayda.
  ///
  /// In en, this message translates to:
  /// **'Fayda - 29838928923'**
  String get applicantFayda;

  /// No description provided for @applicantShort.
  ///
  /// In en, this message translates to:
  /// **'Abebe B. Tadesse'**
  String get applicantShort;

  /// No description provided for @applicationAmount.
  ///
  /// In en, this message translates to:
  /// **'20,000'**
  String get applicationAmount;

  /// No description provided for @applicationDuration.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get applicationDuration;

  /// No description provided for @applicationCrop.
  ///
  /// In en, this message translates to:
  /// **'Teff'**
  String get applicationCrop;

  /// No description provided for @applicationNote.
  ///
  /// In en, this message translates to:
  /// **'Teff & wheat season prep'**
  String get applicationNote;

  /// No description provided for @reviewAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get reviewAmount;

  /// No description provided for @reviewProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get reviewProduct;

  /// No description provided for @reviewPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get reviewPurpose;

  /// No description provided for @reviewDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get reviewDuration;

  /// No description provided for @reviewApplicant.
  ///
  /// In en, this message translates to:
  /// **'Applicant'**
  String get reviewApplicant;

  /// No description provided for @reviewBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get reviewBank;

  /// No description provided for @applicationNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String applicationNoteLabel(String note);

  /// No description provided for @cbeDecision.
  ///
  /// In en, this message translates to:
  /// **'Final decision & disbursement handled by CBE.'**
  String get cbeDecision;

  /// No description provided for @applicationStatus.
  ///
  /// In en, this message translates to:
  /// **'Application Status'**
  String get applicationStatus;

  /// No description provided for @loanTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan type'**
  String get loanTypeLabel;

  /// No description provided for @loanProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Loan product'**
  String get loanProductLabel;

  /// No description provided for @applicationCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get applicationCreated;

  /// No description provided for @applicationHistory.
  ///
  /// In en, this message translates to:
  /// **'Application History'**
  String get applicationHistory;

  /// No description provided for @underReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get underReview;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRepaid.
  ///
  /// In en, this message translates to:
  /// **'Repaid'**
  String get statusRepaid;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @progressSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get progressSubmitted;

  /// No description provided for @progressSubmittedDetail.
  ///
  /// In en, this message translates to:
  /// **'10 Jul 2026 · Application'**
  String get progressSubmittedDetail;

  /// No description provided for @progressReviewDetail.
  ///
  /// In en, this message translates to:
  /// **'11 Jul 2026 · Documents'**
  String get progressReviewDetail;

  /// No description provided for @progressAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get progressAssessment;

  /// No description provided for @progressApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get progressApproval;

  /// No description provided for @progressDisbursement.
  ///
  /// In en, this message translates to:
  /// **'Disbursement'**
  String get progressDisbursement;

  /// No description provided for @progressPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get progressPending;

  /// No description provided for @disbursementNote.
  ///
  /// In en, this message translates to:
  /// **'Disbursement handled by CBE once approved.'**
  String get disbursementNote;

  /// No description provided for @seedLoanCategory.
  ///
  /// In en, this message translates to:
  /// **'Seed loan'**
  String get seedLoanCategory;

  /// No description provided for @inputLoanCategory.
  ///
  /// In en, this message translates to:
  /// **'Input loan'**
  String get inputLoanCategory;

  /// No description provided for @livestockLoanCategory.
  ///
  /// In en, this message translates to:
  /// **'Livestock loan'**
  String get livestockLoanCategory;

  /// No description provided for @navMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get navMarket;

  /// No description provided for @navFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get navFaq;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @weatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather Alerts'**
  String get weatherAlerts;

  /// No description provided for @weatherAlertBanner.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain expected in your area from 12 Oct - 14 Oct'**
  String get weatherAlertBanner;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My Location'**
  String get myLocation;

  /// No description provided for @otherCities.
  ///
  /// In en, this message translates to:
  /// **'Other cities'**
  String get otherCities;

  /// No description provided for @addCity.
  ///
  /// In en, this message translates to:
  /// **'Add City +'**
  String get addCity;

  /// No description provided for @homeSuffix.
  ///
  /// In en, this message translates to:
  /// **'· Home'**
  String get homeSuffix;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCity;

  /// No description provided for @removeCity.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeCity(String name);

  /// No description provided for @searchCities.
  ///
  /// In en, this message translates to:
  /// **'Search 30 cities...'**
  String get searchCities;

  /// No description provided for @noCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities found'**
  String get noCitiesFound;

  /// No description provided for @sevenDayForecast.
  ///
  /// In en, this message translates to:
  /// **'7-Days Forecast'**
  String get sevenDayForecast;

  /// No description provided for @humidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidityLabel;

  /// No description provided for @rainLabel.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get rainLabel;

  /// No description provided for @updatedMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String updatedMinutesAgo(int minutes);

  /// No description provided for @weatherLoadError.
  ///
  /// In en, this message translates to:
  /// **'Weather could not be loaded.'**
  String get weatherLoadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @activeAdvisories.
  ///
  /// In en, this message translates to:
  /// **'Active advisories'**
  String get activeAdvisories;

  /// No description provided for @alertsFooter.
  ///
  /// In en, this message translates to:
  /// **'Advisories are sourced from the National Meteorology Agency.'**
  String get alertsFooter;

  /// No description provided for @weatherSeverityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get weatherSeverityHigh;

  /// No description provided for @severityHigh.
  ///
  /// In en, this message translates to:
  /// **'Severity: High'**
  String get severityHigh;

  /// No description provided for @severityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get severityMedium;

  /// No description provided for @severityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get severityLow;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @brandMark.
  ///
  /// In en, this message translates to:
  /// **'oan'**
  String get brandMark;

  /// No description provided for @farmerName.
  ///
  /// In en, this message translates to:
  /// **'Abebe Kebede'**
  String get farmerName;

  /// No description provided for @farmerPlace.
  ///
  /// In en, this message translates to:
  /// **'Akaki Kality, Addis Ababa'**
  String get farmerPlace;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Info'**
  String get personalInfo;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @accountInfo.
  ///
  /// In en, this message translates to:
  /// **'Account Info'**
  String get accountInfo;

  /// No description provided for @accountInformation.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get accountInformation;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @userRole.
  ///
  /// In en, this message translates to:
  /// **'User role'**
  String get userRole;

  /// No description provided for @organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organization;

  /// No description provided for @employeeEmail.
  ///
  /// In en, this message translates to:
  /// **'Employ email ID'**
  String get employeeEmail;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @faydaId.
  ///
  /// In en, this message translates to:
  /// **'Fayda ID'**
  String get faydaId;

  /// No description provided for @faydaIdValue.
  ///
  /// In en, this message translates to:
  /// **'FY-2026-XXXX'**
  String get faydaIdValue;

  /// No description provided for @landSize.
  ///
  /// In en, this message translates to:
  /// **'Land Holdings'**
  String get landSize;

  /// No description provided for @sourceOfIncome.
  ///
  /// In en, this message translates to:
  /// **'Source of income'**
  String get sourceOfIncome;

  /// No description provided for @cropsGrown.
  ///
  /// In en, this message translates to:
  /// **'Crops Grown'**
  String get cropsGrown;

  /// No description provided for @livestockOwned.
  ///
  /// In en, this message translates to:
  /// **'Livestock Owned'**
  String get livestockOwned;

  /// No description provided for @hectareUnit.
  ///
  /// In en, this message translates to:
  /// **'ha'**
  String get hectareUnit;

  /// No description provided for @tapToChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to change photo'**
  String get tapToChangePhoto;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @profileLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get profileLocation;

  /// No description provided for @landSizeHa.
  ///
  /// In en, this message translates to:
  /// **'Land size (ha)'**
  String get landSizeHa;

  /// No description provided for @crops.
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get crops;

  /// No description provided for @livestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock'**
  String get livestock;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get nameRequired;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @readScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Hear on-screen text in your language'**
  String get readScreenHint;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove your profile and related offline data from this device.'**
  String get deleteAccountMessage;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile Updated'**
  String get profileUpdated;

  /// No description provided for @profileUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your profile information has been saved successfully.'**
  String get profileUpdatedMessage;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @makeMoreChanges.
  ///
  /// In en, this message translates to:
  /// **'Make more changes'**
  String get makeMoreChanges;

  /// No description provided for @noGrievancesYet.
  ///
  /// In en, this message translates to:
  /// **'No grievances yet'**
  String get noGrievancesYet;

  /// No description provided for @noGrievancesMessage.
  ///
  /// In en, this message translates to:
  /// **'When you submit an issue it will appear here.'**
  String get noGrievancesMessage;

  /// No description provided for @applicationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get applicationSubmitted;

  /// No description provided for @applicationSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'{reference} · We will notify you on updates.'**
  String applicationSubmittedMessage(String reference);

  /// No description provided for @viewStatus.
  ///
  /// In en, this message translates to:
  /// **'View status'**
  String get viewStatus;

  /// No description provided for @backToCredit.
  ///
  /// In en, this message translates to:
  /// **'Back to Credit'**
  String get backToCredit;

  /// No description provided for @listingPosted.
  ///
  /// In en, this message translates to:
  /// **'Listing posted'**
  String get listingPosted;

  /// No description provided for @listingPostedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your {crop} listing is now live in the market.'**
  String listingPostedMessage(String crop);

  /// No description provided for @viewListing.
  ///
  /// In en, this message translates to:
  /// **'View listing'**
  String get viewListing;

  /// No description provided for @backToMarket.
  ///
  /// In en, this message translates to:
  /// **'Back to Market'**
  String get backToMarket;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @tryAgainMoment.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get tryAgainMoment;

  /// No description provided for @loadingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingEllipsis;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try a different region or crop filter.'**
  String get noResultsMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpAndSupport;

  /// No description provided for @homeScreenLayout.
  ///
  /// In en, this message translates to:
  /// **'Home screen layout'**
  String get homeScreenLayout;

  /// No description provided for @homeScreenLayoutHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how your services appear on Home'**
  String get homeScreenLayoutHint;

  /// No description provided for @threePerRow.
  ///
  /// In en, this message translates to:
  /// **'3 per row'**
  String get threePerRow;

  /// No description provided for @threePerRowHint.
  ///
  /// In en, this message translates to:
  /// **'Bigger icons, easier to read'**
  String get threePerRowHint;

  /// No description provided for @fourPerRow.
  ///
  /// In en, this message translates to:
  /// **'4 per row'**
  String get fourPerRow;

  /// No description provided for @fourPerRowHint.
  ///
  /// In en, this message translates to:
  /// **'More services at a glance'**
  String get fourPerRowHint;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get highContrast;

  /// No description provided for @highContrastHint.
  ///
  /// In en, this message translates to:
  /// **'Improve text visibility'**
  String get highContrastHint;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @darkModeHint.
  ///
  /// In en, this message translates to:
  /// **'Easier on the eyes at night'**
  String get darkModeHint;

  /// No description provided for @notificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Weather, prices & scheme alerts'**
  String get notificationsHint;

  /// No description provided for @dataAndAccount.
  ///
  /// In en, this message translates to:
  /// **'Data & account'**
  String get dataAndAccount;

  /// No description provided for @exportMyData.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportMyData;

  /// No description provided for @exportMyDataHint.
  ///
  /// In en, this message translates to:
  /// **'Download a copy of your records'**
  String get exportMyDataHint;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @securityHint.
  ///
  /// In en, this message translates to:
  /// **'Manage your passwords'**
  String get securityHint;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a password that is easy for you to remember, but hard for others to guess.'**
  String get changePasswordHint;

  /// No description provided for @changePasswordLead.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password and choose a new one.'**
  String get changePasswordLead;

  /// No description provided for @changePasswordOtpLead.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to your phone.'**
  String get changePasswordOtpLead;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 8 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordMustDiffer.
  ///
  /// In en, this message translates to:
  /// **'New password must be different from the current one.'**
  String get passwordMustDiffer;

  /// No description provided for @passwordCodeSent.
  ///
  /// In en, this message translates to:
  /// **'A code has been sent to {destination}, your registered phone number.'**
  String passwordCodeSent(String destination);

  /// No description provided for @oneTimeCode.
  ///
  /// In en, this message translates to:
  /// **'One-time code'**
  String get oneTimeCode;

  /// No description provided for @sixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get sixDigitCode;

  /// No description provided for @otpSixDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get otpSixDigits;

  /// No description provided for @resendCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCodeAction;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @passwordChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChangedTitle;

  /// No description provided for @passwordChangedSignOut.
  ///
  /// In en, this message translates to:
  /// **'For your security you will be signed out. Sign in again with your new password.'**
  String get passwordChangedSignOut;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get signInAgain;

  /// No description provided for @enterPasswordsAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter your passwords again to get a new code.'**
  String get enterPasswordsAgain;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @createPassword.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get createPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @reenterPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get reenterPassword;

  /// No description provided for @passwordRuleLengthSentence.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get passwordRuleLengthSentence;

  /// No description provided for @passwordRuleNumberSentence.
  ///
  /// In en, this message translates to:
  /// **'Include a number.'**
  String get passwordRuleNumberSentence;

  /// No description provided for @passwordRuleLetterSentence.
  ///
  /// In en, this message translates to:
  /// **'Include a letter.'**
  String get passwordRuleLetterSentence;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get updatePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully.'**
  String get passwordChanged;

  /// No description provided for @passwordChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'The password could not be changed. Try again.'**
  String get passwordChangeFailed;

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @okAction.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okAction;

  /// No description provided for @passwordOtpNote.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a one-time code to confirm your number.'**
  String get passwordOtpNote;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About OpenAgriNet'**
  String get aboutApp;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Ethiopia Farmer Platform'**
  String get aboutTagline;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'OpenAgriNet connects Ethiopian farmers with weather, markets, credit, advisory and grievance services.'**
  String get aboutBody;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @cropTeff.
  ///
  /// In en, this message translates to:
  /// **'Teff'**
  String get cropTeff;

  /// No description provided for @cropMaize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get cropMaize;

  /// No description provided for @cropWheat.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get cropWheat;

  /// No description provided for @cropSorghum.
  ///
  /// In en, this message translates to:
  /// **'Sorghum'**
  String get cropSorghum;

  /// No description provided for @cropBarley.
  ///
  /// In en, this message translates to:
  /// **'Barley'**
  String get cropBarley;

  /// No description provided for @cropCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get cropCoffee;

  /// No description provided for @cropSesame.
  ///
  /// In en, this message translates to:
  /// **'Sesame'**
  String get cropSesame;

  /// No description provided for @cropChickpea.
  ///
  /// In en, this message translates to:
  /// **'Chickpea'**
  String get cropChickpea;

  /// No description provided for @livestockCattle.
  ///
  /// In en, this message translates to:
  /// **'Cattle'**
  String get livestockCattle;

  /// No description provided for @livestockSheep.
  ///
  /// In en, this message translates to:
  /// **'Sheep'**
  String get livestockSheep;

  /// No description provided for @livestockGoat.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get livestockGoat;

  /// No description provided for @livestockPoultry.
  ///
  /// In en, this message translates to:
  /// **'Poultry'**
  String get livestockPoultry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutQuestion;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need your phone number to sign back in.'**
  String get logOutMessage;

  /// No description provided for @allowCameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access'**
  String get allowCameraTitle;

  /// No description provided for @allowCameraMessage.
  ///
  /// In en, this message translates to:
  /// **'Pest ID needs your camera to photograph pests and diseases.'**
  String get allowCameraMessage;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @allowLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get allowLocationTitle;

  /// No description provided for @allowLocationMessage.
  ///
  /// In en, this message translates to:
  /// **'Used to show weather and market prices near you.'**
  String get allowLocationMessage;

  /// No description provided for @enableNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableNotificationsTitle;

  /// No description provided for @enableNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Get weather alerts, price updates and grievance replies.'**
  String get enableNotificationsMessage;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @submitApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit application?'**
  String get submitApplicationTitle;

  /// No description provided for @submitApplicationMessage.
  ///
  /// In en, this message translates to:
  /// **'CBO Agri Input Loan · 30,000 ETB'**
  String get submitApplicationMessage;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @reviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Review again'**
  String get reviewAgain;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @selectLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language. You can change this anytime in Settings.'**
  String get selectLanguageHint;

  /// No description provided for @faqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Farming tools & information.\nFind Simple answers to common farming questions.'**
  String get faqSubtitle;

  /// No description provided for @cropFaq.
  ///
  /// In en, this message translates to:
  /// **'Crop FAQ'**
  String get cropFaq;

  /// No description provided for @livestockFaq.
  ///
  /// In en, this message translates to:
  /// **'Livestock FAQ'**
  String get livestockFaq;

  /// No description provided for @cropFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Teff, Maize, Wheat, Rice'**
  String get cropFaqSubtitle;

  /// No description provided for @livestockFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dairy, Beekeeping, Fish'**
  String get livestockFaqSubtitle;

  /// No description provided for @pestFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo to identify'**
  String get pestFaqSubtitle;

  /// No description provided for @marketplaces.
  ///
  /// In en, this message translates to:
  /// **'Marketplaces'**
  String get marketplaces;

  /// No description provided for @marketplacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'By region, woreda & kebele'**
  String get marketplacesSubtitle;

  /// No description provided for @marketPlace.
  ///
  /// In en, this message translates to:
  /// **'Market Place'**
  String get marketPlace;

  /// No description provided for @marketPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy quality farm inputs and sell your produce'**
  String get marketPlaceTitle;

  /// No description provided for @marketPlaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fair prices and trusted sellers.'**
  String get marketPlaceSubtitle;

  /// No description provided for @cropsHint.
  ///
  /// In en, this message translates to:
  /// **'Grains, pulses, etc.'**
  String get cropsHint;

  /// No description provided for @livestockHint.
  ///
  /// In en, this message translates to:
  /// **'Animals, milk, etc.'**
  String get livestockHint;

  /// No description provided for @marketPlaces.
  ///
  /// In en, this message translates to:
  /// **'Market Places'**
  String get marketPlaces;

  /// No description provided for @marketPlacesHint.
  ///
  /// In en, this message translates to:
  /// **'See nearby markets.'**
  String get marketPlacesHint;

  /// No description provided for @sellProduce.
  ///
  /// In en, this message translates to:
  /// **'Sell produce'**
  String get sellProduce;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @priceUnitHead.
  ///
  /// In en, this message translates to:
  /// **'ETB/head'**
  String get priceUnitHead;

  /// No description provided for @priceUnitBird.
  ///
  /// In en, this message translates to:
  /// **'ETB/bird'**
  String get priceUnitBird;

  /// No description provided for @livestockOx.
  ///
  /// In en, this message translates to:
  /// **'Ox'**
  String get livestockOx;

  /// No description provided for @livestockCow.
  ///
  /// In en, this message translates to:
  /// **'Cow'**
  String get livestockCow;

  /// No description provided for @livestockChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get livestockChicken;

  /// No description provided for @livestockCamel.
  ///
  /// In en, this message translates to:
  /// **'Camel'**
  String get livestockCamel;

  /// No description provided for @relatedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Related questions'**
  String get relatedQuestions;

  /// No description provided for @askAssistant.
  ///
  /// In en, this message translates to:
  /// **'Ask the Assistant'**
  String get askAssistant;

  /// No description provided for @identifyPest.
  ///
  /// In en, this message translates to:
  /// **'Identify a pest'**
  String get identifyPest;

  /// No description provided for @pestHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Identify a pests and diseases in your crops'**
  String get pestHomeTitle;

  /// No description provided for @pestHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your crop and get instant identification and advice.'**
  String get pestHomeSubtitle;

  /// No description provided for @identifyNewPest.
  ///
  /// In en, this message translates to:
  /// **'Identify a new pest'**
  String get identifyNewPest;

  /// No description provided for @identifyNewPestHint.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or choose from gallery'**
  String get identifyNewPestHint;

  /// No description provided for @viewPreviousResults.
  ///
  /// In en, this message translates to:
  /// **'View previous results'**
  String get viewPreviousResults;

  /// No description provided for @viewPreviousHint.
  ///
  /// In en, this message translates to:
  /// **'See your past identifications'**
  String get viewPreviousHint;

  /// No description provided for @pestQuickTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick tip'**
  String get pestQuickTipTitle;

  /// No description provided for @pestQuickTipBody.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the affected leaf, stem or pod. Keep the pest or damage in focus.'**
  String get pestQuickTipBody;

  /// No description provided for @pestWorksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline · No internet needed'**
  String get pestWorksOffline;

  /// No description provided for @pestSavedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Works offline · Saved on your device'**
  String get pestSavedOnDevice;

  /// No description provided for @identifyPestHint.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the affected leaf or pod. Keep the pest in focus.'**
  String get identifyPestHint;

  /// No description provided for @holdSteady.
  ///
  /// In en, this message translates to:
  /// **'Hold steady — fill the frame with the pest'**
  String get holdSteady;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get capturePhoto;

  /// No description provided for @takeClearPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo'**
  String get takeClearPhoto;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @uploadFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Upload from gallery'**
  String get uploadFromGallery;

  /// No description provided for @identifying.
  ///
  /// In en, this message translates to:
  /// **'Identifying'**
  String get identifying;

  /// No description provided for @readScreen.
  ///
  /// In en, this message translates to:
  /// **'Read Screen'**
  String get readScreen;

  /// No description provided for @analyzingImage.
  ///
  /// In en, this message translates to:
  /// **'Analyzing image...'**
  String get analyzingImage;

  /// No description provided for @matchingClasses.
  ///
  /// In en, this message translates to:
  /// **'Matching against {count} pest & disease classes'**
  String matchingClasses(int count);

  /// No description provided for @onDeviceModel.
  ///
  /// In en, this message translates to:
  /// **'On-device model · Pest-ID v4'**
  String get onDeviceModel;

  /// No description provided for @pestKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'This may take a few seconds. Please keep the app open.'**
  String get pestKeepOpen;

  /// No description provided for @viewResult.
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get viewResult;

  /// No description provided for @pestResults.
  ///
  /// In en, this message translates to:
  /// **'Pest results'**
  String get pestResults;

  /// No description provided for @pestSeverityBadge.
  ///
  /// In en, this message translates to:
  /// **'High severity'**
  String get pestSeverityBadge;

  /// No description provided for @matchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String matchPercent(int percent);

  /// No description provided for @podBorerName.
  ///
  /// In en, this message translates to:
  /// **'Pod borer (Helicoverpa)'**
  String get podBorerName;

  /// No description provided for @podBorerScientific.
  ///
  /// In en, this message translates to:
  /// **'Helicoverpa armigera'**
  String get podBorerScientific;

  /// No description provided for @podBorerSummary.
  ///
  /// In en, this message translates to:
  /// **'Caterpillars bore into pods and eat the developing seeds, causing direct yield loss.'**
  String get podBorerSummary;

  /// No description provided for @recommendedAction.
  ///
  /// In en, this message translates to:
  /// **'Recommended action'**
  String get recommendedAction;

  /// No description provided for @actionMonitorTitle.
  ///
  /// In en, this message translates to:
  /// **'Monitor with pheromone traps'**
  String get actionMonitorTitle;

  /// No description provided for @actionMonitorDetail.
  ///
  /// In en, this message translates to:
  /// **'Scout for eggs & larvae'**
  String get actionMonitorDetail;

  /// No description provided for @actionHandPick.
  ///
  /// In en, this message translates to:
  /// **'Hand-pick larvae where feasible'**
  String get actionHandPick;

  /// No description provided for @actionNaturalTitle.
  ///
  /// In en, this message translates to:
  /// **'Encourage natural enemies'**
  String get actionNaturalTitle;

  /// No description provided for @actionNaturalDetail.
  ///
  /// In en, this message translates to:
  /// **'Consider NPV / bio-pesticide'**
  String get actionNaturalDetail;

  /// No description provided for @actionConsult.
  ///
  /// In en, this message translates to:
  /// **'Consult your DA before chemical pesticide'**
  String get actionConsult;

  /// No description provided for @highSeverityBanner.
  ///
  /// In en, this message translates to:
  /// **'High severity — act within a few days.'**
  String get highSeverityBanner;

  /// No description provided for @saveToHistory.
  ///
  /// In en, this message translates to:
  /// **'Save to history'**
  String get saveToHistory;

  /// No description provided for @savedToHistory.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get savedToHistory;

  /// No description provided for @postToIdentify.
  ///
  /// In en, this message translates to:
  /// **'Post to identify'**
  String get postToIdentify;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or photo library. Allow access, then try again.'**
  String get photoUnavailable;

  /// No description provided for @pestNotIdentified.
  ///
  /// In en, this message translates to:
  /// **'No pest was identified in this photo. Take a closer photo of the damage.'**
  String get pestNotIdentified;

  /// No description provided for @pestTryAnotherPhoto.
  ///
  /// In en, this message translates to:
  /// **'Try another photo'**
  String get pestTryAnotherPhoto;

  /// No description provided for @pestSeverityMediumBanner.
  ///
  /// In en, this message translates to:
  /// **'Medium severity — keep checking the field.'**
  String get pestSeverityMediumBanner;

  /// No description provided for @pestSeverityLowBanner.
  ///
  /// In en, this message translates to:
  /// **'Low severity — keep watching the crop.'**
  String get pestSeverityLowBanner;

  /// No description provided for @assistantHello.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}!'**
  String assistantHello(String name);

  /// No description provided for @assistantHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How can I help your farm today?'**
  String get assistantHelpTitle;

  /// No description provided for @assistantSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask a question, speak or share a photo of a farming problem'**
  String get assistantSubtitle;

  /// No description provided for @recentChats.
  ///
  /// In en, this message translates to:
  /// **'Recent chats'**
  String get recentChats;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get newChat;

  /// No description provided for @askQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a question...'**
  String get askQuestionHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @assistantOfflineReply.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. Chats stay here with no connection.'**
  String get assistantOfflineReply;

  /// No description provided for @chatTeffTitle.
  ///
  /// In en, this message translates to:
  /// **'Teff planting season'**
  String get chatTeffTitle;

  /// No description provided for @chatTeffPreview.
  ///
  /// In en, this message translates to:
  /// **'The optimal planting window for Teff is late June to July.'**
  String get chatTeffPreview;

  /// No description provided for @chatTeffDate.
  ///
  /// In en, this message translates to:
  /// **'Apr 19'**
  String get chatTeffDate;

  /// No description provided for @chatTeffQuestion1.
  ///
  /// In en, this message translates to:
  /// **'When should I plant Teff in Oromia?'**
  String get chatTeffQuestion1;

  /// No description provided for @chatTeffAnswer1.
  ///
  /// In en, this message translates to:
  /// **'Teff is best planted at the onset of the main rains (late June to July). Prepare a fine, firm seedbed and broadcast seed evenly at 25-30 kg/ha for good establishment.'**
  String get chatTeffAnswer1;

  /// No description provided for @chatTeffQuestion2.
  ///
  /// In en, this message translates to:
  /// **'How much fertilizer?'**
  String get chatTeffQuestion2;

  /// No description provided for @chatTeffAnswer2.
  ///
  /// In en, this message translates to:
  /// **'Apply 100 kg/ha DAP at planting and 50 kg/ha urea as top-dressing at tillering, adjusted to your soil test.'**
  String get chatTeffAnswer2;

  /// No description provided for @chatLivestockTitle.
  ///
  /// In en, this message translates to:
  /// **'Livestock vaccination'**
  String get chatLivestockTitle;

  /// No description provided for @chatLivestockPreview.
  ///
  /// In en, this message translates to:
  /// **'Vaccinate cattle against blackleg before the rains.'**
  String get chatLivestockPreview;

  /// No description provided for @chatLivestockDate.
  ///
  /// In en, this message translates to:
  /// **'Apr 17'**
  String get chatLivestockDate;

  /// No description provided for @chatLivestockQuestion1.
  ///
  /// In en, this message translates to:
  /// **'When should I vaccinate my cattle?'**
  String get chatLivestockQuestion1;

  /// No description provided for @chatLivestockAnswer1.
  ///
  /// In en, this message translates to:
  /// **'Vaccinate cattle against lumpy skin disease and anthrax before the rainy season. Ask your woreda vet for the local calendar.'**
  String get chatLivestockAnswer1;

  /// No description provided for @chatLivestockQuestion2.
  ///
  /// In en, this message translates to:
  /// **'What if I miss a dose?'**
  String get chatLivestockQuestion2;

  /// No description provided for @chatLivestockAnswer2.
  ///
  /// In en, this message translates to:
  /// **'Catch up as soon as the vet can visit. Keep sick animals separate and record the date on this phone.'**
  String get chatLivestockAnswer2;

  /// No description provided for @chatSoilTitle.
  ///
  /// In en, this message translates to:
  /// **'Soil testing'**
  String get chatSoilTitle;

  /// No description provided for @chatSoilPreview.
  ///
  /// In en, this message translates to:
  /// **'You can get soil tested at your woreda office.'**
  String get chatSoilPreview;

  /// No description provided for @chatSoilDate.
  ///
  /// In en, this message translates to:
  /// **'Apr 14'**
  String get chatSoilDate;

  /// No description provided for @chatSoilQuestion1.
  ///
  /// In en, this message translates to:
  /// **'Where can I test my soil?'**
  String get chatSoilQuestion1;

  /// No description provided for @chatSoilAnswer1.
  ///
  /// In en, this message translates to:
  /// **'You can get soil tested at the woreda agriculture office or a nearby research center. Take samples from several spots in the field.'**
  String get chatSoilAnswer1;

  /// No description provided for @chatSoilQuestion2.
  ///
  /// In en, this message translates to:
  /// **'What should I ask for?'**
  String get chatSoilQuestion2;

  /// No description provided for @chatSoilAnswer2.
  ///
  /// In en, this message translates to:
  /// **'Ask for pH, nitrogen, phosphorus, and potassium. Use the result before you buy DAP or urea.'**
  String get chatSoilAnswer2;

  /// No description provided for @pestHistory.
  ///
  /// In en, this message translates to:
  /// **'Pest history'**
  String get pestHistory;

  /// No description provided for @pestHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No identifications saved on this phone yet.'**
  String get pestHistoryEmpty;

  /// No description provided for @previousResults.
  ///
  /// In en, this message translates to:
  /// **'Previous results'**
  String get previousResults;

  /// No description provided for @searchPestHistory.
  ///
  /// In en, this message translates to:
  /// **'Search by pest, crop or date ....'**
  String get searchPestHistory;

  /// No description provided for @pestFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pestFilterAll;

  /// No description provided for @fallArmyworm.
  ///
  /// In en, this message translates to:
  /// **'Fall armyworm'**
  String get fallArmyworm;

  /// No description provided for @leafSpotDisease.
  ///
  /// In en, this message translates to:
  /// **'Leaf spot disease'**
  String get leafSpotDisease;

  /// No description provided for @aphidName.
  ///
  /// In en, this message translates to:
  /// **'Aphid'**
  String get aphidName;

  /// No description provided for @rustDisease.
  ///
  /// In en, this message translates to:
  /// **'Rust disease'**
  String get rustDisease;

  /// No description provided for @cropCowpea.
  ///
  /// In en, this message translates to:
  /// **'Cowpea'**
  String get cropCowpea;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to OpenAgriNet'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your digital farming companion'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather & market prices'**
  String get onboardingWeatherTitle;

  /// No description provided for @onboardingWeatherBody.
  ///
  /// In en, this message translates to:
  /// **'Live 7-day forecasts and daily NMIS crop prices'**
  String get onboardingWeatherBody;

  /// No description provided for @onboardingCreditTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit & grievances'**
  String get onboardingCreditTitle;

  /// No description provided for @onboardingCreditBody.
  ///
  /// In en, this message translates to:
  /// **'Apply for CBE loans and raise issues to the right office'**
  String get onboardingCreditBody;

  /// No description provided for @onboardingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'You control your data'**
  String get onboardingDataTitle;

  /// No description provided for @onboardingDataBody.
  ///
  /// In en, this message translates to:
  /// **'Choose exactly what to share with Data Consents'**
  String get onboardingDataBody;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @consentHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data. Your choice.'**
  String get consentHeroTitle;

  /// No description provided for @consentHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Every consent you have granted for sharing your data. You can withdraw an active consent at any time — sharing stops immediately and all parties are notified.'**
  String get consentHeroBody;

  /// No description provided for @consentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your access'**
  String get consentWaiting;

  /// No description provided for @consentReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get consentReview;

  /// No description provided for @consentYours.
  ///
  /// In en, this message translates to:
  /// **'Your consents'**
  String get consentYours;

  /// No description provided for @consentWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw consent'**
  String get consentWithdraw;

  /// No description provided for @consentRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get consentRevoked;

  /// No description provided for @consentManagerTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent manager'**
  String get consentManagerTitle;

  /// No description provided for @consentShareQuestion.
  ///
  /// In en, this message translates to:
  /// **'Share your data?'**
  String get consentShareQuestion;

  /// No description provided for @consentAccessBySource.
  ///
  /// In en, this message translates to:
  /// **'They will be able to access by source'**
  String get consentAccessBySource;

  /// No description provided for @consentFarmerRegistry.
  ///
  /// In en, this message translates to:
  /// **'farmer_registry'**
  String get consentFarmerRegistry;

  /// No description provided for @consentFarmerDetails.
  ///
  /// In en, this message translates to:
  /// **'Farmer personal Details'**
  String get consentFarmerDetails;

  /// No description provided for @consentGrantNotice.
  ///
  /// In en, this message translates to:
  /// **'By granting you allow this sharing under the stated purpose only. You can withdraw anytime from your consent dashboard.'**
  String get consentGrantNotice;

  /// No description provided for @consentGrant.
  ///
  /// In en, this message translates to:
  /// **'Grant consent'**
  String get consentGrant;

  /// No description provided for @consentDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get consentDecline;

  /// No description provided for @revokeAccessAsk.
  ///
  /// In en, this message translates to:
  /// **'Revoke access?'**
  String get revokeAccessAsk;

  /// No description provided for @setUpConsents.
  ///
  /// In en, this message translates to:
  /// **'Set up consents'**
  String get setUpConsents;

  /// No description provided for @consentList.
  ///
  /// In en, this message translates to:
  /// **'Consent list'**
  String get consentList;

  /// No description provided for @consentHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get consentHistory;

  /// No description provided for @consentSafe.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe with us. You can change your consent anytime.'**
  String get consentSafe;

  /// No description provided for @consentActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get consentActive;

  /// No description provided for @consentInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get consentInactive;

  /// No description provided for @consentCountStatus.
  ///
  /// In en, this message translates to:
  /// **'{granted}/{total} · {status}'**
  String consentCountStatus(int granted, int total, String status);

  /// No description provided for @consentGrantedLine.
  ///
  /// In en, this message translates to:
  /// **'{granted} of {total} granted'**
  String consentGrantedLine(int granted, int total);

  /// No description provided for @lastDataShared.
  ///
  /// In en, this message translates to:
  /// **'Last data shared'**
  String get lastDataShared;

  /// No description provided for @consentStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Consent status'**
  String get consentStatusLabel;

  /// No description provided for @dataYouShare.
  ///
  /// In en, this message translates to:
  /// **'Data you share'**
  String get dataYouShare;

  /// No description provided for @requiredForCredit.
  ///
  /// In en, this message translates to:
  /// **'Required for credit'**
  String get requiredForCredit;

  /// No description provided for @optionalData.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalData;

  /// No description provided for @grantIncomeHistory.
  ///
  /// In en, this message translates to:
  /// **'Grant income history'**
  String get grantIncomeHistory;

  /// No description provided for @incomeHistoryBanner.
  ///
  /// In en, this message translates to:
  /// **'Grant Income history to unlock full loan eligibility.'**
  String get incomeHistoryBanner;

  /// No description provided for @revokeAllAccess.
  ///
  /// In en, this message translates to:
  /// **'Revoke all access'**
  String get revokeAllAccess;

  /// No description provided for @revokeAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke Access'**
  String get revokeAccessTitle;

  /// No description provided for @revokeAccessQuestion.
  ///
  /// In en, this message translates to:
  /// **'Revoke {name} access?'**
  String revokeAccessQuestion(String name);

  /// No description provided for @revokeAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Active applications may be affected.'**
  String get revokeAccessBody;

  /// No description provided for @revokeAccess.
  ///
  /// In en, this message translates to:
  /// **'Revoke access'**
  String get revokeAccess;

  /// No description provided for @grantAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Grant Access'**
  String get grantAccessTitle;

  /// No description provided for @grantRequest.
  ///
  /// In en, this message translates to:
  /// **'{name} is requesting access to the following data. You can change this anytime in Data Consents.'**
  String grantRequest(String name);

  /// No description provided for @requestedData.
  ///
  /// In en, this message translates to:
  /// **'Requested data'**
  String get requestedData;

  /// No description provided for @confirmWithOtp.
  ///
  /// In en, this message translates to:
  /// **'CONFIRM WITH OTP'**
  String get confirmWithOtp;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to +251 9XX XXX XXX'**
  String get otpSent;

  /// No description provided for @grantAccess.
  ///
  /// In en, this message translates to:
  /// **'Grant access'**
  String get grantAccess;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code in 00:24'**
  String get resendCode;

  /// No description provided for @sharingHistory.
  ///
  /// In en, this message translates to:
  /// **'Sharing History'**
  String get sharingHistory;

  /// No description provided for @setupConsentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Consents'**
  String get setupConsentsTitle;

  /// No description provided for @chooseWhatToShare.
  ///
  /// In en, this message translates to:
  /// **'Choose what to share'**
  String get chooseWhatToShare;

  /// No description provided for @chooseWhatBody.
  ///
  /// In en, this message translates to:
  /// **'You control which organizations can access your data.'**
  String get chooseWhatBody;

  /// No description provided for @consentOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get consentOn;

  /// No description provided for @consentOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get consentOff;

  /// No description provided for @consentCboName.
  ///
  /// In en, this message translates to:
  /// **'Coop Bank of Oromia'**
  String get consentCboName;

  /// No description provided for @consentCboDetailName.
  ///
  /// In en, this message translates to:
  /// **'Cooperative Bank of Oromia'**
  String get consentCboDetailName;

  /// No description provided for @consentCboSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Credit scoring & loan eligibility'**
  String get consentCboSubtitle;

  /// No description provided for @consentCboDetailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Agricultural credit scoring & loan eligibility'**
  String get consentCboDetailSubtitle;

  /// No description provided for @consentCboShort.
  ///
  /// In en, this message translates to:
  /// **'CBO'**
  String get consentCboShort;

  /// No description provided for @consentCboLastShared.
  ///
  /// In en, this message translates to:
  /// **'15 Apr 2026'**
  String get consentCboLastShared;

  /// No description provided for @consentAwashName.
  ///
  /// In en, this message translates to:
  /// **'Awash Bank'**
  String get consentAwashName;

  /// No description provided for @consentAwashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile banking & savings'**
  String get consentAwashSubtitle;

  /// No description provided for @consentAwashLastShared.
  ///
  /// In en, this message translates to:
  /// **'8 Sept 2026'**
  String get consentAwashLastShared;

  /// No description provided for @consentAtaName.
  ///
  /// In en, this message translates to:
  /// **'ATA Buyers Network'**
  String get consentAtaName;

  /// No description provided for @consentAtaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verified commodity buyers'**
  String get consentAtaSubtitle;

  /// No description provided for @consentAtaShort.
  ///
  /// In en, this message translates to:
  /// **'ATA'**
  String get consentAtaShort;

  /// No description provided for @consentAtaLastShared.
  ///
  /// In en, this message translates to:
  /// **'2 Sept 2026'**
  String get consentAtaLastShared;

  /// No description provided for @consentEthioName.
  ///
  /// In en, this message translates to:
  /// **'Ethio Telecom AgriSMS'**
  String get consentEthioName;

  /// No description provided for @consentEthioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'SMS market price alerts'**
  String get consentEthioSubtitle;

  /// No description provided for @consentEthioShort.
  ///
  /// In en, this message translates to:
  /// **'Ethio Telecom'**
  String get consentEthioShort;

  /// No description provided for @consentEthioLastShared.
  ///
  /// In en, this message translates to:
  /// **'2 Sept 2026'**
  String get consentEthioLastShared;

  /// No description provided for @consentNmisName.
  ///
  /// In en, this message translates to:
  /// **'NMIS Registry'**
  String get consentNmisName;

  /// No description provided for @consentNmisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'National market info system'**
  String get consentNmisSubtitle;

  /// No description provided for @consentNmisShort.
  ///
  /// In en, this message translates to:
  /// **'NMIS'**
  String get consentNmisShort;

  /// No description provided for @consentNmisLastShared.
  ///
  /// In en, this message translates to:
  /// **'Not shared yet'**
  String get consentNmisLastShared;

  /// No description provided for @consentShareCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop yield data'**
  String get consentShareCrop;

  /// No description provided for @consentShareLand.
  ///
  /// In en, this message translates to:
  /// **'Land ownership'**
  String get consentShareLand;

  /// No description provided for @consentShareIncome.
  ///
  /// In en, this message translates to:
  /// **'Income history'**
  String get consentShareIncome;

  /// No description provided for @consentShareFayda.
  ///
  /// In en, this message translates to:
  /// **'Fayda ID verification'**
  String get consentShareFayda;

  /// No description provided for @consentShareTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get consentShareTransaction;

  /// No description provided for @consentShareBuyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer identity'**
  String get consentShareBuyer;

  /// No description provided for @consentShareCommodity.
  ///
  /// In en, this message translates to:
  /// **'Commodity records'**
  String get consentShareCommodity;

  /// No description provided for @consentShareContact.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get consentShareContact;

  /// No description provided for @consentSharePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get consentSharePhone;

  /// No description provided for @consentShareAlerts.
  ///
  /// In en, this message translates to:
  /// **'Market price alerts'**
  String get consentShareAlerts;

  /// No description provided for @consentSharePrices.
  ///
  /// In en, this message translates to:
  /// **'Price submissions'**
  String get consentSharePrices;

  /// No description provided for @consentShareLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm location'**
  String get consentShareLocation;

  /// No description provided for @consentCategoryCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit & loans'**
  String get consentCategoryCredit;

  /// No description provided for @consentCategoryCreditHint.
  ///
  /// In en, this message translates to:
  /// **'Banks & microfinance'**
  String get consentCategoryCreditHint;

  /// No description provided for @consentCategoryMarket.
  ///
  /// In en, this message translates to:
  /// **'Market & buyers'**
  String get consentCategoryMarket;

  /// No description provided for @consentCategoryMarketHint.
  ///
  /// In en, this message translates to:
  /// **'Commodity network'**
  String get consentCategoryMarketHint;

  /// No description provided for @consentCategorySms.
  ///
  /// In en, this message translates to:
  /// **'SMS alerts'**
  String get consentCategorySms;

  /// No description provided for @consentCategorySmsHint.
  ///
  /// In en, this message translates to:
  /// **'Weather & prices'**
  String get consentCategorySmsHint;

  /// No description provided for @consentHistoryFarm.
  ///
  /// In en, this message translates to:
  /// **'Granted · Farm profile'**
  String get consentHistoryFarm;

  /// No description provided for @consentHistoryFarmWhen.
  ///
  /// In en, this message translates to:
  /// **'CBO · 12 Sept 2026'**
  String get consentHistoryFarmWhen;

  /// No description provided for @consentHistoryRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked · Transaction history'**
  String get consentHistoryRevoked;

  /// No description provided for @consentHistoryRevokedWhen.
  ///
  /// In en, this message translates to:
  /// **'Awash · 8 Sept 2026'**
  String get consentHistoryRevokedWhen;

  /// No description provided for @consentHistoryAlerts.
  ///
  /// In en, this message translates to:
  /// **'Granted · Market alerts'**
  String get consentHistoryAlerts;

  /// No description provided for @consentHistoryAlertsWhen.
  ///
  /// In en, this message translates to:
  /// **'Ethio Telecom · 2 Sept 2026'**
  String get consentHistoryAlertsWhen;

  /// No description provided for @grievanceHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'We are here to help!'**
  String get grievanceHelpTitle;

  /// No description provided for @grievanceHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Share feedback, report issues or raise a concern.'**
  String get grievanceHelpBody;

  /// No description provided for @grievanceFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get grievanceFilterAll;

  /// No description provided for @grievanceFilterSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get grievanceFilterSubmitted;

  /// No description provided for @grievanceFilterResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get grievanceFilterResolved;

  /// No description provided for @submitGrievance.
  ///
  /// In en, this message translates to:
  /// **'Submit Grievance'**
  String get submitGrievance;

  /// No description provided for @submitGrievanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Grievance'**
  String get submitGrievanceTitle;

  /// No description provided for @trackGrievance.
  ///
  /// In en, this message translates to:
  /// **'Track Grievance'**
  String get trackGrievance;

  /// No description provided for @trackGrievanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Track Grievance'**
  String get trackGrievanceTitle;

  /// No description provided for @trackByReference.
  ///
  /// In en, this message translates to:
  /// **'Track by reference'**
  String get trackByReference;

  /// No description provided for @trackIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter tracking ID'**
  String get trackIdHint;

  /// No description provided for @trackAction.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get trackAction;

  /// No description provided for @trackNotFound.
  ///
  /// In en, this message translates to:
  /// **'No grievance found for that reference.'**
  String get trackNotFound;

  /// No description provided for @trackStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get trackStatus;

  /// No description provided for @trackLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update'**
  String get trackLastUpdate;

  /// No description provided for @grievanceStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get grievanceStatusInProgress;

  /// No description provided for @grievanceStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get grievanceStatusAssigned;

  /// No description provided for @grievanceStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get grievanceStatusSubmitted;

  /// No description provided for @grievanceStatusMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'More Info'**
  String get grievanceStatusMoreInfo;

  /// No description provided for @grievanceStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting You'**
  String get grievanceStatusAwaiting;

  /// No description provided for @grievanceStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get grievanceStatusClosed;

  /// No description provided for @grievanceUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized data sharing'**
  String get grievanceUnauthorized;

  /// No description provided for @grievanceSeedBatch.
  ///
  /// In en, this message translates to:
  /// **'Seed batch germination'**
  String get grievanceSeedBatch;

  /// No description provided for @grievanceWeatherAlert.
  ///
  /// In en, this message translates to:
  /// **'Weather alert'**
  String get grievanceWeatherAlert;

  /// No description provided for @grievanceSchemePayout.
  ///
  /// In en, this message translates to:
  /// **'Scheme payout'**
  String get grievanceSchemePayout;

  /// No description provided for @grievanceFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer subsidy'**
  String get grievanceFertilizer;

  /// No description provided for @grievanceIncorrectPrice.
  ///
  /// In en, this message translates to:
  /// **'Incorrect market price'**
  String get grievanceIncorrectPrice;

  /// No description provided for @grievanceUnauthorizedBody.
  ///
  /// In en, this message translates to:
  /// **'My crop yield data was shared with a third party without my consent. I only found out when a lender referenced figures I never gave them directly.'**
  String get grievanceUnauthorizedBody;

  /// No description provided for @grievanceSeedBody.
  ///
  /// In en, this message translates to:
  /// **'The seed batch did not germinate evenly. I need the input quality checked before I plant the rest.'**
  String get grievanceSeedBody;

  /// No description provided for @grievanceWeatherBody.
  ///
  /// In en, this message translates to:
  /// **'The market weather alert did not match the conditions at the service point.'**
  String get grievanceWeatherBody;

  /// No description provided for @grievanceSchemeBody.
  ///
  /// In en, this message translates to:
  /// **'The scheme payout has not arrived in my account.'**
  String get grievanceSchemeBody;

  /// No description provided for @grievanceFertilizerBody.
  ///
  /// In en, this message translates to:
  /// **'I am still waiting for the fertilizer subsidy benefit to be confirmed.'**
  String get grievanceFertilizerBody;

  /// No description provided for @grievancePriceBody.
  ///
  /// In en, this message translates to:
  /// **'The posted market price did not match the price I was paid.'**
  String get grievancePriceBody;

  /// No description provided for @grievanceCatInputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get grievanceCatInputs;

  /// No description provided for @grievanceCatInputsHint.
  ///
  /// In en, this message translates to:
  /// **'Seeds, fertilizer, agro-chemicals'**
  String get grievanceCatInputsHint;

  /// No description provided for @grievanceCatSchemes.
  ///
  /// In en, this message translates to:
  /// **'Schemes'**
  String get grievanceCatSchemes;

  /// No description provided for @grievanceCatSchemesHint.
  ///
  /// In en, this message translates to:
  /// **'Subsidies & benefit programs'**
  String get grievanceCatSchemesHint;

  /// No description provided for @grievanceCatPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get grievanceCatPayments;

  /// No description provided for @grievanceCatPaymentsHint.
  ///
  /// In en, this message translates to:
  /// **'Payouts & transfers'**
  String get grievanceCatPaymentsHint;

  /// No description provided for @grievanceCatCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get grievanceCatCredit;

  /// No description provided for @grievanceCatCreditHint.
  ///
  /// In en, this message translates to:
  /// **'Loans & data sharing'**
  String get grievanceCatCreditHint;

  /// No description provided for @grievanceCatMarkets.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get grievanceCatMarkets;

  /// No description provided for @grievanceCatMarketsHint.
  ///
  /// In en, this message translates to:
  /// **'Prices & services'**
  String get grievanceCatMarketsHint;

  /// No description provided for @grievanceTypeRejected.
  ///
  /// In en, this message translates to:
  /// **'Application Unfairly Rejected'**
  String get grievanceTypeRejected;

  /// No description provided for @grievanceTypeDelay.
  ///
  /// In en, this message translates to:
  /// **'Disbursement Delay'**
  String get grievanceTypeDelay;

  /// No description provided for @grievanceTypeTerms.
  ///
  /// In en, this message translates to:
  /// **'Loan Terms Dispute'**
  String get grievanceTypeTerms;

  /// No description provided for @grievanceTypeMisuse.
  ///
  /// In en, this message translates to:
  /// **'Data Misuse / Consent Violation'**
  String get grievanceTypeMisuse;

  /// No description provided for @grievanceTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get grievanceTypeOther;

  /// No description provided for @grievanceTypeQuality.
  ///
  /// In en, this message translates to:
  /// **'Input Quality'**
  String get grievanceTypeQuality;

  /// No description provided for @grievanceTypeGermination.
  ///
  /// In en, this message translates to:
  /// **'Germination failure'**
  String get grievanceTypeGermination;

  /// No description provided for @grievanceTypeExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired batch'**
  String get grievanceTypeExpired;

  /// No description provided for @grievanceTypeBenefit.
  ///
  /// In en, this message translates to:
  /// **'Benefit delay'**
  String get grievanceTypeBenefit;

  /// No description provided for @grievanceTypeEligibility.
  ///
  /// In en, this message translates to:
  /// **'Eligibility dispute'**
  String get grievanceTypeEligibility;

  /// No description provided for @grievanceTypeMissing.
  ///
  /// In en, this message translates to:
  /// **'Not Received'**
  String get grievanceTypeMissing;

  /// No description provided for @grievanceTypeAmount.
  ///
  /// In en, this message translates to:
  /// **'Wrong amount'**
  String get grievanceTypeAmount;

  /// No description provided for @grievanceTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service issue'**
  String get grievanceTypeService;

  /// No description provided for @grievanceTypePrice.
  ///
  /// In en, this message translates to:
  /// **'Price Dispute'**
  String get grievanceTypePrice;

  /// No description provided for @grievanceRegionAddis.
  ///
  /// In en, this message translates to:
  /// **'Addis Ababa'**
  String get grievanceRegionAddis;

  /// No description provided for @grievanceRegionOromia.
  ///
  /// In en, this message translates to:
  /// **'Oromia'**
  String get grievanceRegionOromia;

  /// No description provided for @grievanceRegionAmhara.
  ///
  /// In en, this message translates to:
  /// **'Amhara'**
  String get grievanceRegionAmhara;

  /// No description provided for @grievanceRegionTigray.
  ///
  /// In en, this message translates to:
  /// **'Tigray'**
  String get grievanceRegionTigray;

  /// No description provided for @grievanceRegionSidama.
  ///
  /// In en, this message translates to:
  /// **'Sidama'**
  String get grievanceRegionSidama;

  /// No description provided for @grievanceWoredaAkaki.
  ///
  /// In en, this message translates to:
  /// **'Akaki Kality'**
  String get grievanceWoredaAkaki;

  /// No description provided for @grievanceWoredaBole.
  ///
  /// In en, this message translates to:
  /// **'Bole'**
  String get grievanceWoredaBole;

  /// No description provided for @grievanceWoredaYeka.
  ///
  /// In en, this message translates to:
  /// **'Yeka'**
  String get grievanceWoredaYeka;

  /// No description provided for @grievanceWoredaKolfe.
  ///
  /// In en, this message translates to:
  /// **'Kolfe Keranio'**
  String get grievanceWoredaKolfe;

  /// No description provided for @grievanceWoredaAdama.
  ///
  /// In en, this message translates to:
  /// **'Adama'**
  String get grievanceWoredaAdama;

  /// No description provided for @grievanceWoredaBishoftu.
  ///
  /// In en, this message translates to:
  /// **'Bishoftu'**
  String get grievanceWoredaBishoftu;

  /// No description provided for @grievanceWoredaJimma.
  ///
  /// In en, this message translates to:
  /// **'Jimma'**
  String get grievanceWoredaJimma;

  /// No description provided for @grievanceWoredaAmbo.
  ///
  /// In en, this message translates to:
  /// **'Ambo'**
  String get grievanceWoredaAmbo;

  /// No description provided for @grievanceWoredaBahirdar.
  ///
  /// In en, this message translates to:
  /// **'Bahir Dar'**
  String get grievanceWoredaBahirdar;

  /// No description provided for @grievanceWoredaGondar.
  ///
  /// In en, this message translates to:
  /// **'Gondar'**
  String get grievanceWoredaGondar;

  /// No description provided for @grievanceWoredaDebre.
  ///
  /// In en, this message translates to:
  /// **'Debre Markos'**
  String get grievanceWoredaDebre;

  /// No description provided for @grievanceWoredaDessie.
  ///
  /// In en, this message translates to:
  /// **'Dessie'**
  String get grievanceWoredaDessie;

  /// No description provided for @grievanceWoredaMekelle.
  ///
  /// In en, this message translates to:
  /// **'Mekelle'**
  String get grievanceWoredaMekelle;

  /// No description provided for @grievanceWoredaAdwa.
  ///
  /// In en, this message translates to:
  /// **'Adwa'**
  String get grievanceWoredaAdwa;

  /// No description provided for @grievanceWoredaAxum.
  ///
  /// In en, this message translates to:
  /// **'Axum'**
  String get grievanceWoredaAxum;

  /// No description provided for @grievanceWoredaShire.
  ///
  /// In en, this message translates to:
  /// **'Shire'**
  String get grievanceWoredaShire;

  /// No description provided for @grievanceWoredaHawassa.
  ///
  /// In en, this message translates to:
  /// **'Hawassa'**
  String get grievanceWoredaHawassa;

  /// No description provided for @grievanceWoredaYirgalem.
  ///
  /// In en, this message translates to:
  /// **'Yirgalem'**
  String get grievanceWoredaYirgalem;

  /// No description provided for @grievanceWoredaAleta.
  ///
  /// In en, this message translates to:
  /// **'Aleta Wondo'**
  String get grievanceWoredaAleta;

  /// No description provided for @grievanceWoredaBensa.
  ///
  /// In en, this message translates to:
  /// **'Bensa'**
  String get grievanceWoredaBensa;

  /// No description provided for @grievanceFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Service category'**
  String get grievanceFieldCategory;

  /// No description provided for @grievanceFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get grievanceFieldType;

  /// No description provided for @grievanceDetailsType.
  ///
  /// In en, this message translates to:
  /// **'Grievance type'**
  String get grievanceDetailsType;

  /// No description provided for @grievanceFieldRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get grievanceFieldRegion;

  /// No description provided for @grievanceFieldWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get grievanceFieldWoreda;

  /// No description provided for @grievanceFieldKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele / Village'**
  String get grievanceFieldKebele;

  /// No description provided for @grievanceFieldSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get grievanceFieldSubject;

  /// No description provided for @grievanceFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get grievanceFieldDescription;

  /// No description provided for @grievanceSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Brief title'**
  String get grievanceSubjectHint;

  /// No description provided for @grievanceDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue...'**
  String get grievanceDescriptionHint;

  /// No description provided for @grievanceKebeleDefault.
  ///
  /// In en, this message translates to:
  /// **'Kebele 01'**
  String get grievanceKebeleDefault;

  /// No description provided for @grievanceKebeleNamed.
  ///
  /// In en, this message translates to:
  /// **'Kebele {number}'**
  String grievanceKebeleNamed(String number);

  /// No description provided for @grievanceStepIdentity.
  ///
  /// In en, this message translates to:
  /// **'Submitter Identity'**
  String get grievanceStepIdentity;

  /// No description provided for @grievanceStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Grievance Details'**
  String get grievanceStepDetails;

  /// No description provided for @grievanceStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review & Submit'**
  String get grievanceStepReview;

  /// No description provided for @grievanceSaveContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get grievanceSaveContinue;

  /// No description provided for @grievanceTicketNotice.
  ///
  /// In en, this message translates to:
  /// **'Your ticket will be issued when you submit'**
  String get grievanceTicketNotice;

  /// No description provided for @grievanceFieldSubmitterType.
  ///
  /// In en, this message translates to:
  /// **'Submitter type'**
  String get grievanceFieldSubmitterType;

  /// No description provided for @grievanceFieldChannel.
  ///
  /// In en, this message translates to:
  /// **'Submission channel'**
  String get grievanceFieldChannel;

  /// No description provided for @grievanceFieldContactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get grievanceFieldContactNumber;

  /// No description provided for @grievanceFieldContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact Email ID'**
  String get grievanceFieldContactEmail;

  /// No description provided for @grievanceEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get grievanceEmailHint;

  /// No description provided for @grievanceFieldZone.
  ///
  /// In en, this message translates to:
  /// **'Zone / Sub-city'**
  String get grievanceFieldZone;

  /// No description provided for @grievanceFieldProvider.
  ///
  /// In en, this message translates to:
  /// **'Service Provider / Branch / Office Name'**
  String get grievanceFieldProvider;

  /// No description provided for @grievanceFieldOutcome.
  ///
  /// In en, this message translates to:
  /// **'Desired outcome'**
  String get grievanceFieldOutcome;

  /// No description provided for @grievanceFieldEvidence.
  ///
  /// In en, this message translates to:
  /// **'Supporting Documents / Evidence'**
  String get grievanceFieldEvidence;

  /// No description provided for @grievanceEvidenceHint.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG, PDF, MP3 or WAV up to 10MB each · up to 10 files'**
  String get grievanceEvidenceHint;

  /// No description provided for @grievanceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get grievanceNameHint;

  /// No description provided for @grievanceFaydaHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 16-digit fayda ID'**
  String get grievanceFaydaHint;

  /// No description provided for @grievanceZoneHint.
  ///
  /// In en, this message translates to:
  /// **'Select zone'**
  String get grievanceZoneHint;

  /// No description provided for @grievanceWoredaHint.
  ///
  /// In en, this message translates to:
  /// **'Select woreda'**
  String get grievanceWoredaHint;

  /// No description provided for @grievanceKebeleHint.
  ///
  /// In en, this message translates to:
  /// **'Select kebele'**
  String get grievanceKebeleHint;

  /// No description provided for @grievanceProviderHint.
  ///
  /// In en, this message translates to:
  /// **'Search input store, cooperative, bank, or market (if applicable)'**
  String get grievanceProviderHint;

  /// No description provided for @grievanceProviderEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching provider. Leave this empty and describe the provider in the description.'**
  String get grievanceProviderEmpty;

  /// No description provided for @grievanceOutcomeHint.
  ///
  /// In en, this message translates to:
  /// **'Outcome...'**
  String get grievanceOutcomeHint;

  /// No description provided for @grievanceReviewChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get grievanceReviewChannel;

  /// No description provided for @grievanceReviewEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact Email ID'**
  String get grievanceReviewEmail;

  /// No description provided for @grievanceReviewService.
  ///
  /// In en, this message translates to:
  /// **'Service & category'**
  String get grievanceReviewService;

  /// No description provided for @grievanceReviewType.
  ///
  /// In en, this message translates to:
  /// **'Grievance type'**
  String get grievanceReviewType;

  /// No description provided for @grievanceReviewLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get grievanceReviewLocation;

  /// No description provided for @grievanceReviewProvider.
  ///
  /// In en, this message translates to:
  /// **'Service provider / office'**
  String get grievanceReviewProvider;

  /// No description provided for @grievanceReviewOutcome.
  ///
  /// In en, this message translates to:
  /// **'Desired outcome'**
  String get grievanceReviewOutcome;

  /// No description provided for @grievanceReviewAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get grievanceReviewAttachments;

  /// No description provided for @grievanceNoFile.
  ///
  /// In en, this message translates to:
  /// **'No file attached'**
  String get grievanceNoFile;

  /// No description provided for @grievanceAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Submit anonymously — hide my name and contact details from the officers handling this grievance.'**
  String get grievanceAnonymous;

  /// No description provided for @grievanceContactMe.
  ///
  /// In en, this message translates to:
  /// **'Officers may contact me for more information about this grievance.'**
  String get grievanceContactMe;

  /// No description provided for @grievanceConsentShare.
  ///
  /// In en, this message translates to:
  /// **'I consent to this grievance being shared with the relevant department for resolution. I confirm the information above is true and accurate to the best of my knowledge.'**
  String get grievanceConsentShare;

  /// No description provided for @grievanceSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit'**
  String get grievanceSubmitFailed;

  /// No description provided for @grievanceSubmitterTitle.
  ///
  /// In en, this message translates to:
  /// **'Submitter Type'**
  String get grievanceSubmitterTitle;

  /// No description provided for @grievanceChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Submitter Channel'**
  String get grievanceChannelTitle;

  /// No description provided for @grievanceSubmitterAgent.
  ///
  /// In en, this message translates to:
  /// **'Development Agent'**
  String get grievanceSubmitterAgent;

  /// No description provided for @grievanceSubmitterFarmer.
  ///
  /// In en, this message translates to:
  /// **'Individual Farmer'**
  String get grievanceSubmitterFarmer;

  /// No description provided for @grievanceSubmitterFpo.
  ///
  /// In en, this message translates to:
  /// **'FPO'**
  String get grievanceSubmitterFpo;

  /// No description provided for @grievanceSubmitterCooperative.
  ///
  /// In en, this message translates to:
  /// **'Cooperative'**
  String get grievanceSubmitterCooperative;

  /// No description provided for @grievanceSubmitterNgo.
  ///
  /// In en, this message translates to:
  /// **'NGO'**
  String get grievanceSubmitterNgo;

  /// No description provided for @grievanceSubmitterWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda/Kebele Body'**
  String get grievanceSubmitterWoreda;

  /// No description provided for @grievanceChannelMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile App'**
  String get grievanceChannelMobile;

  /// No description provided for @grievanceChannelWeb.
  ///
  /// In en, this message translates to:
  /// **'Web Portal'**
  String get grievanceChannelWeb;

  /// No description provided for @grievancePhoneSample.
  ///
  /// In en, this message translates to:
  /// **'+19-3456678990'**
  String get grievancePhoneSample;

  /// No description provided for @grievancePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter contact number'**
  String get grievancePhoneHint;

  /// No description provided for @grievanceEmailMasked.
  ///
  /// In en, this message translates to:
  /// **'*********@gmail.com'**
  String get grievanceEmailMasked;

  /// No description provided for @attachEvidence.
  ///
  /// In en, this message translates to:
  /// **'Attach evidence'**
  String get attachEvidence;

  /// No description provided for @grievanceCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get grievanceCategoryTitle;

  /// No description provided for @grievanceTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type · {category}'**
  String grievanceTypeTitle(String category);

  /// No description provided for @grievanceTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Types available for the {category} category'**
  String grievanceTypeHint(String category);

  /// No description provided for @grievanceRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get grievanceRegionTitle;

  /// No description provided for @grievanceWoredaTitle.
  ///
  /// In en, this message translates to:
  /// **'Woreda · {region}'**
  String grievanceWoredaTitle(String region);

  /// No description provided for @grievanceDescriptionHeading.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get grievanceDescriptionHeading;

  /// No description provided for @grievanceTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get grievanceTimeline;

  /// No description provided for @grievanceSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced with the national Grievance Service.'**
  String get grievanceSynced;

  /// No description provided for @grievanceAddComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get grievanceAddComment;

  /// No description provided for @grievanceCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get grievanceCommentLabel;

  /// No description provided for @grievanceCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get grievanceCommentHint;

  /// No description provided for @grievanceFiledLine.
  ///
  /// In en, this message translates to:
  /// **'{region} / {woreda} · Filed {date}'**
  String grievanceFiledLine(String region, String woreda, String date);

  /// No description provided for @grievancePlaceLine.
  ///
  /// In en, this message translates to:
  /// **'{place} · Filed {date}'**
  String grievancePlaceLine(String place, String date);

  /// No description provided for @grievanceEventSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get grievanceEventSubmitted;

  /// No description provided for @grievanceEventAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned to officer'**
  String get grievanceEventAssigned;

  /// No description provided for @grievanceEventInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get grievanceEventInProgress;

  /// No description provided for @grievanceEventUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get grievanceEventUnderReview;

  /// No description provided for @grievanceDate12Apr.
  ///
  /// In en, this message translates to:
  /// **'12 Apr 2026'**
  String get grievanceDate12Apr;

  /// No description provided for @grievanceDate14Apr.
  ///
  /// In en, this message translates to:
  /// **'14 Apr 2026'**
  String get grievanceDate14Apr;

  /// No description provided for @libraryHeading.
  ///
  /// In en, this message translates to:
  /// **'Resource Library'**
  String get libraryHeading;

  /// No description provided for @libraryIntro.
  ///
  /// In en, this message translates to:
  /// **'Practical guidance for your farm and practices.'**
  String get libraryIntro;

  /// No description provided for @libraryContent.
  ///
  /// In en, this message translates to:
  /// **'Library content'**
  String get libraryContent;

  /// No description provided for @libraryFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get libraryFilterAll;

  /// No description provided for @libraryFilterGuides.
  ///
  /// In en, this message translates to:
  /// **'Guides'**
  String get libraryFilterGuides;

  /// No description provided for @libraryFilterVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get libraryFilterVideos;

  /// No description provided for @libraryFilterTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get libraryFilterTips;

  /// No description provided for @libraryGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get libraryGuide;

  /// No description provided for @libraryVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get libraryVideo;

  /// No description provided for @libraryTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get libraryTip;

  /// No description provided for @libraryQuickTip.
  ///
  /// In en, this message translates to:
  /// **'Quick tip'**
  String get libraryQuickTip;

  /// No description provided for @libraryLowQuality.
  ///
  /// In en, this message translates to:
  /// **'low quality'**
  String get libraryLowQuality;

  /// No description provided for @libraryHd.
  ///
  /// In en, this message translates to:
  /// **'HD'**
  String get libraryHd;

  /// No description provided for @libraryPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get libraryPlay;

  /// No description provided for @libraryPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get libraryPause;

  /// No description provided for @libraryTeff.
  ///
  /// In en, this message translates to:
  /// **'Teff Planting Guide'**
  String get libraryTeff;

  /// No description provided for @libraryCompost.
  ///
  /// In en, this message translates to:
  /// **'Composting for Beginners'**
  String get libraryCompost;

  /// No description provided for @libraryMaize.
  ///
  /// In en, this message translates to:
  /// **'Maize Pest Management'**
  String get libraryMaize;

  /// No description provided for @librarySoil.
  ///
  /// In en, this message translates to:
  /// **'Soil Conservation'**
  String get librarySoil;

  /// No description provided for @libraryDrip.
  ///
  /// In en, this message translates to:
  /// **'Drip Irrigation Setup'**
  String get libraryDrip;

  /// No description provided for @libraryCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee Drying Practices'**
  String get libraryCoffee;

  /// No description provided for @libraryMaizeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Protect maize from pests'**
  String get libraryMaizeHeadline;

  /// No description provided for @libraryCoffeeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Dry coffee evenly'**
  String get libraryCoffeeHeadline;

  /// No description provided for @libraryTeffBody.
  ///
  /// In en, this message translates to:
  /// **'Teff thrives in well-drained loam soils. Prepare a fine seedbed, broadcast seed at 25-30 kg/ha, and plant at the onset of the main rains for the best yields.'**
  String get libraryTeffBody;

  /// No description provided for @libraryMaizeBody.
  ///
  /// In en, this message translates to:
  /// **'Maize can be affected by pests like stem borer and fall armyworm. Check your plants regularly and use simple, safe methods to protect your crop.'**
  String get libraryMaizeBody;

  /// No description provided for @librarySoilBody.
  ///
  /// In en, this message translates to:
  /// **'Keep soil covered and planted so rain does not wash it away. A living cover protects the field between seasons.'**
  String get librarySoilBody;

  /// No description provided for @libraryDripBody.
  ///
  /// In en, this message translates to:
  /// **'Drip lines bring water to the plant roots and waste less than flooding the field. Lay the lines along the crop rows and check them for leaks.'**
  String get libraryDripBody;

  /// No description provided for @libraryCoffeeBody.
  ///
  /// In en, this message translates to:
  /// **'Dry coffee cherries in a thin layer so they do not mold. Turn them often and keep them off the soil.'**
  String get libraryCoffeeBody;

  /// No description provided for @libraryCompostTranscript.
  ///
  /// In en, this message translates to:
  /// **'Composting turns organic waste into nutrient-rich soil. Start with dry leaves and kitchen scraps. Keep the pile moist, not too wet. Turn it every 2-3 weeks. In 2-3 months, you\'ll have compost ready for your farm.'**
  String get libraryCompostTranscript;

  /// No description provided for @libraryStepSeedbed.
  ///
  /// In en, this message translates to:
  /// **'Prepare a fine seedbed'**
  String get libraryStepSeedbed;

  /// No description provided for @libraryStepSeedbedBody.
  ///
  /// In en, this message translates to:
  /// **'Remove weeds and stones. Make the soil fine and level.'**
  String get libraryStepSeedbedBody;

  /// No description provided for @libraryStepSow.
  ///
  /// In en, this message translates to:
  /// **'Sow when moisture is suitable'**
  String get libraryStepSow;

  /// No description provided for @libraryStepSowBody.
  ///
  /// In en, this message translates to:
  /// **'Plant when there is enough moisture in the soil, usually after a light rain.'**
  String get libraryStepSowBody;

  /// No description provided for @libraryStepLocal.
  ///
  /// In en, this message translates to:
  /// **'Use locally recommended'**
  String get libraryStepLocal;

  /// No description provided for @libraryStepLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Apply 25-30 kg of seed per hectare (depending on the variety).'**
  String get libraryStepLocalBody;

  /// No description provided for @libraryMaizeStep1.
  ///
  /// In en, this message translates to:
  /// **'Check for holes, chewed leaves or webbing on the plants.'**
  String get libraryMaizeStep1;

  /// No description provided for @libraryMaizeStep2.
  ///
  /// In en, this message translates to:
  /// **'Use recommended control methods'**
  String get libraryMaizeStep2;

  /// No description provided for @libraryMaizeStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Remove weeds and stones. Make the soil fine and level.'**
  String get libraryMaizeStep2Body;

  /// No description provided for @libraryMaizeStep3.
  ///
  /// In en, this message translates to:
  /// **'Keep your field clean'**
  String get libraryMaizeStep3;

  /// No description provided for @libraryMaizeStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Remove weeds and plant debris around the field.'**
  String get libraryMaizeStep3Body;

  /// No description provided for @librarySoilStep1.
  ///
  /// In en, this message translates to:
  /// **'Cover bare soil'**
  String get librarySoilStep1;

  /// No description provided for @librarySoilStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Leave crop residue or plant a cover crop after harvest.'**
  String get librarySoilStep1Body;

  /// No description provided for @librarySoilStep2.
  ///
  /// In en, this message translates to:
  /// **'Plant across the slope'**
  String get librarySoilStep2;

  /// No description provided for @librarySoilStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Rows that follow the contour slow the water down.'**
  String get librarySoilStep2Body;

  /// No description provided for @librarySoilStep3.
  ///
  /// In en, this message translates to:
  /// **'Add compost'**
  String get librarySoilStep3;

  /// No description provided for @librarySoilStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Compost helps the soil hold water and resist erosion.'**
  String get librarySoilStep3Body;

  /// No description provided for @libraryCoffeeStep1.
  ///
  /// In en, this message translates to:
  /// **'Use a raised bed'**
  String get libraryCoffeeStep1;

  /// No description provided for @libraryCoffeeStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Keep the cherries off the ground on mesh or mats.'**
  String get libraryCoffeeStep1Body;

  /// No description provided for @libraryCoffeeStep2.
  ///
  /// In en, this message translates to:
  /// **'Turn the cherries'**
  String get libraryCoffeeStep2;

  /// No description provided for @libraryCoffeeStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Turn them two or three times a day so they dry evenly.'**
  String get libraryCoffeeStep2Body;

  /// No description provided for @libraryCoffeeStep3.
  ///
  /// In en, this message translates to:
  /// **'Cover at night'**
  String get libraryCoffeeStep3;

  /// No description provided for @libraryCoffeeStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Pull a cover over the bed if rain is coming.'**
  String get libraryCoffeeStep3Body;

  /// No description provided for @libraryPracticalSteps.
  ///
  /// In en, this message translates to:
  /// **'Practical steps'**
  String get libraryPracticalSteps;

  /// No description provided for @libraryDownloadOffline.
  ///
  /// In en, this message translates to:
  /// **'Download for offline'**
  String get libraryDownloadOffline;

  /// No description provided for @libraryDownloadVideo.
  ///
  /// In en, this message translates to:
  /// **'Download video'**
  String get libraryDownloadVideo;

  /// No description provided for @librarySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get librarySave;

  /// No description provided for @librarySaveTip.
  ///
  /// In en, this message translates to:
  /// **'Save Tip'**
  String get librarySaveTip;

  /// No description provided for @libraryTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get libraryTranscript;

  /// No description provided for @libraryStreamNotice.
  ///
  /// In en, this message translates to:
  /// **'Streaming requires internet. Downloaded videos can be watched offline.'**
  String get libraryStreamNotice;

  /// No description provided for @libraryChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture videos'**
  String get libraryChannelTitle;

  /// No description provided for @libraryLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more videos'**
  String get libraryLoadMore;

  /// No description provided for @libraryMoreVideos.
  ///
  /// In en, this message translates to:
  /// **'More videos'**
  String get libraryMoreVideos;

  /// No description provided for @libraryVideosError.
  ///
  /// In en, this message translates to:
  /// **'Could not load videos. Check your connection and try again.'**
  String get libraryVideosError;

  /// No description provided for @ethiopiaOpenAgriNet.
  ///
  /// In en, this message translates to:
  /// **'Ethiopia OpenAgriNet'**
  String get ethiopiaOpenAgriNet;

  /// No description provided for @accessToCredit.
  ///
  /// In en, this message translates to:
  /// **'Access to Credit'**
  String get accessToCredit;

  /// No description provided for @farmerPortal.
  ///
  /// In en, this message translates to:
  /// **'Farmer portal'**
  String get farmerPortal;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register as a farmer to apply for loans.'**
  String get createAccountSubtitle;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name *'**
  String get fullNameRequired;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @emailRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Email *'**
  String get emailRequiredLabel;

  /// No description provided for @emailSignInHint.
  ///
  /// In en, this message translates to:
  /// **'You will sign in with this address.'**
  String get emailSignInHint;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailHint;

  /// No description provided for @phoneRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number *'**
  String get phoneRequiredLabel;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @passwordRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get passwordRequiredLabel;

  /// No description provided for @confirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm password *'**
  String get confirmPasswordRequired;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRuleLength;

  /// No description provided for @passwordRuleLetter.
  ///
  /// In en, this message translates to:
  /// **'A letter'**
  String get passwordRuleLetter;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'A number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRuleSymbol.
  ///
  /// In en, this message translates to:
  /// **'A symbol'**
  String get passwordRuleSymbol;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @farmerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get farmerSignIn;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your credentials to access the DA portal.'**
  String get signInSubtitle;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Password reset for this email stays on this phone until mail is available.'**
  String get forgotPasswordMessage;

  /// No description provided for @continueToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get continueToSignIn;

  /// No description provided for @newToOan.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get newToOan;

  /// No description provided for @registerAccount.
  ///
  /// In en, this message translates to:
  /// **'Contact your administrator.'**
  String get registerAccount;

  /// No description provided for @ministryOfAgriculture.
  ///
  /// In en, this message translates to:
  /// **'MINISTRY OF AGRICULTURE'**
  String get ministryOfAgriculture;

  /// No description provided for @federalDemocraticRepublic.
  ///
  /// In en, this message translates to:
  /// **'Federal Democratic Republic of Ethiopia'**
  String get federalDemocraticRepublic;

  /// No description provided for @signInHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to\nOpenAgriNet Ethiopia'**
  String get signInHeroTitle;

  /// No description provided for @signInPortalName.
  ///
  /// In en, this message translates to:
  /// **'OpenAgriNet — Development Agent Portal'**
  String get signInPortalName;

  /// No description provided for @signInHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Your gateway to access OAN modules and functionality.'**
  String get signInHeroBody;

  /// No description provided for @signInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInCta;

  /// No description provided for @officialSecurePortal.
  ///
  /// In en, this message translates to:
  /// **'Official Government Secure Portal'**
  String get officialSecurePortal;

  /// No description provided for @ethiopiaAgentPortal.
  ///
  /// In en, this message translates to:
  /// **'ETHIOPIA AGENT PORTAL'**
  String get ethiopiaAgentPortal;

  /// No description provided for @openAgriNetBrand.
  ///
  /// In en, this message translates to:
  /// **'OpenAgriNet'**
  String get openAgriNetBrand;

  /// No description provided for @ministryFooter.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture — Ethiopia'**
  String get ministryFooter;

  /// No description provided for @contactAdministratorMessage.
  ///
  /// In en, this message translates to:
  /// **'Ask your kebele or woreda administrator for portal access.'**
  String get contactAdministratorMessage;

  /// No description provided for @partnerBanks.
  ///
  /// In en, this message translates to:
  /// **'Partner banks'**
  String get partnerBanks;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you sign in with.'**
  String get emailRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number.'**
  String get phoneRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @authNoSavedAccount.
  ///
  /// In en, this message translates to:
  /// **'No saved account on this phone. Connect once to sign in, or create an account here.'**
  String get authNoSavedAccount;

  /// No description provided for @authUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the service. Your details stay on this phone.'**
  String get authUnreachable;

  /// No description provided for @authRejected.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was not accepted. Check the details and try again.'**
  String get authRejected;

  /// No description provided for @authSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Sign in again, then search. The registry session was not saved.'**
  String get authSessionExpired;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again to continue.'**
  String get sessionExpiredMessage;

  /// No description provided for @sessionExpiredAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get sessionExpiredAction;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is unavailable. Your details stay on this phone.'**
  String get authUnavailable;

  /// No description provided for @authStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone could not save the account. Try again.'**
  String get authStorageFailed;

  /// No description provided for @notifFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notifFilterAll;

  /// No description provided for @notifWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get notifWeather;

  /// No description provided for @notifSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notifSystem;

  /// No description provided for @actionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get actionNeeded;

  /// No description provided for @newUpdates.
  ///
  /// In en, this message translates to:
  /// **'New updates'**
  String get newUpdates;

  /// No description provided for @notifHeavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain expected'**
  String get notifHeavyRain;

  /// No description provided for @notifHeavyRainBody.
  ///
  /// In en, this message translates to:
  /// **'Rain is expected in your area. This may affect your crops.'**
  String get notifHeavyRainBody;

  /// No description provided for @notifTeffPrice.
  ///
  /// In en, this message translates to:
  /// **'Teff price increased'**
  String get notifTeffPrice;

  /// No description provided for @notifTeffPriceBody.
  ///
  /// In en, this message translates to:
  /// **'Teff prices moved up in your area.'**
  String get notifTeffPriceBody;

  /// No description provided for @notifDataUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your data has been updated'**
  String get notifDataUpdated;

  /// No description provided for @notifDataUpdatedBody.
  ///
  /// In en, this message translates to:
  /// **'A copy of your profile on this phone was updated.'**
  String get notifDataUpdatedBody;

  /// No description provided for @notifConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Review your data sharing'**
  String get notifConsentTitle;

  /// No description provided for @notifConsentBody.
  ///
  /// In en, this message translates to:
  /// **'A provider is waiting to use your farm data.'**
  String get notifConsentBody;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this filter yet.'**
  String get notifEmptyMessage;

  /// No description provided for @faqAnswerOffline.
  ///
  /// In en, this message translates to:
  /// **'This answer loads when the phone is connected. It stays on this phone after that.'**
  String get faqAnswerOffline;

  /// No description provided for @onboardingPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String onboardingPageLabel(int page, int total);

  /// No description provided for @consentManagement.
  ///
  /// In en, this message translates to:
  /// **'Consent management'**
  String get consentManagement;

  /// No description provided for @faydaIdHint.
  ///
  /// In en, this message translates to:
  /// **'Fayda · 29838928923'**
  String get faydaIdHint;

  /// No description provided for @searchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchAction;

  /// No description provided for @verifyOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Verify now with the OTP sent.'**
  String get verifyOtpHint;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpCode.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otpCode;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @faydaIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a Fayda ID.'**
  String get faydaIdRequired;

  /// No description provided for @faydaMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched: {name} ({phone})'**
  String faydaMatched(String name, String phone);

  /// No description provided for @faydaMatchedName.
  ///
  /// In en, this message translates to:
  /// **'Matched: {name}'**
  String faydaMatchedName(String name);

  /// No description provided for @faydaNotFound.
  ///
  /// In en, this message translates to:
  /// **'No farmer was found for this Fayda ID.'**
  String get faydaNotFound;

  /// No description provided for @consentRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the consent service. Try again.'**
  String get consentRequestFailed;

  /// No description provided for @pdfRequired.
  ///
  /// In en, this message translates to:
  /// **'Attach a signed consent PDF.'**
  String get pdfRequired;

  /// No description provided for @applicationSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'The application could not be submitted. Try again.'**
  String get applicationSubmitFailed;

  /// No description provided for @otpRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the OTP sent to your phone.'**
  String get otpRequired;

  /// No description provided for @otpExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'OTP expires in {time}'**
  String otpExpiresIn(String time);

  /// No description provided for @verifyOtpHintPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify now with the OTP sent to {phone}.'**
  String verifyOtpHintPhone(String phone);

  /// No description provided for @consentRequiredBanner.
  ///
  /// In en, this message translates to:
  /// **'Consent authorisation is required before applying.'**
  String get consentRequiredBanner;

  /// No description provided for @requirementCropData.
  ///
  /// In en, this message translates to:
  /// **'Crop data consent'**
  String get requirementCropData;

  /// No description provided for @creditInformation.
  ///
  /// In en, this message translates to:
  /// **'Credit information'**
  String get creditInformation;

  /// No description provided for @requestedAmount.
  ///
  /// In en, this message translates to:
  /// **'Requested amount'**
  String get requestedAmount;

  /// No description provided for @requestedAmountValue.
  ///
  /// In en, this message translates to:
  /// **'17,000 ETB'**
  String get requestedAmountValue;

  /// No description provided for @consentDetails.
  ///
  /// In en, this message translates to:
  /// **'Consent details'**
  String get consentDetails;

  /// No description provided for @consentApplicantName.
  ///
  /// In en, this message translates to:
  /// **'Abebe'**
  String get consentApplicantName;

  /// No description provided for @consentApplicantPhoneLine.
  ///
  /// In en, this message translates to:
  /// **'Phone: +18289997752'**
  String get consentApplicantPhoneLine;

  /// No description provided for @consentReason.
  ///
  /// In en, this message translates to:
  /// **'Consent reason'**
  String get consentReason;

  /// No description provided for @selectReason.
  ///
  /// In en, this message translates to:
  /// **'Select a reason'**
  String get selectReason;

  /// No description provided for @reasonLoanApplication.
  ///
  /// In en, this message translates to:
  /// **'Loan application'**
  String get reasonLoanApplication;

  /// No description provided for @reasonCreditScoring.
  ///
  /// In en, this message translates to:
  /// **'Credit scoring'**
  String get reasonCreditScoring;

  /// No description provided for @reasonEligibility.
  ///
  /// In en, this message translates to:
  /// **'Eligibility check'**
  String get reasonEligibility;

  /// No description provided for @consentType.
  ///
  /// In en, this message translates to:
  /// **'Consent type'**
  String get consentType;

  /// No description provided for @specificConsent.
  ///
  /// In en, this message translates to:
  /// **'Specific consent'**
  String get specificConsent;

  /// No description provided for @baselineConsent.
  ///
  /// In en, this message translates to:
  /// **'Baseline consent'**
  String get baselineConsent;

  /// No description provided for @consentDuration.
  ///
  /// In en, this message translates to:
  /// **'Consent validation duration'**
  String get consentDuration;

  /// No description provided for @duration1Month.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get duration1Month;

  /// No description provided for @duration2Month.
  ///
  /// In en, this message translates to:
  /// **'2 month'**
  String get duration2Month;

  /// No description provided for @duration6Month.
  ///
  /// In en, this message translates to:
  /// **'6 month'**
  String get duration6Month;

  /// No description provided for @duration1Year.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get duration1Year;

  /// No description provided for @uploadConsentForm.
  ///
  /// In en, this message translates to:
  /// **'Upload signed consent form'**
  String get uploadConsentForm;

  /// No description provided for @evidenceAttached.
  ///
  /// In en, this message translates to:
  /// **'Consent form attached'**
  String get evidenceAttached;

  /// No description provided for @permittedRegistryFields.
  ///
  /// In en, this message translates to:
  /// **'Permitted registry fields'**
  String get permittedRegistryFields;

  /// No description provided for @creditAccess.
  ///
  /// In en, this message translates to:
  /// **'Credit Access'**
  String get creditAccess;

  /// No description provided for @confirmSubmitConsent.
  ///
  /// In en, this message translates to:
  /// **'Confirm and Submit consent'**
  String get confirmSubmitConsent;

  /// No description provided for @searchHere.
  ///
  /// In en, this message translates to:
  /// **'Search here'**
  String get searchHere;

  /// No description provided for @agentName.
  ///
  /// In en, this message translates to:
  /// **'Tadesse Alemu'**
  String get agentName;

  /// No description provided for @agentPlace.
  ///
  /// In en, this message translates to:
  /// **'Bako Tibe'**
  String get agentPlace;

  /// No description provided for @agentKebele.
  ///
  /// In en, this message translates to:
  /// **'Bako Tibe kebele'**
  String get agentKebele;

  /// No description provided for @agentRegion.
  ///
  /// In en, this message translates to:
  /// **'Oromia'**
  String get agentRegion;

  /// No description provided for @agentWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String agentWelcome(String name);

  /// No description provided for @placeKebele.
  ///
  /// In en, this message translates to:
  /// **'{name} kebele'**
  String placeKebele(String name);

  /// No description provided for @placeWoreda.
  ///
  /// In en, this message translates to:
  /// **'{name} woreda'**
  String placeWoreda(String name);

  /// No description provided for @agentRole.
  ///
  /// In en, this message translates to:
  /// **'Development Agent · {place}'**
  String agentRole(String place);

  /// No description provided for @meherSeason.
  ///
  /// In en, this message translates to:
  /// **'Meher season'**
  String get meherSeason;

  /// No description provided for @homeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Attendance'**
  String get homeAttendance;

  /// No description provided for @homeAttendanceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attendance record yet'**
  String get homeAttendanceEmpty;

  /// No description provided for @homeNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get homeNotStarted;

  /// No description provided for @homeCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-In'**
  String get homeCheckIn;

  /// No description provided for @homeCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Record your time for today\'s field work'**
  String get homeCheckInHint;

  /// No description provided for @homeTimeSheet.
  ///
  /// In en, this message translates to:
  /// **'Timesheet'**
  String get homeTimeSheet;

  /// No description provided for @homeTimeSheetHint.
  ///
  /// In en, this message translates to:
  /// **'View your attendance history'**
  String get homeTimeSheetHint;

  /// No description provided for @timesheetThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get timesheetThisMonth;

  /// No description provided for @timesheetWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'working days'**
  String get timesheetWorkingDays;

  /// No description provided for @timesheetRecent.
  ///
  /// In en, this message translates to:
  /// **'RECENT RECORDS'**
  String get timesheetRecent;

  /// No description provided for @timesheetCheckInAt.
  ///
  /// In en, this message translates to:
  /// **'Check-In : {time}'**
  String timesheetCheckInAt(String time);

  /// No description provided for @timesheetCheckOutAt.
  ///
  /// In en, this message translates to:
  /// **'Check-Out : {time}'**
  String timesheetCheckOutAt(String time);

  /// No description provided for @homeCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-In for today?'**
  String get homeCheckInTitle;

  /// No description provided for @homeCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'Your location will be captured with the check-in time'**
  String get homeCheckInBody;

  /// No description provided for @homeCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked-In'**
  String get homeCheckedIn;

  /// No description provided for @homeCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked-Out'**
  String get homeCheckedOut;

  /// No description provided for @homeWorked.
  ///
  /// In en, this message translates to:
  /// **'Worked'**
  String get homeWorked;

  /// No description provided for @homeWorkStarted.
  ///
  /// In en, this message translates to:
  /// **'Work started at'**
  String get homeWorkStarted;

  /// No description provided for @homeCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check-Out'**
  String get homeCheckOut;

  /// No description provided for @homeCheckOutHint.
  ///
  /// In en, this message translates to:
  /// **'Tap when you finish field work'**
  String get homeCheckOutHint;

  /// No description provided for @homeCheckOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-Out for today?'**
  String get homeCheckOutTitle;

  /// No description provided for @homeCheckOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your working hours will be recorded automatically'**
  String get homeCheckOutBody;

  /// No description provided for @homeAttendanceRecorded.
  ///
  /// In en, this message translates to:
  /// **'Attendance recorded'**
  String get homeAttendanceRecorded;

  /// No description provided for @homeWorkedFor.
  ///
  /// In en, this message translates to:
  /// **'Today you worked for'**
  String get homeWorkedFor;

  /// No description provided for @homeCheckInLabel.
  ///
  /// In en, this message translates to:
  /// **'CHECK-IN'**
  String get homeCheckInLabel;

  /// No description provided for @homeCheckOutLabel.
  ///
  /// In en, this message translates to:
  /// **'CHECK-OUT'**
  String get homeCheckOutLabel;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @summaryLast30.
  ///
  /// In en, this message translates to:
  /// **'Summary · Last 30 days'**
  String get summaryLast30;

  /// No description provided for @summaryLast7.
  ///
  /// In en, this message translates to:
  /// **'Summary · Last 7 days'**
  String get summaryLast7;

  /// No description provided for @summaryLast90.
  ///
  /// In en, this message translates to:
  /// **'Summary · Last 90 days'**
  String get summaryLast90;

  /// No description provided for @summaryThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'Summary · This quarter'**
  String get summaryThisQuarter;

  /// No description provided for @summaryThisYear.
  ///
  /// In en, this message translates to:
  /// **'Summary · This year'**
  String get summaryThisYear;

  /// No description provided for @summaryRange7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get summaryRange7;

  /// No description provided for @summaryRange30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get summaryRange30;

  /// No description provided for @summaryRange90.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get summaryRange90;

  /// No description provided for @summaryRangeQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get summaryRangeQuarter;

  /// No description provided for @summaryRangeYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get summaryRangeYear;

  /// No description provided for @summaryApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get summaryApply;

  /// No description provided for @visitsOfPlanned.
  ///
  /// In en, this message translates to:
  /// **'of {count} planned'**
  String visitsOfPlanned(int count);

  /// No description provided for @tasksOpenDone.
  ///
  /// In en, this message translates to:
  /// **'Open · {done} done'**
  String tasksOpenDone(int done);

  /// No description provided for @tasksAllClear.
  ///
  /// In en, this message translates to:
  /// **'Nothing urgent or due today'**
  String get tasksAllClear;

  /// No description provided for @tasksUrgentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} urgent'**
  String tasksUrgentCount(int count);

  /// No description provided for @tasksDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} due today'**
  String tasksDueCount(int count);

  /// No description provided for @syncAllClear.
  ///
  /// In en, this message translates to:
  /// **'All data synced'**
  String get syncAllClear;

  /// No description provided for @syncPendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String syncPendingCount(int count);

  /// No description provided for @syncFailedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String syncFailedCount(int count);

  /// No description provided for @syncConflictCount.
  ///
  /// In en, this message translates to:
  /// **'{count} conflicts'**
  String syncConflictCount(int count);

  /// No description provided for @syncLastReceived.
  ///
  /// In en, this message translates to:
  /// **'Last received {when}'**
  String syncLastReceived(String when);

  /// No description provided for @syncJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get syncJustNow;

  /// No description provided for @syncMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String syncMinutesAgo(int count);

  /// No description provided for @syncHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hr ago'**
  String syncHoursAgo(int count);

  /// No description provided for @syncDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String syncDaysAgo(int count);

  /// No description provided for @farmVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get farmVisits;

  /// No description provided for @tasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksLabel;

  /// No description provided for @homeVisitsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Visits completed'**
  String get homeVisitsCompleted;

  /// No description provided for @homeFollowUpsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Follow ups completed'**
  String get homeFollowUpsCompleted;

  /// No description provided for @homeAdvisoriesCompleted.
  ///
  /// In en, this message translates to:
  /// **'Advisories completed'**
  String get homeAdvisoriesCompleted;

  /// No description provided for @homeRaisedGrievances.
  ///
  /// In en, this message translates to:
  /// **'Raised grievances'**
  String get homeRaisedGrievances;

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get syncStatus;

  /// No description provided for @todaysPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Plan'**
  String get todaysPlan;

  /// No description provided for @viewCalendar.
  ///
  /// In en, this message translates to:
  /// **'View calendar'**
  String get viewCalendar;

  /// No description provided for @nothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today'**
  String get nothingPlanned;

  /// No description provided for @planEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Visits and tasks scheduled for today will show up here.'**
  String get planEmptyBody;

  /// No description provided for @agentQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get agentQuickActions;

  /// No description provided for @yourServices.
  ///
  /// In en, this message translates to:
  /// **'Your services'**
  String get yourServices;

  /// No description provided for @submitCropReport.
  ///
  /// In en, this message translates to:
  /// **'Crop sown survey'**
  String get submitCropReport;

  /// No description provided for @submitCropReportHint.
  ///
  /// In en, this message translates to:
  /// **'Log yield and pest survey'**
  String get submitCropReportHint;

  /// No description provided for @submitLivestockReport.
  ///
  /// In en, this message translates to:
  /// **'Livestock survey'**
  String get submitLivestockReport;

  /// No description provided for @submitLivestockReportHint.
  ///
  /// In en, this message translates to:
  /// **'Log herd counts and vaccinations'**
  String get submitLivestockReportHint;

  /// No description provided for @startFarmVisit.
  ///
  /// In en, this message translates to:
  /// **'Start farm visit'**
  String get startFarmVisit;

  /// No description provided for @startFarmVisitHint.
  ///
  /// In en, this message translates to:
  /// **'Activate GPS routes and inspection logs'**
  String get startFarmVisitHint;

  /// No description provided for @syncQueue.
  ///
  /// In en, this message translates to:
  /// **'Sync queue'**
  String get syncQueue;

  /// No description provided for @syncQueueHint.
  ///
  /// In en, this message translates to:
  /// **'Offline captures and conflicts'**
  String get syncQueueHint;

  /// No description provided for @myFarmers.
  ///
  /// In en, this message translates to:
  /// **'My farmers'**
  String get myFarmers;

  /// No description provided for @beneficiaries.
  ///
  /// In en, this message translates to:
  /// **'Model farmer'**
  String get beneficiaries;

  /// No description provided for @myTeams.
  ///
  /// In en, this message translates to:
  /// **'My teams'**
  String get myTeams;

  /// No description provided for @lifecycleMng.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle management'**
  String get lifecycleMng;

  /// No description provided for @myLeave.
  ///
  /// In en, this message translates to:
  /// **'My leave'**
  String get myLeave;

  /// No description provided for @teamLeave.
  ///
  /// In en, this message translates to:
  /// **'Team leave'**
  String get teamLeave;

  /// No description provided for @knowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get knowledge;

  /// No description provided for @knowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base'**
  String get knowledgeBase;

  /// No description provided for @knowledgeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search here...'**
  String get knowledgeSearch;

  /// No description provided for @knowledgeYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get knowledgeYoutube;

  /// No description provided for @knowledgeArticles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get knowledgeArticles;

  /// No description provided for @knowledgeYoutubeVideos.
  ///
  /// In en, this message translates to:
  /// **'Youtube videos'**
  String get knowledgeYoutubeVideos;

  /// No description provided for @knowledgeNoVideos.
  ///
  /// In en, this message translates to:
  /// **'No videos'**
  String get knowledgeNoVideos;

  /// No description provided for @knowledgeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get knowledgeAll;

  /// No description provided for @knowledgeSends.
  ///
  /// In en, this message translates to:
  /// **'{count} sends'**
  String knowledgeSends(int count);

  /// No description provided for @knowledgeBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Knowledge Base'**
  String get knowledgeBack;

  /// No description provided for @knowledgePublished.
  ///
  /// In en, this message translates to:
  /// **'Published {date}'**
  String knowledgePublished(String date);

  /// No description provided for @knowledgeSmsTitle.
  ///
  /// In en, this message translates to:
  /// **'SMS-ready snippet'**
  String get knowledgeSmsTitle;

  /// No description provided for @knowledgeCharacters.
  ///
  /// In en, this message translates to:
  /// **'{count} characters'**
  String knowledgeCharacters(int count);

  /// No description provided for @knowledgeSegment.
  ///
  /// In en, this message translates to:
  /// **'{count} segment'**
  String knowledgeSegment(int count);

  /// No description provided for @knowledgeSegments.
  ///
  /// In en, this message translates to:
  /// **'{count} segments'**
  String knowledgeSegments(int count);

  /// No description provided for @knowledgeSmsSegment.
  ///
  /// In en, this message translates to:
  /// **'{count} SMS segment'**
  String knowledgeSmsSegment(int count);

  /// No description provided for @knowledgeSmsSegments.
  ///
  /// In en, this message translates to:
  /// **'{count} SMS segments'**
  String knowledgeSmsSegments(int count);

  /// No description provided for @knowledgeSendFarmers.
  ///
  /// In en, this message translates to:
  /// **'Send to farmers'**
  String get knowledgeSendFarmers;

  /// No description provided for @knowledgeDispatchedNote.
  ///
  /// In en, this message translates to:
  /// **'Dispatched via the Broadcast engine and logged.'**
  String get knowledgeDispatchedNote;

  /// No description provided for @knowledgeDissemination.
  ///
  /// In en, this message translates to:
  /// **'Dissemination'**
  String get knowledgeDissemination;

  /// No description provided for @knowledgeTotalSends.
  ///
  /// In en, this message translates to:
  /// **'Total sends'**
  String get knowledgeTotalSends;

  /// No description provided for @knowledgeLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get knowledgeLanguages;

  /// No description provided for @knowledgeAudience.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get knowledgeAudience;

  /// No description provided for @knowledgeAllRegions.
  ///
  /// In en, this message translates to:
  /// **'All regions'**
  String get knowledgeAllRegions;

  /// No description provided for @knowledgeSendTitle.
  ///
  /// In en, this message translates to:
  /// **'Send to Farmers'**
  String get knowledgeSendTitle;

  /// No description provided for @knowledgeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get knowledgeMessage;

  /// No description provided for @knowledgeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get knowledgeLanguage;

  /// No description provided for @knowledgeChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get knowledgeChannels;

  /// No description provided for @knowledgeSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get knowledgeSms;

  /// No description provided for @knowledgeTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get knowledgeTelegram;

  /// No description provided for @knowledgeLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live SMS preview'**
  String get knowledgeLivePreview;

  /// No description provided for @knowledgePreviewBrand.
  ///
  /// In en, this message translates to:
  /// **'OPENAGRINET'**
  String get knowledgePreviewBrand;

  /// No description provided for @knowledgePreviewNow.
  ///
  /// In en, this message translates to:
  /// **'now · {segments}'**
  String knowledgePreviewNow(String segments);

  /// No description provided for @knowledgeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get knowledgeSend;

  /// No description provided for @knowledgeDispatchedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispatched through the Broadcast engine'**
  String get knowledgeDispatchedTitle;

  /// No description provided for @knowledgeDispatchedBody.
  ///
  /// In en, this message translates to:
  /// **'Snippet sent via SMS. The dispatch is logged to broadcast history with per-channel delivery outcomes; farmers without connectivity receive it by SMS.'**
  String get knowledgeDispatchedBody;

  /// No description provided for @profileMine.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileMine;

  /// No description provided for @profileOwnRecord.
  ///
  /// In en, this message translates to:
  /// **'Own record'**
  String get profileOwnRecord;

  /// No description provided for @profileYears.
  ///
  /// In en, this message translates to:
  /// **'Years of service'**
  String get profileYears;

  /// No description provided for @profileSince.
  ///
  /// In en, this message translates to:
  /// **'Since {when}'**
  String profileSince(String when);

  /// No description provided for @profileKebeleAssigned.
  ///
  /// In en, this message translates to:
  /// **'Kebele assigned'**
  String get profileKebeleAssigned;

  /// No description provided for @profileCertification.
  ///
  /// In en, this message translates to:
  /// **'Certification'**
  String get profileCertification;

  /// No description provided for @profileDevelopmentAgent.
  ///
  /// In en, this message translates to:
  /// **'Development Agent'**
  String get profileDevelopmentAgent;

  /// No description provided for @profileDemographics.
  ///
  /// In en, this message translates to:
  /// **'Demographics & personal details'**
  String get profileDemographics;

  /// No description provided for @profileDemographicsBody.
  ///
  /// In en, this message translates to:
  /// **'Your identity details, as the DA Registry holds them.'**
  String get profileDemographicsBody;

  /// No description provided for @profileChangeRequests.
  ///
  /// In en, this message translates to:
  /// **'My change requests'**
  String get profileChangeRequests;

  /// No description provided for @profileChangeRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Each edit you submit goes to your Woreda supervisor.'**
  String get profileChangeRequestsBody;

  /// No description provided for @profileChangeRequestsLead.
  ///
  /// In en, this message translates to:
  /// **'Each edit you submit goes to your Woreda supervisor, then to the DA Registry · {count} requests'**
  String profileChangeRequestsLead(int count);

  /// No description provided for @profileChangeRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Use \"Edit profile\" to request a change to your contact details or qualifications.'**
  String get profileChangeRequestsHint;

  /// No description provided for @profileAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get profileAllStatuses;

  /// No description provided for @profilePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get profilePending;

  /// No description provided for @profileApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get profileApproved;

  /// No description provided for @profileApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get profileApplied;

  /// No description provided for @profileChangesRequested.
  ///
  /// In en, this message translates to:
  /// **'Changes requested'**
  String get profileChangesRequested;

  /// No description provided for @profileRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get profileRejected;

  /// No description provided for @profileCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get profileCancelled;

  /// No description provided for @profileRegistryBadge.
  ///
  /// In en, this message translates to:
  /// **'Registry: {status}'**
  String profileRegistryBadge(String status);

  /// No description provided for @profileSubmittedLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · submitted {when}'**
  String profileSubmittedLine(String name, String when);

  /// No description provided for @profileReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get profileReason;

  /// No description provided for @profileField.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get profileField;

  /// No description provided for @profileCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get profileCurrent;

  /// No description provided for @profileRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get profileRequested;

  /// No description provided for @profileSupervisorDecision.
  ///
  /// In en, this message translates to:
  /// **'Supervisor decision'**
  String get profileSupervisorDecision;

  /// No description provided for @profileAppliedBy.
  ///
  /// In en, this message translates to:
  /// **'Applied by'**
  String get profileAppliedBy;

  /// No description provided for @profileOnDate.
  ///
  /// In en, this message translates to:
  /// **'on {when}'**
  String profileOnDate(String when);

  /// No description provided for @profileSupervisorNote.
  ///
  /// In en, this message translates to:
  /// **'Supervisor note'**
  String get profileSupervisorNote;

  /// No description provided for @profileDaRegistry.
  ///
  /// In en, this message translates to:
  /// **'DA Registry'**
  String get profileDaRegistry;

  /// No description provided for @profileRegistryDecision.
  ///
  /// In en, this message translates to:
  /// **'Registry decision'**
  String get profileRegistryDecision;

  /// No description provided for @profileFamily.
  ///
  /// In en, this message translates to:
  /// **'Family members / dependents'**
  String get profileFamily;

  /// No description provided for @profileFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'Add or update dependents; new entries need approval.'**
  String get profileFamilyBody;

  /// No description provided for @profileQualifications.
  ///
  /// In en, this message translates to:
  /// **'Qualifications & learning'**
  String get profileQualifications;

  /// No description provided for @profileQualificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Learning completion is reflected from the registry.'**
  String get profileQualificationsBody;

  /// No description provided for @profileAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get profileAddMember;

  /// No description provided for @profileNoFamily.
  ///
  /// In en, this message translates to:
  /// **'No family members yet.'**
  String get profileNoFamily;

  /// No description provided for @profileNewDependentsNote.
  ///
  /// In en, this message translates to:
  /// **'New dependents are added here and routed to your Woreda Extension Officer for approval.'**
  String get profileNewDependentsNote;

  /// No description provided for @profileRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get profileRelationship;

  /// No description provided for @profileDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileDateOfBirth;

  /// No description provided for @profileDob.
  ///
  /// In en, this message translates to:
  /// **'DoB'**
  String get profileDob;

  /// No description provided for @profileSelect.
  ///
  /// In en, this message translates to:
  /// **'Select from dropdown'**
  String get profileSelect;

  /// No description provided for @profileMembershipNote.
  ///
  /// In en, this message translates to:
  /// **'Membership is verified against the segment rule before enrolment.'**
  String get profileMembershipNote;

  /// No description provided for @profileUploadCertificate.
  ///
  /// In en, this message translates to:
  /// **'Upload certificate'**
  String get profileUploadCertificate;

  /// No description provided for @profileCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates & documents'**
  String get profileCertificates;

  /// No description provided for @profileCertificatesHint.
  ///
  /// In en, this message translates to:
  /// **'Agrilearn certificates appear automatically. Upload an external certificate.'**
  String get profileCertificatesHint;

  /// No description provided for @profileNoCertificates.
  ///
  /// In en, this message translates to:
  /// **'No certificates yet.'**
  String get profileNoCertificates;

  /// No description provided for @profileExternalCertificate.
  ///
  /// In en, this message translates to:
  /// **'External certificate'**
  String get profileExternalCertificate;

  /// No description provided for @profileAgrilearn.
  ///
  /// In en, this message translates to:
  /// **'Agrilearn'**
  String get profileAgrilearn;

  /// No description provided for @profileCertificateFile.
  ///
  /// In en, this message translates to:
  /// **'Certificate file'**
  String get profileCertificateFile;

  /// No description provided for @profileCertificateName.
  ///
  /// In en, this message translates to:
  /// **'Certificate name'**
  String get profileCertificateName;

  /// No description provided for @profileIssuingOrganisation.
  ///
  /// In en, this message translates to:
  /// **'Issuing organisation'**
  String get profileIssuingOrganisation;

  /// No description provided for @profileCertificateType.
  ///
  /// In en, this message translates to:
  /// **'Certificate type'**
  String get profileCertificateType;

  /// No description provided for @profileIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get profileIssueDate;

  /// No description provided for @profileExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get profileExpiryDate;

  /// No description provided for @profileReferenceId.
  ///
  /// In en, this message translates to:
  /// **'Reference ID'**
  String get profileReferenceId;

  /// No description provided for @profileNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get profileNote;

  /// No description provided for @profileAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add record'**
  String get profileAddRecord;

  /// No description provided for @profileUploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload a file PDF/ JPG/ PNG'**
  String get profileUploadFile;

  /// No description provided for @profileEditingNote.
  ///
  /// In en, this message translates to:
  /// **'Editing — changes are sent to your Woreda supervisor.'**
  String get profileEditingNote;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo'**
  String get profilePhoto;

  /// No description provided for @profilePhotoDrop.
  ///
  /// In en, this message translates to:
  /// **'Drag & drop your photo here'**
  String get profilePhotoDrop;

  /// No description provided for @profilePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Supports JPG, PNG up to 5MB. Minimum 200×200px.'**
  String get profilePhotoHint;

  /// No description provided for @profileUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get profileUploadPhoto;

  /// No description provided for @profilePhotoType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG or PNG files are supported.'**
  String get profilePhotoType;

  /// No description provided for @profilePhotoSize.
  ///
  /// In en, this message translates to:
  /// **'File must be 5MB or smaller.'**
  String get profilePhotoSize;

  /// No description provided for @profileFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} cannot be empty.'**
  String profileFieldRequired(String field);

  /// No description provided for @profileSalutation.
  ///
  /// In en, this message translates to:
  /// **'Salutation'**
  String get profileSalutation;

  /// No description provided for @profileGivenName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileGivenName;

  /// No description provided for @profileFatherName.
  ///
  /// In en, this message translates to:
  /// **'Father\'s name'**
  String get profileFatherName;

  /// No description provided for @profileMarital.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get profileMarital;

  /// No description provided for @profileBirthMonth.
  ///
  /// In en, this message translates to:
  /// **'Month of birth (Ethiopian calendar)'**
  String get profileBirthMonth;

  /// No description provided for @profileBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth (Ethiopian calendar)'**
  String get profileBirthYear;

  /// No description provided for @profileEducation.
  ///
  /// In en, this message translates to:
  /// **'Education level'**
  String get profileEducation;

  /// No description provided for @profilePosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get profilePosition;

  /// No description provided for @profileSpecialisation.
  ///
  /// In en, this message translates to:
  /// **'Specialisation'**
  String get profileSpecialisation;

  /// No description provided for @profileTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram number'**
  String get profileTelegram;

  /// No description provided for @profileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get profileCountry;

  /// No description provided for @profileRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get profileRegion;

  /// No description provided for @profileNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No change requests'**
  String get profileNoChanges;

  /// No description provided for @broadcast.
  ///
  /// In en, this message translates to:
  /// **'Broadcast'**
  String get broadcast;

  /// No description provided for @broadcastSignal.
  ///
  /// In en, this message translates to:
  /// **'Signal source'**
  String get broadcastSignal;

  /// No description provided for @broadcastWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get broadcastWoreda;

  /// No description provided for @broadcastKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get broadcastKebele;

  /// No description provided for @broadcastRecipients.
  ///
  /// In en, this message translates to:
  /// **'Recipients'**
  String get broadcastRecipients;

  /// No description provided for @broadcastTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get broadcastTitle;

  /// No description provided for @broadcastTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Shown as the notification heading (3 to 140 characters).'**
  String get broadcastTitleHint;

  /// No description provided for @broadcastMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get broadcastMessage;

  /// No description provided for @broadcastAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least 5 characters'**
  String get broadcastAtLeast;

  /// No description provided for @broadcastLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'Amharic + English supported'**
  String get broadcastLanguagesNote;

  /// No description provided for @broadcastChannel.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get broadcastChannel;

  /// No description provided for @broadcastInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app'**
  String get broadcastInApp;

  /// No description provided for @broadcastEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence (optional)'**
  String get broadcastEvidence;

  /// No description provided for @broadcastEvidenceHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF, JPG, or PNG file'**
  String get broadcastEvidenceHint;

  /// No description provided for @broadcastCompose.
  ///
  /// In en, this message translates to:
  /// **'Compose'**
  String get broadcastCompose;

  /// No description provided for @broadcastWeatherNote.
  ///
  /// In en, this message translates to:
  /// **'Weather appears only as a source feeding this engine.'**
  String get broadcastWeatherNote;

  /// No description provided for @broadcastOwnWoreda.
  ///
  /// In en, this message translates to:
  /// **'You broadcast to your own Woreda.'**
  String get broadcastOwnWoreda;

  /// No description provided for @broadcastAgentsIn.
  ///
  /// In en, this message translates to:
  /// **'Development Agents in {woreda} Woreda'**
  String broadcastAgentsIn(String woreda);

  /// No description provided for @broadcastFarmersIn.
  ///
  /// In en, this message translates to:
  /// **'Farmers in {woreda} Woreda'**
  String broadcastFarmersIn(String woreda);

  /// No description provided for @broadcastTitlePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fertiliser distribution starts Monday'**
  String get broadcastTitlePlaceholder;

  /// No description provided for @broadcastMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write the message farmers or DAs will receive...'**
  String get broadcastMessageHint;

  /// No description provided for @broadcastChannelsNote.
  ///
  /// In en, this message translates to:
  /// **'In-app delivers to the Development Agents\' notification bell (live). SMS / Telegram are not wired yet.'**
  String get broadcastChannelsNote;

  /// No description provided for @broadcastEvidenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload evidence or drag and drop'**
  String get broadcastEvidenceTitle;

  /// No description provided for @broadcastEvidenceFiles.
  ///
  /// In en, this message translates to:
  /// **'Field photos or documents · PDF, JPG or PNG up to 5 MB each'**
  String get broadcastEvidenceFiles;

  /// No description provided for @broadcastComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete every field marked * to enable Send.'**
  String get broadcastComplete;

  /// No description provided for @broadcastClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get broadcastClear;

  /// No description provided for @broadcastSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {count}'**
  String broadcastSendTo(int count);

  /// No description provided for @broadcastReach.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts reach a whole Woreda.'**
  String get broadcastReach;

  /// No description provided for @broadcastFarmerLine.
  ///
  /// In en, this message translates to:
  /// **'{count} farmers in {woreda} Woreda. In-app delivery reaches Development Agents only.'**
  String broadcastFarmerLine(String count, String woreda);

  /// No description provided for @broadcastAgentsOnly.
  ///
  /// In en, this message translates to:
  /// **'In-app delivery reaches Development Agents only.'**
  String get broadcastAgentsOnly;

  /// No description provided for @broadcastPreviewPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'message preview'**
  String get broadcastPreviewPlaceholder;

  /// No description provided for @broadcastPreviewPlace.
  ///
  /// In en, this message translates to:
  /// **'{name} KEBELE'**
  String broadcastPreviewPlace(String name);

  /// No description provided for @broadcastPreviewNow.
  ///
  /// In en, this message translates to:
  /// **'Now · {segments}'**
  String broadcastPreviewNow(String segments);

  /// No description provided for @broadcastInformational.
  ///
  /// In en, this message translates to:
  /// **'Informational'**
  String get broadcastInformational;

  /// No description provided for @broadcastKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get broadcastKnowledge;

  /// No description provided for @broadcastEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get broadcastEmergency;

  /// No description provided for @broadcastWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get broadcastWeather;

  /// No description provided for @broadcastAllFarmers.
  ///
  /// In en, this message translates to:
  /// **'All farmers'**
  String get broadcastAllFarmers;

  /// No description provided for @broadcastAllAgents.
  ///
  /// In en, this message translates to:
  /// **'All Development Agents'**
  String get broadcastAllAgents;

  /// No description provided for @broadcastRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get broadcastRegion;

  /// No description provided for @broadcastZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get broadcastZone;

  /// No description provided for @broadcastReachAll.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts reach every Development Agent.'**
  String get broadcastReachAll;

  /// No description provided for @broadcastReachRegion.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts reach this region.'**
  String get broadcastReachRegion;

  /// No description provided for @broadcastReachZone.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts reach this zone.'**
  String get broadcastReachZone;

  /// No description provided for @broadcastPreviewAll.
  ///
  /// In en, this message translates to:
  /// **'ALL DEVELOPMENT AGENTS'**
  String get broadcastPreviewAll;

  /// No description provided for @broadcastPreviewRegion.
  ///
  /// In en, this message translates to:
  /// **'{name} REGION'**
  String broadcastPreviewRegion(String name);

  /// No description provided for @broadcastPreviewZone.
  ///
  /// In en, this message translates to:
  /// **'{name} ZONE'**
  String broadcastPreviewZone(String name);

  /// No description provided for @broadcastSendAll.
  ///
  /// In en, this message translates to:
  /// **'Send to all DAs'**
  String get broadcastSendAll;

  /// No description provided for @broadcastSent.
  ///
  /// In en, this message translates to:
  /// **'Broadcast sent to {count} DA(s).'**
  String broadcastSent(int count);

  /// No description provided for @broadcastChooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose an area before sending.'**
  String get broadcastChooseArea;

  /// No description provided for @broadcastInvalid.
  ///
  /// In en, this message translates to:
  /// **'Add a title of 3 to 140 characters and a message of at least 5 characters.'**
  String get broadcastInvalid;

  /// No description provided for @broadcastReceived.
  ///
  /// In en, this message translates to:
  /// **'Received broadcasts'**
  String get broadcastReceived;

  /// No description provided for @broadcastReceivedHint.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts sent to you, newest first. Select one to open it and mark it read.'**
  String get broadcastReceivedHint;

  /// No description provided for @broadcastSearch.
  ///
  /// In en, this message translates to:
  /// **'Search broadcast by title ...'**
  String get broadcastSearch;

  /// No description provided for @broadcastNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get broadcastNew;

  /// No description provided for @broadcastRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get broadcastRead;

  /// No description provided for @broadcastSentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get broadcastSentOn;

  /// No description provided for @broadcastReceivedOn.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get broadcastReceivedOn;

  /// No description provided for @broadcastSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get broadcastSource;

  /// No description provided for @broadcastEvidenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get broadcastEvidenceLabel;

  /// No description provided for @broadcastDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get broadcastDownload;

  /// No description provided for @broadcastSavedFile.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String broadcastSavedFile(String name);

  /// No description provided for @broadcastSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this file.'**
  String get broadcastSaveFailed;

  /// No description provided for @broadcastTelegramUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Telegram delivery is not available yet; use In-App or SMS.'**
  String get broadcastTelegramUnavailable;

  /// No description provided for @broadcastShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing'**
  String get broadcastShowing;

  /// No description provided for @broadcastOfCount.
  ///
  /// In en, this message translates to:
  /// **'of {count} broadcasts'**
  String broadcastOfCount(int count);

  /// No description provided for @broadcastPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get broadcastPrevious;

  /// No description provided for @broadcastNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get broadcastNext;

  /// No description provided for @broadcastEmpty.
  ///
  /// In en, this message translates to:
  /// **'No broadcasts'**
  String get broadcastEmpty;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @survey.
  ///
  /// In en, this message translates to:
  /// **'Survey'**
  String get survey;

  /// No description provided for @surveySearch.
  ///
  /// In en, this message translates to:
  /// **'Search window, survey, lang...'**
  String get surveySearch;

  /// No description provided for @surveyTemplate.
  ///
  /// In en, this message translates to:
  /// **'template {version}'**
  String surveyTemplate(String version);

  /// No description provided for @surveyWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get surveyWindow;

  /// No description provided for @surveyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get surveyLanguage;

  /// No description provided for @surveyResponses.
  ///
  /// In en, this message translates to:
  /// **'Responses'**
  String get surveyResponses;

  /// No description provided for @surveyResponsesOf.
  ///
  /// In en, this message translates to:
  /// **'{collected} of {target}'**
  String surveyResponsesOf(int collected, int target);

  /// No description provided for @surveyAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get surveyAction;

  /// No description provided for @surveyCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect response'**
  String get surveyCollect;

  /// No description provided for @surveyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get surveyOpen;

  /// No description provided for @surveyClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing soon'**
  String get surveyClosing;

  /// No description provided for @surveyClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get surveyClosed;

  /// No description provided for @surveyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No surveys'**
  String get surveyEmpty;

  /// No description provided for @surveySelectFarmer.
  ///
  /// In en, this message translates to:
  /// **'Select farmer...'**
  String get surveySelectFarmer;

  /// No description provided for @surveyBegin.
  ///
  /// In en, this message translates to:
  /// **'Select a farmer to begin'**
  String get surveyBegin;

  /// No description provided for @surveyQuestionsConsent.
  ///
  /// In en, this message translates to:
  /// **'{count} questions · consent is taken first.'**
  String surveyQuestionsConsent(int count);

  /// No description provided for @surveyResponseFor.
  ///
  /// In en, this message translates to:
  /// **'Response for {name}'**
  String surveyResponseFor(String name);

  /// No description provided for @surveyResponseHint.
  ///
  /// In en, this message translates to:
  /// **'Use Previous / Next or the question numbers. Questions marked * must be answered.'**
  String get surveyResponseHint;

  /// No description provided for @surveyAnsweredOf.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String surveyAnsweredOf(int answered, int total);

  /// No description provided for @surveyConsentContinue.
  ///
  /// In en, this message translates to:
  /// **'Farmer consents — continue'**
  String get surveyConsentContinue;

  /// No description provided for @surveyConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'Farmer declines — end response'**
  String get surveyConsentDecline;

  /// No description provided for @surveyDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'The farmer declined, so the other questions are not asked. Ending records only the declined consent.'**
  String get surveyDeclinedNote;

  /// No description provided for @surveyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get surveyPrevious;

  /// No description provided for @surveyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get surveyNext;

  /// No description provided for @surveySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit response'**
  String get surveySubmit;

  /// No description provided for @surveyEnd.
  ///
  /// In en, this message translates to:
  /// **'End response'**
  String get surveyEnd;

  /// No description provided for @surveyQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String surveyQuestionOf(int current, int total);

  /// No description provided for @surveyQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question {number}:'**
  String surveyQuestionLabel(int number);

  /// No description provided for @surveyNeedsAnswer.
  ///
  /// In en, this message translates to:
  /// **'This question needs an answer.'**
  String get surveyNeedsAnswer;

  /// No description provided for @surveyMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Some questions still need an answer'**
  String get surveyMissingTitle;

  /// No description provided for @surveyMissingOne.
  ///
  /// In en, this message translates to:
  /// **'1 required question is not answered yet. Their numbers are marked in red.'**
  String get surveyMissingOne;

  /// No description provided for @surveyMissingMany.
  ///
  /// In en, this message translates to:
  /// **'{count} required questions are not answered yet. Their numbers are marked in red.'**
  String surveyMissingMany(int count);

  /// No description provided for @surveyProgressFarmers.
  ///
  /// In en, this message translates to:
  /// **'{collected} of {total} farmers'**
  String surveyProgressFarmers(int collected, int total);

  /// No description provided for @surveyMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min'**
  String surveyMinutes(int minutes);

  /// No description provided for @surveyTemplateChip.
  ///
  /// In en, this message translates to:
  /// **'Template {version}'**
  String surveyTemplateChip(String version);

  /// No description provided for @surveyLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get surveyLanguages;

  /// No description provided for @surveyProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get surveyProgress;

  /// No description provided for @surveySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Response submitted'**
  String get surveySubmitted;

  /// No description provided for @surveyFarmerAnswered.
  ///
  /// In en, this message translates to:
  /// **'answered'**
  String get surveyFarmerAnswered;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get training;

  /// No description provided for @homeSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches that search'**
  String get homeSearchEmpty;

  /// No description provided for @cropReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop sown survey'**
  String get cropReportTitle;

  /// No description provided for @livestockReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Livestock survey'**
  String get livestockReportTitle;

  /// No description provided for @submitCropReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop sown survey'**
  String get submitCropReportTitle;

  /// No description provided for @submitLivestockReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Livestock survey'**
  String get submitLivestockReportTitle;

  /// No description provided for @cropReportIntro.
  ///
  /// In en, this message translates to:
  /// **'Select a farmer. Their registry details fill in automatically; complete each Crop Sown stage and submit.'**
  String get cropReportIntro;

  /// No description provided for @cropFarmerLabel.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get cropFarmerLabel;

  /// No description provided for @cropSelectFarmer.
  ///
  /// In en, this message translates to:
  /// **'Select farmer'**
  String get cropSelectFarmer;

  /// No description provided for @cropSelectForm.
  ///
  /// In en, this message translates to:
  /// **'Select form'**
  String get cropSelectForm;

  /// No description provided for @cropFarmerPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Select farmer'**
  String get cropFarmerPickTitle;

  /// No description provided for @cropFarmersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No farmers found.'**
  String get cropFarmersEmpty;

  /// No description provided for @cropFormsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Crop sown forms could not be loaded.'**
  String get cropFormsUnavailable;

  /// No description provided for @cropStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get cropStartOver;

  /// No description provided for @cropFilledByForm.
  ///
  /// In en, this message translates to:
  /// **'Filled by the form'**
  String get cropFilledByForm;

  /// No description provided for @cropFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get cropFieldRequired;

  /// No description provided for @cropRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cropRemove;

  /// No description provided for @cropAddCultivation.
  ///
  /// In en, this message translates to:
  /// **'Add Cultivation'**
  String get cropAddCultivation;

  /// No description provided for @cropAddCluster.
  ///
  /// In en, this message translates to:
  /// **'Add cultivation cluster'**
  String get cropAddCluster;

  /// No description provided for @cropConfirmSubmit.
  ///
  /// In en, this message translates to:
  /// **'Confirm & submit'**
  String get cropConfirmSubmit;

  /// No description provided for @cropSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'It goes for approval and can no longer be changed here.'**
  String get cropSubmitBody;

  /// No description provided for @cropSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit crop report for {name}?'**
  String cropSubmitTitle(String name);

  /// No description provided for @cropRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record} other{{count} records}}'**
  String cropRecordCount(int count);

  /// No description provided for @cropSelectNamed.
  ///
  /// In en, this message translates to:
  /// **'Select {label}'**
  String cropSelectNamed(String label);

  /// No description provided for @cropEnterNamed.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String cropEnterNamed(String label);

  /// No description provided for @livestockReportIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick the farmer, record their animals, health, vaccination, breeding and vital events, and send the form for approval.'**
  String get livestockReportIntro;

  /// No description provided for @livestockFindFarmerHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the farmer from your list, or type a name or Farmer ID in the box to search.'**
  String get livestockFindFarmerHint;

  /// No description provided for @livestockFormsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Livestock forms could not be loaded.'**
  String get livestockFormsUnavailable;

  /// No description provided for @intakeConfirmForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get intakeConfirmForm;

  /// No description provided for @intakeConfirmCluster.
  ///
  /// In en, this message translates to:
  /// **'Cluster'**
  String get intakeConfirmCluster;

  /// No description provided for @intakeConfirmEntered.
  ///
  /// In en, this message translates to:
  /// **'Entered details'**
  String get intakeConfirmEntered;

  /// No description provided for @intakeConfirmMore.
  ///
  /// In en, this message translates to:
  /// **'{items} and {count} more'**
  String intakeConfirmMore(String items, int count);

  /// No description provided for @livestockNothingToSend.
  ///
  /// In en, this message translates to:
  /// **'Nothing to send'**
  String get livestockNothingToSend;

  /// No description provided for @livestockSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Livestock Survey for {name}?'**
  String livestockSubmitTitle(String name);

  /// No description provided for @findFarmer.
  ///
  /// In en, this message translates to:
  /// **'Find Farmer'**
  String get findFarmer;

  /// No description provided for @findFarmerHint.
  ///
  /// In en, this message translates to:
  /// **'Assigned location, kebele details, and regional placement info'**
  String get findFarmerHint;

  /// No description provided for @farmerIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Farmer ID'**
  String get farmerIdLabel;

  /// No description provided for @farmerIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter farmer ID...'**
  String get farmerIdHint;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @changeAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeAction;

  /// No description provided for @cropFarmerEdit.
  ///
  /// In en, this message translates to:
  /// **'Crop farmer edit'**
  String get cropFarmerEdit;

  /// No description provided for @livestockFarmerEdit.
  ///
  /// In en, this message translates to:
  /// **'Livestock farmer edit'**
  String get livestockFarmerEdit;

  /// No description provided for @livestockAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal {number}'**
  String livestockAnimal(int number);

  /// No description provided for @livestockRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get livestockRemove;

  /// No description provided for @livestockSelect.
  ///
  /// In en, this message translates to:
  /// **'Select {level}'**
  String livestockSelect(String level);

  /// No description provided for @livestockRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get livestockRegion;

  /// No description provided for @livestockZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get livestockZone;

  /// No description provided for @livestockWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get livestockWoreda;

  /// No description provided for @livestockKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get livestockKebele;

  /// No description provided for @livestockHoldingLatitude.
  ///
  /// In en, this message translates to:
  /// **'Holding latitude'**
  String get livestockHoldingLatitude;

  /// No description provided for @livestockHoldingLongitude.
  ///
  /// In en, this message translates to:
  /// **'Holding longitude'**
  String get livestockHoldingLongitude;

  /// No description provided for @livestockAge.
  ///
  /// In en, this message translates to:
  /// **'{years} Years, {months} Months'**
  String livestockAge(String years, String months);

  /// No description provided for @farmerAutoAssigned.
  ///
  /// In en, this message translates to:
  /// **'Auto-assigned from KPIs by the aggregation engine (backend)'**
  String get farmerAutoAssigned;

  /// No description provided for @fieldsAutofilled.
  ///
  /// In en, this message translates to:
  /// **'12 fields auto-filled for {name}'**
  String fieldsAutofilled(String name);

  /// No description provided for @fieldsAutofilledBody.
  ///
  /// In en, this message translates to:
  /// **'Taken from the farmer\'s Farmer Registry record and last livestock census (marked Auto-filled, read-only). Enter the remaining fields.'**
  String get fieldsAutofilledBody;

  /// No description provided for @farmerIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a farmer ID.'**
  String get farmerIdRequired;

  /// No description provided for @farmerNotFound.
  ///
  /// In en, this message translates to:
  /// **'No farmer was found for this ID.'**
  String get farmerNotFound;

  /// No description provided for @cropRecords.
  ///
  /// In en, this message translates to:
  /// **'Crop records'**
  String get cropRecords;

  /// No description provided for @stagePlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get stagePlanning;

  /// No description provided for @stageCultivation.
  ///
  /// In en, this message translates to:
  /// **'Cultivation/ Land prep'**
  String get stageCultivation;

  /// No description provided for @stageSowing.
  ///
  /// In en, this message translates to:
  /// **'Sowing'**
  String get stageSowing;

  /// No description provided for @stageHarvesting.
  ///
  /// In en, this message translates to:
  /// **'Harvesting'**
  String get stageHarvesting;

  /// No description provided for @cropSownTab.
  ///
  /// In en, this message translates to:
  /// **'Crop Sown'**
  String get cropSownTab;

  /// No description provided for @cropCultivationTab.
  ///
  /// In en, this message translates to:
  /// **'Cultivation'**
  String get cropCultivationTab;

  /// No description provided for @cropAutoFilled.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled'**
  String get cropAutoFilled;

  /// No description provided for @cropFarmerIdentity.
  ///
  /// In en, this message translates to:
  /// **'Farmer Identity'**
  String get cropFarmerIdentity;

  /// No description provided for @cropAddressLocation.
  ///
  /// In en, this message translates to:
  /// **'Address / Location'**
  String get cropAddressLocation;

  /// No description provided for @cropPlanningDetails.
  ///
  /// In en, this message translates to:
  /// **'Crop Planning Details'**
  String get cropPlanningDetails;

  /// No description provided for @cropFarmerName.
  ///
  /// In en, this message translates to:
  /// **'Farmer Name'**
  String get cropFarmerName;

  /// No description provided for @cropFaydaId.
  ///
  /// In en, this message translates to:
  /// **'Fayda ID (FAN)'**
  String get cropFaydaId;

  /// No description provided for @cropYear.
  ///
  /// In en, this message translates to:
  /// **'Crop Year'**
  String get cropYear;

  /// No description provided for @cropYearHint.
  ///
  /// In en, this message translates to:
  /// **'Enter crop year'**
  String get cropYearHint;

  /// No description provided for @cropProductionSeason.
  ///
  /// In en, this message translates to:
  /// **'Production Season'**
  String get cropProductionSeason;

  /// No description provided for @cropSelectProductionSeason.
  ///
  /// In en, this message translates to:
  /// **'Select production season'**
  String get cropSelectProductionSeason;

  /// No description provided for @cropSelectSeason.
  ///
  /// In en, this message translates to:
  /// **'Select season'**
  String get cropSelectSeason;

  /// No description provided for @cropLocationHierarchy.
  ///
  /// In en, this message translates to:
  /// **'Location Hierarchy'**
  String get cropLocationHierarchy;

  /// No description provided for @cropGeoLatitude.
  ///
  /// In en, this message translates to:
  /// **'Geo Latitude'**
  String get cropGeoLatitude;

  /// No description provided for @cropGeoLongitude.
  ///
  /// In en, this message translates to:
  /// **'Geo Longitude'**
  String get cropGeoLongitude;

  /// No description provided for @cropEnterLatitude.
  ///
  /// In en, this message translates to:
  /// **'Enter geo latitude'**
  String get cropEnterLatitude;

  /// No description provided for @cropEnterLongitude.
  ///
  /// In en, this message translates to:
  /// **'Enter geo longitude'**
  String get cropEnterLongitude;

  /// No description provided for @cropSeasonMeher.
  ///
  /// In en, this message translates to:
  /// **'Meher'**
  String get cropSeasonMeher;

  /// No description provided for @cropSeasonBelg.
  ///
  /// In en, this message translates to:
  /// **'Belg'**
  String get cropSeasonBelg;

  /// No description provided for @cropSeasonIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get cropSeasonIrrigation;

  /// No description provided for @cropPlotNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Is Plot Not Registered?'**
  String get cropPlotNotRegistered;

  /// No description provided for @cropPlotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Is Plot registered'**
  String get cropPlotRegistered;

  /// No description provided for @cropSelectPlotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Select is plot registered'**
  String get cropSelectPlotRegistered;

  /// No description provided for @cropSelectPlotCategory.
  ///
  /// In en, this message translates to:
  /// **'Select plot category'**
  String get cropSelectPlotCategory;

  /// No description provided for @cropSelectOwnership.
  ///
  /// In en, this message translates to:
  /// **'Select ownership type'**
  String get cropSelectOwnership;

  /// No description provided for @cropSelectSoil.
  ///
  /// In en, this message translates to:
  /// **'Select soil fertility'**
  String get cropSelectSoil;

  /// No description provided for @cropSelectCrop.
  ///
  /// In en, this message translates to:
  /// **'Select crop'**
  String get cropSelectCrop;

  /// No description provided for @cropSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select crop category'**
  String get cropSelectCategory;

  /// No description provided for @cropSelectVariety.
  ///
  /// In en, this message translates to:
  /// **'Select variety'**
  String get cropSelectVariety;

  /// No description provided for @cropSelectPrimary.
  ///
  /// In en, this message translates to:
  /// **'Select primary commodity'**
  String get cropSelectPrimary;

  /// No description provided for @cropSelectSecondary.
  ///
  /// In en, this message translates to:
  /// **'Select secondary commodity'**
  String get cropSelectSecondary;

  /// No description provided for @cropSelectFpcType.
  ///
  /// In en, this message translates to:
  /// **'Select fpc type'**
  String get cropSelectFpcType;

  /// No description provided for @cropSelectAgro.
  ///
  /// In en, this message translates to:
  /// **'Select agro-ecological zone'**
  String get cropSelectAgro;

  /// No description provided for @cropSelectLeader.
  ///
  /// In en, this message translates to:
  /// **'Select leader'**
  String get cropSelectLeader;

  /// No description provided for @cropSelectCoLeader.
  ///
  /// In en, this message translates to:
  /// **'Select co-leader'**
  String get cropSelectCoLeader;

  /// No description provided for @cropSelectCoordinator.
  ///
  /// In en, this message translates to:
  /// **'Select coordinator'**
  String get cropSelectCoordinator;

  /// No description provided for @cropSelectSecretary.
  ///
  /// In en, this message translates to:
  /// **'Select secretary'**
  String get cropSelectSecretary;

  /// No description provided for @cropCultivationDetails.
  ///
  /// In en, this message translates to:
  /// **'Cultivation / Land Preparation Details'**
  String get cropCultivationDetails;

  /// No description provided for @cropActualCultivationGc.
  ///
  /// In en, this message translates to:
  /// **'Actual Cultivation Date (GC)'**
  String get cropActualCultivationGc;

  /// No description provided for @cropActualCultivationEc.
  ///
  /// In en, this message translates to:
  /// **'Actual Cultivation Date (EC)'**
  String get cropActualCultivationEc;

  /// No description provided for @cropActualGrowth.
  ///
  /// In en, this message translates to:
  /// **'Actual Growth Duration (days)'**
  String get cropActualGrowth;

  /// No description provided for @cropActualArea.
  ///
  /// In en, this message translates to:
  /// **'Actual Crop Area (ha)'**
  String get cropActualArea;

  /// No description provided for @cropActualYield.
  ///
  /// In en, this message translates to:
  /// **'Actual Yield (quintal)'**
  String get cropActualYield;

  /// No description provided for @cropCultivationType.
  ///
  /// In en, this message translates to:
  /// **'Cultivation Type'**
  String get cropCultivationType;

  /// No description provided for @cropSelectCultivationType.
  ///
  /// In en, this message translates to:
  /// **'Select cultivation type'**
  String get cropSelectCultivationType;

  /// No description provided for @cropLandPrepMethod.
  ///
  /// In en, this message translates to:
  /// **'Land Preparation Method'**
  String get cropLandPrepMethod;

  /// No description provided for @cropSelectLandPrep.
  ///
  /// In en, this message translates to:
  /// **'Select Land Preparation Method'**
  String get cropSelectLandPrep;

  /// No description provided for @cropActualSeedQty.
  ///
  /// In en, this message translates to:
  /// **'Actual Seed Quantity (kg)'**
  String get cropActualSeedQty;

  /// No description provided for @cropActualFertilizerType.
  ///
  /// In en, this message translates to:
  /// **'Actual Fertilizer Type'**
  String get cropActualFertilizerType;

  /// No description provided for @cropSelectActualFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Select actual fertilizer type'**
  String get cropSelectActualFertilizer;

  /// No description provided for @cropActualFertilizerQty.
  ///
  /// In en, this message translates to:
  /// **'Actual Fertilizer Quantity (kg)'**
  String get cropActualFertilizerQty;

  /// No description provided for @cropCultivationCluster.
  ///
  /// In en, this message translates to:
  /// **'Cultivation Cluster Information Details'**
  String get cropCultivationCluster;

  /// No description provided for @cropEnterLandId.
  ///
  /// In en, this message translates to:
  /// **'Enter land id'**
  String get cropEnterLandId;

  /// No description provided for @cropEnterFpcName.
  ///
  /// In en, this message translates to:
  /// **'Enter fpc name'**
  String get cropEnterFpcName;

  /// No description provided for @cropEnterDaName.
  ///
  /// In en, this message translates to:
  /// **'Enter da name'**
  String get cropEnterDaName;

  /// No description provided for @cropEnterDaMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter da mobile number'**
  String get cropEnterDaMobile;

  /// No description provided for @cropEnterSupervisorName.
  ///
  /// In en, this message translates to:
  /// **'Enter supervisor name'**
  String get cropEnterSupervisorName;

  /// No description provided for @cropEnterSupervisorMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter supervisor mobile number'**
  String get cropEnterSupervisorMobile;

  /// No description provided for @cropEnterPlotLat.
  ///
  /// In en, this message translates to:
  /// **'Enter plot latitude'**
  String get cropEnterPlotLat;

  /// No description provided for @cropEnterPlotLng.
  ///
  /// In en, this message translates to:
  /// **'Enter plot longitude'**
  String get cropEnterPlotLng;

  /// No description provided for @cropEnterLocalName.
  ///
  /// In en, this message translates to:
  /// **'Enter local name'**
  String get cropEnterLocalName;

  /// No description provided for @cropEnterScientificName.
  ///
  /// In en, this message translates to:
  /// **'Enter scientific name'**
  String get cropEnterScientificName;

  /// No description provided for @cropActualPlan.
  ///
  /// In en, this message translates to:
  /// **'Actual Plan (ha)'**
  String get cropActualPlan;

  /// No description provided for @cropActualCollectedLand.
  ///
  /// In en, this message translates to:
  /// **'Actual Collected Land (Quintal)'**
  String get cropActualCollectedLand;

  /// No description provided for @cropActualCollectedQuintal.
  ///
  /// In en, this message translates to:
  /// **'Actual Collected Quintal'**
  String get cropActualCollectedQuintal;

  /// No description provided for @cropActualCollectedCombiner.
  ///
  /// In en, this message translates to:
  /// **'Actual Collected by Combiner (ha)'**
  String get cropActualCollectedCombiner;

  /// No description provided for @cropSowingDetails.
  ///
  /// In en, this message translates to:
  /// **'Sowing Details'**
  String get cropSowingDetails;

  /// No description provided for @cropClusterStatus.
  ///
  /// In en, this message translates to:
  /// **'Cluster / Non Cluster Status'**
  String get cropClusterStatus;

  /// No description provided for @cropSelectClusterStatus.
  ///
  /// In en, this message translates to:
  /// **'Select Cluster / Non Cluster Status'**
  String get cropSelectClusterStatus;

  /// No description provided for @cropSeasonCluster.
  ///
  /// In en, this message translates to:
  /// **'Season (Cluster)'**
  String get cropSeasonCluster;

  /// No description provided for @cropSelectSeasonCluster.
  ///
  /// In en, this message translates to:
  /// **'Select season (cluster)'**
  String get cropSelectSeasonCluster;

  /// No description provided for @cropAreaSownCluster.
  ///
  /// In en, this message translates to:
  /// **'Area Sown (ha) (Cluster)'**
  String get cropAreaSownCluster;

  /// No description provided for @cropPestOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Pest / Disease Occurrence'**
  String get cropPestOccurrence;

  /// No description provided for @cropYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get cropYes;

  /// No description provided for @cropNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get cropNo;

  /// No description provided for @cropAreaSown.
  ///
  /// In en, this message translates to:
  /// **'Area Sown (ha)'**
  String get cropAreaSown;

  /// No description provided for @cropActualCropName.
  ///
  /// In en, this message translates to:
  /// **'Actual Crop Name'**
  String get cropActualCropName;

  /// No description provided for @cropSelectActualCrop.
  ///
  /// In en, this message translates to:
  /// **'Select actual crop name'**
  String get cropSelectActualCrop;

  /// No description provided for @cropSowingDateGc.
  ///
  /// In en, this message translates to:
  /// **'Sowing Date (GC)'**
  String get cropSowingDateGc;

  /// No description provided for @cropSowingDateEc.
  ///
  /// In en, this message translates to:
  /// **'Sowing Date (EC)'**
  String get cropSowingDateEc;

  /// No description provided for @cropInfestationDetails.
  ///
  /// In en, this message translates to:
  /// **'Infestation Incident Details'**
  String get cropInfestationDetails;

  /// No description provided for @cropIncidentId.
  ///
  /// In en, this message translates to:
  /// **'Incident Record ID'**
  String get cropIncidentId;

  /// No description provided for @cropEnterIncidentId.
  ///
  /// In en, this message translates to:
  /// **'Enter incident record id'**
  String get cropEnterIncidentId;

  /// No description provided for @cropCropAffected.
  ///
  /// In en, this message translates to:
  /// **'Crop type affected'**
  String get cropCropAffected;

  /// No description provided for @cropSelectCropAffected.
  ///
  /// In en, this message translates to:
  /// **'Select crop type affected'**
  String get cropSelectCropAffected;

  /// No description provided for @cropInfestationType.
  ///
  /// In en, this message translates to:
  /// **'Type of Infestation'**
  String get cropInfestationType;

  /// No description provided for @cropSelectInfestationType.
  ///
  /// In en, this message translates to:
  /// **'Select type of infestation'**
  String get cropSelectInfestationType;

  /// No description provided for @cropPestType.
  ///
  /// In en, this message translates to:
  /// **'Pest Type'**
  String get cropPestType;

  /// No description provided for @cropSelectPestType.
  ///
  /// In en, this message translates to:
  /// **'Select pest type'**
  String get cropSelectPestType;

  /// No description provided for @cropPestName.
  ///
  /// In en, this message translates to:
  /// **'Pest Name'**
  String get cropPestName;

  /// No description provided for @cropSelectPestName.
  ///
  /// In en, this message translates to:
  /// **'Select pest name'**
  String get cropSelectPestName;

  /// No description provided for @cropControlPest.
  ///
  /// In en, this message translates to:
  /// **'Method of Control (Pest)'**
  String get cropControlPest;

  /// No description provided for @cropSelectControlPest.
  ///
  /// In en, this message translates to:
  /// **'Select method of control (pest)'**
  String get cropSelectControlPest;

  /// No description provided for @cropPesticideType.
  ///
  /// In en, this message translates to:
  /// **'Pesticide Type'**
  String get cropPesticideType;

  /// No description provided for @cropSelectPesticideType.
  ///
  /// In en, this message translates to:
  /// **'Select pesticide type'**
  String get cropSelectPesticideType;

  /// No description provided for @cropPesticideName.
  ///
  /// In en, this message translates to:
  /// **'Pesticide Name'**
  String get cropPesticideName;

  /// No description provided for @cropEnterPesticideName.
  ///
  /// In en, this message translates to:
  /// **'Enter pesticide name'**
  String get cropEnterPesticideName;

  /// No description provided for @cropApplicationFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency of Application'**
  String get cropApplicationFrequency;

  /// No description provided for @cropEnterApplicationFrequency.
  ///
  /// In en, this message translates to:
  /// **'Enter frequency of application'**
  String get cropEnterApplicationFrequency;

  /// No description provided for @cropWeedType.
  ///
  /// In en, this message translates to:
  /// **'Weed Type'**
  String get cropWeedType;

  /// No description provided for @cropSelectWeedType.
  ///
  /// In en, this message translates to:
  /// **'Select weed type'**
  String get cropSelectWeedType;

  /// No description provided for @cropWeedName.
  ///
  /// In en, this message translates to:
  /// **'Weed Name'**
  String get cropWeedName;

  /// No description provided for @cropEnterWeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter weed name'**
  String get cropEnterWeedName;

  /// No description provided for @cropControlWeed.
  ///
  /// In en, this message translates to:
  /// **'Method of Control (Weed)'**
  String get cropControlWeed;

  /// No description provided for @cropSelectControlWeed.
  ///
  /// In en, this message translates to:
  /// **'Select method of control (weed)'**
  String get cropSelectControlWeed;

  /// No description provided for @cropWeedicideType.
  ///
  /// In en, this message translates to:
  /// **'Weedicides Type'**
  String get cropWeedicideType;

  /// No description provided for @cropSelectWeedicideType.
  ///
  /// In en, this message translates to:
  /// **'Select weedicides type'**
  String get cropSelectWeedicideType;

  /// No description provided for @cropWeedicideName.
  ///
  /// In en, this message translates to:
  /// **'Weedicides Name'**
  String get cropWeedicideName;

  /// No description provided for @cropEnterWeedicideName.
  ///
  /// In en, this message translates to:
  /// **'Enter weedicides name'**
  String get cropEnterWeedicideName;

  /// No description provided for @cropDiseaseType.
  ///
  /// In en, this message translates to:
  /// **'Disease Type'**
  String get cropDiseaseType;

  /// No description provided for @cropSelectDiseaseType.
  ///
  /// In en, this message translates to:
  /// **'Select disease type'**
  String get cropSelectDiseaseType;

  /// No description provided for @cropDiseaseName.
  ///
  /// In en, this message translates to:
  /// **'Disease Name'**
  String get cropDiseaseName;

  /// No description provided for @cropEnterDiseaseName.
  ///
  /// In en, this message translates to:
  /// **'Enter disease name'**
  String get cropEnterDiseaseName;

  /// No description provided for @cropControlDisease.
  ///
  /// In en, this message translates to:
  /// **'Method of Control (Disease)'**
  String get cropControlDisease;

  /// No description provided for @cropSelectControlDisease.
  ///
  /// In en, this message translates to:
  /// **'Select method of control (disease)'**
  String get cropSelectControlDisease;

  /// No description provided for @cropFungicideType.
  ///
  /// In en, this message translates to:
  /// **'Fungicide/Bactericide Type'**
  String get cropFungicideType;

  /// No description provided for @cropSelectFungicideType.
  ///
  /// In en, this message translates to:
  /// **'Select fungicide/bactericide type'**
  String get cropSelectFungicideType;

  /// No description provided for @cropFungicideName.
  ///
  /// In en, this message translates to:
  /// **'Fungicide/Bactericide Name'**
  String get cropFungicideName;

  /// No description provided for @cropEnterFungicideName.
  ///
  /// In en, this message translates to:
  /// **'Enter fungicide/bactericide name'**
  String get cropEnterFungicideName;

  /// No description provided for @cropNutrientType.
  ///
  /// In en, this message translates to:
  /// **'Nutrient Type'**
  String get cropNutrientType;

  /// No description provided for @cropSelectNutrientType.
  ///
  /// In en, this message translates to:
  /// **'Select nutrient type'**
  String get cropSelectNutrientType;

  /// No description provided for @cropNutrientName.
  ///
  /// In en, this message translates to:
  /// **'Nutrient Name'**
  String get cropNutrientName;

  /// No description provided for @cropEnterNutrientName.
  ///
  /// In en, this message translates to:
  /// **'Enter nutrient name'**
  String get cropEnterNutrientName;

  /// No description provided for @cropControlNutrient.
  ///
  /// In en, this message translates to:
  /// **'Method of Control (Nutrient)'**
  String get cropControlNutrient;

  /// No description provided for @cropSelectControlNutrient.
  ///
  /// In en, this message translates to:
  /// **'Select method of control (nutrient)'**
  String get cropSelectControlNutrient;

  /// No description provided for @cropAmendmentType.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer/Amendment Type'**
  String get cropAmendmentType;

  /// No description provided for @cropSelectAmendmentType.
  ///
  /// In en, this message translates to:
  /// **'Select fertilizer/amendment type'**
  String get cropSelectAmendmentType;

  /// No description provided for @cropAmendmentName.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer/Amendment Name'**
  String get cropAmendmentName;

  /// No description provided for @cropEnterAmendmentName.
  ///
  /// In en, this message translates to:
  /// **'Enter fertilizer/amendment name'**
  String get cropEnterAmendmentName;

  /// No description provided for @cropShockType.
  ///
  /// In en, this message translates to:
  /// **'Shock Type'**
  String get cropShockType;

  /// No description provided for @cropSelectShockType.
  ///
  /// In en, this message translates to:
  /// **'Select shock type'**
  String get cropSelectShockType;

  /// No description provided for @cropShockEvent.
  ///
  /// In en, this message translates to:
  /// **'Shock Event Name/Description'**
  String get cropShockEvent;

  /// No description provided for @cropEnterShockEvent.
  ///
  /// In en, this message translates to:
  /// **'Enter shock event name/description'**
  String get cropEnterShockEvent;

  /// No description provided for @cropControlClimate.
  ///
  /// In en, this message translates to:
  /// **'Method of Control (Climate)'**
  String get cropControlClimate;

  /// No description provided for @cropSelectControlClimate.
  ///
  /// In en, this message translates to:
  /// **'Select method of control (climate)'**
  String get cropSelectControlClimate;

  /// No description provided for @cropRecoveryType.
  ///
  /// In en, this message translates to:
  /// **'Recovery Input Type'**
  String get cropRecoveryType;

  /// No description provided for @cropSelectRecoveryType.
  ///
  /// In en, this message translates to:
  /// **'Select recovery input type'**
  String get cropSelectRecoveryType;

  /// No description provided for @cropRecoveryName.
  ///
  /// In en, this message translates to:
  /// **'Recovery Input Name'**
  String get cropRecoveryName;

  /// No description provided for @cropEnterRecoveryName.
  ///
  /// In en, this message translates to:
  /// **'Enter recovery input name'**
  String get cropEnterRecoveryName;

  /// No description provided for @cropGrowthStage.
  ///
  /// In en, this message translates to:
  /// **'Growth Stage'**
  String get cropGrowthStage;

  /// No description provided for @cropSelectGrowthStage.
  ///
  /// In en, this message translates to:
  /// **'Select growth stage'**
  String get cropSelectGrowthStage;

  /// No description provided for @cropObservationGc.
  ///
  /// In en, this message translates to:
  /// **'Date of Observation(GC)'**
  String get cropObservationGc;

  /// No description provided for @cropObservationEc.
  ///
  /// In en, this message translates to:
  /// **'Date of Observation(EC)'**
  String get cropObservationEc;

  /// No description provided for @cropSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity Level'**
  String get cropSeverity;

  /// No description provided for @cropSelectSeverity.
  ///
  /// In en, this message translates to:
  /// **'Select severity level'**
  String get cropSelectSeverity;

  /// No description provided for @cropEstimatedDamage.
  ///
  /// In en, this message translates to:
  /// **'Estimated Crop Damage (%) or (ha)'**
  String get cropEstimatedDamage;

  /// No description provided for @cropEnterEstimatedDamage.
  ///
  /// In en, this message translates to:
  /// **'Enter estimated crop damage (%) or (ha)'**
  String get cropEnterEstimatedDamage;

  /// No description provided for @cropHarvestDetails.
  ///
  /// In en, this message translates to:
  /// **'Harvest Details'**
  String get cropHarvestDetails;

  /// No description provided for @cropMaturity.
  ///
  /// In en, this message translates to:
  /// **'Crop Maturity Status'**
  String get cropMaturity;

  /// No description provided for @cropSelectMaturity.
  ///
  /// In en, this message translates to:
  /// **'Select crop maturity status'**
  String get cropSelectMaturity;

  /// No description provided for @cropHarvestDate.
  ///
  /// In en, this message translates to:
  /// **'Harvest Date'**
  String get cropHarvestDate;

  /// No description provided for @cropAreaHarvested.
  ///
  /// In en, this message translates to:
  /// **'Area Harvested (ha)'**
  String get cropAreaHarvested;

  /// No description provided for @cropQuantityHarvested.
  ///
  /// In en, this message translates to:
  /// **'Quantity Harvested (quintal)'**
  String get cropQuantityHarvested;

  /// No description provided for @cropPostHarvestLoss.
  ///
  /// In en, this message translates to:
  /// **'Post-harvest Loss (%)'**
  String get cropPostHarvestLoss;

  /// No description provided for @cropQuantityStored.
  ///
  /// In en, this message translates to:
  /// **'Quantity Stored (quintal)'**
  String get cropQuantityStored;

  /// No description provided for @cropQuantitySold.
  ///
  /// In en, this message translates to:
  /// **'Quantity Sold (quintal)'**
  String get cropQuantitySold;

  /// No description provided for @cropYieldKg.
  ///
  /// In en, this message translates to:
  /// **'Yield (kg/ha)'**
  String get cropYieldKg;

  /// No description provided for @cropYieldPerformance.
  ///
  /// In en, this message translates to:
  /// **'Yield Performance (%)'**
  String get cropYieldPerformance;

  /// No description provided for @cropFertilizerEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Efficiency'**
  String get cropFertilizerEfficiency;

  /// No description provided for @cropLandUtilization.
  ///
  /// In en, this message translates to:
  /// **'Land Utilization Rate'**
  String get cropLandUtilization;

  /// No description provided for @cropSeedProductivity.
  ///
  /// In en, this message translates to:
  /// **'Seed Productivity'**
  String get cropSeedProductivity;

  /// No description provided for @cropSubmitStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get cropSubmitStart;

  /// No description provided for @cropSubmitIntro.
  ///
  /// In en, this message translates to:
  /// **'Review the summary below. Auto-filled registry data and your entries will be recorded together.'**
  String get cropSubmitIntro;

  /// No description provided for @cropRequestSummary.
  ///
  /// In en, this message translates to:
  /// **'REQUEST SUMMARY'**
  String get cropRequestSummary;

  /// No description provided for @cropSubmitFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get cropSubmitFarmer;

  /// No description provided for @cropSubmitCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropSubmitCrop;

  /// No description provided for @cropSubmitYearSeason.
  ///
  /// In en, this message translates to:
  /// **'Crop year / season'**
  String get cropSubmitYearSeason;

  /// No description provided for @cropSubmitRegistry.
  ///
  /// In en, this message translates to:
  /// **'Registry data'**
  String get cropSubmitRegistry;

  /// No description provided for @cropSubmitRegistryValue.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled (read-only) from Farmer, Land and Cluster records'**
  String get cropSubmitRegistryValue;

  /// No description provided for @cropSubmitEntered.
  ///
  /// In en, this message translates to:
  /// **'Fields you entered'**
  String get cropSubmitEntered;

  /// No description provided for @cropSubmitEnteredValue.
  ///
  /// In en, this message translates to:
  /// **'Planning, Cultivation, Sowing and Harvesting details for this crop cycle'**
  String get cropSubmitEnteredValue;

  /// No description provided for @cropSubmitDate.
  ///
  /// In en, this message translates to:
  /// **'Submission date'**
  String get cropSubmitDate;

  /// No description provided for @cropSubmitNotice.
  ///
  /// In en, this message translates to:
  /// **'The Woreda office is notified once submitted.'**
  String get cropSubmitNotice;

  /// No description provided for @cropSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get cropSubmitAction;

  /// No description provided for @cropSubmitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Crop report submitted!'**
  String get cropSubmitSuccess;

  /// No description provided for @cropSubmitSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'The Crop Sown report for {name} ({id}) — {crop}, {year} {season} season — has been submitted and sent to the Woreda office for review.'**
  String cropSubmitSuccessBody(
    String name,
    String id,
    String crop,
    String year,
    String season,
  );

  /// No description provided for @cropSubmitPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Woreda review'**
  String get cropSubmitPending;

  /// No description provided for @cropSubmitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cropSubmitDone;

  /// No description provided for @cropClusterDetails.
  ///
  /// In en, this message translates to:
  /// **'Cluster Information Details'**
  String get cropClusterDetails;

  /// No description provided for @cropEnterClusterId.
  ///
  /// In en, this message translates to:
  /// **'Enter cluster id'**
  String get cropEnterClusterId;

  /// No description provided for @cropVarietyLabel.
  ///
  /// In en, this message translates to:
  /// **'Variety'**
  String get cropVarietyLabel;

  /// No description provided for @cropDateSlash.
  ///
  /// In en, this message translates to:
  /// **'dd/mm/yyyy'**
  String get cropDateSlash;

  /// No description provided for @cropLandId.
  ///
  /// In en, this message translates to:
  /// **'Land ID'**
  String get cropLandId;

  /// No description provided for @cropPlotCategory.
  ///
  /// In en, this message translates to:
  /// **'Plot Category'**
  String get cropPlotCategory;

  /// No description provided for @cropOwnershipType.
  ///
  /// In en, this message translates to:
  /// **'Ownership Type'**
  String get cropOwnershipType;

  /// No description provided for @cropTotalLandArea.
  ///
  /// In en, this message translates to:
  /// **'Total Land Area (ha)'**
  String get cropTotalLandArea;

  /// No description provided for @cropSoilFertility.
  ///
  /// In en, this message translates to:
  /// **'Soil Fertility'**
  String get cropSoilFertility;

  /// No description provided for @cropRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get cropRegion;

  /// No description provided for @cropWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get cropWoreda;

  /// No description provided for @cropGps.
  ///
  /// In en, this message translates to:
  /// **'GPS Coordinate'**
  String get cropGps;

  /// No description provided for @cropSeason.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get cropSeason;

  /// No description provided for @cropStartGc.
  ///
  /// In en, this message translates to:
  /// **'Start GC'**
  String get cropStartGc;

  /// No description provided for @cropEndGc.
  ///
  /// In en, this message translates to:
  /// **'End GC'**
  String get cropEndGc;

  /// No description provided for @cropStartMonth.
  ///
  /// In en, this message translates to:
  /// **'Start Month'**
  String get cropStartMonth;

  /// No description provided for @cropStartDay.
  ///
  /// In en, this message translates to:
  /// **'Start Day'**
  String get cropStartDay;

  /// No description provided for @cropEndMonth.
  ///
  /// In en, this message translates to:
  /// **'End Month'**
  String get cropEndMonth;

  /// No description provided for @cropEndDay.
  ///
  /// In en, this message translates to:
  /// **'End Day'**
  String get cropEndDay;

  /// No description provided for @cropDateHint.
  ///
  /// In en, this message translates to:
  /// **'dd-mm-yyyy'**
  String get cropDateHint;

  /// No description provided for @cropCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropCrop;

  /// No description provided for @cropVariety.
  ///
  /// In en, this message translates to:
  /// **'Crop Variety'**
  String get cropVariety;

  /// No description provided for @cropCategory.
  ///
  /// In en, this message translates to:
  /// **'Crop Category'**
  String get cropCategory;

  /// No description provided for @cropLocalName.
  ///
  /// In en, this message translates to:
  /// **'Local Name'**
  String get cropLocalName;

  /// No description provided for @cropScientificName.
  ///
  /// In en, this message translates to:
  /// **'Scientific Name'**
  String get cropScientificName;

  /// No description provided for @cropCroppingSystem.
  ///
  /// In en, this message translates to:
  /// **'Cropping System'**
  String get cropCroppingSystem;

  /// No description provided for @cropSelectCroppingSystem.
  ///
  /// In en, this message translates to:
  /// **'Select cropping system'**
  String get cropSelectCroppingSystem;

  /// No description provided for @cropPlannedDateGc.
  ///
  /// In en, this message translates to:
  /// **'Planned Date (GC)'**
  String get cropPlannedDateGc;

  /// No description provided for @cropPlannedDateEc.
  ///
  /// In en, this message translates to:
  /// **'Planned Date (EC)'**
  String get cropPlannedDateEc;

  /// No description provided for @cropGrowthDuration.
  ///
  /// In en, this message translates to:
  /// **'Average Growth Duration (days)'**
  String get cropGrowthDuration;

  /// No description provided for @cropPlannedArea.
  ///
  /// In en, this message translates to:
  /// **'Planned Crop Area (ha)'**
  String get cropPlannedArea;

  /// No description provided for @cropExpectedYield.
  ///
  /// In en, this message translates to:
  /// **'Expected Yield (quintals)'**
  String get cropExpectedYield;

  /// No description provided for @cropSeedType.
  ///
  /// In en, this message translates to:
  /// **'Seed Type'**
  String get cropSeedType;

  /// No description provided for @cropSelectSeedType.
  ///
  /// In en, this message translates to:
  /// **'Select seed type'**
  String get cropSelectSeedType;

  /// No description provided for @cropSeedSource.
  ///
  /// In en, this message translates to:
  /// **'Seed Source'**
  String get cropSeedSource;

  /// No description provided for @cropSelectSeedSource.
  ///
  /// In en, this message translates to:
  /// **'Select seed source'**
  String get cropSelectSeedSource;

  /// No description provided for @cropSeedVariety.
  ///
  /// In en, this message translates to:
  /// **'Seed Variety'**
  String get cropSeedVariety;

  /// No description provided for @cropSelectSeedVariety.
  ///
  /// In en, this message translates to:
  /// **'Select seed variety'**
  String get cropSelectSeedVariety;

  /// No description provided for @cropSeedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Planned Seed Quantity (kg)'**
  String get cropSeedQuantity;

  /// No description provided for @cropFertilizerType.
  ///
  /// In en, this message translates to:
  /// **'Planned Fertilizer Type'**
  String get cropFertilizerType;

  /// No description provided for @cropSelectFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Select planned fertilizer type'**
  String get cropSelectFertilizer;

  /// No description provided for @cropFertilizerQuantity.
  ///
  /// In en, this message translates to:
  /// **'Planned Fertilizer Quantity (kg)'**
  String get cropFertilizerQuantity;

  /// No description provided for @cropPlannedLabour.
  ///
  /// In en, this message translates to:
  /// **'Planned Labour'**
  String get cropPlannedLabour;

  /// No description provided for @cropWaterSource.
  ///
  /// In en, this message translates to:
  /// **'Water Source'**
  String get cropWaterSource;

  /// No description provided for @cropSelectWater.
  ///
  /// In en, this message translates to:
  /// **'Select water source'**
  String get cropSelectWater;

  /// No description provided for @cropMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get cropMethod;

  /// No description provided for @cropSelectMethod.
  ///
  /// In en, this message translates to:
  /// **'Select method'**
  String get cropSelectMethod;

  /// No description provided for @cropFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get cropFrequency;

  /// No description provided for @cropSelectFrequency.
  ///
  /// In en, this message translates to:
  /// **'Select frequency'**
  String get cropSelectFrequency;

  /// No description provided for @cropDaName.
  ///
  /// In en, this message translates to:
  /// **'DA Name'**
  String get cropDaName;

  /// No description provided for @cropDaMobile.
  ///
  /// In en, this message translates to:
  /// **'DA Mobile Number'**
  String get cropDaMobile;

  /// No description provided for @cropSupervisorName.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Name'**
  String get cropSupervisorName;

  /// No description provided for @cropSupervisorMobile.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Mobile Number'**
  String get cropSupervisorMobile;

  /// No description provided for @cropClusterId.
  ///
  /// In en, this message translates to:
  /// **'Cluster ID'**
  String get cropClusterId;

  /// No description provided for @cropFpcName.
  ///
  /// In en, this message translates to:
  /// **'FPC Name'**
  String get cropFpcName;

  /// No description provided for @cropEstablishingGc.
  ///
  /// In en, this message translates to:
  /// **'Establishing Date (GC)'**
  String get cropEstablishingGc;

  /// No description provided for @cropEstablishingEc.
  ///
  /// In en, this message translates to:
  /// **'Establishing Date (EC)'**
  String get cropEstablishingEc;

  /// No description provided for @cropSubKebele.
  ///
  /// In en, this message translates to:
  /// **'Sub Kebele'**
  String get cropSubKebele;

  /// No description provided for @cropAgroZone.
  ///
  /// In en, this message translates to:
  /// **'Agro-ecological Zone'**
  String get cropAgroZone;

  /// No description provided for @cropPlotLatitude.
  ///
  /// In en, this message translates to:
  /// **'Plot Latitude'**
  String get cropPlotLatitude;

  /// No description provided for @cropPlotLongitude.
  ///
  /// In en, this message translates to:
  /// **'Plot Longitude'**
  String get cropPlotLongitude;

  /// No description provided for @cropReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get cropReference;

  /// No description provided for @cropReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'Enter reference'**
  String get cropReferenceHint;

  /// No description provided for @cropPrimaryCommodity.
  ///
  /// In en, this message translates to:
  /// **'Primary Commodity'**
  String get cropPrimaryCommodity;

  /// No description provided for @cropSecondaryCommodity.
  ///
  /// In en, this message translates to:
  /// **'Secondary Commodity'**
  String get cropSecondaryCommodity;

  /// No description provided for @cropFpcType.
  ///
  /// In en, this message translates to:
  /// **'FPC Type'**
  String get cropFpcType;

  /// No description provided for @cropLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get cropLeader;

  /// No description provided for @cropCoLeader.
  ///
  /// In en, this message translates to:
  /// **'Co-Leader'**
  String get cropCoLeader;

  /// No description provided for @cropCoordinator.
  ///
  /// In en, this message translates to:
  /// **'Coordinator'**
  String get cropCoordinator;

  /// No description provided for @cropSecretary.
  ///
  /// In en, this message translates to:
  /// **'Secretary'**
  String get cropSecretary;

  /// No description provided for @cropAreaTimad.
  ///
  /// In en, this message translates to:
  /// **'Total Cultivated Area (Timad)'**
  String get cropAreaTimad;

  /// No description provided for @cropAreaHa.
  ///
  /// In en, this message translates to:
  /// **'Total Cultivated Area (ha)'**
  String get cropAreaHa;

  /// No description provided for @cropPlanHa.
  ///
  /// In en, this message translates to:
  /// **'Plan (ha)'**
  String get cropPlanHa;

  /// No description provided for @cropCollectedLand.
  ///
  /// In en, this message translates to:
  /// **'Collected Land (Quintial)'**
  String get cropCollectedLand;

  /// No description provided for @cropCollectedQuintal.
  ///
  /// In en, this message translates to:
  /// **'Collected Quintal'**
  String get cropCollectedQuintal;

  /// No description provided for @cropCollectedCombiner.
  ///
  /// In en, this message translates to:
  /// **'Collected by Combiner (ha)'**
  String get cropCollectedCombiner;

  /// No description provided for @cropSmallholders.
  ///
  /// In en, this message translates to:
  /// **'Number of Smallholders'**
  String get cropSmallholders;

  /// No description provided for @cropSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save Draft'**
  String get cropSaveDraft;

  /// No description provided for @cropAutoSaved.
  ///
  /// In en, this message translates to:
  /// **'Auto-saved'**
  String get cropAutoSaved;

  /// No description provided for @cropPreviousStep.
  ///
  /// In en, this message translates to:
  /// **'Previous Step'**
  String get cropPreviousStep;

  /// No description provided for @cropNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get cropNextStep;

  /// No description provided for @cropSaveNext.
  ///
  /// In en, this message translates to:
  /// **'Save & Next'**
  String get cropSaveNext;

  /// No description provided for @stageLivestockHolding.
  ///
  /// In en, this message translates to:
  /// **'Livestock Holding'**
  String get stageLivestockHolding;

  /// No description provided for @stageHerdComposition.
  ///
  /// In en, this message translates to:
  /// **'Herd Composition'**
  String get stageHerdComposition;

  /// No description provided for @stageHealthVaccination.
  ///
  /// In en, this message translates to:
  /// **'Health & Vaccination'**
  String get stageHealthVaccination;

  /// No description provided for @stageFeedingWater.
  ///
  /// In en, this message translates to:
  /// **'Feeding & Water'**
  String get stageFeedingWater;

  /// No description provided for @stageProductionSales.
  ///
  /// In en, this message translates to:
  /// **'Production and Sales'**
  String get stageProductionSales;

  /// No description provided for @reportFieldZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get reportFieldZone;

  /// No description provided for @reportFieldKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get reportFieldKebele;

  /// No description provided for @reportFieldProvider.
  ///
  /// In en, this message translates to:
  /// **'Service provider'**
  String get reportFieldProvider;

  /// No description provided for @reportProviderHint.
  ///
  /// In en, this message translates to:
  /// **'Enter store, bank, market ...'**
  String get reportProviderHint;

  /// No description provided for @visitPlanner.
  ///
  /// In en, this message translates to:
  /// **'Visit Planner'**
  String get visitPlanner;

  /// No description provided for @logVisitOutcome.
  ///
  /// In en, this message translates to:
  /// **'Log visit outcome'**
  String get logVisitOutcome;

  /// No description provided for @planVisit.
  ///
  /// In en, this message translates to:
  /// **'Plan visit'**
  String get planVisit;

  /// No description provided for @visitsUploadEvidence.
  ///
  /// In en, this message translates to:
  /// **'Upload Evidence'**
  String get visitsUploadEvidence;

  /// No description provided for @visitEvidenceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Select a grievance, then upload your documents.'**
  String get visitEvidenceSearchHint;

  /// No description provided for @visitEvidenceId.
  ///
  /// In en, this message translates to:
  /// **'Grievance ID'**
  String get visitEvidenceId;

  /// No description provided for @visitEvidenceIdHint.
  ///
  /// In en, this message translates to:
  /// **'Select a grievance'**
  String get visitEvidenceIdHint;

  /// No description provided for @visitEvidencePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select grievance'**
  String get visitEvidencePickerTitle;

  /// No description provided for @visitEvidenceSearchId.
  ///
  /// In en, this message translates to:
  /// **'Search grievance ID'**
  String get visitEvidenceSearchId;

  /// No description provided for @visitEvidenceNoGrievances.
  ///
  /// In en, this message translates to:
  /// **'No grievances found'**
  String get visitEvidenceNoGrievances;

  /// No description provided for @visitEvidenceVerified.
  ///
  /// In en, this message translates to:
  /// **'Grievance verified. You can now upload documents.'**
  String get visitEvidenceVerified;

  /// No description provided for @visitEvidenceFound.
  ///
  /// In en, this message translates to:
  /// **'Grievance found · {id}'**
  String visitEvidenceFound(String id);

  /// No description provided for @visitEvidenceSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted on'**
  String get visitEvidenceSubmittedOn;

  /// No description provided for @visitEvidenceBrowse.
  ///
  /// In en, this message translates to:
  /// **'Click to browse or drag and drop documents'**
  String get visitEvidenceBrowse;

  /// No description provided for @visitEvidenceResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Evidence submission result'**
  String get visitEvidenceResultTitle;

  /// No description provided for @visitEvidenceResultReview.
  ///
  /// In en, this message translates to:
  /// **'Review the submission status of your {count, plural, =1{1 document} other{{count} documents}} for grievance {ticketId}.'**
  String visitEvidenceResultReview(int count, String ticketId);

  /// No description provided for @visitEvidenceUploadedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document uploaded} other{{count} documents uploaded}}'**
  String visitEvidenceUploadedCount(int count);

  /// No description provided for @visitEvidenceAllAttached.
  ///
  /// In en, this message translates to:
  /// **'All documents are attached to the grievance. Each is scanned for viruses and can be opened from the grievance once the scan is complete.'**
  String get visitEvidenceAllAttached;

  /// No description provided for @visitEvidenceSubmissionResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Submission results (1 document)} other{Submission results ({count} documents)}}'**
  String visitEvidenceSubmissionResults(int count);

  /// No description provided for @visitEvidenceScanning.
  ///
  /// In en, this message translates to:
  /// **'Uploaded, scanning for viruses'**
  String get visitEvidenceScanning;

  /// No description provided for @visitEvidenceUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get visitEvidenceUploaded;

  /// No description provided for @visitTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get visitTime;

  /// No description provided for @visitVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visitVisits;

  /// No description provided for @visitScheduled.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULED'**
  String get visitScheduled;

  /// No description provided for @visitDueToday.
  ///
  /// In en, this message translates to:
  /// **'DUE TODAY'**
  String get visitDueToday;

  /// No description provided for @visitCompleted.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get visitCompleted;

  /// No description provided for @todaysVisits.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Visits'**
  String get todaysVisits;

  /// No description provided for @todaysVisitsHint.
  ///
  /// In en, this message translates to:
  /// **'Planning ↔ actual harvest data'**
  String get todaysVisitsHint;

  /// No description provided for @priorityList.
  ///
  /// In en, this message translates to:
  /// **'Priority List'**
  String get priorityList;

  /// No description provided for @priorityListHint.
  ///
  /// In en, this message translates to:
  /// **'Credit · Market-linked transactions'**
  String get priorityListHint;

  /// No description provided for @visitNone.
  ///
  /// In en, this message translates to:
  /// **'No visits on this day.'**
  String get visitNone;

  /// No description provided for @visitOutcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visit · Lelise Gudeta · Bako Tibe kebele · 24 Jun 08:30'**
  String get visitOutcomeSubtitle;

  /// No description provided for @visitType.
  ///
  /// In en, this message translates to:
  /// **'Visit type'**
  String get visitType;

  /// No description provided for @visitPurpose.
  ///
  /// In en, this message translates to:
  /// **'Visit purpose'**
  String get visitPurpose;

  /// No description provided for @visitPurposeValue.
  ///
  /// In en, this message translates to:
  /// **'Advisory — teff rust management'**
  String get visitPurposeValue;

  /// No description provided for @farmerResponse.
  ///
  /// In en, this message translates to:
  /// **'Farmer response'**
  String get farmerResponse;

  /// No description provided for @farmerResponseValue.
  ///
  /// In en, this message translates to:
  /// **'Understood — will apply'**
  String get farmerResponseValue;

  /// No description provided for @visitObserved.
  ///
  /// In en, this message translates to:
  /// **'What was observed'**
  String get visitObserved;

  /// No description provided for @visitObservedValue.
  ///
  /// In en, this message translates to:
  /// **'Rust pustules on ~15% of the teff plot; farmer had not yet sprayed. Soil moisture adequate.'**
  String get visitObservedValue;

  /// No description provided for @visitAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice given'**
  String get visitAdvice;

  /// No description provided for @visitAdviceValue.
  ///
  /// In en, this message translates to:
  /// **'Recommended propiconazole at label rate within 3 days; demonstrated mixing; advised resistant variety next season.'**
  String get visitAdviceValue;

  /// No description provided for @visitInputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs/actions logged'**
  String get visitInputs;

  /// No description provided for @visitInputsValue.
  ///
  /// In en, this message translates to:
  /// **'Fungicide advisory issued · demo done'**
  String get visitInputsValue;

  /// No description provided for @visitNextNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get visitNextNote;

  /// No description provided for @visitNextDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get visitNextDate;

  /// No description provided for @visitNextTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get visitNextTime;

  /// No description provided for @visitObservedRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe what was observed; it becomes the visit\'s outcome.'**
  String get visitObservedRequired;

  /// No description provided for @visitNextWhenRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the date and time of the next action.'**
  String get visitNextWhenRequired;

  /// No description provided for @visitAdvisoryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get visitAdvisoryQuestion;

  /// No description provided for @visitAdvisoryAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get visitAdvisoryAnswer;

  /// No description provided for @visitAdvisoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get visitAdvisoryAdd;

  /// No description provided for @visitAdvisoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one question the farmer asked on this Advisory visit.'**
  String get visitAdvisoryRequired;

  /// No description provided for @visitEvidenceCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get visitEvidenceCategory;

  /// No description provided for @visitCategoryCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get visitCategoryCrop;

  /// No description provided for @visitCategoryLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get visitCategoryLand;

  /// No description provided for @visitCategoryAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get visitCategoryAnimal;

  /// No description provided for @visitCategoryDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get visitCategoryDocument;

  /// No description provided for @visitNextAction.
  ///
  /// In en, this message translates to:
  /// **'Next action'**
  String get visitNextAction;

  /// No description provided for @visitNextNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get visitNextNone;

  /// No description provided for @visitNextFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up visit'**
  String get visitNextFollowUp;

  /// No description provided for @visitNextTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get visitNextTask;

  /// No description provided for @visitNext.
  ///
  /// In en, this message translates to:
  /// **'Next action & date'**
  String get visitNext;

  /// No description provided for @visitNextValue.
  ///
  /// In en, this message translates to:
  /// **'Follow-up visit · 12 Aug 2026'**
  String get visitNextValue;

  /// No description provided for @visitPhotos.
  ///
  /// In en, this message translates to:
  /// **'PHOTOS/EVIDENCE (geo-tagged)'**
  String get visitPhotos;

  /// No description provided for @visitUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a PDF, JPG, or PNG file'**
  String get visitUpload;

  /// No description provided for @visitSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get visitSaveDraft;

  /// No description provided for @visitSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit visit report'**
  String get visitSubmit;

  /// No description provided for @visitView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get visitView;

  /// No description provided for @visitReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get visitReplace;

  /// No description provided for @visitDiploma.
  ///
  /// In en, this message translates to:
  /// **'Diploma in Plant Science'**
  String get visitDiploma;

  /// No description provided for @visitDiplomaMeta.
  ///
  /// In en, this message translates to:
  /// **'Jimma University · issued 12 Jul 2018'**
  String get visitDiplomaMeta;

  /// No description provided for @visitClimate.
  ///
  /// In en, this message translates to:
  /// **'Climate-Smart Agriculture'**
  String get visitClimate;

  /// No description provided for @visitClimateMeta.
  ///
  /// In en, this message translates to:
  /// **'Agrilearn · completed 03 Jun 2026'**
  String get visitClimateMeta;

  /// No description provided for @visitIpm.
  ///
  /// In en, this message translates to:
  /// **'Integrated Pest Management'**
  String get visitIpm;

  /// No description provided for @visitIpmMeta.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian Agricultural Transformation Institute'**
  String get visitIpmMeta;

  /// No description provided for @visitsCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get visitsCompletedCount;

  /// No description provided for @visitsPlannedWeek.
  ///
  /// In en, this message translates to:
  /// **'Planned this week'**
  String get visitsPlannedWeek;

  /// No description provided for @visitsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get visitsPlanned;

  /// No description provided for @visitsMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed / rescheduled'**
  String get visitsMissed;

  /// No description provided for @visitsOnTime.
  ///
  /// In en, this message translates to:
  /// **'On-time rate'**
  String get visitsOnTime;

  /// No description provided for @visitsAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get visitsAllDates;

  /// No description provided for @visitsForToday.
  ///
  /// In en, this message translates to:
  /// **'For today'**
  String get visitsForToday;

  /// No description provided for @visitsForAllDates.
  ///
  /// In en, this message translates to:
  /// **'For all dates'**
  String get visitsForAllDates;

  /// No description provided for @visitsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, farmer ID, phone ...'**
  String get visitsSearchHint;

  /// No description provided for @visitsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get visitsDownload;

  /// No description provided for @visitsListTotal.
  ///
  /// In en, this message translates to:
  /// **'Visits {count} total'**
  String visitsListTotal(int count);

  /// No description provided for @visitsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get visitsAdvanced;

  /// No description provided for @visitsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get visitsStart;

  /// No description provided for @visitsReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get visitsReschedule;

  /// No description provided for @visitsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get visitsCancel;

  /// No description provided for @visitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visits for this date'**
  String get visitsEmpty;

  /// No description provided for @visitsFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get visitsFarmer;

  /// No description provided for @visitsKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get visitsKebele;

  /// No description provided for @visitsPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get visitsPurpose;

  /// No description provided for @visitsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get visitsStatus;

  /// No description provided for @visitsDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get visitsDash;

  /// No description provided for @planFieldVisit.
  ///
  /// In en, this message translates to:
  /// **'Plan a field visit'**
  String get planFieldVisit;

  /// No description provided for @planFieldVisitHint.
  ///
  /// In en, this message translates to:
  /// **'Plan a field visit and notify the farmer'**
  String get planFieldVisitHint;

  /// No description provided for @planFarmerName.
  ///
  /// In en, this message translates to:
  /// **'Lelise Gudeta'**
  String get planFarmerName;

  /// No description provided for @planFarmerMeta.
  ///
  /// In en, this message translates to:
  /// **'FR-88466 · Bako Tibe, Bako'**
  String get planFarmerMeta;

  /// No description provided for @planChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get planChange;

  /// No description provided for @planVisitType.
  ///
  /// In en, this message translates to:
  /// **'Visit type*'**
  String get planVisitType;

  /// No description provided for @planTypeAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Advisory'**
  String get planTypeAdvisory;

  /// No description provided for @planTypeCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop survey'**
  String get planTypeCrop;

  /// No description provided for @planTypeServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get planTypeServices;

  /// No description provided for @planTypeFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get planTypeFollow;

  /// No description provided for @planPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose/objective*'**
  String get planPurpose;

  /// No description provided for @planPurposeValue.
  ///
  /// In en, this message translates to:
  /// **'Planning-round crop survey — record plot boundary and crop split'**
  String get planPurposeValue;

  /// No description provided for @planDate.
  ///
  /// In en, this message translates to:
  /// **'Date*'**
  String get planDate;

  /// No description provided for @planTime.
  ///
  /// In en, this message translates to:
  /// **'Time*'**
  String get planTime;

  /// No description provided for @planTimePast.
  ///
  /// In en, this message translates to:
  /// **'For today, pick the current time or later.'**
  String get planTimePast;

  /// No description provided for @planDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get planDuration;

  /// No description provided for @planLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get planLocation;

  /// No description provided for @planLocationValue.
  ///
  /// In en, this message translates to:
  /// **'Addis Ababa'**
  String get planLocationValue;

  /// No description provided for @planPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get planPriority;

  /// No description provided for @planPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get planPriorityHigh;

  /// No description provided for @planPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get planPriorityMedium;

  /// No description provided for @planPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get planPriorityLow;

  /// No description provided for @planAutoCompiled.
  ///
  /// In en, this message translates to:
  /// **'Auto-compiled from submitted visit outcomes'**
  String get planAutoCompiled;

  /// No description provided for @planCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get planCancel;

  /// No description provided for @planVisitGathering.
  ///
  /// In en, this message translates to:
  /// **'Plan visit / gathering'**
  String get planVisitGathering;

  /// No description provided for @planModeVisit.
  ///
  /// In en, this message translates to:
  /// **'Plan a visit (upto 5)'**
  String get planModeVisit;

  /// No description provided for @planModeGathering.
  ///
  /// In en, this message translates to:
  /// **'Gathering (upto 20)'**
  String get planModeGathering;

  /// No description provided for @planGatheringTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan a gathering'**
  String get planGatheringTitle;

  /// No description provided for @visitsLog.
  ///
  /// In en, this message translates to:
  /// **'Visits log'**
  String get visitsLog;

  /// No description provided for @dayVisitCount.
  ///
  /// In en, this message translates to:
  /// **'{count} visits'**
  String dayVisitCount(int count);

  /// No description provided for @gatheringBadge.
  ///
  /// In en, this message translates to:
  /// **'GATHERING'**
  String get gatheringBadge;

  /// No description provided for @visitOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get visitOverdue;

  /// No description provided for @visitScheduledLabel.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get visitScheduledLabel;

  /// No description provided for @visitDetailFailed.
  ///
  /// In en, this message translates to:
  /// **'This visit could not be loaded.'**
  String get visitDetailFailed;

  /// No description provided for @planInvitedFarmers.
  ///
  /// In en, this message translates to:
  /// **'Invited farmers*'**
  String get planInvitedFarmers;

  /// No description provided for @planFarmers.
  ///
  /// In en, this message translates to:
  /// **'Farmers*'**
  String get planFarmers;

  /// No description provided for @planGatheringName.
  ///
  /// In en, this message translates to:
  /// **'Title*'**
  String get planGatheringName;

  /// No description provided for @planGatheringTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a gathering title'**
  String get planGatheringTitleHint;

  /// No description provided for @planGatheringPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose/objective'**
  String get planGatheringPurpose;

  /// No description provided for @planGatheringPurposeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the purpose of the gathering'**
  String get planGatheringPurposeHint;

  /// No description provided for @planVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue*'**
  String get planVenue;

  /// No description provided for @planVenueHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the venue'**
  String get planVenueHint;

  /// No description provided for @planLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get planLandmark;

  /// No description provided for @planLandmarkHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a landmark'**
  String get planLandmarkHint;

  /// No description provided for @planLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get planLatitude;

  /// No description provided for @planLatitudeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter latitude'**
  String get planLatitudeHint;

  /// No description provided for @planLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get planLongitude;

  /// No description provided for @planLongitudeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter longitude'**
  String get planLongitudeHint;

  /// No description provided for @planLatLngBoth.
  ///
  /// In en, this message translates to:
  /// **'Enter both latitude and longitude, or leave both empty.'**
  String get planLatLngBoth;

  /// No description provided for @planEmptyNa.
  ///
  /// In en, this message translates to:
  /// **'NA'**
  String get planEmptyNa;

  /// No description provided for @planRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planRemove;

  /// No description provided for @planGatheringAction.
  ///
  /// In en, this message translates to:
  /// **'Plan gathering'**
  String get planGatheringAction;

  /// No description provided for @gatheringPlannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Gathering planned'**
  String get gatheringPlannedTitle;

  /// No description provided for @gatheringTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get gatheringTime;

  /// No description provided for @gatheringVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get gatheringVenue;

  /// No description provided for @gatheringStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get gatheringStatus;

  /// No description provided for @gatheringAttendees.
  ///
  /// In en, this message translates to:
  /// **'Attendees ({count})'**
  String gatheringAttendees(int count);

  /// No description provided for @gatheringSmsStatus.
  ///
  /// In en, this message translates to:
  /// **'SMS {status}'**
  String gatheringSmsStatus(String status);

  /// No description provided for @gatheringMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark completed'**
  String get gatheringMarkCompleted;

  /// No description provided for @gatheringDetailFailed.
  ///
  /// In en, this message translates to:
  /// **'This gathering could not be loaded.'**
  String get gatheringDetailFailed;

  /// No description provided for @planSearchFarmers.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, kebele...'**
  String get planSearchFarmers;

  /// No description provided for @planSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get planSearchAction;

  /// No description provided for @planTickFarmers.
  ///
  /// In en, this message translates to:
  /// **'Tick the farmers to visit. Select more than one to plan a batch visit.'**
  String get planTickFarmers;

  /// No description provided for @planBatchTypeHint.
  ///
  /// In en, this message translates to:
  /// **'The visit type below is the same for every farmer. Date, time, duration, purpose and location are set on each farmer above.'**
  String get planBatchTypeHint;

  /// No description provided for @planTypeCropSurvey.
  ///
  /// In en, this message translates to:
  /// **'Crop Survey'**
  String get planTypeCropSurvey;

  /// No description provided for @planTypeLivestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock Survey'**
  String get planTypeLivestock;

  /// No description provided for @planPurposeObjective.
  ///
  /// In en, this message translates to:
  /// **'Purpose / objective *'**
  String get planPurposeObjective;

  /// No description provided for @planPurposeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the purpose of the visit'**
  String get planPurposeHint;

  /// No description provided for @planTodayOrLater.
  ///
  /// In en, this message translates to:
  /// **'Today or later.'**
  String get planTodayOrLater;

  /// No description provided for @planPriorityReason.
  ///
  /// In en, this message translates to:
  /// **'Priority reason'**
  String get planPriorityReason;

  /// No description provided for @planPriorityReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Overdue by 4 days'**
  String get planPriorityReasonHint;

  /// No description provided for @planPlotReference.
  ///
  /// In en, this message translates to:
  /// **'Plot reference'**
  String get planPlotReference;

  /// No description provided for @planFromPlots.
  ///
  /// In en, this message translates to:
  /// **'From the farmer\'s registered plots'**
  String get planFromPlots;

  /// No description provided for @planNoGps.
  ///
  /// In en, this message translates to:
  /// **'This plot has no GPS in its land record'**
  String get planNoGps;

  /// No description provided for @planFromPickedPlot.
  ///
  /// In en, this message translates to:
  /// **'From the picked plot'**
  String get planFromPickedPlot;

  /// No description provided for @planNoPlots.
  ///
  /// In en, this message translates to:
  /// **'No plots registered'**
  String get planNoPlots;

  /// No description provided for @planNoPlotBlocked.
  ///
  /// In en, this message translates to:
  /// **'This farmer has no registered plot, so a visit cannot be planned.'**
  String get planNoPlotBlocked;

  /// No description provided for @planNotifySms.
  ///
  /// In en, this message translates to:
  /// **'Notify the farmer by SMS'**
  String get planNotifySms;

  /// No description provided for @planSelectPlot.
  ///
  /// In en, this message translates to:
  /// **'Select a plot'**
  String get planSelectPlot;

  /// No description provided for @planSelectedMark.
  ///
  /// In en, this message translates to:
  /// **'Selected ✓'**
  String get planSelectedMark;

  /// No description provided for @planHaHeads.
  ///
  /// In en, this message translates to:
  /// **'{hectares} ha · — {heads} heads'**
  String planHaHeads(String hectares, int heads);

  /// No description provided for @planSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {limit} selected · You can select up to {limit} farmers'**
  String planSelectedCount(int count, int limit);

  /// No description provided for @activityReport.
  ///
  /// In en, this message translates to:
  /// **'Activity report — 2026-W45'**
  String get activityReport;

  /// No description provided for @activityLog.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityLog;

  /// No description provided for @exportReport.
  ///
  /// In en, this message translates to:
  /// **'Export report'**
  String get exportReport;

  /// No description provided for @visitsCompletedStat.
  ///
  /// In en, this message translates to:
  /// **'Visits completed'**
  String get visitsCompletedStat;

  /// No description provided for @farmersReached.
  ///
  /// In en, this message translates to:
  /// **'Farmers reached'**
  String get farmersReached;

  /// No description provided for @advisoriesIssued.
  ///
  /// In en, this message translates to:
  /// **'Advisories issued'**
  String get advisoriesIssued;

  /// No description provided for @issuesRaised.
  ///
  /// In en, this message translates to:
  /// **'Issues raised'**
  String get issuesRaised;

  /// No description provided for @followUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get followUps;

  /// No description provided for @visitPlannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit Planned'**
  String get visitPlannedTitle;

  /// No description provided for @draftSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Draft Saved'**
  String get draftSavedTitle;

  /// No description provided for @visitSavedBody.
  ///
  /// In en, this message translates to:
  /// **'The visit is saved. The farmer is notified by SMS.'**
  String get visitSavedBody;

  /// No description provided for @visitPlannedBody.
  ///
  /// In en, this message translates to:
  /// **'{type} visit with {farmer} on {date} at {time} is saved as {id}. The farmer is notified by SMS.'**
  String visitPlannedBody(
    String type,
    String farmer,
    String date,
    String time,
    String id,
  );

  /// No description provided for @visitPlannedBodyNoId.
  ///
  /// In en, this message translates to:
  /// **'{type} visit with {farmer} on {date} at {time} is saved. The farmer is notified by SMS.'**
  String visitPlannedBodyNoId(
    String type,
    String farmer,
    String date,
    String time,
  );

  /// No description provided for @planLocationCodesMissing.
  ///
  /// In en, this message translates to:
  /// **'Location codes are missing for this farmer, so the visit cannot be planned.'**
  String get planLocationCodesMissing;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV file (.csv)'**
  String get exportCsv;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF document (.pdf)'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel spreadsheet (.xlsx)'**
  String get exportExcel;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @todaysVisitsScreen.
  ///
  /// In en, this message translates to:
  /// **'Today\'s visits'**
  String get todaysVisitsScreen;

  /// No description provided for @todaysVisitsArranged.
  ///
  /// In en, this message translates to:
  /// **'Visits you\'ve arranged with farmers for Mon 24 June'**
  String get todaysVisitsArranged;

  /// No description provided for @todaysVisitsFor.
  ///
  /// In en, this message translates to:
  /// **'Visits you\'ve arranged with farmers for {day}'**
  String todaysVisitsFor(String day);

  /// No description provided for @todaysVisitLocations.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Visit Locations'**
  String get todaysVisitLocations;

  /// No description provided for @todaysVisitOrder.
  ///
  /// In en, this message translates to:
  /// **'{count} visits · {day} · in the order you arranged them'**
  String todaysVisitOrder(int count, String day);

  /// No description provided for @visitsNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not yet confirmed'**
  String get visitsNotConfirmed;

  /// No description provided for @viewVisitLocations.
  ///
  /// In en, this message translates to:
  /// **'View visit locations'**
  String get viewVisitLocations;

  /// No description provided for @visitsArrangeNote.
  ///
  /// In en, this message translates to:
  /// **'You arrange and order visits directly with farmers based on their availability - the app does not assign or optimise routes.'**
  String get visitsArrangeNote;

  /// No description provided for @plannedArrival.
  ///
  /// In en, this message translates to:
  /// **'Planned arrival · {time}'**
  String plannedArrival(String time);

  /// No description provided for @confirmedMorning.
  ///
  /// In en, this message translates to:
  /// **'Confirmed · 8:00am'**
  String get confirmedMorning;

  /// No description provided for @confirmedAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Confirmed · after 2 pm'**
  String get confirmedAfternoon;

  /// No description provided for @tentativeSms.
  ///
  /// In en, this message translates to:
  /// **'Tentative · reconfirm by SMS'**
  String get tentativeSms;

  /// No description provided for @visitCompletedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get visitCompletedLabel;

  /// No description provided for @startVisitFarmer.
  ///
  /// In en, this message translates to:
  /// **'Start visit · Abebe Kebede'**
  String get startVisitFarmer;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get openInMaps;

  /// No description provided for @visitPlaceBako.
  ///
  /// In en, this message translates to:
  /// **'Bako Tibe, Bako Tibe'**
  String get visitPlaceBako;

  /// No description provided for @farmerBontu.
  ///
  /// In en, this message translates to:
  /// **'Bontu Roba'**
  String get farmerBontu;

  /// No description provided for @farmerChaltu.
  ///
  /// In en, this message translates to:
  /// **'Chaltu Dinkesa'**
  String get farmerChaltu;

  /// No description provided for @farmerAbebe.
  ///
  /// In en, this message translates to:
  /// **'Abebe Kebede'**
  String get farmerAbebe;

  /// No description provided for @farmerTadesse.
  ///
  /// In en, this message translates to:
  /// **'Tadesse Alemu'**
  String get farmerTadesse;

  /// No description provided for @priorityListScreen.
  ///
  /// In en, this message translates to:
  /// **'Priority list'**
  String get priorityListScreen;

  /// No description provided for @priorityListDetail.
  ///
  /// In en, this message translates to:
  /// **'Farmers with critical issues flagged for attention'**
  String get priorityListDetail;

  /// No description provided for @prioritySchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get prioritySchedule;

  /// No description provided for @issueArmyworm.
  ///
  /// In en, this message translates to:
  /// **'Armyworm infestation'**
  String get issueArmyworm;

  /// No description provided for @issueSalinity.
  ///
  /// In en, this message translates to:
  /// **'Soil salinity test'**
  String get issueSalinity;

  /// No description provided for @issueIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation audit'**
  String get issueIrrigation;

  /// No description provided for @issueFertilizer.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer delivery delay'**
  String get issueFertilizer;

  /// No description provided for @syncAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting sync'**
  String get syncAwaiting;

  /// No description provided for @syncConflictsLabel.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get syncConflictsLabel;

  /// No description provided for @syncConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get syncConflict;

  /// No description provided for @syncFailedLabel.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get syncFailedLabel;

  /// No description provided for @syncDeviceStorage.
  ///
  /// In en, this message translates to:
  /// **'Device storage'**
  String get syncDeviceStorage;

  /// No description provided for @syncStorageValue.
  ///
  /// In en, this message translates to:
  /// **'71%'**
  String get syncStorageValue;

  /// No description provided for @syncDeviceQueue.
  ///
  /// In en, this message translates to:
  /// **'Device sync queue'**
  String get syncDeviceQueue;

  /// No description provided for @syncDeviceQueueHint.
  ///
  /// In en, this message translates to:
  /// **'Everything captured on this device that hasn\'t reached the server'**
  String get syncDeviceQueueHint;

  /// No description provided for @syncSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search here'**
  String get syncSearchHint;

  /// No description provided for @syncAction.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncAction;

  /// No description provided for @syncFarmerUpdate.
  ///
  /// In en, this message translates to:
  /// **'Farmer update'**
  String get syncFarmerUpdate;

  /// No description provided for @syncFarmerDetail.
  ///
  /// In en, this message translates to:
  /// **'Abebe Kebede · abebe-kebede'**
  String get syncFarmerDetail;

  /// No description provided for @syncVisitOutcome.
  ///
  /// In en, this message translates to:
  /// **'Visit outcome'**
  String get syncVisitOutcome;

  /// No description provided for @syncVisitDetail.
  ///
  /// In en, this message translates to:
  /// **'Visit 16 Sep · Chaltu Dinkesa'**
  String get syncVisitDetail;

  /// No description provided for @syncSurveyResponse.
  ///
  /// In en, this message translates to:
  /// **'Survey response'**
  String get syncSurveyResponse;

  /// No description provided for @syncSurveyDetail.
  ///
  /// In en, this message translates to:
  /// **'Meher satisfaction · chaltu-dink'**
  String get syncSurveyDetail;

  /// No description provided for @syncGrievanceItem.
  ///
  /// In en, this message translates to:
  /// **'Grievance'**
  String get syncGrievanceItem;

  /// No description provided for @syncGrievanceDetail.
  ///
  /// In en, this message translates to:
  /// **'On behalf of Tigist Worku'**
  String get syncGrievanceDetail;

  /// No description provided for @syncAwaitingCount.
  ///
  /// In en, this message translates to:
  /// **'4'**
  String get syncAwaitingCount;

  /// No description provided for @syncConflictCountValue.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get syncConflictCountValue;

  /// No description provided for @syncFailedCountValue.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get syncFailedCountValue;

  /// No description provided for @farmersAssignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get farmersAssignments;

  /// No description provided for @farmersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add new farmer'**
  String get farmersAdd;

  /// No description provided for @farmersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, farmer ID, phone ...'**
  String get farmersSearchHint;

  /// No description provided for @farmersPlanGathering.
  ///
  /// In en, this message translates to:
  /// **'Plan a visit / gathering'**
  String get farmersPlanGathering;

  /// No description provided for @farmersPlanGatheringCount.
  ///
  /// In en, this message translates to:
  /// **'Plan a visit / gathering ({count})'**
  String farmersPlanGatheringCount(int count);

  /// No description provided for @farmersAddModel.
  ///
  /// In en, this message translates to:
  /// **'Add to Model Farmers ({count})'**
  String farmersAddModel(int count);

  /// No description provided for @farmersAddModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to Model Farmers'**
  String get farmersAddModelTitle;

  /// No description provided for @farmersSelectedOne.
  ///
  /// In en, this message translates to:
  /// **'1 farmer selected'**
  String get farmersSelectedOne;

  /// No description provided for @farmersSelectedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} farmers selected'**
  String farmersSelectedMany(int count);

  /// No description provided for @farmersPackageRecord.
  ///
  /// In en, this message translates to:
  /// **'The farmer\'s kebele, woreda, zone and region are taken from their Farmer Registry record.'**
  String get farmersPackageRecord;

  /// No description provided for @farmersLand.
  ///
  /// In en, this message translates to:
  /// **'Land'**
  String get farmersLand;

  /// No description provided for @farmersPlots.
  ///
  /// In en, this message translates to:
  /// **'Plots'**
  String get farmersPlots;

  /// No description provided for @farmersApprovedDate.
  ///
  /// In en, this message translates to:
  /// **'Approved date'**
  String get farmersApprovedDate;

  /// No description provided for @farmersAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get farmersAction;

  /// No description provided for @farmersView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get farmersView;

  /// No description provided for @farmersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No farmers in your area yet'**
  String get farmersEmptyTitle;

  /// No description provided for @farmersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Approved farmers in your scope appear here.'**
  String get farmersEmptyBody;

  /// No description provided for @farmersPlannedWeek.
  ///
  /// In en, this message translates to:
  /// **'Planned this week'**
  String get farmersPlannedWeek;

  /// No description provided for @farmersCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get farmersCompleted;

  /// No description provided for @farmersMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed /rescheduled'**
  String get farmersMissed;

  /// No description provided for @farmersOnTime.
  ///
  /// In en, this message translates to:
  /// **'On-time rate'**
  String get farmersOnTime;

  /// No description provided for @farmersPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get farmersPlanned;

  /// No description provided for @farmersCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get farmersCancelled;

  /// No description provided for @farmersCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list'**
  String get farmersCouldNotLoad;

  /// No description provided for @farmersCouldNotLoadBody.
  ///
  /// In en, this message translates to:
  /// **'The service did not respond. Retry, or check the sync queue.'**
  String get farmersCouldNotLoadBody;

  /// No description provided for @farmersRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get farmersRetry;

  /// No description provided for @farmersMyKebele.
  ///
  /// In en, this message translates to:
  /// **'My kebele'**
  String get farmersMyKebele;

  /// No description provided for @farmersLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked farmers'**
  String get farmersLinked;

  /// No description provided for @farmersEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective since'**
  String get farmersEffective;

  /// No description provided for @farmersAssignedBy.
  ///
  /// In en, this message translates to:
  /// **'Assigned by'**
  String get farmersAssignedBy;

  /// No description provided for @farmersDash.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get farmersDash;

  /// No description provided for @farmersWoredaLine.
  ///
  /// In en, this message translates to:
  /// **'{code} woreda'**
  String farmersWoredaLine(String code);

  /// No description provided for @farmersNoneAssignedYet.
  ///
  /// In en, this message translates to:
  /// **'No farmer assigned to you yet'**
  String get farmersNoneAssignedYet;

  /// No description provided for @farmersNoFarmers.
  ///
  /// In en, this message translates to:
  /// **'No farmer assigned'**
  String get farmersNoFarmers;

  /// No description provided for @farmersWoredaSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Woreda supervisor'**
  String get farmersWoredaSupervisor;

  /// No description provided for @farmersAssignedEmpty.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get farmersAssignedEmpty;

  /// No description provided for @farmersAssignmentHeading.
  ///
  /// In en, this message translates to:
  /// **'My assignment from supervisor'**
  String get farmersAssignmentHeading;

  /// No description provided for @farmersAssignmentSearch.
  ///
  /// In en, this message translates to:
  /// **'Search Agent, DA-ID, Woreda, ...'**
  String get farmersAssignmentSearch;

  /// No description provided for @farmersAssignedToMe.
  ///
  /// In en, this message translates to:
  /// **'Farmers assigned to me'**
  String get farmersAssignedToMe;

  /// No description provided for @farmersSerial.
  ///
  /// In en, this message translates to:
  /// **'S. No.'**
  String get farmersSerial;

  /// No description provided for @farmersAssignedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} assigned'**
  String farmersAssignedCount(int count);

  /// No description provided for @farmersAssignedSearch.
  ///
  /// In en, this message translates to:
  /// **'Search Farmer-ID, Farmer name, Assigned by...'**
  String get farmersAssignedSearch;

  /// No description provided for @farmersShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {from}–{to} of {total} farmers'**
  String farmersShowing(int from, int to, int total);

  /// No description provided for @farmersAgentAssignment.
  ///
  /// In en, this message translates to:
  /// **'Agent assignment'**
  String get farmersAgentAssignment;

  /// No description provided for @farmersAgentAssignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Agent Assignment'**
  String get farmersAgentAssignmentTitle;

  /// No description provided for @farmersAssignFarmer.
  ///
  /// In en, this message translates to:
  /// **'+ Assign Farmer'**
  String get farmersAssignFarmer;

  /// No description provided for @farmersAssignKebele.
  ///
  /// In en, this message translates to:
  /// **'+ Assign Kebele'**
  String get farmersAssignKebele;

  /// No description provided for @farmersKebeleTab.
  ///
  /// In en, this message translates to:
  /// **'Kebele assignment'**
  String get farmersKebeleTab;

  /// No description provided for @farmersFarmerTab.
  ///
  /// In en, this message translates to:
  /// **'Farmer assignment'**
  String get farmersFarmerTab;

  /// No description provided for @farmersActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get farmersActive;

  /// No description provided for @farmersKebeleAssigned.
  ///
  /// In en, this message translates to:
  /// **'Kebele Assigned'**
  String get farmersKebeleAssigned;

  /// No description provided for @farmersFarmerAssigned.
  ///
  /// In en, this message translates to:
  /// **'Farmer Assigned'**
  String get farmersFarmerAssigned;

  /// No description provided for @farmersEffectiveDate.
  ///
  /// In en, this message translates to:
  /// **'Effective date'**
  String get farmersEffectiveDate;

  /// No description provided for @farmersFarmerCount.
  ///
  /// In en, this message translates to:
  /// **'Farmer count'**
  String get farmersFarmerCount;

  /// No description provided for @farmersAssignmentId.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get farmersAssignmentId;

  /// No description provided for @farmersAssignedOn.
  ///
  /// In en, this message translates to:
  /// **'Assigned on'**
  String get farmersAssignedOn;

  /// No description provided for @farmersAssignKebeleTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign Kebele'**
  String get farmersAssignKebeleTitle;

  /// No description provided for @farmersAssignKebeleHint.
  ///
  /// In en, this message translates to:
  /// **'Plan a field visit and notify the farmer'**
  String get farmersAssignKebeleHint;

  /// No description provided for @farmersAssignFarmerTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign Farmer'**
  String get farmersAssignFarmerTitle;

  /// No description provided for @farmersAssignFarmerHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the farmer and the agent'**
  String get farmersAssignFarmerHint;

  /// No description provided for @farmersRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get farmersRegion;

  /// No description provided for @farmersZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get farmersZone;

  /// No description provided for @farmersAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get farmersAgent;

  /// No description provided for @farmersFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmersFarmer;

  /// No description provided for @farmersReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get farmersReason;

  /// No description provided for @farmersValidateCommit.
  ///
  /// In en, this message translates to:
  /// **'Validate & Commit'**
  String get farmersValidateCommit;

  /// No description provided for @farmersAssignCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get farmersAssignCancel;

  /// No description provided for @farmersAssignRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill every required field.'**
  String get farmersAssignRequired;

  /// No description provided for @farmersAssignmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Assignment submitted'**
  String get farmersAssignmentSaved;

  /// No description provided for @farmersApprovals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get farmersApprovals;

  /// No description provided for @farmersAwaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get farmersAwaitingVerification;

  /// No description provided for @farmersApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get farmersApproved;

  /// No description provided for @farmersRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get farmersRejected;

  /// No description provided for @farmersSelfInitiated.
  ///
  /// In en, this message translates to:
  /// **'Self-initiated'**
  String get farmersSelfInitiated;

  /// No description provided for @farmersSubmittedData.
  ///
  /// In en, this message translates to:
  /// **'Submitted data'**
  String get farmersSubmittedData;

  /// No description provided for @farmersAgentUser.
  ///
  /// In en, this message translates to:
  /// **'Agent user'**
  String get farmersAgentUser;

  /// No description provided for @farmersGeofence.
  ///
  /// In en, this message translates to:
  /// **'Geofence'**
  String get farmersGeofence;

  /// No description provided for @farmersNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get farmersNotChecked;

  /// No description provided for @farmersWorkflowState.
  ///
  /// In en, this message translates to:
  /// **'Workflow state'**
  String get farmersWorkflowState;

  /// No description provided for @farmersPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get farmersPending;

  /// No description provided for @farmersAuditTrail.
  ///
  /// In en, this message translates to:
  /// **'Audit trail'**
  String get farmersAuditTrail;

  /// No description provided for @farmersSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get farmersSubmitted;

  /// No description provided for @farmersWaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'waiting for approval'**
  String get farmersWaitingApproval;

  /// No description provided for @farmersReviewerNote.
  ///
  /// In en, this message translates to:
  /// **'Reviewer feedback note'**
  String get farmersReviewerNote;

  /// No description provided for @farmersRemarkHint.
  ///
  /// In en, this message translates to:
  /// **'Add a remark (kept on the assignment)...'**
  String get farmersRemarkHint;

  /// No description provided for @farmersApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get farmersApprove;

  /// No description provided for @farmersReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get farmersReject;

  /// No description provided for @farmersKebeleAssignment.
  ///
  /// In en, this message translates to:
  /// **'Kebele assignment'**
  String get farmersKebeleAssignment;

  /// No description provided for @farmersRecentAssignmentActivity.
  ///
  /// In en, this message translates to:
  /// **'RECENT ASSIGNMENT ACTIVITY'**
  String get farmersRecentAssignmentActivity;

  /// No description provided for @farmersAssignedToYou.
  ///
  /// In en, this message translates to:
  /// **'{name} assigned to you'**
  String farmersAssignedToYou(String name);

  /// No description provided for @farmersKebeleAssignedToYou.
  ///
  /// In en, this message translates to:
  /// **'{kebele} Kebele assigned to you'**
  String farmersKebeleAssignedToYou(String kebele);

  /// No description provided for @farmersSubmittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by {name} (Agent ID: {id})'**
  String farmersSubmittedBy(String name, String id);

  /// No description provided for @farmersAdvancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get farmersAdvancedFilters;

  /// No description provided for @farmersDaId.
  ///
  /// In en, this message translates to:
  /// **'DA-ID'**
  String get farmersDaId;

  /// No description provided for @farmersWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get farmersWoreda;

  /// No description provided for @farmersKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get farmersKebele;

  /// No description provided for @farmersFarmers.
  ///
  /// In en, this message translates to:
  /// **'Farmers'**
  String get farmersFarmers;

  /// No description provided for @farmersSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String farmersSince(String date);

  /// No description provided for @farmersStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start visit'**
  String get farmersStartTitle;

  /// No description provided for @farmersStartBody.
  ///
  /// In en, this message translates to:
  /// **'Starting a visit checks you in at the farm. The arrival time and location are saved with the visit.'**
  String get farmersStartBody;

  /// No description provided for @farmersArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival time'**
  String get farmersArrival;

  /// No description provided for @farmersArrivalValue.
  ///
  /// In en, this message translates to:
  /// **'05:08 PM'**
  String get farmersArrivalValue;

  /// No description provided for @farmersGps.
  ///
  /// In en, this message translates to:
  /// **'GPS location'**
  String get farmersGps;

  /// No description provided for @farmersGpsValue.
  ///
  /// In en, this message translates to:
  /// **'XXXX'**
  String get farmersGpsValue;

  /// No description provided for @farmersVisitLabel.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get farmersVisitLabel;

  /// No description provided for @farmersCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get farmersCheckIn;

  /// No description provided for @farmersPresent.
  ///
  /// In en, this message translates to:
  /// **'I am at the farm and {id} is present for this visit.'**
  String farmersPresent(String id);

  /// No description provided for @farmersPlannedOn.
  ///
  /// In en, this message translates to:
  /// **'{id} · planned Nov 05, 2026'**
  String farmersPlannedOn(String id);

  /// No description provided for @farmersVisitWhen.
  ///
  /// In en, this message translates to:
  /// **'Nov 05, 2026'**
  String get farmersVisitWhen;

  /// No description provided for @farmersVisitClock.
  ///
  /// In en, this message translates to:
  /// **'11:30'**
  String get farmersVisitClock;

  /// No description provided for @visitsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get visitsToday;

  /// No description provided for @farmersInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get farmersInProgress;

  /// No description provided for @farmersMissedStatus.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get farmersMissedStatus;

  /// No description provided for @farmersLogOutcome.
  ///
  /// In en, this message translates to:
  /// **'Log outcome'**
  String get farmersLogOutcome;

  /// No description provided for @farmersVisitsTotal.
  ///
  /// In en, this message translates to:
  /// **'Visits {count} total'**
  String farmersVisitsTotal(int count);

  /// No description provided for @farmersAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get farmersAnyDate;

  /// No description provided for @visitDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit Details'**
  String get visitDetailsTitle;

  /// No description provided for @visitInformation.
  ///
  /// In en, this message translates to:
  /// **'Visit Information'**
  String get visitInformation;

  /// No description provided for @visitIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Visit ID'**
  String get visitIdLabel;

  /// No description provided for @visitAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get visitAgent;

  /// No description provided for @visitWhen.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get visitWhen;

  /// No description provided for @visitPlot.
  ///
  /// In en, this message translates to:
  /// **'Plot reference'**
  String get visitPlot;

  /// No description provided for @visitDuration.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration'**
  String get visitDuration;

  /// No description provided for @visitTimeline.
  ///
  /// In en, this message translates to:
  /// **'Status timeline'**
  String get visitTimeline;

  /// No description provided for @visitEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get visitEvidence;

  /// No description provided for @visitDetailPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get visitDetailPurpose;

  /// No description provided for @visitLocation.
  ///
  /// In en, this message translates to:
  /// **'Location (lat, lng)'**
  String get visitLocation;

  /// No description provided for @visitFarmerPlace.
  ///
  /// In en, this message translates to:
  /// **'Farmer : {place} kebele'**
  String visitFarmerPlace(String place);

  /// No description provided for @visitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String visitMinutes(int count);

  /// No description provided for @visitGeoTag.
  ///
  /// In en, this message translates to:
  /// **'Geo-tag {lat}, {lng}'**
  String visitGeoTag(String lat, String lng);

  /// No description provided for @rescheduleSelect.
  ///
  /// In en, this message translates to:
  /// **'Select a reason'**
  String get rescheduleSelect;

  /// No description provided for @beneficiariesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Model farmer'**
  String get beneficiariesAdd;

  /// No description provided for @beneficiariesAddSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link farmers from your list to a package'**
  String get beneficiariesAddSubtitle;

  /// No description provided for @beneficiariesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No farmers match the selected filters'**
  String get beneficiariesEmptyTitle;

  /// No description provided for @beneficiariesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Clear a filter or try a different search.'**
  String get beneficiariesEmptyBody;

  /// No description provided for @beneficiariesRule.
  ///
  /// In en, this message translates to:
  /// **'primary crop ={crops}AND land>0.5 ha'**
  String beneficiariesRule(String crops);

  /// No description provided for @beneficiariesSubsidyTitle.
  ///
  /// In en, this message translates to:
  /// **'Package 1'**
  String get beneficiariesSubsidyTitle;

  /// No description provided for @beneficiariesSubsidyBody.
  ///
  /// In en, this message translates to:
  /// **'MoA input voucher 2026/27'**
  String get beneficiariesSubsidyBody;

  /// No description provided for @beneficiariesPackageCrops.
  ///
  /// In en, this message translates to:
  /// **'Teff, Wheat'**
  String get beneficiariesPackageCrops;

  /// No description provided for @beneficiariesPackageKebeles.
  ///
  /// In en, this message translates to:
  /// **'Gedo, Adea'**
  String get beneficiariesPackageKebeles;

  /// No description provided for @beneficiariesSubsidyRule.
  ///
  /// In en, this message translates to:
  /// **'primary crop ∈ {crops} AND land ≥ 0.5 ha'**
  String beneficiariesSubsidyRule(String crops);

  /// No description provided for @beneficiariesSubsidyCount.
  ///
  /// In en, this message translates to:
  /// **'142'**
  String get beneficiariesSubsidyCount;

  /// No description provided for @beneficiariesCreditTitle.
  ///
  /// In en, this message translates to:
  /// **'Package 2'**
  String get beneficiariesCreditTitle;

  /// No description provided for @beneficiariesCreditBody.
  ///
  /// In en, this message translates to:
  /// **'Access to Credit (partner banks)'**
  String get beneficiariesCreditBody;

  /// No description provided for @beneficiariesCreditRule.
  ///
  /// In en, this message translates to:
  /// **'Fayda verified AND no open credit application'**
  String get beneficiariesCreditRule;

  /// No description provided for @beneficiariesCreditCount.
  ///
  /// In en, this message translates to:
  /// **'123'**
  String get beneficiariesCreditCount;

  /// No description provided for @beneficiariesDroughtTitle.
  ///
  /// In en, this message translates to:
  /// **'Package 3'**
  String get beneficiariesDroughtTitle;

  /// No description provided for @beneficiariesDroughtBody.
  ///
  /// In en, this message translates to:
  /// **'Emergency seed distribution'**
  String get beneficiariesDroughtBody;

  /// No description provided for @beneficiariesDroughtRule.
  ///
  /// In en, this message translates to:
  /// **'kebele ∈ {kebeles}'**
  String beneficiariesDroughtRule(String kebeles);

  /// No description provided for @beneficiariesDroughtCount.
  ///
  /// In en, this message translates to:
  /// **'118'**
  String get beneficiariesDroughtCount;

  /// No description provided for @beneficiariesWomenTitle.
  ///
  /// In en, this message translates to:
  /// **'Package 4'**
  String get beneficiariesWomenTitle;

  /// No description provided for @beneficiariesWomenBody.
  ///
  /// In en, this message translates to:
  /// **'Livelihood grant (ATI)'**
  String get beneficiariesWomenBody;

  /// No description provided for @beneficiariesWomenRule.
  ///
  /// In en, this message translates to:
  /// **'household head = female'**
  String get beneficiariesWomenRule;

  /// No description provided for @beneficiariesWomenCount.
  ///
  /// In en, this message translates to:
  /// **'64'**
  String get beneficiariesWomenCount;

  /// No description provided for @beneficiariesFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmers'**
  String get beneficiariesFarmer;

  /// No description provided for @beneficiariesFarmerField.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get beneficiariesFarmerField;

  /// No description provided for @beneficiariesClickToFilter.
  ///
  /// In en, this message translates to:
  /// **'Click to filter'**
  String get beneficiariesClickToFilter;

  /// No description provided for @beneficiariesFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Filter active'**
  String get beneficiariesFilterActive;

  /// No description provided for @beneficiariesSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get beneficiariesSelected;

  /// No description provided for @beneficiariesAllFarmersFilter.
  ///
  /// In en, this message translates to:
  /// **'All Farmers'**
  String get beneficiariesAllFarmersFilter;

  /// No description provided for @beneficiariesAllPackages.
  ///
  /// In en, this message translates to:
  /// **'All Packages'**
  String get beneficiariesAllPackages;

  /// No description provided for @beneficiariesViewCriteria.
  ///
  /// In en, this message translates to:
  /// **'View criteria'**
  String get beneficiariesViewCriteria;

  /// No description provided for @beneficiariesNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No package description'**
  String get beneficiariesNoDescription;

  /// No description provided for @beneficiariesNoPackageInfo.
  ///
  /// In en, this message translates to:
  /// **'No package info provided'**
  String get beneficiariesNoPackageInfo;

  /// No description provided for @beneficiariesCriteriaTitle.
  ///
  /// In en, this message translates to:
  /// **'Eligibility Criteria'**
  String get beneficiariesCriteriaTitle;

  /// No description provided for @beneficiariesNoCriteria.
  ///
  /// In en, this message translates to:
  /// **'This package has no eligibility criteria yet.\nAn administrator must add them before farmers can be added.'**
  String get beneficiariesNoCriteria;

  /// No description provided for @beneficiariesSelectFarmers.
  ///
  /// In en, this message translates to:
  /// **'Select farmers'**
  String get beneficiariesSelectFarmers;

  /// No description provided for @beneficiariesSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get beneficiariesSelectAll;

  /// No description provided for @beneficiariesClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get beneficiariesClearAll;

  /// No description provided for @beneficiariesApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get beneficiariesApply;

  /// No description provided for @beneficiariesLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get beneficiariesLinked;

  /// No description provided for @beneficiariesAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by'**
  String get beneficiariesAddedBy;

  /// No description provided for @beneficiariesAllFarmers.
  ///
  /// In en, this message translates to:
  /// **'All farmers'**
  String get beneficiariesAllFarmers;

  /// No description provided for @beneficiariesFarmersChosen.
  ///
  /// In en, this message translates to:
  /// **'{count} farmers selected'**
  String beneficiariesFarmersChosen(int count);

  /// No description provided for @beneficiariesFarmerHint.
  ///
  /// In en, this message translates to:
  /// **'Only farmers linked to you appear here (Farmer Registry is the source of records).'**
  String get beneficiariesFarmerHint;

  /// No description provided for @beneficiariesSegment.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get beneficiariesSegment;

  /// No description provided for @beneficiariesSelectSegment.
  ///
  /// In en, this message translates to:
  /// **'Select from dropdown'**
  String get beneficiariesSelectSegment;

  /// No description provided for @beneficiariesSegmentHint.
  ///
  /// In en, this message translates to:
  /// **'Membership is verified against the package rule before enrolment.'**
  String get beneficiariesSegmentHint;

  /// No description provided for @beneficiariesAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get beneficiariesAddAction;

  /// No description provided for @beneficiariesConfirmEligibility.
  ///
  /// In en, this message translates to:
  /// **'Confirm eligibility'**
  String get beneficiariesConfirmEligibility;

  /// No description provided for @beneficiariesFarmerOf.
  ///
  /// In en, this message translates to:
  /// **'{package} · Farmer {index} of {total}'**
  String beneficiariesFarmerOf(String package, int index, int total);

  /// No description provided for @beneficiariesTickCriteria.
  ///
  /// In en, this message translates to:
  /// **'Tick each criterion this farmer meets:'**
  String get beneficiariesTickCriteria;

  /// No description provided for @beneficiariesConfirmAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Confirm and add'**
  String get beneficiariesConfirmAndAdd;

  /// No description provided for @beneficiariesPendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Pending verification'**
  String get beneficiariesPendingStatus;

  /// No description provided for @beneficiariesLinkedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get beneficiariesLinkedJustNow;

  /// No description provided for @farmerProfileBar.
  ///
  /// In en, this message translates to:
  /// **'Farmer profile'**
  String get farmerProfileBar;

  /// No description provided for @farmerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Farmer profile - {name}'**
  String farmerProfileTitle(String name);

  /// No description provided for @farmerProfileActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get farmerProfileActive;

  /// No description provided for @farmerProfileSource.
  ///
  /// In en, this message translates to:
  /// **'Sourced from Farmer Registry · read-only'**
  String get farmerProfileSource;

  /// No description provided for @farmerProfileEmailNa.
  ///
  /// In en, this message translates to:
  /// **'NA'**
  String get farmerProfileEmailNa;

  /// No description provided for @farmerProfilePlanVisitBody.
  ///
  /// In en, this message translates to:
  /// **'Schedule a field visit'**
  String get farmerProfilePlanVisitBody;

  /// No description provided for @farmerProfileServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get farmerProfileServices;

  /// No description provided for @farmerProfileServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Credit applications'**
  String get farmerProfileServicesBody;

  /// No description provided for @farmerServicesIntro.
  ///
  /// In en, this message translates to:
  /// **'The farmer\'s credit applications with the partner bank. Assessment and approval happen at the bank; this view mirrors their status.'**
  String get farmerServicesIntro;

  /// No description provided for @farmerServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services - {name}'**
  String farmerServicesTitle(String name);

  /// No description provided for @farmerServicesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No credit applications for this farmer yet'**
  String get farmerServicesEmptyTitle;

  /// No description provided for @farmerServicesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Applications the partner bank receives for this farmer appear here.'**
  String get farmerServicesEmptyBody;

  /// No description provided for @farmerServicesCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit applications'**
  String get farmerServicesCredit;

  /// No description provided for @farmerServicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} for {id}'**
  String farmerServicesCount(int count, String id);

  /// No description provided for @farmerServicesNew.
  ///
  /// In en, this message translates to:
  /// **'+ New Credit Application'**
  String get farmerServicesNew;

  /// No description provided for @farmerServicesProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get farmerServicesProduct;

  /// No description provided for @farmerServicesAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get farmerServicesAmount;

  /// No description provided for @farmerServicesBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get farmerServicesBank;

  /// No description provided for @farmerServicesApplication.
  ///
  /// In en, this message translates to:
  /// **'Application {id}'**
  String farmerServicesApplication(String id);

  /// No description provided for @farmerServicesApplicant.
  ///
  /// In en, this message translates to:
  /// **'Applicant'**
  String get farmerServicesApplicant;

  /// No description provided for @farmerServicesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get farmerServicesStatus;

  /// No description provided for @farmerServicesStage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get farmerServicesStage;

  /// No description provided for @farmerServicesWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get farmerServicesWoreda;

  /// No description provided for @farmerServicesKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get farmerServicesKebele;

  /// No description provided for @farmerServicesSupportingDoc.
  ///
  /// In en, this message translates to:
  /// **'Supporting doc'**
  String get farmerServicesSupportingDoc;

  /// No description provided for @farmerServicesMore.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get farmerServicesMore;

  /// No description provided for @farmerServicesMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get farmerServicesMobile;

  /// No description provided for @farmerServicesGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get farmerServicesGender;

  /// No description provided for @farmerServicesLandSize.
  ///
  /// In en, this message translates to:
  /// **'Land size'**
  String get farmerServicesLandSize;

  /// No description provided for @farmerServicesMainCrop.
  ///
  /// In en, this message translates to:
  /// **'Main crop'**
  String get farmerServicesMainCrop;

  /// No description provided for @farmerServicesRepayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment period'**
  String get farmerServicesRepayment;

  /// No description provided for @farmerServicesInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest rate'**
  String get farmerServicesInterest;

  /// No description provided for @farmerServicesSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted on'**
  String get farmerServicesSubmittedOn;

  /// No description provided for @farmerServicesLead.
  ///
  /// In en, this message translates to:
  /// **'Lead credit information'**
  String get farmerServicesLead;

  /// No description provided for @farmerServicesLoanType.
  ///
  /// In en, this message translates to:
  /// **'Loan type'**
  String get farmerServicesLoanType;

  /// No description provided for @farmerServicesPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get farmerServicesPurpose;

  /// No description provided for @farmerServicesStatusDocument.
  ///
  /// In en, this message translates to:
  /// **'Document verification'**
  String get farmerServicesStatusDocument;

  /// No description provided for @farmerServicesStatusDisbursement.
  ///
  /// In en, this message translates to:
  /// **'Disbursement'**
  String get farmerServicesStatusDisbursement;

  /// No description provided for @farmerServicesStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get farmerServicesStatusClosed;

  /// No description provided for @farmerProfileRaiseBody.
  ///
  /// In en, this message translates to:
  /// **'Via Grievance Service'**
  String get farmerProfileRaiseBody;

  /// No description provided for @farmerProfileRequestUpdate.
  ///
  /// In en, this message translates to:
  /// **'Request update'**
  String get farmerProfileRequestUpdate;

  /// No description provided for @farmerProfileRequestUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'Routed to Woreda'**
  String get farmerProfileRequestUpdateBody;

  /// No description provided for @farmerProfileConsent.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get farmerProfileConsent;

  /// No description provided for @farmerProfileConsentBody.
  ///
  /// In en, this message translates to:
  /// **'View or withdraw'**
  String get farmerProfileConsentBody;

  /// No description provided for @farmerProfileTotalPlots.
  ///
  /// In en, this message translates to:
  /// **'Total plots'**
  String get farmerProfileTotalPlots;

  /// No description provided for @farmerProfileTotalLand.
  ///
  /// In en, this message translates to:
  /// **'Total land'**
  String get farmerProfileTotalLand;

  /// No description provided for @farmerProfileVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get farmerProfileVisits;

  /// No description provided for @farmerProfileLastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get farmerProfileLastVisit;

  /// No description provided for @farmerProfileLandValue.
  ///
  /// In en, this message translates to:
  /// **'{area} ha'**
  String farmerProfileLandValue(String area);

  /// No description provided for @farmerProfilePending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending updates'**
  String farmerProfilePending(int count);

  /// No description provided for @farmerProfileHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get farmerProfileHoldings;

  /// No description provided for @farmerProfileCropSown.
  ///
  /// In en, this message translates to:
  /// **'Crop details'**
  String get farmerProfileCropSown;

  /// No description provided for @farmerProfileLivestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock details'**
  String get farmerProfileLivestock;

  /// No description provided for @farmerProfileVisitHistory.
  ///
  /// In en, this message translates to:
  /// **'Visit history'**
  String get farmerProfileVisitHistory;

  /// No description provided for @farmerProfileDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get farmerProfileDocuments;

  /// No description provided for @farmerProfileAdvisory.
  ///
  /// In en, this message translates to:
  /// **'Advisory'**
  String get farmerProfileAdvisory;

  /// No description provided for @farmerProfileHoldingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Holdings and Plots'**
  String get farmerProfileHoldingsTitle;

  /// No description provided for @farmerProfileNoPlots.
  ///
  /// In en, this message translates to:
  /// **'No plots recorded in the Farmer Registry.'**
  String get farmerProfileNoPlots;

  /// No description provided for @farmerProfilePlot.
  ///
  /// In en, this message translates to:
  /// **'Plot'**
  String get farmerProfilePlot;

  /// No description provided for @farmerProfileLandUse.
  ///
  /// In en, this message translates to:
  /// **'Land Use'**
  String get farmerProfileLandUse;

  /// No description provided for @farmerProfileArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get farmerProfileArea;

  /// No description provided for @farmerProfileSoil.
  ///
  /// In en, this message translates to:
  /// **'Soil Fertility'**
  String get farmerProfileSoil;

  /// No description provided for @farmerProfileKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get farmerProfileKebele;

  /// No description provided for @farmerProfileOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership'**
  String get farmerProfileOwnership;

  /// No description provided for @farmerProfileCropSownTab.
  ///
  /// In en, this message translates to:
  /// **'Crop Sown'**
  String get farmerProfileCropSownTab;

  /// No description provided for @farmerProfilePlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get farmerProfilePlanning;

  /// No description provided for @farmerProfileCultivation.
  ///
  /// In en, this message translates to:
  /// **'Cultivation / Land Preparation'**
  String get farmerProfileCultivation;

  /// No description provided for @farmerProfileSowing.
  ///
  /// In en, this message translates to:
  /// **'Sowing'**
  String get farmerProfileSowing;

  /// No description provided for @farmerProfileHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get farmerProfileHarvest;

  /// No description provided for @farmerProfileIdentity.
  ///
  /// In en, this message translates to:
  /// **'Farmer Identity'**
  String get farmerProfileIdentity;

  /// No description provided for @farmerProfileFarmerId.
  ///
  /// In en, this message translates to:
  /// **'Farmer ID'**
  String get farmerProfileFarmerId;

  /// No description provided for @farmerProfileFarmerName.
  ///
  /// In en, this message translates to:
  /// **'Farmer name'**
  String get farmerProfileFarmerName;

  /// No description provided for @farmerProfileFayda.
  ///
  /// In en, this message translates to:
  /// **'Fayda ID (FAN)'**
  String get farmerProfileFayda;

  /// No description provided for @farmerProfileCropYear.
  ///
  /// In en, this message translates to:
  /// **'Crop year'**
  String get farmerProfileCropYear;

  /// No description provided for @farmerProfileSeason.
  ///
  /// In en, this message translates to:
  /// **'Production season'**
  String get farmerProfileSeason;

  /// No description provided for @farmerProfileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address / Location'**
  String get farmerProfileAddress;

  /// No description provided for @farmerProfileHierarchy.
  ///
  /// In en, this message translates to:
  /// **'Location hierarchy'**
  String get farmerProfileHierarchy;

  /// No description provided for @farmerProfileLatitude.
  ///
  /// In en, this message translates to:
  /// **'Geo latitude'**
  String get farmerProfileLatitude;

  /// No description provided for @farmerProfileNoAdvisoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No advisory questions yet'**
  String get farmerProfileNoAdvisoryTitle;

  /// No description provided for @farmerProfileNoAdvisoryBody.
  ///
  /// In en, this message translates to:
  /// **'Use Plan a visit and choose the Advisory visit type to record the farmer\'s questions and your answers.'**
  String get farmerProfileNoAdvisoryBody;

  /// No description provided for @farmerProfileNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get farmerProfileNoDocuments;

  /// No description provided for @farmerProfileNoCrops.
  ///
  /// In en, this message translates to:
  /// **'No crop has been recorded for this farmer yet.'**
  String get farmerProfileNoCrops;

  /// No description provided for @farmerProfileLongitude.
  ///
  /// In en, this message translates to:
  /// **'Geo longitude'**
  String get farmerProfileLongitude;

  /// No description provided for @farmerProfileNoLivestockTitle.
  ///
  /// In en, this message translates to:
  /// **'No livestock on record'**
  String get farmerProfileNoLivestockTitle;

  /// No description provided for @farmerProfileNoLivestockBody.
  ///
  /// In en, this message translates to:
  /// **'The registry returned no livestock submissions or records for {id}. A submitted Livestock survey shows here.'**
  String farmerProfileNoLivestockBody(String id);

  /// No description provided for @farmerProfileLivestockRecord.
  ///
  /// In en, this message translates to:
  /// **'Livestock Record'**
  String get farmerProfileLivestockRecord;

  /// No description provided for @farmerProfileLivestockId.
  ///
  /// In en, this message translates to:
  /// **'Application reference'**
  String get farmerProfileLivestockId;

  /// No description provided for @farmerProfileStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get farmerProfileStatus;

  /// No description provided for @farmerProfileNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get farmerProfileNoRecords;

  /// No description provided for @farmerProfileHeadCount.
  ///
  /// In en, this message translates to:
  /// **'Head count (alive)'**
  String get farmerProfileHeadCount;

  /// No description provided for @farmerProfileSurveyPersonnel.
  ///
  /// In en, this message translates to:
  /// **'Survey Personnel'**
  String get farmerProfileSurveyPersonnel;

  /// No description provided for @farmerProfileDaName.
  ///
  /// In en, this message translates to:
  /// **'DA Name'**
  String get farmerProfileDaName;

  /// No description provided for @farmerProfileDaMobile.
  ///
  /// In en, this message translates to:
  /// **'DA Mobile Number'**
  String get farmerProfileDaMobile;

  /// No description provided for @farmerProfileSupervisor.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Name'**
  String get farmerProfileSupervisor;

  /// No description provided for @farmerProfileSupervisorMobile.
  ///
  /// In en, this message translates to:
  /// **'Supervisor Mobile Number'**
  String get farmerProfileSupervisorMobile;

  /// No description provided for @farmerProfileLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get farmerProfileLocation;

  /// No description provided for @farmerProfileZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get farmerProfileZone;

  /// No description provided for @farmerProfileWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get farmerProfileWoreda;

  /// No description provided for @farmerProfileTabFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmerProfileTabFarmer;

  /// No description provided for @farmerProfileTabLivestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock'**
  String get farmerProfileTabLivestock;

  /// No description provided for @farmerProfileTabHealth.
  ///
  /// In en, this message translates to:
  /// **'Health & Vaccination'**
  String get farmerProfileTabHealth;

  /// No description provided for @farmerProfileTabBreeding.
  ///
  /// In en, this message translates to:
  /// **'Breeding & Vital Events'**
  String get farmerProfileTabBreeding;

  /// No description provided for @farmerProfileTabImports.
  ///
  /// In en, this message translates to:
  /// **'Imports & Audit'**
  String get farmerProfileTabImports;

  /// No description provided for @farmerProfileImportsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The Livestock API does not provide this yet.'**
  String get farmerProfileImportsUnavailable;

  /// No description provided for @farmerProfileVisitHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit History'**
  String get farmerProfileVisitHistoryTitle;

  /// No description provided for @farmerProfileNoVisits.
  ///
  /// In en, this message translates to:
  /// **'No visits with this farmer yet.'**
  String get farmerProfileNoVisits;

  /// No description provided for @farmerProfileDocumentsBody.
  ///
  /// In en, this message translates to:
  /// **'Documents attached to this farmer\'s visits and grievances'**
  String get farmerProfileDocumentsBody;

  /// No description provided for @farmerProfileDocumentsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get farmerProfileDocumentsAll;

  /// No description provided for @farmerProfileVisitDocuments.
  ///
  /// In en, this message translates to:
  /// **'Visit documents'**
  String get farmerProfileVisitDocuments;

  /// No description provided for @farmerProfileGrievanceDocuments.
  ///
  /// In en, this message translates to:
  /// **'Grievance documents'**
  String get farmerProfileGrievanceDocuments;

  /// No description provided for @farmerProfileDash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get farmerProfileDash;

  /// No description provided for @farmerDetailLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load these details.'**
  String get farmerDetailLoadError;

  /// No description provided for @farmerDetailRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get farmerDetailRecord;

  /// No description provided for @farmerDetailOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect to the internet and try again.'**
  String get farmerDetailOffline;

  /// No description provided for @farmerDetailPartialError.
  ///
  /// In en, this message translates to:
  /// **'Some details could not be loaded.'**
  String get farmerDetailPartialError;

  /// No description provided for @farmerDetailHoldingsSummary.
  ///
  /// In en, this message translates to:
  /// **'Holdings summary'**
  String get farmerDetailHoldingsSummary;

  /// No description provided for @farmerDetailOwnedArea.
  ///
  /// In en, this message translates to:
  /// **'Owned land'**
  String get farmerDetailOwnedArea;

  /// No description provided for @farmerDetailRentedArea.
  ///
  /// In en, this message translates to:
  /// **'Rented land'**
  String get farmerDetailRentedArea;

  /// No description provided for @farmerDetailSharedArea.
  ///
  /// In en, this message translates to:
  /// **'Crop-sharing land'**
  String get farmerDetailSharedArea;

  /// No description provided for @farmerDetailFarmingType.
  ///
  /// In en, this message translates to:
  /// **'Farming type'**
  String get farmerDetailFarmingType;

  /// No description provided for @farmerDetailOtherKebele.
  ///
  /// In en, this message translates to:
  /// **'Other kebele'**
  String get farmerDetailOtherKebele;

  /// No description provided for @farmerDetailAcquisition.
  ///
  /// In en, this message translates to:
  /// **'Means of acquisition'**
  String get farmerDetailAcquisition;

  /// No description provided for @farmerDetailAcquiredOn.
  ///
  /// In en, this message translates to:
  /// **'Year of acquisition'**
  String get farmerDetailAcquiredOn;

  /// No description provided for @farmerDetailCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate provided'**
  String get farmerDetailCertificate;

  /// No description provided for @farmerDetailGps.
  ///
  /// In en, this message translates to:
  /// **'GPS (centroid)'**
  String get farmerDetailGps;

  /// No description provided for @farmerDetailNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get farmerDetailNotRecorded;

  /// No description provided for @farmerDetailPlusCode.
  ///
  /// In en, this message translates to:
  /// **'Plus code'**
  String get farmerDetailPlusCode;

  /// No description provided for @farmerDetailNrlaisStatus.
  ///
  /// In en, this message translates to:
  /// **'NRLAIS status'**
  String get farmerDetailNrlaisStatus;

  /// No description provided for @farmerDetailNrlaisChecked.
  ///
  /// In en, this message translates to:
  /// **'NRLAIS checked at'**
  String get farmerDetailNrlaisChecked;

  /// No description provided for @farmerDetailRemark.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get farmerDetailRemark;

  /// No description provided for @farmerDetailProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get farmerDetailProduction;

  /// No description provided for @farmerDetailNoStage.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been submitted for this stage.'**
  String get farmerDetailNoStage;

  /// No description provided for @farmerDetailCropRecord.
  ///
  /// In en, this message translates to:
  /// **'Crop sown record'**
  String get farmerDetailCropRecord;

  /// No description provided for @farmerDetailCropSownId.
  ///
  /// In en, this message translates to:
  /// **'Crop sown ID'**
  String get farmerDetailCropSownId;

  /// No description provided for @farmerDetailCropSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select a record to see its stage details.'**
  String get farmerDetailCropSelectHint;

  /// No description provided for @farmerDetailSelectRecord.
  ///
  /// In en, this message translates to:
  /// **'Select this record'**
  String get farmerDetailSelectRecord;

  /// No description provided for @farmerDetailCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get farmerDetailCreatedBy;

  /// No description provided for @farmerDetailCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created at'**
  String get farmerDetailCreatedAt;

  /// No description provided for @farmerDetailApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Last approved by'**
  String get farmerDetailApprovedBy;

  /// No description provided for @farmerDetailUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Last updated at'**
  String get farmerDetailUpdatedAt;

  /// No description provided for @farmerDetailProductionSummary.
  ///
  /// In en, this message translates to:
  /// **'Production summary'**
  String get farmerDetailProductionSummary;

  /// No description provided for @farmerDetailProductionId.
  ///
  /// In en, this message translates to:
  /// **'Production ID'**
  String get farmerDetailProductionId;

  /// No description provided for @farmerDetailFaydaFin.
  ///
  /// In en, this message translates to:
  /// **'Fayda FIN'**
  String get farmerDetailFaydaFin;

  /// No description provided for @farmerDetailRegistryStatus.
  ///
  /// In en, this message translates to:
  /// **'Farmer registry status'**
  String get farmerDetailRegistryStatus;

  /// No description provided for @farmerDetailStagePlanning.
  ///
  /// In en, this message translates to:
  /// **'Crop Planning Details'**
  String get farmerDetailStagePlanning;

  /// No description provided for @farmerDetailStageCluster.
  ///
  /// In en, this message translates to:
  /// **'Cluster Information Details'**
  String get farmerDetailStageCluster;

  /// No description provided for @farmerDetailStageCultivation.
  ///
  /// In en, this message translates to:
  /// **'Cultivation / Land Preparation Details'**
  String get farmerDetailStageCultivation;

  /// No description provided for @farmerDetailStageCultivationCluster.
  ///
  /// In en, this message translates to:
  /// **'Cultivation Cluster Information Details'**
  String get farmerDetailStageCultivationCluster;

  /// No description provided for @farmerDetailStageSowing.
  ///
  /// In en, this message translates to:
  /// **'Sowing Details'**
  String get farmerDetailStageSowing;

  /// No description provided for @farmerDetailStageInfestation.
  ///
  /// In en, this message translates to:
  /// **'Infestation Incident Details'**
  String get farmerDetailStageInfestation;

  /// No description provided for @farmerDetailStageHarvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest Details'**
  String get farmerDetailStageHarvest;

  /// No description provided for @farmerDetailLivestockId.
  ///
  /// In en, this message translates to:
  /// **'Livestock ID'**
  String get farmerDetailLivestockId;

  /// No description provided for @farmerDetailOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get farmerDetailOutcome;

  /// No description provided for @farmerDetailSourceVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get farmerDetailSourceVisit;

  /// No description provided for @farmerDetailSourceGrievance.
  ///
  /// In en, this message translates to:
  /// **'Grievance'**
  String get farmerDetailSourceGrievance;

  /// No description provided for @farmerDetailCapturedOn.
  ///
  /// In en, this message translates to:
  /// **'Captured on'**
  String get farmerDetailCapturedOn;

  /// No description provided for @farmerDetailAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get farmerDetailAnswered;

  /// No description provided for @farmerDetailUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Awaiting answer'**
  String get farmerDetailUnanswered;

  /// No description provided for @farmerDetailNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer to be added during the visit'**
  String get farmerDetailNoAnswer;

  /// No description provided for @farmerDetailAskedOn.
  ///
  /// In en, this message translates to:
  /// **'Asked on'**
  String get farmerDetailAskedOn;

  /// No description provided for @farmerDetailUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated on'**
  String get farmerDetailUpdatedOn;

  /// No description provided for @farmerDetailLsHealthEventDetails.
  ///
  /// In en, this message translates to:
  /// **'Health Event Details'**
  String get farmerDetailLsHealthEventDetails;

  /// No description provided for @farmerDetailLsVaccinationDetails.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Details'**
  String get farmerDetailLsVaccinationDetails;

  /// No description provided for @farmerDetailLsBreedingDetails.
  ///
  /// In en, this message translates to:
  /// **'Breeding Details'**
  String get farmerDetailLsBreedingDetails;

  /// No description provided for @farmerDetailLsVitalEventDetails.
  ///
  /// In en, this message translates to:
  /// **'Vital Event Details'**
  String get farmerDetailLsVitalEventDetails;

  /// No description provided for @farmerDetailLsEarTagReplacement.
  ///
  /// In en, this message translates to:
  /// **'Ear Tag Replacement'**
  String get farmerDetailLsEarTagReplacement;

  /// No description provided for @farmerDetailLsImportBatchDetails.
  ///
  /// In en, this message translates to:
  /// **'Import Batch Details'**
  String get farmerDetailLsImportBatchDetails;

  /// No description provided for @farmerDetailLsAuditLogDetails.
  ///
  /// In en, this message translates to:
  /// **'Audit Log Details'**
  String get farmerDetailLsAuditLogDetails;

  /// No description provided for @farmerDetailLsEarTag.
  ///
  /// In en, this message translates to:
  /// **'Ear tag'**
  String get farmerDetailLsEarTag;

  /// No description provided for @farmerDetailLsSecondaryIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Secondary identifier'**
  String get farmerDetailLsSecondaryIdentifier;

  /// No description provided for @farmerDetailLsSpecies.
  ///
  /// In en, this message translates to:
  /// **'Species'**
  String get farmerDetailLsSpecies;

  /// No description provided for @farmerDetailLsBreed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get farmerDetailLsBreed;

  /// No description provided for @farmerDetailLsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get farmerDetailLsQuantity;

  /// No description provided for @farmerDetailLsWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get farmerDetailLsWeight;

  /// No description provided for @farmerDetailLsAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get farmerDetailLsAge;

  /// No description provided for @farmerDetailLsSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get farmerDetailLsSex;

  /// No description provided for @farmerDetailLsHealthStatus.
  ///
  /// In en, this message translates to:
  /// **'Health status'**
  String get farmerDetailLsHealthStatus;

  /// No description provided for @farmerDetailLsVaccinationStatus.
  ///
  /// In en, this message translates to:
  /// **'Vaccination status'**
  String get farmerDetailLsVaccinationStatus;

  /// No description provided for @farmerDetailLsRegistrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration date'**
  String get farmerDetailLsRegistrationDate;

  /// No description provided for @farmerDetailLsEarTagSecondaryIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Ear tag / secondary identifier'**
  String get farmerDetailLsEarTagSecondaryIdentifier;

  /// No description provided for @farmerDetailLsEventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get farmerDetailLsEventType;

  /// No description provided for @farmerDetailLsDisease.
  ///
  /// In en, this message translates to:
  /// **'Disease'**
  String get farmerDetailLsDisease;

  /// No description provided for @farmerDetailLsDateOfOnset.
  ///
  /// In en, this message translates to:
  /// **'Date of onset'**
  String get farmerDetailLsDateOfOnset;

  /// No description provided for @farmerDetailLsDateOfResolution.
  ///
  /// In en, this message translates to:
  /// **'Date of resolution'**
  String get farmerDetailLsDateOfResolution;

  /// No description provided for @farmerDetailLsNotifiableDisease.
  ///
  /// In en, this message translates to:
  /// **'Notifiable disease'**
  String get farmerDetailLsNotifiableDisease;

  /// No description provided for @farmerDetailLsTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get farmerDetailLsTreatment;

  /// No description provided for @farmerDetailLsVeterinarianOfficer.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian / officer'**
  String get farmerDetailLsVeterinarianOfficer;

  /// No description provided for @farmerDetailLsLocationDetails.
  ///
  /// In en, this message translates to:
  /// **'Location details'**
  String get farmerDetailLsLocationDetails;

  /// No description provided for @farmerDetailLsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get farmerDetailLsNotes;

  /// No description provided for @farmerDetailLsVaccine.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get farmerDetailLsVaccine;

  /// No description provided for @farmerDetailLsVaccinationDate.
  ///
  /// In en, this message translates to:
  /// **'Vaccination date'**
  String get farmerDetailLsVaccinationDate;

  /// No description provided for @farmerDetailLsNextDueDate.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get farmerDetailLsNextDueDate;

  /// No description provided for @farmerDetailLsBatchLotNumber.
  ///
  /// In en, this message translates to:
  /// **'Batch / lot number'**
  String get farmerDetailLsBatchLotNumber;

  /// No description provided for @farmerDetailLsAdministeredBy.
  ///
  /// In en, this message translates to:
  /// **'Administered by'**
  String get farmerDetailLsAdministeredBy;

  /// No description provided for @farmerDetailLsOldEarTag.
  ///
  /// In en, this message translates to:
  /// **'Old Ear Tag'**
  String get farmerDetailLsOldEarTag;

  /// No description provided for @farmerDetailLsNewEarTag.
  ///
  /// In en, this message translates to:
  /// **'New Ear Tag'**
  String get farmerDetailLsNewEarTag;

  /// No description provided for @farmerDetailLsReasonForReplacement.
  ///
  /// In en, this message translates to:
  /// **'Reason for Replacement'**
  String get farmerDetailLsReasonForReplacement;

  /// No description provided for @farmerDetailLsDateOfRetagging.
  ///
  /// In en, this message translates to:
  /// **'Date of Retagging'**
  String get farmerDetailLsDateOfRetagging;

  /// No description provided for @farmerDetailLsApprovingOfficer.
  ///
  /// In en, this message translates to:
  /// **'Approving Officer'**
  String get farmerDetailLsApprovingOfficer;

  /// No description provided for @farmerDetailLsJustificationNotes.
  ///
  /// In en, this message translates to:
  /// **'Justification Notes'**
  String get farmerDetailLsJustificationNotes;

  /// No description provided for @farmerDetailLsAppliedOn.
  ///
  /// In en, this message translates to:
  /// **'Applied On'**
  String get farmerDetailLsAppliedOn;

  /// No description provided for @farmerDetailLsEventDate.
  ///
  /// In en, this message translates to:
  /// **'Event date'**
  String get farmerDetailLsEventDate;

  /// No description provided for @farmerDetailLsCause.
  ///
  /// In en, this message translates to:
  /// **'Cause'**
  String get farmerDetailLsCause;

  /// No description provided for @farmerDetailLsOffspringCount.
  ///
  /// In en, this message translates to:
  /// **'Offspring count'**
  String get farmerDetailLsOffspringCount;

  /// No description provided for @farmerDetailLsOffspringGender.
  ///
  /// In en, this message translates to:
  /// **'Offspring gender'**
  String get farmerDetailLsOffspringGender;

  /// No description provided for @farmerDetailLsOffspringEarTags.
  ///
  /// In en, this message translates to:
  /// **'Offspring ear tags'**
  String get farmerDetailLsOffspringEarTags;

  /// No description provided for @farmerDetailLsReportingOfficer.
  ///
  /// In en, this message translates to:
  /// **'Reporting officer'**
  String get farmerDetailLsReportingOfficer;

  /// No description provided for @farmerDetailLsBreedingDate.
  ///
  /// In en, this message translates to:
  /// **'Breeding date'**
  String get farmerDetailLsBreedingDate;

  /// No description provided for @farmerDetailLsSireOrSemenId.
  ///
  /// In en, this message translates to:
  /// **'Sire or semen id'**
  String get farmerDetailLsSireOrSemenId;

  /// No description provided for @farmerDetailLsAiTechnician.
  ///
  /// In en, this message translates to:
  /// **'AI technician'**
  String get farmerDetailLsAiTechnician;

  /// No description provided for @farmerDetailLsAiTechnique.
  ///
  /// In en, this message translates to:
  /// **'AI technique'**
  String get farmerDetailLsAiTechnique;

  /// No description provided for @farmerDetailLsSemenBatchNumber.
  ///
  /// In en, this message translates to:
  /// **'Semen batch number'**
  String get farmerDetailLsSemenBatchNumber;

  /// No description provided for @farmerDetailLsExpectedCalvingDate.
  ///
  /// In en, this message translates to:
  /// **'Expected calving date'**
  String get farmerDetailLsExpectedCalvingDate;

  /// No description provided for @farmerDetailLsPregnancyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy confirmed'**
  String get farmerDetailLsPregnancyConfirmed;

  /// No description provided for @farmerDetailLsPregnancyConfirmationDate.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy confirmation date'**
  String get farmerDetailLsPregnancyConfirmationDate;

  /// No description provided for @farmerDetailLsRecordName.
  ///
  /// In en, this message translates to:
  /// **'Record name'**
  String get farmerDetailLsRecordName;

  /// No description provided for @farmerDetailLsBatchId.
  ///
  /// In en, this message translates to:
  /// **'Batch ID'**
  String get farmerDetailLsBatchId;

  /// No description provided for @farmerDetailLsSourceSystem.
  ///
  /// In en, this message translates to:
  /// **'Source System'**
  String get farmerDetailLsSourceSystem;

  /// No description provided for @farmerDetailLsFileName.
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get farmerDetailLsFileName;

  /// No description provided for @farmerDetailLsFileDocument.
  ///
  /// In en, this message translates to:
  /// **'File Document'**
  String get farmerDetailLsFileDocument;

  /// No description provided for @farmerDetailLsTotalRows.
  ///
  /// In en, this message translates to:
  /// **'Total Rows'**
  String get farmerDetailLsTotalRows;

  /// No description provided for @farmerDetailLsSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get farmerDetailLsSucceeded;

  /// No description provided for @farmerDetailLsErrorConflictLog.
  ///
  /// In en, this message translates to:
  /// **'Error / Conflict Log'**
  String get farmerDetailLsErrorConflictLog;

  /// No description provided for @farmerDetailLsProcessedBy.
  ///
  /// In en, this message translates to:
  /// **'Processed By'**
  String get farmerDetailLsProcessedBy;

  /// No description provided for @farmerDetailLsProcessedOn.
  ///
  /// In en, this message translates to:
  /// **'Processed On'**
  String get farmerDetailLsProcessedOn;

  /// No description provided for @farmerDetailLsRelatedModel.
  ///
  /// In en, this message translates to:
  /// **'Related Model'**
  String get farmerDetailLsRelatedModel;

  /// No description provided for @farmerDetailLsRelatedRecord.
  ///
  /// In en, this message translates to:
  /// **'Related Record'**
  String get farmerDetailLsRelatedRecord;

  /// No description provided for @farmerDetailLsUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get farmerDetailLsUser;

  /// No description provided for @farmerDetailLsUserRole.
  ///
  /// In en, this message translates to:
  /// **'User Role'**
  String get farmerDetailLsUserRole;

  /// No description provided for @farmerDetailLsChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get farmerDetailLsChanges;

  /// No description provided for @farmerDetailLsTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get farmerDetailLsTimestamp;

  /// No description provided for @farmerDetailLsIpAddress.
  ///
  /// In en, this message translates to:
  /// **'IP Address'**
  String get farmerDetailLsIpAddress;

  /// No description provided for @farmerDetailLsSessionId.
  ///
  /// In en, this message translates to:
  /// **'Session ID'**
  String get farmerDetailLsSessionId;

  /// No description provided for @grievanceRaise.
  ///
  /// In en, this message translates to:
  /// **'Raise grievance'**
  String get grievanceRaise;

  /// No description provided for @grievanceRaiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Raise a Grievance'**
  String get grievanceRaiseTitle;

  /// No description provided for @grievanceRaiseBody.
  ///
  /// In en, this message translates to:
  /// **'Submitted to the external OAN Grievance Service — triage, re closure happen there.'**
  String get grievanceRaiseBody;

  /// No description provided for @grievanceReopened.
  ///
  /// In en, this message translates to:
  /// **'Reopened'**
  String get grievanceReopened;

  /// No description provided for @grievanceDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get grievanceDuplicates;

  /// No description provided for @grievanceRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get grievanceRejected;

  /// No description provided for @grievanceResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get grievanceResolved;

  /// No description provided for @grievanceAllCount.
  ///
  /// In en, this message translates to:
  /// **'45'**
  String get grievanceAllCount;

  /// No description provided for @grievanceSubmittedCount.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get grievanceSubmittedCount;

  /// No description provided for @grievanceAssignedCount.
  ///
  /// In en, this message translates to:
  /// **'34'**
  String get grievanceAssignedCount;

  /// No description provided for @grievanceReopenedCount.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get grievanceReopenedCount;

  /// No description provided for @grievanceProgressCount.
  ///
  /// In en, this message translates to:
  /// **'5'**
  String get grievanceProgressCount;

  /// No description provided for @grievanceDuplicatesCount.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get grievanceDuplicatesCount;

  /// No description provided for @grievanceRejectedCount.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get grievanceRejectedCount;

  /// No description provided for @grievanceResolvedCount.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get grievanceResolvedCount;

  /// No description provided for @grievanceClosedCount.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get grievanceClosedCount;

  /// No description provided for @grievanceTicketId.
  ///
  /// In en, this message translates to:
  /// **'Ticket ID'**
  String get grievanceTicketId;

  /// No description provided for @grievanceTicketValue.
  ///
  /// In en, this message translates to:
  /// **'0-004-0002-0'**
  String get grievanceTicketValue;

  /// No description provided for @grievancePlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get grievancePlanned;

  /// No description provided for @grievanceDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get grievanceDetails;

  /// No description provided for @grievanceCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get grievanceCategory;

  /// No description provided for @grievanceDetailsValue.
  ///
  /// In en, this message translates to:
  /// **'xxx'**
  String get grievanceDetailsValue;

  /// No description provided for @grievanceLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get grievanceLocation;

  /// No description provided for @grievanceSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get grievanceSubmittedOn;

  /// No description provided for @grievanceAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get grievanceAction;

  /// No description provided for @grievanceUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get grievanceUpload;

  /// No description provided for @grievanceUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload evidence'**
  String get grievanceUploadTitle;

  /// No description provided for @grievanceUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Attach supporting documents to grievance {ticketId}'**
  String grievanceUploadHint(String ticketId);

  /// No description provided for @grievanceEvidenceDocuments.
  ///
  /// In en, this message translates to:
  /// **'Evidence documents'**
  String get grievanceEvidenceDocuments;

  /// No description provided for @grievanceEvidenceCount.
  ///
  /// In en, this message translates to:
  /// **'Evidence documents ({count}/10)'**
  String grievanceEvidenceCount(int count);

  /// No description provided for @grievanceVoiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Voice recording'**
  String get grievanceVoiceRecording;

  /// No description provided for @grievanceVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice grievance'**
  String get grievanceVoiceTitle;

  /// No description provided for @grievanceVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'please listen to the attached audio recording.'**
  String get grievanceVoiceHint;

  /// No description provided for @grievanceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get grievanceDownload;

  /// No description provided for @grievancePlaybackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get grievancePlaybackSpeed;

  /// No description provided for @grievanceReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get grievanceReady;

  /// No description provided for @grievanceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get grievanceOpen;

  /// No description provided for @grievanceRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get grievanceRefresh;

  /// No description provided for @grievanceSavedFile.
  ///
  /// In en, this message translates to:
  /// **'Saved {name}'**
  String grievanceSavedFile(String name);

  /// No description provided for @grievanceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save this file.'**
  String get grievanceSaveFailed;

  /// No description provided for @grievanceOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this file.'**
  String get grievanceOpenFailed;

  /// No description provided for @grievanceUploadAttach.
  ///
  /// In en, this message translates to:
  /// **'Selected documents will be attached to {ticketId} on submission.'**
  String grievanceUploadAttach(String ticketId);

  /// No description provided for @grievanceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get grievanceRemove;

  /// No description provided for @grievanceSubmittedOk.
  ///
  /// In en, this message translates to:
  /// **'Successfully submitted'**
  String get grievanceSubmittedOk;

  /// No description provided for @grievanceStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get grievanceStatusFailed;

  /// No description provided for @grievanceRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed ({count})'**
  String grievanceRetryFailed(int count);

  /// No description provided for @grievanceViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get grievanceViewDetails;

  /// No description provided for @grievanceLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Loan amount is high'**
  String get grievanceLoanTitle;

  /// No description provided for @grievanceMark.
  ///
  /// In en, this message translates to:
  /// **'XXXX'**
  String get grievanceMark;

  /// No description provided for @grievanceSubmittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by'**
  String get grievanceSubmittedBy;

  /// No description provided for @grievanceSlaDue.
  ///
  /// In en, this message translates to:
  /// **'SLA due'**
  String get grievanceSlaDue;

  /// No description provided for @grievanceStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get grievanceStatusLabel;

  /// No description provided for @grievanceBadgeSubmitted.
  ///
  /// In en, this message translates to:
  /// **'submitted'**
  String get grievanceBadgeSubmitted;

  /// No description provided for @grievanceBadgeEscalation.
  ///
  /// In en, this message translates to:
  /// **'escalation'**
  String get grievanceBadgeEscalation;

  /// No description provided for @grievanceBadgePartial.
  ///
  /// In en, this message translates to:
  /// **'Partially resolved'**
  String get grievanceBadgePartial;

  /// No description provided for @grievanceBadgeNote.
  ///
  /// In en, this message translates to:
  /// **'note'**
  String get grievanceBadgeNote;

  /// No description provided for @grievanceActorFarmer.
  ///
  /// In en, this message translates to:
  /// **'sanat Farmer Testest (Indi'**
  String get grievanceActorFarmer;

  /// No description provided for @grievanceActorAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get grievanceActorAdmin;

  /// No description provided for @grievanceActorAlmaz.
  ///
  /// In en, this message translates to:
  /// **'Almaz Worku'**
  String get grievanceActorAlmaz;

  /// No description provided for @grievanceNoteHigh.
  ///
  /// In en, this message translates to:
  /// **'loan amount is high d'**
  String get grievanceNoteHigh;

  /// No description provided for @grievanceNoteEscalated.
  ///
  /// In en, this message translates to:
  /// **'Case escalated to Senior Nod'**
  String get grievanceNoteEscalated;

  /// No description provided for @grievanceNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Action taken: The depar'**
  String get grievanceNoteAction;

  /// No description provided for @grievanceNoteLower.
  ///
  /// In en, this message translates to:
  /// **'loan amount is not higher'**
  String get grievanceNoteLower;

  /// No description provided for @grievanceVisitShort.
  ///
  /// In en, this message translates to:
  /// **'DA-VIS-2026-0000145'**
  String get grievanceVisitShort;

  /// No description provided for @raiseOnBehalf.
  ///
  /// In en, this message translates to:
  /// **'On behalf of a farmer'**
  String get raiseOnBehalf;

  /// No description provided for @raiseForMyself.
  ///
  /// In en, this message translates to:
  /// **'For myself'**
  String get raiseForMyself;

  /// No description provided for @raiseFarmerId.
  ///
  /// In en, this message translates to:
  /// **'Farmer ID'**
  String get raiseFarmerId;

  /// No description provided for @raiseFarmerIdHint.
  ///
  /// In en, this message translates to:
  /// **'FR-...'**
  String get raiseFarmerIdHint;

  /// No description provided for @raiseFarmerIdRule.
  ///
  /// In en, this message translates to:
  /// **'Required, e.g. FR-675618129549.'**
  String get raiseFarmerIdRule;

  /// No description provided for @raiseFromProfile.
  ///
  /// In en, this message translates to:
  /// **'From the farmer\'s profile.'**
  String get raiseFromProfile;

  /// No description provided for @raiseNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get raiseNameHint;

  /// No description provided for @raiseNameRule.
  ///
  /// In en, this message translates to:
  /// **'At least 2 characters.'**
  String get raiseNameRule;

  /// No description provided for @raiseMobileHint.
  ///
  /// In en, this message translates to:
  /// **'09xxxxxxxxx'**
  String get raiseMobileHint;

  /// No description provided for @raiseMobileRule.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian mobile, e.g. 0911234567.'**
  String get raiseMobileRule;

  /// No description provided for @raiseSelectRegion.
  ///
  /// In en, this message translates to:
  /// **'Select region'**
  String get raiseSelectRegion;

  /// No description provided for @raiseSelectZone.
  ///
  /// In en, this message translates to:
  /// **'Select zone'**
  String get raiseSelectZone;

  /// No description provided for @raiseSelectWoreda.
  ///
  /// In en, this message translates to:
  /// **'Select woreda'**
  String get raiseSelectWoreda;

  /// No description provided for @raiseSelectKebele.
  ///
  /// In en, this message translates to:
  /// **'Select kebele'**
  String get raiseSelectKebele;

  /// No description provided for @raiseOutcomeHint.
  ///
  /// In en, this message translates to:
  /// **'What resolution the submitter is seeking'**
  String get raiseOutcomeHint;

  /// No description provided for @raiseRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'Complete every field marked * to enable Submit.'**
  String get raiseRequiredNote;

  /// No description provided for @raiseSubmitterHint.
  ///
  /// In en, this message translates to:
  /// **'09:00AM'**
  String get raiseSubmitterHint;

  /// No description provided for @raiseSubmitterName.
  ///
  /// In en, this message translates to:
  /// **'Submitter name'**
  String get raiseSubmitterName;

  /// No description provided for @raiseMobile.
  ///
  /// In en, this message translates to:
  /// **'Contact mobile'**
  String get raiseMobile;

  /// No description provided for @raiseServiceCategory.
  ///
  /// In en, this message translates to:
  /// **'Service category'**
  String get raiseServiceCategory;

  /// No description provided for @raiseGrievanceType.
  ///
  /// In en, this message translates to:
  /// **'Grievance type'**
  String get raiseGrievanceType;

  /// No description provided for @raiseFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required.'**
  String raiseFieldRequired(String field);

  /// No description provided for @raiseZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get raiseZone;

  /// No description provided for @raiseWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get raiseWoreda;

  /// No description provided for @raiseKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get raiseKebele;

  /// No description provided for @raiseSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get raiseSubject;

  /// No description provided for @raiseSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Short title'**
  String get raiseSubjectHint;

  /// No description provided for @raiseSubjectRule.
  ///
  /// In en, this message translates to:
  /// **'Subject must contain at least 20 characters.'**
  String get raiseSubjectRule;

  /// No description provided for @raiseRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get raiseRecord;

  /// No description provided for @raiseRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get raiseRecording;

  /// No description provided for @raiseStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get raiseStop;

  /// No description provided for @raiseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get raiseDelete;

  /// No description provided for @raiseSelect.
  ///
  /// In en, this message translates to:
  /// **'Select...'**
  String get raiseSelect;

  /// No description provided for @raiseFromRecord.
  ///
  /// In en, this message translates to:
  /// **'From your DA record.'**
  String get raiseFromRecord;

  /// No description provided for @raiseKebeleCode.
  ///
  /// In en, this message translates to:
  /// **'Kebele code'**
  String get raiseKebeleCode;

  /// No description provided for @raiseKebeleName.
  ///
  /// In en, this message translates to:
  /// **'Kebele name'**
  String get raiseKebeleName;

  /// No description provided for @raiseIssueHint.
  ///
  /// In en, this message translates to:
  /// **'What happened, where, and when'**
  String get raiseIssueHint;

  /// No description provided for @raiseVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get raiseVoiceNote;

  /// No description provided for @raiseVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Speak in your own words instead of typing. Officers will listen to the recording and route it to the right department.'**
  String get raiseVoiceHint;

  /// No description provided for @raiseDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional: a voice recording is attached.'**
  String get raiseDescriptionOptional;

  /// No description provided for @grievanceDuplicateOf.
  ///
  /// In en, this message translates to:
  /// **'Duplicate of'**
  String get grievanceDuplicateOf;

  /// No description provided for @grievanceOutsideArea.
  ///
  /// In en, this message translates to:
  /// **'You can\'t view this ticket: it is outside your area.'**
  String get grievanceOutsideArea;

  /// No description provided for @grievanceNotFound.
  ///
  /// In en, this message translates to:
  /// **'This ticket was not found.'**
  String get grievanceNotFound;

  /// No description provided for @grievanceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this grievance.'**
  String get grievanceLoadFailed;

  /// No description provided for @raiseAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get raiseAttachments;

  /// No description provided for @raiseAttachTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach photos, voice recordings, or documents'**
  String get raiseAttachTitle;

  /// No description provided for @raiseAttachRule.
  ///
  /// In en, this message translates to:
  /// **'Max 10 MB · JPG, PNG, PDF, MP3, WAV · Up to 10 files'**
  String get raiseAttachRule;

  /// No description provided for @grievanceFileTypes.
  ///
  /// In en, this message translates to:
  /// **'Use JPG, PNG, PDF, MP3, or WAV.'**
  String get grievanceFileTypes;

  /// No description provided for @raiseBrowseFiles.
  ///
  /// In en, this message translates to:
  /// **'+ Browse Files'**
  String get raiseBrowseFiles;

  /// No description provided for @raiseAttachTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Each file must be 10 MB or smaller.'**
  String get raiseAttachTooLarge;

  /// No description provided for @raiseConsentShare.
  ///
  /// In en, this message translates to:
  /// **'The submitter consents to sharing this grievance with the Grievance Service.'**
  String get raiseConsentShare;

  /// No description provided for @raiseAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Submit anonymously (hide the submitter\'s identity in reports).'**
  String get raiseAnonymous;

  /// No description provided for @rescheduleVisit.
  ///
  /// In en, this message translates to:
  /// **'Reschedule visit'**
  String get rescheduleVisit;

  /// No description provided for @rescheduleDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get rescheduleDate;

  /// No description provided for @rescheduleTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get rescheduleTime;

  /// No description provided for @rescheduleReason.
  ///
  /// In en, this message translates to:
  /// **'Reason of reschedule'**
  String get rescheduleReason;

  /// No description provided for @rescheduleReasonValue.
  ///
  /// In en, this message translates to:
  /// **'XXXXX'**
  String get rescheduleReasonValue;

  /// No description provided for @rescheduleNotice.
  ///
  /// In en, this message translates to:
  /// **'{id} will be notified of the new time by SMS once confirmed.'**
  String rescheduleNotice(String id);

  /// No description provided for @rescheduleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get rescheduleConfirm;

  /// No description provided for @cancelVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Visit'**
  String get cancelVisitTitle;

  /// No description provided for @cancelReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for cancel'**
  String get cancelReason;

  /// No description provided for @cancelRequired.
  ///
  /// In en, this message translates to:
  /// **'Required. Kept on the visit record.'**
  String get cancelRequired;

  /// No description provided for @cancelStays.
  ///
  /// In en, this message translates to:
  /// **'The visit stays in the record as Cancelled. Plan a new visit if it is still needed.'**
  String get cancelStays;

  /// No description provided for @cancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep visit'**
  String get cancelKeep;

  /// No description provided for @cancelVisitAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel visit'**
  String get cancelVisitAction;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'My team'**
  String get teamTitle;

  /// No description provided for @teamAdvisors.
  ///
  /// In en, this message translates to:
  /// **'Advisors'**
  String get teamAdvisors;

  /// No description provided for @teamEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No team members yet'**
  String get teamEmptyTitle;

  /// No description provided for @teamEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'You will see your Kebele colleagues here once the DA Registry lists them in your Woreda.'**
  String get teamEmptyBody;

  /// No description provided for @teamMoaUnit.
  ///
  /// In en, this message translates to:
  /// **'MoA unit'**
  String get teamMoaUnit;

  /// No description provided for @teamRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get teamRegion;

  /// No description provided for @teamContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get teamContact;

  /// No description provided for @teamLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get teamLastUpdated;

  /// No description provided for @teamAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get teamAction;

  /// No description provided for @teamMark.
  ///
  /// In en, this message translates to:
  /// **'xxx'**
  String get teamMark;

  /// No description provided for @teamViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get teamViewDetails;

  /// No description provided for @teamActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get teamActive;

  /// No description provided for @teamExpertise.
  ///
  /// In en, this message translates to:
  /// **'Expertise area'**
  String get teamExpertise;

  /// No description provided for @teamExpertiseValue.
  ///
  /// In en, this message translates to:
  /// **'Livestock health'**
  String get teamExpertiseValue;

  /// No description provided for @teamUnitValue.
  ///
  /// In en, this message translates to:
  /// **'Animal Health Directorate'**
  String get teamUnitValue;

  /// No description provided for @teamRegionValue.
  ///
  /// In en, this message translates to:
  /// **'Oromia'**
  String get teamRegionValue;

  /// No description provided for @teamKebele.
  ///
  /// In en, this message translates to:
  /// **'Kebele'**
  String get teamKebele;

  /// No description provided for @teamWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get teamWoreda;

  /// No description provided for @teamWoredaValue.
  ///
  /// In en, this message translates to:
  /// **'Ambo'**
  String get teamWoredaValue;

  /// No description provided for @teamStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get teamStatus;

  /// No description provided for @teamStatusValue.
  ///
  /// In en, this message translates to:
  /// **'Active • available in directory'**
  String get teamStatusValue;

  /// No description provided for @teamLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update'**
  String get teamLastUpdate;

  /// No description provided for @teamLastUpdateValue.
  ///
  /// In en, this message translates to:
  /// **'11 Sep 2026, 10:15 EAT'**
  String get teamLastUpdateValue;

  /// No description provided for @teamContactChannels.
  ///
  /// In en, this message translates to:
  /// **'Contact Channels'**
  String get teamContactChannels;

  /// No description provided for @teamPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get teamPhone;

  /// No description provided for @teamPhoneValue.
  ///
  /// In en, this message translates to:
  /// **'+251 91 245 6630'**
  String get teamPhoneValue;

  /// No description provided for @teamEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get teamEmail;

  /// No description provided for @teamAvailability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get teamAvailability;

  /// No description provided for @teamEmailValue.
  ///
  /// In en, this message translates to:
  /// **'getachew.t@moa.gov.et'**
  String get teamEmailValue;

  /// No description provided for @teamCall.
  ///
  /// In en, this message translates to:
  /// **'Call advisor'**
  String get teamCall;

  /// No description provided for @teamEmailAction.
  ///
  /// In en, this message translates to:
  /// **'Email advisor'**
  String get teamEmailAction;

  /// No description provided for @teamAbout.
  ///
  /// In en, this message translates to:
  /// **'About This Directory'**
  String get teamAbout;

  /// No description provided for @teamAboutBody.
  ///
  /// In en, this message translates to:
  /// **'DAs can reference the expert\'s specialism and geographic coverage. Records are maintained outside this DA view; this is neither the DA registry nor a MoA staff HR record.'**
  String get teamAboutBody;

  /// No description provided for @teamInitials.
  ///
  /// In en, this message translates to:
  /// **'TA'**
  String get teamInitials;

  /// No description provided for @teamAdvisorName.
  ///
  /// In en, this message translates to:
  /// **'Dr. Alemayehu Bekele'**
  String get teamAdvisorName;

  /// No description provided for @teamAdvisorCode.
  ///
  /// In en, this message translates to:
  /// **'ADV-0101'**
  String get teamAdvisorCode;

  /// No description provided for @teamCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop protection'**
  String get teamCrop;

  /// No description provided for @teamSoil.
  ///
  /// In en, this message translates to:
  /// **'Soil fertility'**
  String get teamSoil;

  /// No description provided for @teamLivestock.
  ///
  /// In en, this message translates to:
  /// **'Livestock health'**
  String get teamLivestock;

  /// No description provided for @teamIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get teamIrrigation;

  /// No description provided for @teamHorticulture.
  ///
  /// In en, this message translates to:
  /// **'Horticulture'**
  String get teamHorticulture;

  /// No description provided for @advisorAllSpecialisations.
  ///
  /// In en, this message translates to:
  /// **'All Specialisations'**
  String get advisorAllSpecialisations;

  /// No description provided for @advisorAllSpecialisationsMenu.
  ///
  /// In en, this message translates to:
  /// **'All specialisations'**
  String get advisorAllSpecialisationsMenu;

  /// No description provided for @advisorAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All Status'**
  String get advisorAllStatus;

  /// No description provided for @advisorSearchSpecialisation.
  ///
  /// In en, this message translates to:
  /// **'Search specialisation...'**
  String get advisorSearchSpecialisation;

  /// No description provided for @advisorSearchStatus.
  ///
  /// In en, this message translates to:
  /// **'Search status...'**
  String get advisorSearchStatus;

  /// No description provided for @advisorResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get advisorResetFilters;

  /// No description provided for @advisorApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get advisorApplyFilters;

  /// No description provided for @advisorOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On leave'**
  String get advisorOnLeave;

  /// No description provided for @advisorAllWoredas.
  ///
  /// In en, this message translates to:
  /// **'All woredas'**
  String get advisorAllWoredas;

  /// No description provided for @advisorSearchWoreda.
  ///
  /// In en, this message translates to:
  /// **'Search woreda...'**
  String get advisorSearchWoreda;

  /// No description provided for @visitsStatusComplete.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get visitsStatusComplete;

  /// No description provided for @visitsAllKebele.
  ///
  /// In en, this message translates to:
  /// **'All kebeles'**
  String get visitsAllKebele;

  /// No description provided for @visitsSearchKebele.
  ///
  /// In en, this message translates to:
  /// **'Search kebele...'**
  String get visitsSearchKebele;

  /// No description provided for @visitsCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get visitsCrop;

  /// No description provided for @visitsAllCrop.
  ///
  /// In en, this message translates to:
  /// **'All crops'**
  String get visitsAllCrop;

  /// No description provided for @visitsSearchCrop.
  ///
  /// In en, this message translates to:
  /// **'Search crop...'**
  String get visitsSearchCrop;

  /// No description provided for @visitsAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get visitsAllStatus;

  /// No description provided for @visitsSearchStatus.
  ///
  /// In en, this message translates to:
  /// **'Search status...'**
  String get visitsSearchStatus;

  /// No description provided for @visitsDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get visitsDateRange;

  /// No description provided for @visitsDateFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get visitsDateFrom;

  /// No description provided for @visitsDateTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get visitsDateTo;

  /// No description provided for @visitsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get visitsYesterday;

  /// No description provided for @visitsLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get visitsLast7Days;

  /// No description provided for @visitsLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get visitsLast30Days;

  /// No description provided for @notifUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifUnread;

  /// No description provided for @notifMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notifMarkAllRead;

  /// No description provided for @notifSectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notifSectionToday;

  /// No description provided for @notifSectionEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notifSectionEarlier;

  /// No description provided for @notifLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get notifLoadMore;

  /// No description provided for @notifViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all Notifications'**
  String get notifViewAll;

  /// No description provided for @notifLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get notifLast7;

  /// No description provided for @notifLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get notifLast30;

  /// No description provided for @notifAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get notifAnyTime;

  /// No description provided for @notifIntro.
  ///
  /// In en, this message translates to:
  /// **'Broadcasts, approvals, and updates from your work.'**
  String get notifIntro;

  /// No description provided for @notifSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notifications here ...'**
  String get notifSearchHint;

  /// No description provided for @notifAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get notifAllTypes;

  /// No description provided for @notifSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} · {unread} unread'**
  String notifSummary(int count, int unread);

  /// No description provided for @notifJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notifJustNow;

  /// No description provided for @notifMinuteAgo.
  ///
  /// In en, this message translates to:
  /// **'1 minute ago'**
  String get notifMinuteAgo;

  /// No description provided for @notifMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes ago'**
  String notifMinutesAgo(int count);

  /// No description provided for @notifHourAgo.
  ///
  /// In en, this message translates to:
  /// **'1 hour ago'**
  String get notifHourAgo;

  /// No description provided for @notifHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hours ago'**
  String notifHoursAgo(int count);

  /// No description provided for @profileSubmittedAt.
  ///
  /// In en, this message translates to:
  /// **'Submitted {when}'**
  String profileSubmittedAt(String when);

  /// No description provided for @profileCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get profileCurrentValue;

  /// No description provided for @profileRequestedValue.
  ///
  /// In en, this message translates to:
  /// **'Requested value'**
  String get profileRequestedValue;

  /// No description provided for @profileSubmissionReason.
  ///
  /// In en, this message translates to:
  /// **'Submission reason'**
  String get profileSubmissionReason;

  /// No description provided for @profileDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get profileDecision;

  /// No description provided for @profileRegistryStatus.
  ///
  /// In en, this message translates to:
  /// **'Registry status'**
  String get profileRegistryStatus;

  /// No description provided for @profileWaitingDecision.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a decision'**
  String get profileWaitingDecision;

  /// No description provided for @profileQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get profileQualification;

  /// No description provided for @profileFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get profileFamilyMember;

  /// No description provided for @requestPortalAccess.
  ///
  /// In en, this message translates to:
  /// **'Request Portal Access'**
  String get requestPortalAccess;

  /// No description provided for @requestPortalAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Woreda or regional administrator will create or restore your account.'**
  String get requestPortalAccessSubtitle;

  /// No description provided for @portalFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get portalFullNameHint;

  /// No description provided for @portalEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get portalEmailHint;

  /// No description provided for @woredaOffice.
  ///
  /// In en, this message translates to:
  /// **'Woreda / office'**
  String get woredaOffice;

  /// No description provided for @woredaOfficeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bako Tibe Woreda Agriculture Office'**
  String get woredaOfficeHint;

  /// No description provided for @woredaOfficeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the woreda or office.'**
  String get woredaOfficeRequired;

  /// No description provided for @requestMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get requestMessage;

  /// No description provided for @requestMessageHelp.
  ///
  /// In en, this message translates to:
  /// **'Your role (DA, supervisor...) and DA-ID if you have one.'**
  String get requestMessageHelp;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your username and we\'ll send you a one-time code.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordOtpLead.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent and choose a new password.'**
  String get forgotPasswordOtpLead;

  /// No description provided for @forgotCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {username}, a code has been sent to its registered phone number.'**
  String forgotCodeSent(String username);

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @passwordResetMin.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordResetMin;

  /// No description provided for @passwordChangedDone.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed.'**
  String get passwordChangedDone;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get passwordUpdated;

  /// No description provided for @signInWithNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your new password.'**
  String get signInWithNewPassword;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired OTP'**
  String get invalidOtp;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get usernameHint;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username.'**
  String get usernameRequired;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @rememberPasswordLead.
  ///
  /// In en, this message translates to:
  /// **'Remember your password?'**
  String get rememberPasswordLead;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @profileSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Language, contrast, notifications, and account.'**
  String get profileSettingsBody;

  /// No description provided for @listEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get listEmptyTitle;

  /// No description provided for @listEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show here yet.'**
  String get listEmptyMessage;

  /// No description provided for @todaysVisitsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No visits today'**
  String get todaysVisitsEmptyTitle;

  /// No description provided for @todaysVisitsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Visits scheduled for today will appear here.'**
  String get todaysVisitsEmptyMessage;

  /// No description provided for @priorityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No priority farmers'**
  String get priorityEmptyTitle;

  /// No description provided for @priorityEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Farmers flagged for attention will appear here.'**
  String get priorityEmptyMessage;

  /// No description provided for @advisorsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No advisors yet'**
  String get advisorsEmptyTitle;

  /// No description provided for @advisorsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Advisors in your area will appear here.'**
  String get advisorsEmptyMessage;

  /// No description provided for @applicationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No applications yet'**
  String get applicationsEmptyTitle;

  /// No description provided for @applicationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Credit applications will appear here.'**
  String get applicationsEmptyMessage;

  /// No description provided for @loansEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No loan offers'**
  String get loansEmptyTitle;

  /// No description provided for @loansEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Available loan products will appear here.'**
  String get loansEmptyMessage;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Items you add will appear here.'**
  String get cartEmptyMessage;

  /// No description provided for @syncEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting to sync'**
  String get syncEmptyTitle;

  /// No description provided for @syncEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Offline captures will appear here until they sync.'**
  String get syncEmptyMessage;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No resources yet'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Knowledge articles and videos will appear here.'**
  String get libraryEmptyMessage;

  /// No description provided for @grievanceQueueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No grievances yet'**
  String get grievanceQueueEmptyTitle;

  /// No description provided for @grievanceQueueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Grievances you raise show up here.'**
  String get grievanceQueueEmptyMessage;

  /// No description provided for @planFarmerEmpty.
  ///
  /// In en, this message translates to:
  /// **'Select a farmer to plan this visit.'**
  String get planFarmerEmpty;

  /// No description provided for @grievanceAllKebele.
  ///
  /// In en, this message translates to:
  /// **'All Kebele'**
  String get grievanceAllKebele;

  /// No description provided for @grievanceAllCrop.
  ///
  /// In en, this message translates to:
  /// **'All Crop'**
  String get grievanceAllCrop;

  /// No description provided for @grievanceAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All Status'**
  String get grievanceAllStatus;

  /// No description provided for @grievanceAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get grievanceAllCategories;

  /// No description provided for @grievanceAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get grievanceAllStatuses;

  /// No description provided for @grievanceDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get grievanceDateRange;

  /// No description provided for @grievanceClearDates.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get grievanceClearDates;

  /// No description provided for @grievanceFromDate.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get grievanceFromDate;

  /// No description provided for @grievanceToDate.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get grievanceToDate;

  /// No description provided for @grievanceLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get grievanceLast7Days;

  /// No description provided for @grievanceLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days'**
  String get grievanceLast30Days;

  /// No description provided for @raiseYourArea.
  ///
  /// In en, this message translates to:
  /// **'Your area (from your account): {area}'**
  String raiseYourArea(String area);

  /// No description provided for @grievanceSubmitSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Submitted to the Grievance Service'**
  String get grievanceSubmitSuccessTitle;

  /// No description provided for @grievanceSubmitSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'External case ID {ticket}. Status is sourced from the Grievance Service; the submitter is notified on every change.'**
  String grievanceSubmitSuccessBody(String ticket);

  /// No description provided for @beneficiariesAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Model farmer added'**
  String get beneficiariesAddedTitle;

  /// No description provided for @beneficiariesAddedBody.
  ///
  /// In en, this message translates to:
  /// **'{count} farmer(s) added to the selected package.'**
  String beneficiariesAddedBody(int count);

  /// No description provided for @familyMemberAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Family member added'**
  String get familyMemberAddedTitle;

  /// No description provided for @familyMemberAddedBody.
  ///
  /// In en, this message translates to:
  /// **'The family member was added and sent for approval.'**
  String get familyMemberAddedBody;

  /// No description provided for @certificateAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate added'**
  String get certificateAddedTitle;

  /// No description provided for @certificateAddedBody.
  ///
  /// In en, this message translates to:
  /// **'The certificate was added and sent for approval.'**
  String get certificateAddedBody;

  /// No description provided for @raiseFarmerName.
  ///
  /// In en, this message translates to:
  /// **'Farmer name'**
  String get raiseFarmerName;

  /// No description provided for @raiseFarmerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, Farmer-ID or phone'**
  String get raiseFarmerSearchHint;

  /// No description provided for @cropChooseLand.
  ///
  /// In en, this message translates to:
  /// **'Choose a land'**
  String get cropChooseLand;

  /// No description provided for @cropUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get cropUseLocation;

  /// No description provided for @cropUpdateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update to my location'**
  String get cropUpdateLocation;

  /// No description provided for @cropClearLocation.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get cropClearLocation;

  /// No description provided for @cropLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Stand at the crop and use the device\'s location.'**
  String get cropLocationHint;

  /// No description provided for @cropSurveySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit Crop Sown Survey'**
  String get cropSurveySubmit;

  /// No description provided for @grievanceNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Grievance not submitted'**
  String get grievanceNotSubmitted;

  /// No description provided for @grievanceNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get grievanceNetworkError;

  /// No description provided for @grievanceSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get grievanceSessionEnded;

  /// No description provided for @grievanceSubmitTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Could not submit the grievance. Please try again.'**
  String get grievanceSubmitTryAgain;

  /// No description provided for @grievanceSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get grievanceSubmitting;

  /// No description provided for @grievanceCategoriesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Categories unavailable'**
  String get grievanceCategoriesUnavailable;

  /// No description provided for @grievanceCategoriesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the grievance categories.'**
  String get grievanceCategoriesFailed;

  /// No description provided for @grievanceQueuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Queued for the Grievance Service'**
  String get grievanceQueuedTitle;

  /// No description provided for @grievanceQueuedReason.
  ///
  /// In en, this message translates to:
  /// **'The Grievance Service is temporarily unavailable.'**
  String get grievanceQueuedReason;

  /// No description provided for @grievanceQueuedBody.
  ///
  /// In en, this message translates to:
  /// **'{reason} It is forwarded automatically; the external case ID is assigned then.'**
  String grievanceQueuedBody(String reason);

  /// No description provided for @grievanceQueuedReference.
  ///
  /// In en, this message translates to:
  /// **'queued'**
  String get grievanceQueuedReference;

  /// No description provided for @grievanceReference.
  ///
  /// In en, this message translates to:
  /// **'Reference: {reference}'**
  String grievanceReference(String reference);

  /// No description provided for @grievancePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Your status PIN'**
  String get grievancePinTitle;

  /// No description provided for @grievancePinHint.
  ///
  /// In en, this message translates to:
  /// **'Keep this PIN private. You’ll get a link by SMS or email; open it and enter this PIN to view your grievance.'**
  String get grievancePinHint;

  /// No description provided for @grievancePinLabel.
  ///
  /// In en, this message translates to:
  /// **'Status PIN {digits}'**
  String grievancePinLabel(String digits);

  /// No description provided for @raiseDescriptionMin.
  ///
  /// In en, this message translates to:
  /// **'Description must contain at least {count} characters.'**
  String raiseDescriptionMin(int count);

  /// No description provided for @raiseNameFromRecord.
  ///
  /// In en, this message translates to:
  /// **'Your name, from your DA record.'**
  String get raiseNameFromRecord;

  /// No description provided for @raiseEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get raiseEmail;

  /// No description provided for @raiseEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.org'**
  String get raiseEmailHint;

  /// No description provided for @raiseEmailRule.
  ///
  /// In en, this message translates to:
  /// **'Optional.'**
  String get raiseEmailRule;

  /// No description provided for @raiseEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address, e.g. name@example.org.'**
  String get raiseEmailInvalid;

  /// No description provided for @raiseRegionFirst.
  ///
  /// In en, this message translates to:
  /// **'Select the region first'**
  String get raiseRegionFirst;

  /// No description provided for @raiseZoneFirst.
  ///
  /// In en, this message translates to:
  /// **'Select the zone first'**
  String get raiseZoneFirst;

  /// No description provided for @raiseWoredaFirst.
  ///
  /// In en, this message translates to:
  /// **'Select the woreda first'**
  String get raiseWoredaFirst;

  /// No description provided for @raiseNoRegion.
  ///
  /// In en, this message translates to:
  /// **'No region found'**
  String get raiseNoRegion;

  /// No description provided for @raiseNoZone.
  ///
  /// In en, this message translates to:
  /// **'No zone found'**
  String get raiseNoZone;

  /// No description provided for @raiseNoWoreda.
  ///
  /// In en, this message translates to:
  /// **'No woreda found'**
  String get raiseNoWoreda;

  /// No description provided for @raiseNoKebele.
  ///
  /// In en, this message translates to:
  /// **'No kebele found'**
  String get raiseNoKebele;

  /// No description provided for @raiseAreasFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the areas. Please try again.'**
  String get raiseAreasFailed;

  /// No description provided for @grievanceListFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load grievances'**
  String get grievanceListFailed;

  /// No description provided for @grievanceServiceSilent.
  ///
  /// In en, this message translates to:
  /// **'The Grievance Service did not answer. Try again shortly.'**
  String get grievanceServiceSilent;

  /// No description provided for @grievanceNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No grievances match the selected filters'**
  String get grievanceNoMatchTitle;

  /// No description provided for @grievanceNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Clear a filter or try a different search.'**
  String get grievanceNoMatchMessage;

  /// No description provided for @grievanceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Ticket ID, Subject, Submitter, Farmer-ID…'**
  String get grievanceSearchHint;

  /// No description provided for @grievanceServiceUp.
  ///
  /// In en, this message translates to:
  /// **'Grievance Service is Up. Raise a Grievance'**
  String get grievanceServiceUp;

  /// No description provided for @grievanceServiceDown.
  ///
  /// In en, this message translates to:
  /// **'Currently, Grievance Service is down'**
  String get grievanceServiceDown;

  /// No description provided for @grievanceApiSynced.
  ///
  /// In en, this message translates to:
  /// **'API: Synced · {time}'**
  String grievanceApiSynced(String time);

  /// No description provided for @grievanceSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get grievanceSyncing;

  /// No description provided for @grievanceAllLocations.
  ///
  /// In en, this message translates to:
  /// **'All Locations'**
  String get grievanceAllLocations;

  /// No description provided for @grievanceFarmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get grievanceFarmer;

  /// No description provided for @grievanceScanBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get grievanceScanBlocked;

  /// No description provided for @grievanceScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning'**
  String get grievanceScanning;

  /// No description provided for @grievanceFileInfected.
  ///
  /// In en, this message translates to:
  /// **'Failed the virus scan and cannot be opened.'**
  String get grievanceFileInfected;

  /// No description provided for @grievanceFileScanning.
  ///
  /// In en, this message translates to:
  /// **'Being scanned for viruses. Refresh in a moment.'**
  String get grievanceFileScanning;

  /// No description provided for @grievanceVoiceInfected.
  ///
  /// In en, this message translates to:
  /// **'Failed the virus scan and cannot be played.'**
  String get grievanceVoiceInfected;

  /// No description provided for @grievanceVoiceScanning.
  ///
  /// In en, this message translates to:
  /// **'Being scanned for viruses. Open the grievance again in a moment.'**
  String get grievanceVoiceScanning;

  /// No description provided for @grievanceNoEvidence.
  ///
  /// In en, this message translates to:
  /// **'No evidence documents on this grievance.'**
  String get grievanceNoEvidence;

  /// No description provided for @grievanceEvidenceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the evidence documents.'**
  String get grievanceEvidenceFailed;

  /// No description provided for @grievanceServiceName.
  ///
  /// In en, this message translates to:
  /// **'Grievance Service'**
  String get grievanceServiceName;

  /// No description provided for @grievanceResolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get grievanceResolution;

  /// No description provided for @grievanceInternalNote.
  ///
  /// In en, this message translates to:
  /// **'Internal note'**
  String get grievanceInternalNote;

  /// No description provided for @grievanceRemark.
  ///
  /// In en, this message translates to:
  /// **'Remark: “{text}”'**
  String grievanceRemark(String text);

  /// No description provided for @grievanceUploadPick.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose documents'**
  String get grievanceUploadPick;

  /// No description provided for @grievanceUploadPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Find a grievance to upload documents'**
  String get grievanceUploadPickFirst;

  /// No description provided for @grievanceUploadLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Document limit reached'**
  String get grievanceUploadLimitReached;

  /// No description provided for @grievanceUploadRule.
  ///
  /// In en, this message translates to:
  /// **'PDF, PNG, JPG, MP3 Audio · Up to 10 documents a grievance · 10 MB per document'**
  String get grievanceUploadRule;

  /// No description provided for @grievanceUploadHas.
  ///
  /// In en, this message translates to:
  /// **'This grievance already has {count, plural, =1{1 document} other{{count} documents}}.'**
  String grievanceUploadHas(int count);

  /// No description provided for @grievanceUploadCanAdd.
  ///
  /// In en, this message translates to:
  /// **'You can add {count, plural, =1{1 more document} other{{count} more documents}}.'**
  String grievanceUploadCanAdd(int count);

  /// No description provided for @grievanceUploadAtLimit.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit of 10 documents.'**
  String get grievanceUploadAtLimit;

  /// No description provided for @grievanceUploadMaxSize.
  ///
  /// In en, this message translates to:
  /// **'Each document must be 10 MB or smaller.'**
  String get grievanceUploadMaxSize;

  /// No description provided for @grievanceUploadAttachLater.
  ///
  /// In en, this message translates to:
  /// **'Documents will be attached to the grievance when you submit.'**
  String get grievanceUploadAttachLater;

  /// No description provided for @grievanceSkipEmpty.
  ///
  /// In en, this message translates to:
  /// **'{name}: the file is empty'**
  String grievanceSkipEmpty(String name);

  /// No description provided for @grievanceSkipLarge.
  ///
  /// In en, this message translates to:
  /// **'{name}: larger than 10 MB'**
  String grievanceSkipLarge(String name);

  /// No description provided for @grievanceSkipSelected.
  ///
  /// In en, this message translates to:
  /// **'{name}: already selected'**
  String grievanceSkipSelected(String name);

  /// No description provided for @grievanceSkipLimit.
  ///
  /// In en, this message translates to:
  /// **'{name}: limit of 10 documents reached'**
  String grievanceSkipLimit(String name);

  /// No description provided for @grievanceSkipType.
  ///
  /// In en, this message translates to:
  /// **'{name}: file type not allowed (PDF, PNG, JPG, MP3 Audio only)'**
  String grievanceSkipType(String name);

  /// No description provided for @grievanceSelectedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Selected documents ({count}/{limit})'**
  String grievanceSelectedDocuments(int count, int limit);

  /// No description provided for @grievanceReadyToSubmit.
  ///
  /// In en, this message translates to:
  /// **'{size} · Ready to submit'**
  String grievanceReadyToSubmit(String size);

  /// No description provided for @grievanceSelectOne.
  ///
  /// In en, this message translates to:
  /// **'Select at least one document to submit.'**
  String get grievanceSelectOne;

  /// No description provided for @grievanceSavedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents on this grievance'**
  String get grievanceSavedDocuments;

  /// No description provided for @grievanceNotAttached.
  ///
  /// In en, this message translates to:
  /// **'The document was not attached. Try again.'**
  String get grievanceNotAttached;

  /// No description provided for @grievanceFailedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 document} other{{count} documents}} failed to upload. See the reason on each, then retry.'**
  String grievanceFailedCount(int count);

  /// No description provided for @grievanceEachScanned.
  ///
  /// In en, this message translates to:
  /// **'Each is scanned for viruses and can be opened from the grievance once the scan is complete.'**
  String get grievanceEachScanned;

  /// No description provided for @grievanceRetrySaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The 1 document uploaded is saved.} other{The {count} documents uploaded are saved.}}'**
  String grievanceRetrySaved(int count);

  /// No description provided for @grievanceRetryOnly.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Retrying will only resend the failed document; uploaded documents will not be duplicated.} other{Retrying will only resend the failed documents; uploaded documents will not be duplicated.}}'**
  String grievanceRetryOnly(int count);

  /// No description provided for @visitEvidenceNotFound.
  ///
  /// In en, this message translates to:
  /// **'No grievance found with ID {id}.'**
  String visitEvidenceNotFound(String id);

  /// No description provided for @visitEvidenceSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not search the grievance. Please try again.'**
  String get visitEvidenceSearchFailed;

  /// No description provided for @visitEvidencePickFirst.
  ///
  /// In en, this message translates to:
  /// **'Search a valid Grievance ID before submitting.'**
  String get visitEvidencePickFirst;

  /// No description provided for @grievanceOneLocation.
  ///
  /// In en, this message translates to:
  /// **'One location at a time.'**
  String get grievanceOneLocation;

  /// No description provided for @grievanceSubmitter.
  ///
  /// In en, this message translates to:
  /// **'Submitter'**
  String get grievanceSubmitter;

  /// No description provided for @grievanceEvidenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Evidence documents'**
  String get grievanceEvidenceTitle;

  /// No description provided for @cropSurveySubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit Crop Sown Survey for {name}?'**
  String cropSurveySubmitTitle(String name);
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
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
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
