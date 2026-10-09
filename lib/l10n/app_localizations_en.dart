// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Open Agri Net';

  @override
  String get homeTitle => 'Farm records';

  @override
  String get emptyRecords =>
      'No records yet. Everything you add stays on this device and works with no connection.';

  @override
  String get addRecord => 'Add record';

  @override
  String get noteHint => 'Crop or field note';

  @override
  String get save => 'Save';

  @override
  String get savedLocally => 'Saved on this device';

  @override
  String get pendingSync => 'Waiting to sync';

  @override
  String pendingCount(int count) {
    return '$count waiting to sync';
  }

  @override
  String get syncing => 'Syncing';

  @override
  String get synced => 'Synced';

  @override
  String get offlineStatus => 'Offline. Every feature still works.';

  @override
  String get onlineStatus => 'Online. Sync runs in the background.';

  @override
  String get syncFailed => 'Sync paused. Records stay saved on this device.';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get amharic => 'Amharic';

  @override
  String get englishShort => 'EN';

  @override
  String get amharicShort => 'አማ';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get storageError =>
      'Local storage could not be opened. Restart the app and try again.';

  @override
  String get noteRequired => 'Enter a note before saving.';

  @override
  String get noteTooLong => 'Notes are limited to 500 characters.';

  @override
  String get savedOnDevice => 'Saved on this device';

  @override
  String get awaitingSync => 'Waiting to sync';

  @override
  String get syncingState => 'Syncing';

  @override
  String get syncedValidated => 'Synced';

  @override
  String get needsCorrection => 'Needs correction';

  @override
  String get conflictNeedsReview => 'Conflict needs review';

  @override
  String get keepMine => 'Keep mine';

  @override
  String get keepServer => 'Keep server';

  @override
  String get merge => 'Merge';

  @override
  String get brandTitle => 'Ethiopia OAN';

  @override
  String get welcomeBack => 'Welcome back, Abebe';

  @override
  String get woredaLine => 'Woreda: Akaki Kality, Addis Ababa';

  @override
  String get liveWeather => 'LIVE WEATHER';

  @override
  String get weatherClock => '09:20 PM';

  @override
  String get weatherCity => 'Addis Ababa';

  @override
  String get weatherTemp => '18°C';

  @override
  String get weatherCondition => 'Partly Cloudy';

  @override
  String get humidityLine => 'Humidity: 40%';

  @override
  String get rainChanceLine => 'Rain: 0%';

  @override
  String get quickActions => 'Services';

  @override
  String get weatherForecast => 'Weather Forecast';

  @override
  String get pestId => 'Pest ID';

  @override
  String get marketAction => 'Market';

  @override
  String get assistantAction => 'Assistant';

  @override
  String get dataConsents => 'Data Consents';

  @override
  String get grievances => 'Grievances';

  @override
  String get library => 'Library';

  @override
  String get settings => 'Settings';

  @override
  String get reviewDataSharing => 'Review your data sharing settings';

  @override
  String get checkCreditEligibility => 'Check your credit eligibility';

  @override
  String get trendingPrices => 'Trending Prices';

  @override
  String get viewAll => 'View All';

  @override
  String get priceUnit => 'ETB/qt';

  @override
  String get priceTeffTitle => 'Teff';

  @override
  String get priceTeffSubtitle => 'White · Addis Ababa (NMIS)';

  @override
  String get priceTeffAmount => '7,800';

  @override
  String get priceTeffChange => '+2.4%';

  @override
  String get priceMaizeTitle => 'Maize';

  @override
  String get priceMaizeSubtitle => 'White · Adama';

  @override
  String get priceMaizeAmount => '3,150';

  @override
  String get priceMaizeChange => '-1.1%';

  @override
  String get priceWheatTitle => 'Wheat';

  @override
  String get priceWheatSubtitle => 'Bread · Bahir Dar';

  @override
  String get priceWheatAmount => '4,600';

  @override
  String get priceWheatChange => '+0.8%';

  @override
  String get navHome => 'Home';

  @override
  String get navCredit => 'Credit';

  @override
  String get navMarket => 'Market';

  @override
  String get navFaq => 'FAQ';

  @override
  String get navMore => 'More';

  @override
  String get weatherAlerts => 'Alerts';

  @override
  String get searchCities => 'Search 30 cities...';

  @override
  String get noCitiesFound => 'No cities found';

  @override
  String get sevenDayForecast => '7-Day Forecast';

  @override
  String get humidityLabel => 'Humidity';

  @override
  String get rainLabel => 'Rain';

  @override
  String updatedMinutesAgo(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String get weatherLoadError => 'Weather could not be loaded.';

  @override
  String get retry => 'Retry';

  @override
  String get activeAdvisories => 'Active advisories';

  @override
  String get alertsFooter =>
      'Advisories are sourced from the National Meteorology Agency.';

  @override
  String get severityHigh => 'High';

  @override
  String get severityMedium => 'Medium';

  @override
  String get severityLow => 'Low';

  @override
  String get notifications => 'Notifications';

  @override
  String get profile => 'Profile';

  @override
  String get brandMark => 'oan';

  @override
  String get farmerName => 'Abebe Kebede';

  @override
  String get farmerPlace => 'Akaki Kality, Addis Ababa';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get myProfile => 'My Profile';

  @override
  String get about => 'About';

  @override
  String get logOut => 'Log Out';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get faydaId => 'Fayda ID';

  @override
  String get faydaIdValue => 'FY-2026-XXXX';

  @override
  String get landSize => 'Land Size';

  @override
  String get cropsGrown => 'Crops Grown';

  @override
  String get livestockOwned => 'Livestock Owned';

  @override
  String get hectareUnit => 'ha';

  @override
  String get tapToChangePhoto => 'Tap to change photo';

  @override
  String get fullName => 'Full name';

  @override
  String get profileLocation => 'Location';

  @override
  String get landSizeHa => 'Land size (ha)';

  @override
  String get crops => 'Crops';

  @override
  String get livestock => 'Livestock';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String get preferences => 'Preferences';

  @override
  String get highContrast => 'High contrast';

  @override
  String get highContrastHint => 'Improve text visibility';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get darkModeHint => 'Easier on the eyes at night';

  @override
  String get notificationsHint => 'Weather, prices & scheme alerts';

  @override
  String get dataAndAccount => 'Data & account';

  @override
  String get exportMyData => 'Export my data';

  @override
  String get exportMyDataHint => 'Download a copy of your records';

  @override
  String get aboutApp => 'About OpenAgriNet';

  @override
  String get aboutTagline => 'Ethiopia Farmer Platform';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBody =>
      'OpenAgriNet connects Ethiopian farmers with weather, markets, credit, advisory and grievance services.';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get licenses => 'Licenses';

  @override
  String get cropTeff => 'Teff';

  @override
  String get cropMaize => 'Maize';

  @override
  String get cropWheat => 'Wheat';

  @override
  String get cropSorghum => 'Sorghum';

  @override
  String get cropBarley => 'Barley';

  @override
  String get cropCoffee => 'Coffee';

  @override
  String get cropSesame => 'Sesame';

  @override
  String get cropChickpea => 'Chickpea';

  @override
  String get livestockCattle => 'Cattle';

  @override
  String get livestockSheep => 'Sheep';

  @override
  String get livestockGoat => 'Goat';

  @override
  String get livestockPoultry => 'Poultry';

  @override
  String get cancel => 'Cancel';

  @override
  String get logOutQuestion => 'Log out?';

  @override
  String get logOutMessage =>
      'You will need your phone number to sign back in.';

  @override
  String get allowCameraTitle => 'Allow camera access';

  @override
  String get allowCameraMessage =>
      'Pest ID needs your camera to photograph pests and diseases.';

  @override
  String get allow => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String get allowLocationTitle => 'Allow location';

  @override
  String get allowLocationMessage =>
      'Used to show weather and market prices near you.';

  @override
  String get enableNotificationsTitle => 'Enable notifications';

  @override
  String get enableNotificationsMessage =>
      'Get weather alerts, price updates and grievance replies.';

  @override
  String get enable => 'Enable';

  @override
  String get submitApplicationTitle => 'Submit application?';

  @override
  String get submitApplicationMessage => 'CBO Agri Input Loan · 30,000 ETB';

  @override
  String get submit => 'Submit';

  @override
  String get reviewAgain => 'Review again';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get selectLanguageHint =>
      'Choose your preferred language. You can change this anytime in Settings.';

  @override
  String get faqSubtitle => 'Farming tools & information';

  @override
  String get cropFaq => 'Crop FAQ';

  @override
  String get livestockFaq => 'Livestock FAQ';

  @override
  String get cropFaqSubtitle => 'Teff, Maize, Wheat, Rice';

  @override
  String get livestockFaqSubtitle => 'Dairy, Beekeeping, Fish Farming';

  @override
  String get pestFaqSubtitle => 'Snap a photo to identify pests';

  @override
  String get marketplaces => 'Marketplaces';

  @override
  String get marketplacesSubtitle => 'By region, woreda & market';

  @override
  String get relatedQuestions => 'Related questions';

  @override
  String get askAssistant => 'Ask the Assistant';
}
