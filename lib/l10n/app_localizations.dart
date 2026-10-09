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
  /// **'Welcome back, Abebe'**
  String get welcomeBack;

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
  /// **'Alerts'**
  String get weatherAlerts;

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
  /// **'7-Day Forecast'**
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

  /// No description provided for @severityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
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
  /// **'Land Size'**
  String get landSize;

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
  /// **'Farming tools & information'**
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
  /// **'Dairy, Beekeeping, Fish Farming'**
  String get livestockFaqSubtitle;

  /// No description provided for @pestFaqSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo to identify pests'**
  String get pestFaqSubtitle;

  /// No description provided for @marketplaces.
  ///
  /// In en, this message translates to:
  /// **'Marketplaces'**
  String get marketplaces;

  /// No description provided for @marketplacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'By region, woreda & market'**
  String get marketplacesSubtitle;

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
