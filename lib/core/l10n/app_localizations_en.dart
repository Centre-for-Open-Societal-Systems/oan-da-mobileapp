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
  String get welcomeBack => 'Welcome back, Abebe!';

  @override
  String welcomeBackNamed(String name) {
    return 'Welcome back, $name!';
  }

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
  String get marketPrices => 'Market Prices';

  @override
  String get refresh => 'Refresh';

  @override
  String get pricesAsOf => 'Prices as of 5 Oct 2026 · NMIS feed';

  @override
  String get pricesFeedLine => 'NMIS · prices as of 5 Oct 2026';

  @override
  String get regionAll => 'All regions';

  @override
  String get regionAddisAbaba => 'Addis Ababa';

  @override
  String get regionOromia => 'Oromia';

  @override
  String get regionAmhara => 'Amhara';

  @override
  String get regionTigray => 'Tigray';

  @override
  String get regionSidama => 'Sidama';

  @override
  String get regionDireDawa => 'Dire Dawa';

  @override
  String get sellCrop => 'Sell Crop';

  @override
  String get cropField => 'Crop';

  @override
  String get cart => 'Cart';

  @override
  String get checkout => 'Checkout';

  @override
  String get totalLabel => 'Total';

  @override
  String get postListing => 'Post listing';

  @override
  String get selectCrop => 'Select Crop';

  @override
  String get selectMarketplace => 'Select Marketplace';

  @override
  String get varietyGrade => 'Variety / grade';

  @override
  String get quantityQt => 'Quantity (qt)';

  @override
  String get pricePerQt => 'Price per qt (ETB)';

  @override
  String get marketplaceField => 'Marketplace';

  @override
  String get selectCropHint => 'Select crop';

  @override
  String get selectMarketplaceHint => 'Select marketplace';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get setPriceAlert => 'Set price alert';

  @override
  String get priceAlertSaved => 'Price alert saved on this phone';

  @override
  String get nearbyMarkets => 'Nearby markets';

  @override
  String get marketField => 'Market';

  @override
  String get priceField => 'Price';

  @override
  String get weeklyChange => 'Weekly change';

  @override
  String get regionField => 'Region';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get browseMarkets => 'Browse by region, woreda & kebele';

  @override
  String get hintQuantity => 'e.g. 12';

  @override
  String get hintPrice => 'e.g. 7,800';

  @override
  String cartLineDetail(int qty, String price) {
    return '$qty qt × $price';
  }

  @override
  String totalWithUnit(String amount) {
    return '$amount ETB';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navCredit => 'Credit';

  @override
  String get needLoans => 'Need Loans?';

  @override
  String get creditIntro =>
      'Agricultural loans from Commercial Bank of Ethiopia. Explore loans, check eligibility and manage application';

  @override
  String get browseLoanOffers => 'Browse loan offers';

  @override
  String get browseLoanOffersHint => '3 CBE products';

  @override
  String get checkEligibility => 'Check eligibility';

  @override
  String get creditScoreLine => 'Your credit score: 682';

  @override
  String get startApplication => 'Start application';

  @override
  String get applyInSteps => 'Apply in 3 steps';

  @override
  String get manageDataSharing => 'Manage data sharing';

  @override
  String get lendersNeed => 'Lenders need these to score you';

  @override
  String get yourApplications => 'Your applications';

  @override
  String get viewHistory => 'View history';

  @override
  String get loanOffers => 'Loan Offers';

  @override
  String get loanFilterSeed => 'Seed';

  @override
  String get loanFilterInput => 'Input';

  @override
  String get loanEligible => 'Eligible';

  @override
  String get consentNeeded => 'Consent needed';

  @override
  String get creditScoreTitle => 'Credit score 682';

  @override
  String eligibleCount(int count, int total) {
    return 'You\'re eligible for $count of $total products';
  }

  @override
  String get eligibleForYou => 'Eligible for you';

  @override
  String get incomeConsentBanner =>
      'CBE Agri Input Finance needs your income-data consent.';

  @override
  String get grantIncomeConsent => 'Grant income consent';

  @override
  String get browseOffers => 'Browse offers';

  @override
  String get requirements => 'Requirements';

  @override
  String get cropDataConsent => 'Crop data consent (CBO)';

  @override
  String get landRegistryConsent => 'Land registry consent';

  @override
  String get faydaVerified => 'Fayda ID verified';

  @override
  String get eligibleBanner => 'You\'re eligible — credit score 682.';

  @override
  String get applyNow => 'Apply now';

  @override
  String get loanAmount => 'Amount';

  @override
  String get loanInterest => 'Interest';

  @override
  String get loanTenure => 'Tenure';

  @override
  String get loanProvider => 'Provider';

  @override
  String get loanCategory => 'Category';

  @override
  String get loanBank => 'Comm. Bank of Ethiopia';

  @override
  String applicationStepTitle(int step) {
    return 'Application · Step $step of 3';
  }

  @override
  String get stepDetails => 'Details';

  @override
  String get stepLoan => 'Loan';

  @override
  String get stepReview => 'Review';

  @override
  String get prefilledFayda => 'Prefilled from your Fayda profile.';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldWoreda => 'Woreda / kebele';

  @override
  String get fieldLandSize => 'Land size';

  @override
  String get fieldId => 'Id';

  @override
  String get fieldLoanProduct => 'Loan product';

  @override
  String get fieldAmountEtb => 'Amount (ETB)';

  @override
  String get fieldPurpose => 'Purpose';

  @override
  String get fieldDuration => 'Duration';

  @override
  String get fieldPrimaryCrop => 'Primary crop';

  @override
  String get continueAction => 'Continue';

  @override
  String get reviewApplication => 'Review application';

  @override
  String get submitApplicationAction => 'Submit application';

  @override
  String get loanPurpose => 'Loan Purpose';

  @override
  String get purposeSeeds => 'Seeds';

  @override
  String get purposeFertilizer => 'Fertilizer';

  @override
  String get purposeEquipment => 'Equipment';

  @override
  String get purposeOther => 'Other';

  @override
  String get applicantName => 'Abebe Bekele Tadesse';

  @override
  String get applicantPhone => '+251 987 654 3210';

  @override
  String get applicantPlace => 'Bishoftu · Bishoftu 03';

  @override
  String get applicantLand => '12 acres';

  @override
  String get applicantFayda => 'Fayda - 29838928923';

  @override
  String get applicantShort => 'Abebe B. Tadesse';

  @override
  String get applicationAmount => '20,000';

  @override
  String get applicationDuration => '6 months';

  @override
  String get applicationCrop => 'Teff';

  @override
  String get applicationNote => 'Teff & wheat season prep';

  @override
  String get reviewAmount => 'Amount';

  @override
  String get reviewProduct => 'Product';

  @override
  String get reviewPurpose => 'Purpose';

  @override
  String get reviewDuration => 'Duration';

  @override
  String get reviewApplicant => 'Applicant';

  @override
  String get reviewBank => 'Bank';

  @override
  String applicationNoteLabel(String note) {
    return 'Note: $note';
  }

  @override
  String get cbeDecision => 'Final decision & disbursement handled by CBE.';

  @override
  String get applicationStatus => 'Application Status';

  @override
  String get loanTypeLabel => 'Loan type';

  @override
  String get loanProductLabel => 'Loan product';

  @override
  String get applicationCreated => 'Created';

  @override
  String get applicationHistory => 'Application History';

  @override
  String get underReview => 'Under review';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRepaid => 'Repaid';

  @override
  String get progress => 'Progress';

  @override
  String get progressSubmitted => 'Submitted';

  @override
  String get progressSubmittedDetail => '10 Jul 2026 · Application';

  @override
  String get progressReviewDetail => '11 Jul 2026 · Documents';

  @override
  String get progressAssessment => 'Assessment';

  @override
  String get progressApproval => 'Approval';

  @override
  String get progressDisbursement => 'Disbursement';

  @override
  String get progressPending => 'Pending';

  @override
  String get disbursementNote => 'Disbursement handled by CBE once approved.';

  @override
  String get seedLoanCategory => 'Seed loan';

  @override
  String get inputLoanCategory => 'Input loan';

  @override
  String get livestockLoanCategory => 'Livestock loan';

  @override
  String get navMarket => 'Market';

  @override
  String get navFaq => 'FAQ';

  @override
  String get navMore => 'More';

  @override
  String get weatherAlerts => 'Weather Alerts';

  @override
  String get weatherAlertBanner =>
      'Heavy rain expected in your area from 12 Oct - 14 Oct';

  @override
  String get myLocation => 'My Location';

  @override
  String get otherCities => 'Other cities';

  @override
  String get addCity => 'Add City +';

  @override
  String get homeSuffix => '· Home';

  @override
  String get selectCity => 'Select City';

  @override
  String removeCity(String name) {
    return 'Remove $name';
  }

  @override
  String get searchCities => 'Search 30 cities...';

  @override
  String get noCitiesFound => 'No cities found';

  @override
  String get sevenDayForecast => '7-Days Forecast';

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
  String get weatherSeverityHigh => 'High';

  @override
  String get severityHigh => 'Severity: High';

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
  String get personalInfo => 'Personal Info';

  @override
  String get personalInformation => 'Personal information';

  @override
  String get accountInfo => 'Account Info';

  @override
  String get accountInformation => 'Account information';

  @override
  String get gender => 'Gender';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get userRole => 'User role';

  @override
  String get organization => 'Organization';

  @override
  String get employeeEmail => 'Employ email ID';

  @override
  String get notProvided => 'Not provided';

  @override
  String get memberSince => 'Member since';

  @override
  String get faydaId => 'Fayda ID';

  @override
  String get faydaIdValue => 'FY-2026-XXXX';

  @override
  String get landSize => 'Land Holdings';

  @override
  String get sourceOfIncome => 'Source of income';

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
  String get accessibility => 'Accessibility';

  @override
  String get readScreenHint => 'Hear on-screen text in your language';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountQuestion => 'Delete Account?';

  @override
  String get deleteAccountMessage =>
      'This will remove your profile and related offline data from this device.';

  @override
  String get profileUpdated => 'Profile Updated';

  @override
  String get profileUpdatedMessage =>
      'Your profile information has been saved successfully.';

  @override
  String get viewProfile => 'View profile';

  @override
  String get makeMoreChanges => 'Make more changes';

  @override
  String get noGrievancesYet => 'No grievances yet';

  @override
  String get noGrievancesMessage =>
      'When you submit an issue it will appear here.';

  @override
  String get applicationSubmitted => 'Application submitted';

  @override
  String applicationSubmittedMessage(String reference) {
    return '$reference · We will notify you on updates.';
  }

  @override
  String get viewStatus => 'View status';

  @override
  String get backToCredit => 'Back to Credit';

  @override
  String get listingPosted => 'Listing posted';

  @override
  String listingPostedMessage(String crop) {
    return 'Your $crop listing is now live in the market.';
  }

  @override
  String get viewListing => 'View listing';

  @override
  String get backToMarket => 'Back to Market';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get tryAgainMoment => 'Please try again in a moment.';

  @override
  String get loadingEllipsis => 'Loading...';

  @override
  String get noResults => 'No results';

  @override
  String get noResultsMessage => 'Try a different region or crop filter.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get helpAndSupport => 'Help & support';

  @override
  String get homeScreenLayout => 'Home screen layout';

  @override
  String get homeScreenLayoutHint => 'Choose how your services appear on Home';

  @override
  String get threePerRow => '3 per row';

  @override
  String get threePerRowHint => 'Bigger icons, easier to read';

  @override
  String get fourPerRow => '4 per row';

  @override
  String get fourPerRowHint => 'More services at a glance';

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
  String get security => 'Security';

  @override
  String get securityHint => 'Manage your password';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordHint =>
      'Choose a password that is easy for you to remember, but hard for others to guess.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get createPassword => 'Create password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get reenterPassword => 'Re-enter password';

  @override
  String get passwordRuleLengthSentence => 'At least 8 characters.';

  @override
  String get passwordRuleNumberSentence => 'Include a number.';

  @override
  String get passwordRuleLetterSentence => 'Include a letter.';

  @override
  String get updatePassword => 'Update password';

  @override
  String get passwordChanged => 'Password changed successfully.';

  @override
  String get passwordChangeFailed =>
      'The password could not be changed. Try again.';

  @override
  String get doneAction => 'Done';

  @override
  String get passwordOtpNote =>
      'We\'ll send a one-time code to confirm your number.';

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
  String get faqSubtitle =>
      'Farming tools & information.\nFind Simple answers to common farming questions.';

  @override
  String get cropFaq => 'Crop FAQ';

  @override
  String get livestockFaq => 'Livestock FAQ';

  @override
  String get cropFaqSubtitle => 'Teff, Maize, Wheat, Rice';

  @override
  String get livestockFaqSubtitle => 'Dairy, Beekeeping, Fish';

  @override
  String get pestFaqSubtitle => 'Snap a photo to identify';

  @override
  String get marketplaces => 'Marketplaces';

  @override
  String get marketplacesSubtitle => 'By region, woreda & kebele';

  @override
  String get marketPlace => 'Market Place';

  @override
  String get marketPlaceTitle =>
      'Buy quality farm inputs and sell your produce';

  @override
  String get marketPlaceSubtitle => 'Fair prices and trusted sellers.';

  @override
  String get cropsHint => 'Grains, pulses, etc.';

  @override
  String get livestockHint => 'Animals, milk, etc.';

  @override
  String get marketPlaces => 'Market Places';

  @override
  String get marketPlacesHint => 'See nearby markets.';

  @override
  String get sellProduce => 'Sell produce';

  @override
  String get viewCart => 'View cart';

  @override
  String get priceUnitHead => 'ETB/head';

  @override
  String get priceUnitBird => 'ETB/bird';

  @override
  String get livestockOx => 'Ox';

  @override
  String get livestockCow => 'Cow';

  @override
  String get livestockChicken => 'Chicken';

  @override
  String get livestockCamel => 'Camel';

  @override
  String get relatedQuestions => 'Related questions';

  @override
  String get askAssistant => 'Ask the Assistant';

  @override
  String get identifyPest => 'Identify a pest';

  @override
  String get pestHomeTitle => 'Identify a pests and diseases in your crops';

  @override
  String get pestHomeSubtitle =>
      'Take a photo of your crop and get instant identification and advice.';

  @override
  String get identifyNewPest => 'Identify a new pest';

  @override
  String get identifyNewPestHint => 'Take a photo or choose from gallery';

  @override
  String get viewPreviousResults => 'View previous results';

  @override
  String get viewPreviousHint => 'See your past identifications';

  @override
  String get pestQuickTipTitle => 'Quick tip';

  @override
  String get pestQuickTipBody =>
      'Take a clear photo of the affected leaf, stem or pod. Keep the pest or damage in focus.';

  @override
  String get pestWorksOffline => 'Works offline · No internet needed';

  @override
  String get pestSavedOnDevice => 'Works offline · Saved on your device';

  @override
  String get identifyPestHint =>
      'Point your camera at the affected leaf or pod. Keep the pest in focus.';

  @override
  String get holdSteady => 'Hold steady — fill the frame with the pest';

  @override
  String get capturePhoto => 'Capture Photo';

  @override
  String get takeClearPhoto => 'Take a clear photo';

  @override
  String get capture => 'Capture';

  @override
  String get uploadFromGallery => 'Upload from gallery';

  @override
  String get identifying => 'Identifying';

  @override
  String get readScreen => 'Read Screen';

  @override
  String get analyzingImage => 'Analyzing image...';

  @override
  String matchingClasses(int count) {
    return 'Matching against $count pest & disease classes';
  }

  @override
  String get onDeviceModel => 'On-device model · Pest-ID v4';

  @override
  String get pestKeepOpen =>
      'This may take a few seconds. Please keep the app open.';

  @override
  String get viewResult => 'View result';

  @override
  String get pestResults => 'Pest results';

  @override
  String get pestSeverityBadge => 'High severity';

  @override
  String matchPercent(int percent) {
    return '$percent% match';
  }

  @override
  String get podBorerName => 'Pod borer (Helicoverpa)';

  @override
  String get podBorerScientific => 'Helicoverpa armigera';

  @override
  String get podBorerSummary =>
      'Caterpillars bore into pods and eat the developing seeds, causing direct yield loss.';

  @override
  String get recommendedAction => 'Recommended action';

  @override
  String get actionMonitorTitle => 'Monitor with pheromone traps';

  @override
  String get actionMonitorDetail => 'Scout for eggs & larvae';

  @override
  String get actionHandPick => 'Hand-pick larvae where feasible';

  @override
  String get actionNaturalTitle => 'Encourage natural enemies';

  @override
  String get actionNaturalDetail => 'Consider NPV / bio-pesticide';

  @override
  String get actionConsult => 'Consult your DA before chemical pesticide';

  @override
  String get highSeverityBanner => 'High severity — act within a few days.';

  @override
  String get saveToHistory => 'Save to history';

  @override
  String get savedToHistory => 'Saved on this phone';

  @override
  String get postToIdentify => 'Post to identify';

  @override
  String get photoUnavailable =>
      'Could not open the camera or photo library. Allow access, then try again.';

  @override
  String get pestNotIdentified =>
      'No pest was identified in this photo. Take a closer photo of the damage.';

  @override
  String get pestTryAnotherPhoto => 'Try another photo';

  @override
  String get pestSeverityMediumBanner =>
      'Medium severity — keep checking the field.';

  @override
  String get pestSeverityLowBanner => 'Low severity — keep watching the crop.';

  @override
  String assistantHello(String name) {
    return 'Hello $name!';
  }

  @override
  String get assistantHelpTitle => 'How can I help your farm today?';

  @override
  String get assistantSubtitle =>
      'Ask a question, speak or share a photo of a farming problem';

  @override
  String get recentChats => 'Recent chats';

  @override
  String get newChat => 'New Chat';

  @override
  String get askQuestionHint => 'Ask a question...';

  @override
  String get send => 'Send';

  @override
  String get assistantOfflineReply =>
      'Saved on this phone. Chats stay here with no connection.';

  @override
  String get chatTeffTitle => 'Teff planting season';

  @override
  String get chatTeffPreview =>
      'The optimal planting window for Teff is late June to July.';

  @override
  String get chatTeffDate => 'Apr 19';

  @override
  String get chatTeffQuestion1 => 'When should I plant Teff in Oromia?';

  @override
  String get chatTeffAnswer1 =>
      'Teff is best planted at the onset of the main rains (late June to July). Prepare a fine, firm seedbed and broadcast seed evenly at 25-30 kg/ha for good establishment.';

  @override
  String get chatTeffQuestion2 => 'How much fertilizer?';

  @override
  String get chatTeffAnswer2 =>
      'Apply 100 kg/ha DAP at planting and 50 kg/ha urea as top-dressing at tillering, adjusted to your soil test.';

  @override
  String get chatLivestockTitle => 'Livestock vaccination';

  @override
  String get chatLivestockPreview =>
      'Vaccinate cattle against blackleg before the rains.';

  @override
  String get chatLivestockDate => 'Apr 17';

  @override
  String get chatLivestockQuestion1 => 'When should I vaccinate my cattle?';

  @override
  String get chatLivestockAnswer1 =>
      'Vaccinate cattle against lumpy skin disease and anthrax before the rainy season. Ask your woreda vet for the local calendar.';

  @override
  String get chatLivestockQuestion2 => 'What if I miss a dose?';

  @override
  String get chatLivestockAnswer2 =>
      'Catch up as soon as the vet can visit. Keep sick animals separate and record the date on this phone.';

  @override
  String get chatSoilTitle => 'Soil testing';

  @override
  String get chatSoilPreview =>
      'You can get soil tested at your woreda office.';

  @override
  String get chatSoilDate => 'Apr 14';

  @override
  String get chatSoilQuestion1 => 'Where can I test my soil?';

  @override
  String get chatSoilAnswer1 =>
      'You can get soil tested at the woreda agriculture office or a nearby research center. Take samples from several spots in the field.';

  @override
  String get chatSoilQuestion2 => 'What should I ask for?';

  @override
  String get chatSoilAnswer2 =>
      'Ask for pH, nitrogen, phosphorus, and potassium. Use the result before you buy DAP or urea.';

  @override
  String get pestHistory => 'Pest history';

  @override
  String get pestHistoryEmpty => 'No identifications saved on this phone yet.';

  @override
  String get previousResults => 'Previous results';

  @override
  String get searchPestHistory => 'Search by pest, crop or date ....';

  @override
  String get pestFilterAll => 'All';

  @override
  String get fallArmyworm => 'Fall armyworm';

  @override
  String get leafSpotDisease => 'Leaf spot disease';

  @override
  String get aphidName => 'Aphid';

  @override
  String get rustDisease => 'Rust disease';

  @override
  String get cropCowpea => 'Cowpea';

  @override
  String get onboardingWelcomeTitle => 'Welcome to OpenAgriNet';

  @override
  String get onboardingWelcomeBody => 'Your digital farming companion';

  @override
  String get onboardingWeatherTitle => 'Weather & market prices';

  @override
  String get onboardingWeatherBody =>
      'Live 7-day forecasts and daily NMIS crop prices';

  @override
  String get onboardingCreditTitle => 'Credit & grievances';

  @override
  String get onboardingCreditBody =>
      'Apply for CBE loans and raise issues to the right office';

  @override
  String get onboardingDataTitle => 'You control your data';

  @override
  String get onboardingDataBody =>
      'Choose exactly what to share with Data Consents';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get consentHeroTitle => 'Your data. Your choice.';

  @override
  String get consentHeroBody =>
      'Every consent you have granted for sharing your data. You can withdraw an active consent at any time — sharing stops immediately and all parties are notified.';

  @override
  String get consentWaiting => 'Waiting for your access';

  @override
  String get consentReview => 'Review';

  @override
  String get consentYours => 'Your consents';

  @override
  String get consentWithdraw => 'Withdraw consent';

  @override
  String get consentRevoked => 'Revoked';

  @override
  String get consentManagerTitle => 'Consent manager';

  @override
  String get consentShareQuestion => 'Share your data?';

  @override
  String get consentAccessBySource => 'They will be able to access by source';

  @override
  String get consentFarmerRegistry => 'farmer_registry';

  @override
  String get consentFarmerDetails => 'Farmer personal Details';

  @override
  String get consentGrantNotice =>
      'By granting you allow this sharing under the stated purpose only. You can withdraw anytime from your consent dashboard.';

  @override
  String get consentGrant => 'Grant consent';

  @override
  String get consentDecline => 'Decline';

  @override
  String get revokeAccessAsk => 'Revoke access?';

  @override
  String get setUpConsents => 'Set up consents';

  @override
  String get consentList => 'Consent list';

  @override
  String get consentHistory => 'History';

  @override
  String get consentSafe =>
      'Your data is safe with us. You can change your consent anytime.';

  @override
  String get consentActive => 'Active';

  @override
  String get consentInactive => 'Inactive';

  @override
  String consentCountStatus(int granted, int total, String status) {
    return '$granted/$total · $status';
  }

  @override
  String consentGrantedLine(int granted, int total) {
    return '$granted of $total granted';
  }

  @override
  String get lastDataShared => 'Last data shared';

  @override
  String get consentStatusLabel => 'Consent status';

  @override
  String get dataYouShare => 'Data you share';

  @override
  String get requiredForCredit => 'Required for credit';

  @override
  String get optionalData => 'Optional';

  @override
  String get grantIncomeHistory => 'Grant income history';

  @override
  String get incomeHistoryBanner =>
      'Grant Income history to unlock full loan eligibility.';

  @override
  String get revokeAllAccess => 'Revoke all access';

  @override
  String get revokeAccessTitle => 'Revoke Access';

  @override
  String revokeAccessQuestion(String name) {
    return 'Revoke $name access?';
  }

  @override
  String get revokeAccessBody => 'Active applications may be affected.';

  @override
  String get revokeAccess => 'Revoke access';

  @override
  String get grantAccessTitle => 'Grant Access';

  @override
  String grantRequest(String name) {
    return '$name is requesting access to the following data. You can change this anytime in Data Consents.';
  }

  @override
  String get requestedData => 'Requested data';

  @override
  String get confirmWithOtp => 'CONFIRM WITH OTP';

  @override
  String get otpSent => 'Enter the 6-digit code sent to +251 9XX XXX XXX';

  @override
  String get grantAccess => 'Grant access';

  @override
  String get resendCode => 'Resend code in 00:24';

  @override
  String get sharingHistory => 'Sharing History';

  @override
  String get setupConsentsTitle => 'Set Up Consents';

  @override
  String get chooseWhatToShare => 'Choose what to share';

  @override
  String get chooseWhatBody =>
      'You control which organizations can access your data.';

  @override
  String get consentOn => 'On';

  @override
  String get consentOff => 'Off';

  @override
  String get consentCboName => 'Coop Bank of Oromia';

  @override
  String get consentCboDetailName => 'Cooperative Bank of Oromia';

  @override
  String get consentCboSubtitle => 'Credit scoring & loan eligibility';

  @override
  String get consentCboDetailSubtitle =>
      'Agricultural credit scoring & loan eligibility';

  @override
  String get consentCboShort => 'CBO';

  @override
  String get consentCboLastShared => '15 Apr 2026';

  @override
  String get consentAwashName => 'Awash Bank';

  @override
  String get consentAwashSubtitle => 'Mobile banking & savings';

  @override
  String get consentAwashLastShared => '8 Sept 2026';

  @override
  String get consentAtaName => 'ATA Buyers Network';

  @override
  String get consentAtaSubtitle => 'Verified commodity buyers';

  @override
  String get consentAtaShort => 'ATA';

  @override
  String get consentAtaLastShared => '2 Sept 2026';

  @override
  String get consentEthioName => 'Ethio Telecom AgriSMS';

  @override
  String get consentEthioSubtitle => 'SMS market price alerts';

  @override
  String get consentEthioShort => 'Ethio Telecom';

  @override
  String get consentEthioLastShared => '2 Sept 2026';

  @override
  String get consentNmisName => 'NMIS Registry';

  @override
  String get consentNmisSubtitle => 'National market info system';

  @override
  String get consentNmisShort => 'NMIS';

  @override
  String get consentNmisLastShared => 'Not shared yet';

  @override
  String get consentShareCrop => 'Crop yield data';

  @override
  String get consentShareLand => 'Land ownership';

  @override
  String get consentShareIncome => 'Income history';

  @override
  String get consentShareFayda => 'Fayda ID verification';

  @override
  String get consentShareTransaction => 'Transaction history';

  @override
  String get consentShareBuyer => 'Buyer identity';

  @override
  String get consentShareCommodity => 'Commodity records';

  @override
  String get consentShareContact => 'Contact number';

  @override
  String get consentSharePhone => 'Phone number';

  @override
  String get consentShareAlerts => 'Market price alerts';

  @override
  String get consentSharePrices => 'Price submissions';

  @override
  String get consentShareLocation => 'Farm location';

  @override
  String get consentCategoryCredit => 'Credit & loans';

  @override
  String get consentCategoryCreditHint => 'Banks & microfinance';

  @override
  String get consentCategoryMarket => 'Market & buyers';

  @override
  String get consentCategoryMarketHint => 'Commodity network';

  @override
  String get consentCategorySms => 'SMS alerts';

  @override
  String get consentCategorySmsHint => 'Weather & prices';

  @override
  String get consentHistoryFarm => 'Granted · Farm profile';

  @override
  String get consentHistoryFarmWhen => 'CBO · 12 Sept 2026';

  @override
  String get consentHistoryRevoked => 'Revoked · Transaction history';

  @override
  String get consentHistoryRevokedWhen => 'Awash · 8 Sept 2026';

  @override
  String get consentHistoryAlerts => 'Granted · Market alerts';

  @override
  String get consentHistoryAlertsWhen => 'Ethio Telecom · 2 Sept 2026';

  @override
  String get grievanceHelpTitle => 'We are here to help!';

  @override
  String get grievanceHelpBody =>
      'Share feedback, report issues or raise a concern.';

  @override
  String get grievanceFilterAll => 'All';

  @override
  String get grievanceFilterSubmitted => 'Submitted';

  @override
  String get grievanceFilterResolved => 'Resolved';

  @override
  String get submitGrievance => 'Submit Grievance';

  @override
  String get submitGrievanceTitle => 'Submit Grievance';

  @override
  String get trackGrievance => 'Track Grievance';

  @override
  String get trackGrievanceTitle => 'Track Grievance';

  @override
  String get trackByReference => 'Track by reference';

  @override
  String get trackIdHint => 'Enter tracking ID';

  @override
  String get trackAction => 'Track';

  @override
  String get trackNotFound => 'No grievance found for that reference.';

  @override
  String get trackStatus => 'Status';

  @override
  String get trackLastUpdate => 'Last update';

  @override
  String get grievanceStatusInProgress => 'In Progress';

  @override
  String get grievanceStatusAssigned => 'Assigned';

  @override
  String get grievanceStatusSubmitted => 'Submitted';

  @override
  String get grievanceStatusMoreInfo => 'More Info';

  @override
  String get grievanceStatusAwaiting => 'Awaiting You';

  @override
  String get grievanceStatusClosed => 'Closed';

  @override
  String get grievanceUnauthorized => 'Unauthorized data sharing';

  @override
  String get grievanceSeedBatch => 'Seed batch germination';

  @override
  String get grievanceWeatherAlert => 'Weather alert';

  @override
  String get grievanceSchemePayout => 'Scheme payout';

  @override
  String get grievanceFertilizer => 'Fertilizer subsidy';

  @override
  String get grievanceIncorrectPrice => 'Incorrect market price';

  @override
  String get grievanceUnauthorizedBody =>
      'My crop yield data was shared with a third party without my consent. I only found out when a lender referenced figures I never gave them directly.';

  @override
  String get grievanceSeedBody =>
      'The seed batch did not germinate evenly. I need the input quality checked before I plant the rest.';

  @override
  String get grievanceWeatherBody =>
      'The market weather alert did not match the conditions at the service point.';

  @override
  String get grievanceSchemeBody =>
      'The scheme payout has not arrived in my account.';

  @override
  String get grievanceFertilizerBody =>
      'I am still waiting for the fertilizer subsidy benefit to be confirmed.';

  @override
  String get grievancePriceBody =>
      'The posted market price did not match the price I was paid.';

  @override
  String get grievanceCatInputs => 'Inputs';

  @override
  String get grievanceCatInputsHint => 'Seeds, fertilizer, agro-chemicals';

  @override
  String get grievanceCatSchemes => 'Schemes';

  @override
  String get grievanceCatSchemesHint => 'Subsidies & benefit programs';

  @override
  String get grievanceCatPayments => 'Payments';

  @override
  String get grievanceCatPaymentsHint => 'Payouts & transfers';

  @override
  String get grievanceCatCredit => 'Credit';

  @override
  String get grievanceCatCreditHint => 'Loans & data sharing';

  @override
  String get grievanceCatMarkets => 'Markets';

  @override
  String get grievanceCatMarketsHint => 'Prices & services';

  @override
  String get grievanceTypeRejected => 'Application Unfairly Rejected';

  @override
  String get grievanceTypeDelay => 'Disbursement Delay';

  @override
  String get grievanceTypeTerms => 'Loan Terms Dispute';

  @override
  String get grievanceTypeMisuse => 'Data Misuse / Consent Violation';

  @override
  String get grievanceTypeOther => 'Other';

  @override
  String get grievanceTypeQuality => 'Input Quality';

  @override
  String get grievanceTypeGermination => 'Germination failure';

  @override
  String get grievanceTypeExpired => 'Expired batch';

  @override
  String get grievanceTypeBenefit => 'Benefit delay';

  @override
  String get grievanceTypeEligibility => 'Eligibility dispute';

  @override
  String get grievanceTypeMissing => 'Not Received';

  @override
  String get grievanceTypeAmount => 'Wrong amount';

  @override
  String get grievanceTypeService => 'Service issue';

  @override
  String get grievanceTypePrice => 'Price Dispute';

  @override
  String get grievanceRegionAddis => 'Addis Ababa';

  @override
  String get grievanceRegionOromia => 'Oromia';

  @override
  String get grievanceRegionAmhara => 'Amhara';

  @override
  String get grievanceRegionTigray => 'Tigray';

  @override
  String get grievanceRegionSidama => 'Sidama';

  @override
  String get grievanceWoredaAkaki => 'Akaki Kality';

  @override
  String get grievanceWoredaBole => 'Bole';

  @override
  String get grievanceWoredaYeka => 'Yeka';

  @override
  String get grievanceWoredaKolfe => 'Kolfe Keranio';

  @override
  String get grievanceWoredaAdama => 'Adama';

  @override
  String get grievanceWoredaBishoftu => 'Bishoftu';

  @override
  String get grievanceWoredaJimma => 'Jimma';

  @override
  String get grievanceWoredaAmbo => 'Ambo';

  @override
  String get grievanceWoredaBahirdar => 'Bahir Dar';

  @override
  String get grievanceWoredaGondar => 'Gondar';

  @override
  String get grievanceWoredaDebre => 'Debre Markos';

  @override
  String get grievanceWoredaDessie => 'Dessie';

  @override
  String get grievanceWoredaMekelle => 'Mekelle';

  @override
  String get grievanceWoredaAdwa => 'Adwa';

  @override
  String get grievanceWoredaAxum => 'Axum';

  @override
  String get grievanceWoredaShire => 'Shire';

  @override
  String get grievanceWoredaHawassa => 'Hawassa';

  @override
  String get grievanceWoredaYirgalem => 'Yirgalem';

  @override
  String get grievanceWoredaAleta => 'Aleta Wondo';

  @override
  String get grievanceWoredaBensa => 'Bensa';

  @override
  String get grievanceFieldCategory => 'Service category';

  @override
  String get grievanceFieldType => 'Type';

  @override
  String get grievanceDetailsType => 'Grievance type';

  @override
  String get grievanceFieldRegion => 'Region';

  @override
  String get grievanceFieldWoreda => 'Woreda';

  @override
  String get grievanceFieldKebele => 'Kebele / Village';

  @override
  String get grievanceFieldSubject => 'Subject';

  @override
  String get grievanceFieldDescription => 'Description';

  @override
  String get grievanceSubjectHint => 'Brief title';

  @override
  String get grievanceDescriptionHint => 'Describe the issue...';

  @override
  String get grievanceKebeleDefault => 'Kebele 01';

  @override
  String grievanceKebeleNamed(String number) {
    return 'Kebele $number';
  }

  @override
  String get grievanceStepIdentity => 'Submitter Identity';

  @override
  String get grievanceStepDetails => 'Grievance Details';

  @override
  String get grievanceStepReview => 'Review & Submit';

  @override
  String get grievanceSaveContinue => 'Save & Continue';

  @override
  String get grievanceTicketNotice =>
      'Your ticket will be issued when you submit';

  @override
  String get grievanceFieldSubmitterType => 'Submitter type';

  @override
  String get grievanceFieldChannel => 'Submission channel';

  @override
  String get grievanceFieldContactNumber => 'Contact number';

  @override
  String get grievanceFieldContactEmail => 'Contact Email ID';

  @override
  String get grievanceEmailHint => 'Enter email';

  @override
  String get grievanceFieldZone => 'Zone / Sub-city';

  @override
  String get grievanceFieldProvider =>
      'Service Provider / Branch / Office Name';

  @override
  String get grievanceFieldOutcome => 'Desired outcome';

  @override
  String get grievanceFieldEvidence => 'Supporting Documents / Evidence';

  @override
  String get grievanceEvidenceHint =>
      'JPG, PNG, PDF or MP3 up to 10MB each · up to 10 files';

  @override
  String get grievanceNameHint => 'Enter full name';

  @override
  String get grievanceFaydaHint => 'Enter 16-digit fayda ID';

  @override
  String get grievanceZoneHint => 'Select zone';

  @override
  String get grievanceWoredaHint => 'Select woreda';

  @override
  String get grievanceKebeleHint => 'Select kebele';

  @override
  String get grievanceProviderHint =>
      'Search input store, cooperative, bank, or market (if applicable)';

  @override
  String get grievanceProviderEmpty =>
      'No matching provider. Leave this empty and describe the provider in the description.';

  @override
  String get grievanceOutcomeHint => 'Outcome...';

  @override
  String get grievanceReviewChannel => 'Channel';

  @override
  String get grievanceReviewEmail => 'Contact Email ID';

  @override
  String get grievanceReviewService => 'Service & category';

  @override
  String get grievanceReviewType => 'Grievance type';

  @override
  String get grievanceReviewLocation => 'Location';

  @override
  String get grievanceReviewProvider => 'Service provider / office';

  @override
  String get grievanceReviewOutcome => 'Desired outcome';

  @override
  String get grievanceReviewAttachments => 'Attachments';

  @override
  String get grievanceNoFile => 'No file attached';

  @override
  String get grievanceAnonymous =>
      'Submit anonymously — hide my name and contact details from the officers handling this grievance.';

  @override
  String get grievanceContactMe =>
      'Officers may contact me for more information about this grievance.';

  @override
  String get grievanceConsentShare =>
      'I consent to this grievance being shared with the relevant department for resolution. I confirm the information above is true and accurate to the best of my knowledge.';

  @override
  String get grievanceSubmitFailed =>
      'The grievance could not be submitted. Try again.';

  @override
  String get grievanceSubmitterTitle => 'Submitter Type';

  @override
  String get grievanceChannelTitle => 'Submitter Channel';

  @override
  String get grievanceSubmitterAgent => 'Development Agent';

  @override
  String get grievanceSubmitterFarmer => 'Individual Farmer';

  @override
  String get grievanceSubmitterFpo => 'FPO';

  @override
  String get grievanceSubmitterCooperative => 'Cooperative';

  @override
  String get grievanceSubmitterNgo => 'NGO';

  @override
  String get grievanceSubmitterWoreda => 'Woreda/Kebele Body';

  @override
  String get grievanceChannelMobile => 'Mobile App';

  @override
  String get grievanceChannelWeb => 'Web Portal';

  @override
  String get grievancePhoneSample => '+19-3456678990';

  @override
  String get grievancePhoneHint => 'Enter contact number';

  @override
  String get grievanceEmailMasked => '*********@gmail.com';

  @override
  String get attachEvidence => 'Attach evidence';

  @override
  String get grievanceCategoryTitle => 'Category';

  @override
  String grievanceTypeTitle(String category) {
    return 'Type · $category';
  }

  @override
  String grievanceTypeHint(String category) {
    return 'Types available for the $category category';
  }

  @override
  String get grievanceRegionTitle => 'Region';

  @override
  String grievanceWoredaTitle(String region) {
    return 'Woreda · $region';
  }

  @override
  String get grievanceDescriptionHeading => 'Description';

  @override
  String get grievanceTimeline => 'Timeline';

  @override
  String get grievanceSynced => 'Synced with the national Grievance Service.';

  @override
  String get grievanceAddComment => 'Add a comment';

  @override
  String get grievanceCommentLabel => 'Comment';

  @override
  String get grievanceCommentHint => 'Write a comment';

  @override
  String grievanceFiledLine(String region, String woreda, String date) {
    return '$region / $woreda · Filed $date';
  }

  @override
  String grievancePlaceLine(String place, String date) {
    return '$place · Filed $date';
  }

  @override
  String get grievanceEventSubmitted => 'Submitted';

  @override
  String get grievanceEventAssigned => 'Assigned to officer';

  @override
  String get grievanceEventInProgress => 'In progress';

  @override
  String get grievanceEventUnderReview => 'Under review';

  @override
  String get grievanceDate12Apr => '12 Apr 2026';

  @override
  String get grievanceDate14Apr => '14 Apr 2026';

  @override
  String get libraryHeading => 'Resource Library';

  @override
  String get libraryIntro => 'Practical guidance for your farm and practices.';

  @override
  String get libraryContent => 'Library content';

  @override
  String get libraryFilterAll => 'All';

  @override
  String get libraryFilterGuides => 'Guides';

  @override
  String get libraryFilterVideos => 'Videos';

  @override
  String get libraryFilterTips => 'Tips';

  @override
  String get libraryGuide => 'Guide';

  @override
  String get libraryVideo => 'Video';

  @override
  String get libraryTip => 'Tip';

  @override
  String get libraryQuickTip => 'Quick tip';

  @override
  String get libraryLowQuality => 'low quality';

  @override
  String get libraryHd => 'HD';

  @override
  String get libraryPlay => 'Play';

  @override
  String get libraryPause => 'Pause';

  @override
  String get libraryTeff => 'Teff Planting Guide';

  @override
  String get libraryCompost => 'Composting for Beginners';

  @override
  String get libraryMaize => 'Maize Pest Management';

  @override
  String get librarySoil => 'Soil Conservation';

  @override
  String get libraryDrip => 'Drip Irrigation Setup';

  @override
  String get libraryCoffee => 'Coffee Drying Practices';

  @override
  String get libraryMaizeHeadline => 'Protect maize from pests';

  @override
  String get libraryCoffeeHeadline => 'Dry coffee evenly';

  @override
  String get libraryTeffBody =>
      'Teff thrives in well-drained loam soils. Prepare a fine seedbed, broadcast seed at 25-30 kg/ha, and plant at the onset of the main rains for the best yields.';

  @override
  String get libraryMaizeBody =>
      'Maize can be affected by pests like stem borer and fall armyworm. Check your plants regularly and use simple, safe methods to protect your crop.';

  @override
  String get librarySoilBody =>
      'Keep soil covered and planted so rain does not wash it away. A living cover protects the field between seasons.';

  @override
  String get libraryDripBody =>
      'Drip lines bring water to the plant roots and waste less than flooding the field. Lay the lines along the crop rows and check them for leaks.';

  @override
  String get libraryCoffeeBody =>
      'Dry coffee cherries in a thin layer so they do not mold. Turn them often and keep them off the soil.';

  @override
  String get libraryCompostTranscript =>
      'Composting turns organic waste into nutrient-rich soil. Start with dry leaves and kitchen scraps. Keep the pile moist, not too wet. Turn it every 2-3 weeks. In 2-3 months, you\'ll have compost ready for your farm.';

  @override
  String get libraryStepSeedbed => 'Prepare a fine seedbed';

  @override
  String get libraryStepSeedbedBody =>
      'Remove weeds and stones. Make the soil fine and level.';

  @override
  String get libraryStepSow => 'Sow when moisture is suitable';

  @override
  String get libraryStepSowBody =>
      'Plant when there is enough moisture in the soil, usually after a light rain.';

  @override
  String get libraryStepLocal => 'Use locally recommended';

  @override
  String get libraryStepLocalBody =>
      'Apply 25-30 kg of seed per hectare (depending on the variety).';

  @override
  String get libraryMaizeStep1 =>
      'Check for holes, chewed leaves or webbing on the plants.';

  @override
  String get libraryMaizeStep2 => 'Use recommended control methods';

  @override
  String get libraryMaizeStep2Body =>
      'Remove weeds and stones. Make the soil fine and level.';

  @override
  String get libraryMaizeStep3 => 'Keep your field clean';

  @override
  String get libraryMaizeStep3Body =>
      'Remove weeds and plant debris around the field.';

  @override
  String get librarySoilStep1 => 'Cover bare soil';

  @override
  String get librarySoilStep1Body =>
      'Leave crop residue or plant a cover crop after harvest.';

  @override
  String get librarySoilStep2 => 'Plant across the slope';

  @override
  String get librarySoilStep2Body =>
      'Rows that follow the contour slow the water down.';

  @override
  String get librarySoilStep3 => 'Add compost';

  @override
  String get librarySoilStep3Body =>
      'Compost helps the soil hold water and resist erosion.';

  @override
  String get libraryCoffeeStep1 => 'Use a raised bed';

  @override
  String get libraryCoffeeStep1Body =>
      'Keep the cherries off the ground on mesh or mats.';

  @override
  String get libraryCoffeeStep2 => 'Turn the cherries';

  @override
  String get libraryCoffeeStep2Body =>
      'Turn them two or three times a day so they dry evenly.';

  @override
  String get libraryCoffeeStep3 => 'Cover at night';

  @override
  String get libraryCoffeeStep3Body =>
      'Pull a cover over the bed if rain is coming.';

  @override
  String get libraryPracticalSteps => 'Practical steps';

  @override
  String get libraryDownloadOffline => 'Download for offline';

  @override
  String get libraryDownloadVideo => 'Download video';

  @override
  String get librarySave => 'Save';

  @override
  String get librarySaveTip => 'Save Tip';

  @override
  String get libraryTranscript => 'Transcript';

  @override
  String get libraryStreamNotice =>
      'Streaming requires internet. Downloaded videos can be watched offline.';

  @override
  String get libraryChannelTitle => 'Ministry of Agriculture videos';

  @override
  String get libraryLoadMore => 'Load more videos';

  @override
  String get libraryMoreVideos => 'More videos';

  @override
  String get libraryVideosError =>
      'Could not load videos. Check your connection and try again.';

  @override
  String get ethiopiaOpenAgriNet => 'Ethiopia OpenAgriNet';

  @override
  String get accessToCredit => 'Access to Credit';

  @override
  String get farmerPortal => 'Farmer portal';

  @override
  String get createAccount => 'Create Account';

  @override
  String get createAccountSubtitle =>
      'Register as a farmer to apply for loans.';

  @override
  String get fullNameRequired => 'Full name *';

  @override
  String get email => 'Email';

  @override
  String get emailRequiredLabel => 'Email *';

  @override
  String get emailSignInHint => 'You will sign in with this address.';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get phoneRequiredLabel => 'Phone number *';

  @override
  String get password => 'Password';

  @override
  String get passwordRequiredLabel => 'Password *';

  @override
  String get confirmPasswordRequired => 'Confirm password *';

  @override
  String get passwordRuleLength => 'At least 8 characters';

  @override
  String get passwordRuleLetter => 'A letter';

  @override
  String get passwordRuleNumber => 'A number';

  @override
  String get passwordRuleSymbol => 'A symbol';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get logIn => 'Log in';

  @override
  String get farmerSignIn => 'Welcome back !';

  @override
  String get signInSubtitle =>
      'Log in to access your farm services, market prices, and more.';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordMessage =>
      'Password reset for this email stays on this phone until mail is available.';

  @override
  String get continueToSignIn => 'Continue to Sign In';

  @override
  String get newToOan => 'New to OAN?';

  @override
  String get registerAccount => 'Register account';

  @override
  String get partnerBanks => 'Partner banks';

  @override
  String get emailRequired => 'Enter the email you sign in with.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get phoneRequired => 'Enter a phone number.';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get authNoSavedAccount =>
      'No saved account on this phone. Connect once to sign in, or create an account here.';

  @override
  String get authUnreachable =>
      'Could not reach the service. Your details stay on this phone.';

  @override
  String get authRejected =>
      'Sign-in was not accepted. Check the details and try again.';

  @override
  String get authUnavailable =>
      'The service is unavailable. Your details stay on this phone.';

  @override
  String get authStorageFailed =>
      'This phone could not save the account. Try again.';

  @override
  String get notifFilterAll => 'All';

  @override
  String get notifWeather => 'Weather';

  @override
  String get notifSystem => 'System';

  @override
  String get actionNeeded => 'Action needed';

  @override
  String get newUpdates => 'New updates';

  @override
  String get notifHeavyRain => 'Heavy rain expected';

  @override
  String get notifHeavyRainBody =>
      'Rain is expected in your area. This may affect your crops.';

  @override
  String get notifTeffPrice => 'Teff price increased';

  @override
  String get notifTeffPriceBody => 'Teff prices moved up in your area.';

  @override
  String get notifDataUpdated => 'Your data has been updated';

  @override
  String get notifDataUpdatedBody =>
      'A copy of your profile on this phone was updated.';

  @override
  String get notifConsentTitle => 'Review your data sharing';

  @override
  String get notifConsentBody => 'A provider is waiting to use your farm data.';

  @override
  String get notifEmptyTitle => 'No notifications';

  @override
  String get notifEmptyMessage => 'Nothing in this filter yet.';

  @override
  String get faqAnswerOffline =>
      'This answer loads when the phone is connected. It stays on this phone after that.';

  @override
  String onboardingPageLabel(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get consentManagement => 'Consent management';

  @override
  String get faydaIdHint => 'Fayda · 29838928923';

  @override
  String get searchAction => 'Search';

  @override
  String get verifyOtpHint => 'Verify now with the OTP sent.';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpCode => 'OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get faydaIdRequired => 'Enter a Fayda ID.';

  @override
  String faydaMatched(String name, String phone) {
    return 'Matched: $name ($phone)';
  }

  @override
  String faydaMatchedName(String name) {
    return 'Matched: $name';
  }

  @override
  String get faydaNotFound => 'No farmer was found for this Fayda ID.';

  @override
  String get consentRequestFailed =>
      'Could not reach the consent service. Try again.';

  @override
  String get pdfRequired => 'Attach a signed consent PDF.';

  @override
  String get applicationSubmitFailed =>
      'The application could not be submitted. Try again.';

  @override
  String get otpRequired => 'Enter the OTP sent to your phone.';

  @override
  String otpExpiresIn(String time) {
    return 'OTP expires in $time';
  }

  @override
  String verifyOtpHintPhone(String phone) {
    return 'Verify now with the OTP sent to $phone.';
  }

  @override
  String get consentRequiredBanner =>
      'Consent authorisation is required before applying.';

  @override
  String get requirementCropData => 'Crop data consent';

  @override
  String get creditInformation => 'Credit information';

  @override
  String get requestedAmount => 'Requested amount';

  @override
  String get requestedAmountValue => '17,000 ETB';

  @override
  String get consentDetails => 'Consent details';

  @override
  String get consentApplicantName => 'Abebe';

  @override
  String get consentApplicantPhoneLine => 'Phone: +18289997752';

  @override
  String get consentReason => 'Consent reason';

  @override
  String get selectReason => 'Select a reason';

  @override
  String get reasonLoanApplication => 'Loan application';

  @override
  String get reasonCreditScoring => 'Credit scoring';

  @override
  String get reasonEligibility => 'Eligibility check';

  @override
  String get consentType => 'Consent type';

  @override
  String get specificConsent => 'Specific consent';

  @override
  String get baselineConsent => 'Baseline consent';

  @override
  String get consentDuration => 'Consent validation duration';

  @override
  String get duration1Month => '1 month';

  @override
  String get duration2Month => '2 month';

  @override
  String get duration6Month => '6 month';

  @override
  String get duration1Year => '1 year';

  @override
  String get uploadConsentForm => 'Upload signed consent form';

  @override
  String get evidenceAttached => 'Consent form attached';

  @override
  String get permittedRegistryFields => 'Permitted registry fields';

  @override
  String get creditAccess => 'Credit Access';

  @override
  String get confirmSubmitConsent => 'Confirm and Submit consent';
}
