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
  /// **'Id'**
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
  /// **'Manage your password'**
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
  /// **'JPG, PNG, PDF or MP3 up to 10MB each · up to 10 files'**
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
  /// **'The grievance could not be submitted. Try again.'**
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
  /// **'you@example.com'**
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
  /// **'Welcome back !'**
  String get farmerSignIn;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to access your farm services, market prices, and more.'**
  String get signInSubtitle;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Password reset for this email stays on this phone until mail is available.'**
  String get forgotPasswordMessage;

  /// No description provided for @continueToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue to Sign In'**
  String get continueToSignIn;

  /// No description provided for @newToOan.
  ///
  /// In en, this message translates to:
  /// **'New to OAN?'**
  String get newToOan;

  /// No description provided for @registerAccount.
  ///
  /// In en, this message translates to:
  /// **'Register account'**
  String get registerAccount;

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
