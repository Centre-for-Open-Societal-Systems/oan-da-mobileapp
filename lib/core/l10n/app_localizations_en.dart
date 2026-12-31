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
  String get searchClear => 'Clear search';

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
  String get fieldId => 'ID';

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
  String get securityHint => 'Manage your passwords';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordHint =>
      'Choose a password that is easy for you to remember, but hard for others to guess.';

  @override
  String get changePasswordLead =>
      'Enter your current password and choose a new one.';

  @override
  String get changePasswordOtpLead =>
      'Enter the 6-digit code we sent to your phone.';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordTooShort => 'New password must be at least 8 characters.';

  @override
  String get passwordMustDiffer =>
      'New password must be different from the current one.';

  @override
  String passwordCodeSent(String destination) {
    return 'A code has been sent to $destination, your registered phone number.';
  }

  @override
  String get oneTimeCode => 'One-time code';

  @override
  String get sixDigitCode => '6-digit code';

  @override
  String get otpSixDigits => 'Enter the 6-digit code.';

  @override
  String get resendCodeAction => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get passwordChangedTitle => 'Password changed';

  @override
  String get passwordChangedSignOut =>
      'For your security you will be signed out. Sign in again with your new password.';

  @override
  String get signInAgain => 'Sign in again';

  @override
  String get enterPasswordsAgain =>
      'Enter your passwords again to get a new code.';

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
  String get okAction => 'OK';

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
      'JPG, PNG, PDF, MP3 or WAV up to 10MB each · up to 10 files';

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
  String get grievanceSubmitFailed => 'Failed to submit';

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
  String get emailAddress => 'Email address';

  @override
  String get emailRequiredLabel => 'Email *';

  @override
  String get emailSignInHint => 'You will sign in with this address.';

  @override
  String get emailHint => 'Enter your email address';

  @override
  String get phoneRequiredLabel => 'Phone number *';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => '••••••••';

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
  String get farmerSignIn => 'Sign in to your account';

  @override
  String get signInSubtitle =>
      'Enter your credentials to access the DA portal.';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordMessage =>
      'Password reset for this email stays on this phone until mail is available.';

  @override
  String get continueToSignIn => 'Sign in';

  @override
  String get newToOan => 'Don\'t have an account?';

  @override
  String get registerAccount => 'Contact your administrator.';

  @override
  String get ministryOfAgriculture => 'MINISTRY OF AGRICULTURE';

  @override
  String get federalDemocraticRepublic =>
      'Federal Democratic Republic of Ethiopia';

  @override
  String get signInHeroTitle => 'Welcome to\nOpenAgriNet Ethiopia';

  @override
  String get signInPortalName => 'OpenAgriNet — Development Agent Portal';

  @override
  String get signInHeroBody =>
      'Your gateway to access OAN modules and functionality.';

  @override
  String get signInCta => 'Sign in';

  @override
  String get officialSecurePortal => 'Official Government Secure Portal';

  @override
  String get ethiopiaAgentPortal => 'ETHIOPIA AGENT PORTAL';

  @override
  String get openAgriNetBrand => 'OpenAgriNet';

  @override
  String get ministryFooter => 'Ministry of Agriculture — Ethiopia';

  @override
  String get contactAdministratorMessage =>
      'Ask your kebele or woreda administrator for portal access.';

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
  String get authSessionExpired =>
      'Sign in again, then search. The registry session was not saved.';

  @override
  String get sessionExpiredTitle => 'Session expired';

  @override
  String get sessionExpiredMessage =>
      'Your session has expired. Please sign in again to continue.';

  @override
  String get sessionExpiredAction => 'Sign in again';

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

  @override
  String get searchHere => 'Search here';

  @override
  String get agentName => 'Tadesse Alemu';

  @override
  String get agentPlace => 'Bako Tibe';

  @override
  String get agentKebele => 'Bako Tibe kebele';

  @override
  String get agentRegion => 'Oromia';

  @override
  String agentWelcome(String name) {
    return 'Welcome back, $name';
  }

  @override
  String placeKebele(String name) {
    return '$name kebele';
  }

  @override
  String placeWoreda(String name) {
    return '$name woreda';
  }

  @override
  String agentRole(String place) {
    return 'Development Agent · $place';
  }

  @override
  String get meherSeason => 'Meher season';

  @override
  String get homeAttendance => 'Today\'s Attendance';

  @override
  String get homeAttendanceEmpty => 'No attendance record yet';

  @override
  String get homeNotStarted => 'Not started';

  @override
  String get homeCheckIn => 'Check-In';

  @override
  String get homeCheckInHint => 'Record your time for today\'s field work';

  @override
  String get homeTimeSheet => 'Timesheet';

  @override
  String get homeTimeSheetHint => 'View your attendance history';

  @override
  String get timesheetThisMonth => 'This month';

  @override
  String get timesheetWorkingDays => 'working days';

  @override
  String get timesheetRecent => 'RECENT RECORDS';

  @override
  String timesheetCheckInAt(String time) {
    return 'Check-In : $time';
  }

  @override
  String timesheetCheckOutAt(String time) {
    return 'Check-Out : $time';
  }

  @override
  String get homeCheckInTitle => 'Check-In for today?';

  @override
  String get homeCheckInBody =>
      'Your location will be captured with the check-in time';

  @override
  String get homeCheckedIn => 'Checked-In';

  @override
  String get homeCheckedOut => 'Checked-Out';

  @override
  String get homeWorked => 'Worked';

  @override
  String get homeWorkStarted => 'Work started at';

  @override
  String get homeCheckOut => 'Check-Out';

  @override
  String get homeCheckOutHint => 'Tap when you finish field work';

  @override
  String get homeCheckOutTitle => 'Check-Out for today?';

  @override
  String get homeCheckOutBody =>
      'Your working hours will be recorded automatically';

  @override
  String get homeAttendanceRecorded => 'Attendance recorded';

  @override
  String get homeWorkedFor => 'Today you worked for';

  @override
  String get homeCheckInLabel => 'CHECK-IN';

  @override
  String get homeCheckOutLabel => 'CHECK-OUT';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get summaryLast30 => 'Summary · Last 30 days';

  @override
  String get summaryLast7 => 'Summary · Last 7 days';

  @override
  String get summaryLast90 => 'Summary · Last 90 days';

  @override
  String get summaryThisQuarter => 'Summary · This quarter';

  @override
  String get summaryThisYear => 'Summary · This year';

  @override
  String get summaryRange7 => 'Last 7 days';

  @override
  String get summaryRange30 => 'Last 30 days';

  @override
  String get summaryRange90 => 'Last 90 days';

  @override
  String get summaryRangeQuarter => 'This quarter';

  @override
  String get summaryRangeYear => 'This year';

  @override
  String get summaryApply => 'Apply';

  @override
  String visitsOfPlanned(int count) {
    return 'of $count planned';
  }

  @override
  String tasksOpenDone(int done) {
    return 'Open · $done done';
  }

  @override
  String get tasksAllClear => 'Nothing urgent or due today';

  @override
  String tasksUrgentCount(int count) {
    return '$count urgent';
  }

  @override
  String tasksDueCount(int count) {
    return '$count due today';
  }

  @override
  String get syncAllClear => 'All data synced';

  @override
  String syncPendingCount(int count) {
    return '$count pending';
  }

  @override
  String syncFailedCount(int count) {
    return '$count failed';
  }

  @override
  String syncConflictCount(int count) {
    return '$count conflicts';
  }

  @override
  String syncLastReceived(String when) {
    return 'Last received $when';
  }

  @override
  String get syncJustNow => 'just now';

  @override
  String syncMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String syncHoursAgo(int count) {
    return '$count hr ago';
  }

  @override
  String syncDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get farmVisits => 'Visits';

  @override
  String get tasksLabel => 'Tasks';

  @override
  String get homeVisitsCompleted => 'Visits completed';

  @override
  String get homeFollowUpsCompleted => 'Follow ups completed';

  @override
  String get homeAdvisoriesCompleted => 'Advisories completed';

  @override
  String get homeRaisedGrievances => 'Raised grievances';

  @override
  String get syncStatus => 'Sync status';

  @override
  String get todaysPlan => 'Today\'s Plan';

  @override
  String get viewCalendar => 'View calendar';

  @override
  String get nothingPlanned => 'Nothing planned for today';

  @override
  String get planEmptyBody =>
      'Visits and tasks scheduled for today will show up here.';

  @override
  String get agentQuickActions => 'Quick actions';

  @override
  String get yourServices => 'Your services';

  @override
  String get submitCropReport => 'Crop sown survey';

  @override
  String get submitCropReportHint => 'Log yield and pest survey';

  @override
  String get submitLivestockReport => 'Livestock survey';

  @override
  String get submitLivestockReportHint => 'Log herd counts and vaccinations';

  @override
  String get startFarmVisit => 'Start farm visit';

  @override
  String get startFarmVisitHint => 'Activate GPS routes and inspection logs';

  @override
  String get syncQueue => 'Sync queue';

  @override
  String get syncQueueHint => 'Offline captures and conflicts';

  @override
  String get myFarmers => 'My farmers';

  @override
  String get beneficiaries => 'Model farmer';

  @override
  String get myTeams => 'My teams';

  @override
  String get lifecycleMng => 'Lifecycle management';

  @override
  String get myLeave => 'My leave';

  @override
  String get teamLeave => 'Team leave';

  @override
  String get knowledge => 'Knowledge';

  @override
  String get knowledgeBase => 'Knowledge base';

  @override
  String get knowledgeSearch => 'Search here...';

  @override
  String get knowledgeYoutube => 'YouTube';

  @override
  String get knowledgeArticles => 'Articles';

  @override
  String get knowledgeYoutubeVideos => 'Youtube videos';

  @override
  String get knowledgeNoVideos => 'No videos';

  @override
  String get knowledgeAll => 'All';

  @override
  String knowledgeSends(int count) {
    return '$count sends';
  }

  @override
  String get knowledgeBack => 'Back to Knowledge Base';

  @override
  String knowledgePublished(String date) {
    return 'Published $date';
  }

  @override
  String get knowledgeSmsTitle => 'SMS-ready snippet';

  @override
  String knowledgeCharacters(int count) {
    return '$count characters';
  }

  @override
  String knowledgeSegment(int count) {
    return '$count segment';
  }

  @override
  String knowledgeSegments(int count) {
    return '$count segments';
  }

  @override
  String knowledgeSmsSegment(int count) {
    return '$count SMS segment';
  }

  @override
  String knowledgeSmsSegments(int count) {
    return '$count SMS segments';
  }

  @override
  String get knowledgeSendFarmers => 'Send to farmers';

  @override
  String get knowledgeDispatchedNote =>
      'Dispatched via the Broadcast engine and logged.';

  @override
  String get knowledgeDissemination => 'Dissemination';

  @override
  String get knowledgeTotalSends => 'Total sends';

  @override
  String get knowledgeLanguages => 'Languages';

  @override
  String get knowledgeAudience => 'Audience';

  @override
  String get knowledgeAllRegions => 'All regions';

  @override
  String get knowledgeSendTitle => 'Send to Farmers';

  @override
  String get knowledgeMessage => 'Message';

  @override
  String get knowledgeLanguage => 'Language';

  @override
  String get knowledgeChannels => 'Channels';

  @override
  String get knowledgeSms => 'SMS';

  @override
  String get knowledgeTelegram => 'Telegram';

  @override
  String get knowledgeLivePreview => 'Live SMS preview';

  @override
  String get knowledgePreviewBrand => 'OPENAGRINET';

  @override
  String knowledgePreviewNow(String segments) {
    return 'now · $segments';
  }

  @override
  String get knowledgeSend => 'Send';

  @override
  String get knowledgeDispatchedTitle =>
      'Dispatched through the Broadcast engine';

  @override
  String get knowledgeDispatchedBody =>
      'Snippet sent via SMS. The dispatch is logged to broadcast history with per-channel delivery outcomes; farmers without connectivity receive it by SMS.';

  @override
  String get profileMine => 'My profile';

  @override
  String get profileOwnRecord => 'Own record';

  @override
  String get profileYears => 'Years of service';

  @override
  String profileSince(String when) {
    return 'Since $when';
  }

  @override
  String get profileKebeleAssigned => 'Kebele assigned';

  @override
  String get profileCertification => 'Certification';

  @override
  String get profileDevelopmentAgent => 'Development Agent';

  @override
  String get profileDemographics => 'Demographics & personal details';

  @override
  String get profileDemographicsBody =>
      'Your identity details, as the DA Registry holds them.';

  @override
  String get profileChangeRequests => 'My change requests';

  @override
  String get profileChangeRequestsBody =>
      'Each edit you submit goes to your Woreda supervisor.';

  @override
  String profileChangeRequestsLead(int count) {
    return 'Each edit you submit goes to your Woreda supervisor, then to the DA Registry · $count requests';
  }

  @override
  String get profileChangeRequestsHint =>
      'Use \"Edit profile\" to request a change to your contact details or qualifications.';

  @override
  String get profileAllStatuses => 'All statuses';

  @override
  String get profilePending => 'Pending';

  @override
  String get profileApproved => 'Approved';

  @override
  String get profileApplied => 'Applied';

  @override
  String get profileChangesRequested => 'Changes requested';

  @override
  String get profileRejected => 'Rejected';

  @override
  String get profileCancelled => 'Cancelled';

  @override
  String profileRegistryBadge(String status) {
    return 'Registry: $status';
  }

  @override
  String profileSubmittedLine(String name, String when) {
    return '$name · submitted $when';
  }

  @override
  String get profileReason => 'Reason';

  @override
  String get profileField => 'Field';

  @override
  String get profileCurrent => 'Current';

  @override
  String get profileRequested => 'Requested';

  @override
  String get profileSupervisorDecision => 'Supervisor decision';

  @override
  String get profileAppliedBy => 'Applied by';

  @override
  String profileOnDate(String when) {
    return 'on $when';
  }

  @override
  String get profileSupervisorNote => 'Supervisor note';

  @override
  String get profileDaRegistry => 'DA Registry';

  @override
  String get profileRegistryDecision => 'Registry decision';

  @override
  String get profileFamily => 'Family members / dependents';

  @override
  String get profileFamilyBody =>
      'Add or update dependents; new entries need approval.';

  @override
  String get profileQualifications => 'Qualifications & learning';

  @override
  String get profileQualificationsBody =>
      'Learning completion is reflected from the registry.';

  @override
  String get profileAddMember => 'Add member';

  @override
  String get profileNoFamily => 'No family members yet.';

  @override
  String get profileNewDependentsNote =>
      'New dependents are added here and routed to your Woreda Extension Officer for approval.';

  @override
  String get profileRelationship => 'Relationship';

  @override
  String get profileDateOfBirth => 'Date of birth';

  @override
  String get profileDob => 'DoB';

  @override
  String get profileSelect => 'Select from dropdown';

  @override
  String get profileMembershipNote =>
      'Membership is verified against the segment rule before enrolment.';

  @override
  String get profileUploadCertificate => 'Upload certificate';

  @override
  String get profileCertificates => 'Certificates & documents';

  @override
  String get profileCertificatesHint =>
      'Agrilearn certificates appear automatically. Upload an external certificate.';

  @override
  String get profileNoCertificates => 'No certificates yet.';

  @override
  String get profileExternalCertificate => 'External certificate';

  @override
  String get profileAgrilearn => 'Agrilearn';

  @override
  String get profileCertificateFile => 'Certificate file';

  @override
  String get profileCertificateName => 'Certificate name';

  @override
  String get profileIssuingOrganisation => 'Issuing organisation';

  @override
  String get profileCertificateType => 'Certificate type';

  @override
  String get profileIssueDate => 'Issue date';

  @override
  String get profileExpiryDate => 'Expiry date';

  @override
  String get profileReferenceId => 'Reference ID';

  @override
  String get profileNote => 'Note';

  @override
  String get profileAddRecord => 'Add record';

  @override
  String get profileUploadFile => 'Upload a file PDF/ JPG/ PNG';

  @override
  String get profileEditingNote =>
      'Editing — changes are sent to your Woreda supervisor.';

  @override
  String get profilePhoto => 'Profile Photo';

  @override
  String get profilePhotoDrop => 'Drag & drop your photo here';

  @override
  String get profilePhotoHint =>
      'Supports JPG, PNG up to 5MB. Minimum 200×200px.';

  @override
  String get profileUploadPhoto => 'Upload photo';

  @override
  String get profilePhotoType => 'Only JPG or PNG files are supported.';

  @override
  String get profilePhotoSize => 'File must be 5MB or smaller.';

  @override
  String profileFieldRequired(String field) {
    return '$field cannot be empty.';
  }

  @override
  String get profileSalutation => 'Salutation';

  @override
  String get profileGivenName => 'Name';

  @override
  String get profileFatherName => 'Father\'s name';

  @override
  String get profileMarital => 'Marital status';

  @override
  String get profileBirthMonth => 'Month of birth (Ethiopian calendar)';

  @override
  String get profileBirthYear => 'Year of birth (Ethiopian calendar)';

  @override
  String get profileEducation => 'Education level';

  @override
  String get profilePosition => 'Position';

  @override
  String get profileSpecialisation => 'Specialisation';

  @override
  String get profileTelegram => 'Telegram number';

  @override
  String get profileCountry => 'Country';

  @override
  String get profileRegion => 'Region';

  @override
  String get profileNoChanges => 'No change requests';

  @override
  String get broadcast => 'Broadcast';

  @override
  String get broadcastSignal => 'Signal source';

  @override
  String get broadcastWoreda => 'Woreda';

  @override
  String get broadcastKebele => 'Kebele';

  @override
  String get broadcastRecipients => 'Recipients';

  @override
  String get broadcastTitle => 'Title';

  @override
  String get broadcastTitleHint =>
      'Shown as the notification heading (3 to 140 characters).';

  @override
  String get broadcastMessage => 'Message';

  @override
  String get broadcastAtLeast => 'At least 5 characters';

  @override
  String get broadcastLanguagesNote => 'Amharic + English supported';

  @override
  String get broadcastChannel => 'Channels';

  @override
  String get broadcastInApp => 'In-app';

  @override
  String get broadcastEvidence => 'Evidence (optional)';

  @override
  String get broadcastEvidenceHint => 'Upload a PDF, JPG, or PNG file';

  @override
  String get broadcastCompose => 'Compose';

  @override
  String get broadcastWeatherNote =>
      'Weather appears only as a source feeding this engine.';

  @override
  String get broadcastOwnWoreda => 'You broadcast to your own Woreda.';

  @override
  String broadcastAgentsIn(String woreda) {
    return 'Development Agents in $woreda Woreda';
  }

  @override
  String broadcastFarmersIn(String woreda) {
    return 'Farmers in $woreda Woreda';
  }

  @override
  String get broadcastTitlePlaceholder =>
      'e.g. Fertiliser distribution starts Monday';

  @override
  String get broadcastMessageHint =>
      'Write the message farmers or DAs will receive...';

  @override
  String get broadcastChannelsNote =>
      'In-app delivers to the Development Agents\' notification bell (live). SMS / Telegram are not wired yet.';

  @override
  String get broadcastEvidenceTitle => 'Upload evidence or drag and drop';

  @override
  String get broadcastEvidenceFiles =>
      'Field photos or documents · PDF, JPG or PNG up to 5 MB each';

  @override
  String get broadcastComplete =>
      'Complete every field marked * to enable Send.';

  @override
  String get broadcastClear => 'Clear';

  @override
  String broadcastSendTo(int count) {
    return 'Send to $count';
  }

  @override
  String get broadcastReach => 'Broadcasts reach a whole Woreda.';

  @override
  String broadcastFarmerLine(String count, String woreda) {
    return '$count farmers in $woreda Woreda. In-app delivery reaches Development Agents only.';
  }

  @override
  String get broadcastAgentsOnly =>
      'In-app delivery reaches Development Agents only.';

  @override
  String get broadcastPreviewPlaceholder => 'message preview';

  @override
  String broadcastPreviewPlace(String name) {
    return '$name KEBELE';
  }

  @override
  String broadcastPreviewNow(String segments) {
    return 'Now · $segments';
  }

  @override
  String get broadcastInformational => 'Informational';

  @override
  String get broadcastKnowledge => 'Knowledge';

  @override
  String get broadcastEmergency => 'Emergency';

  @override
  String get broadcastWeather => 'Weather';

  @override
  String get broadcastAllFarmers => 'All farmers';

  @override
  String get broadcastAllAgents => 'All Development Agents';

  @override
  String get broadcastRegion => 'Region';

  @override
  String get broadcastZone => 'Zone';

  @override
  String get broadcastReachAll => 'Broadcasts reach every Development Agent.';

  @override
  String get broadcastReachRegion => 'Broadcasts reach this region.';

  @override
  String get broadcastReachZone => 'Broadcasts reach this zone.';

  @override
  String get broadcastPreviewAll => 'ALL DEVELOPMENT AGENTS';

  @override
  String broadcastPreviewRegion(String name) {
    return '$name REGION';
  }

  @override
  String broadcastPreviewZone(String name) {
    return '$name ZONE';
  }

  @override
  String get broadcastSendAll => 'Send to all DAs';

  @override
  String broadcastSent(int count) {
    return 'Broadcast sent to $count DA(s).';
  }

  @override
  String get broadcastChooseArea => 'Choose an area before sending.';

  @override
  String get broadcastInvalid =>
      'Add a title of 3 to 140 characters and a message of at least 5 characters.';

  @override
  String get broadcastReceived => 'Received broadcasts';

  @override
  String get broadcastReceivedHint =>
      'Broadcasts sent to you, newest first. Select one to open it and mark it read.';

  @override
  String get broadcastSearch => 'Search broadcast by title ...';

  @override
  String get broadcastNew => 'New';

  @override
  String get broadcastRead => 'Read';

  @override
  String get broadcastSentOn => 'Sent';

  @override
  String get broadcastReceivedOn => 'Received';

  @override
  String get broadcastSource => 'Source';

  @override
  String get broadcastEvidenceLabel => 'Evidence';

  @override
  String get broadcastDownload => 'Download';

  @override
  String broadcastSavedFile(String name) {
    return 'Saved $name';
  }

  @override
  String get broadcastSaveFailed => 'Could not save this file.';

  @override
  String get broadcastTelegramUnavailable =>
      'Telegram delivery is not available yet; use In-App or SMS.';

  @override
  String get broadcastShowing => 'Showing';

  @override
  String broadcastOfCount(int count) {
    return 'of $count broadcasts';
  }

  @override
  String get broadcastPrevious => 'Previous';

  @override
  String get broadcastNext => 'Next';

  @override
  String get broadcastEmpty => 'No broadcasts';

  @override
  String get performance => 'Performance';

  @override
  String get survey => 'Survey';

  @override
  String get surveySearch => 'Search window, survey, lang...';

  @override
  String surveyTemplate(String version) {
    return 'template $version';
  }

  @override
  String get surveyWindow => 'Window';

  @override
  String get surveyLanguage => 'Language';

  @override
  String get surveyResponses => 'Responses';

  @override
  String surveyResponsesOf(int collected, int target) {
    return '$collected of $target';
  }

  @override
  String get surveyAction => 'Action';

  @override
  String get surveyCollect => 'Collect response';

  @override
  String get surveyOpen => 'Open';

  @override
  String get surveyClosing => 'Closing soon';

  @override
  String get surveyClosed => 'Closed';

  @override
  String get surveyEmpty => 'No surveys';

  @override
  String get surveySelectFarmer => 'Select farmer...';

  @override
  String get surveyBegin => 'Select a farmer to begin';

  @override
  String surveyQuestionsConsent(int count) {
    return '$count questions · consent is taken first.';
  }

  @override
  String surveyResponseFor(String name) {
    return 'Response for $name';
  }

  @override
  String get surveyResponseHint =>
      'Use Previous / Next or the question numbers. Questions marked * must be answered.';

  @override
  String surveyAnsweredOf(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String get surveyConsentContinue => 'Farmer consents — continue';

  @override
  String get surveyConsentDecline => 'Farmer declines — end response';

  @override
  String get surveyDeclinedNote =>
      'The farmer declined, so the other questions are not asked. Ending records only the declined consent.';

  @override
  String get surveyPrevious => 'Previous';

  @override
  String get surveyNext => 'Next';

  @override
  String get surveySubmit => 'Submit response';

  @override
  String get surveyEnd => 'End response';

  @override
  String surveyQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String surveyQuestionLabel(int number) {
    return 'Question $number:';
  }

  @override
  String get surveyNeedsAnswer => 'This question needs an answer.';

  @override
  String get surveyMissingTitle => 'Some questions still need an answer';

  @override
  String get surveyMissingOne =>
      '1 required question is not answered yet. Their numbers are marked in red.';

  @override
  String surveyMissingMany(int count) {
    return '$count required questions are not answered yet. Their numbers are marked in red.';
  }

  @override
  String surveyProgressFarmers(int collected, int total) {
    return '$collected of $total farmers';
  }

  @override
  String surveyMinutes(int minutes) {
    return '~$minutes min';
  }

  @override
  String surveyTemplateChip(String version) {
    return 'Template $version';
  }

  @override
  String get surveyLanguages => 'Languages';

  @override
  String get surveyProgress => 'Progress';

  @override
  String get surveySubmitted => 'Response submitted';

  @override
  String get surveyFarmerAnswered => 'answered';

  @override
  String get training => 'Training';

  @override
  String get homeSearchEmpty => 'Nothing matches that search';

  @override
  String get cropReportTitle => 'Crop sown survey';

  @override
  String get livestockReportTitle => 'Livestock survey';

  @override
  String get submitCropReportTitle => 'Crop sown survey';

  @override
  String get submitLivestockReportTitle => 'Livestock survey';

  @override
  String get cropReportIntro =>
      'Select a farmer. Their registry details fill in automatically; complete each Crop Sown stage and submit.';

  @override
  String get cropFarmerLabel => 'Farmer';

  @override
  String get cropSelectFarmer => 'Select farmer';

  @override
  String get cropSelectForm => 'Select form';

  @override
  String get cropFarmerPickTitle => 'Select farmer';

  @override
  String get cropFarmersEmpty => 'No farmers found.';

  @override
  String get cropFormsUnavailable => 'Crop sown forms could not be loaded.';

  @override
  String get cropStartOver => 'Start over';

  @override
  String get cropFilledByForm => 'Filled by the form';

  @override
  String get cropFieldRequired => 'This field is required';

  @override
  String get cropRemove => 'Remove';

  @override
  String get cropAddCultivation => 'Add Cultivation';

  @override
  String get cropAddCluster => 'Add cultivation cluster';

  @override
  String get cropConfirmSubmit => 'Confirm & submit';

  @override
  String get cropSubmitBody =>
      'It goes for approval and can no longer be changed here.';

  @override
  String cropSubmitTitle(String name) {
    return 'Submit crop report for $name?';
  }

  @override
  String cropRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String cropSelectNamed(String label) {
    return 'Select $label';
  }

  @override
  String cropEnterNamed(String label) {
    return 'Enter $label';
  }

  @override
  String get livestockReportIntro =>
      'Pick the farmer, record their animals, health, vaccination, breeding and vital events, and send the form for approval.';

  @override
  String get livestockFindFarmerHint =>
      'Pick the farmer from your list, or type a name or Farmer ID in the box to search.';

  @override
  String get livestockFormsUnavailable =>
      'Livestock forms could not be loaded.';

  @override
  String get intakeConfirmForm => 'Form';

  @override
  String get intakeConfirmCluster => 'Cluster';

  @override
  String get intakeConfirmEntered => 'Entered details';

  @override
  String intakeConfirmMore(String items, int count) {
    return '$items and $count more';
  }

  @override
  String get livestockNothingToSend => 'Nothing to send';

  @override
  String livestockSubmitTitle(String name) {
    return 'Submit Livestock Survey for $name?';
  }

  @override
  String get findFarmer => 'Find Farmer';

  @override
  String get findFarmerHint =>
      'Assigned location, kebele details, and regional placement info';

  @override
  String get farmerIdLabel => 'Farmer ID';

  @override
  String get farmerIdHint => 'Enter farmer ID...';

  @override
  String get editAction => 'Edit';

  @override
  String get changeAction => 'Change';

  @override
  String get cropFarmerEdit => 'Crop farmer edit';

  @override
  String get livestockFarmerEdit => 'Livestock farmer edit';

  @override
  String livestockAnimal(int number) {
    return 'Animal $number';
  }

  @override
  String get livestockRemove => 'Remove';

  @override
  String livestockSelect(String level) {
    return 'Select $level';
  }

  @override
  String get livestockRegion => 'Region';

  @override
  String get livestockZone => 'Zone';

  @override
  String get livestockWoreda => 'Woreda';

  @override
  String get livestockKebele => 'Kebele';

  @override
  String get livestockHoldingLatitude => 'Holding latitude';

  @override
  String get livestockHoldingLongitude => 'Holding longitude';

  @override
  String livestockAge(String years, String months) {
    return '$years Years, $months Months';
  }

  @override
  String get farmerAutoAssigned =>
      'Auto-assigned from KPIs by the aggregation engine (backend)';

  @override
  String fieldsAutofilled(String name) {
    return '12 fields auto-filled for $name';
  }

  @override
  String get fieldsAutofilledBody =>
      'Taken from the farmer\'s Farmer Registry record and last livestock census (marked Auto-filled, read-only). Enter the remaining fields.';

  @override
  String get farmerIdRequired => 'Enter a farmer ID.';

  @override
  String get farmerNotFound => 'No farmer was found for this ID.';

  @override
  String get cropRecords => 'Crop records';

  @override
  String get stagePlanning => 'Planning';

  @override
  String get stageCultivation => 'Cultivation/ Land prep';

  @override
  String get stageSowing => 'Sowing';

  @override
  String get stageHarvesting => 'Harvesting';

  @override
  String get cropSownTab => 'Crop Sown';

  @override
  String get cropCultivationTab => 'Cultivation';

  @override
  String get cropAutoFilled => 'Auto-filled';

  @override
  String get cropFarmerIdentity => 'Farmer Identity';

  @override
  String get cropAddressLocation => 'Address / Location';

  @override
  String get cropPlanningDetails => 'Crop Planning Details';

  @override
  String get cropFarmerName => 'Farmer Name';

  @override
  String get cropFaydaId => 'Fayda ID (FAN)';

  @override
  String get cropYear => 'Crop Year';

  @override
  String get cropYearHint => 'Enter crop year';

  @override
  String get cropProductionSeason => 'Production Season';

  @override
  String get cropSelectProductionSeason => 'Select production season';

  @override
  String get cropSelectSeason => 'Select season';

  @override
  String get cropLocationHierarchy => 'Location Hierarchy';

  @override
  String get cropGeoLatitude => 'Geo Latitude';

  @override
  String get cropGeoLongitude => 'Geo Longitude';

  @override
  String get cropEnterLatitude => 'Enter geo latitude';

  @override
  String get cropEnterLongitude => 'Enter geo longitude';

  @override
  String get cropSeasonMeher => 'Meher';

  @override
  String get cropSeasonBelg => 'Belg';

  @override
  String get cropSeasonIrrigation => 'Irrigation';

  @override
  String get cropPlotNotRegistered => 'Is Plot Not Registered?';

  @override
  String get cropPlotRegistered => 'Is Plot registered';

  @override
  String get cropSelectPlotRegistered => 'Select is plot registered';

  @override
  String get cropSelectPlotCategory => 'Select plot category';

  @override
  String get cropSelectOwnership => 'Select ownership type';

  @override
  String get cropSelectSoil => 'Select soil fertility';

  @override
  String get cropSelectCrop => 'Select crop';

  @override
  String get cropSelectCategory => 'Select crop category';

  @override
  String get cropSelectVariety => 'Select variety';

  @override
  String get cropSelectPrimary => 'Select primary commodity';

  @override
  String get cropSelectSecondary => 'Select secondary commodity';

  @override
  String get cropSelectFpcType => 'Select fpc type';

  @override
  String get cropSelectAgro => 'Select agro-ecological zone';

  @override
  String get cropSelectLeader => 'Select leader';

  @override
  String get cropSelectCoLeader => 'Select co-leader';

  @override
  String get cropSelectCoordinator => 'Select coordinator';

  @override
  String get cropSelectSecretary => 'Select secretary';

  @override
  String get cropCultivationDetails => 'Cultivation / Land Preparation Details';

  @override
  String get cropActualCultivationGc => 'Actual Cultivation Date (GC)';

  @override
  String get cropActualCultivationEc => 'Actual Cultivation Date (EC)';

  @override
  String get cropActualGrowth => 'Actual Growth Duration (days)';

  @override
  String get cropActualArea => 'Actual Crop Area (ha)';

  @override
  String get cropActualYield => 'Actual Yield (quintal)';

  @override
  String get cropCultivationType => 'Cultivation Type';

  @override
  String get cropSelectCultivationType => 'Select cultivation type';

  @override
  String get cropLandPrepMethod => 'Land Preparation Method';

  @override
  String get cropSelectLandPrep => 'Select Land Preparation Method';

  @override
  String get cropActualSeedQty => 'Actual Seed Quantity (kg)';

  @override
  String get cropActualFertilizerType => 'Actual Fertilizer Type';

  @override
  String get cropSelectActualFertilizer => 'Select actual fertilizer type';

  @override
  String get cropActualFertilizerQty => 'Actual Fertilizer Quantity (kg)';

  @override
  String get cropCultivationCluster =>
      'Cultivation Cluster Information Details';

  @override
  String get cropEnterLandId => 'Enter land id';

  @override
  String get cropEnterFpcName => 'Enter fpc name';

  @override
  String get cropEnterDaName => 'Enter da name';

  @override
  String get cropEnterDaMobile => 'Enter da mobile number';

  @override
  String get cropEnterSupervisorName => 'Enter supervisor name';

  @override
  String get cropEnterSupervisorMobile => 'Enter supervisor mobile number';

  @override
  String get cropEnterPlotLat => 'Enter plot latitude';

  @override
  String get cropEnterPlotLng => 'Enter plot longitude';

  @override
  String get cropEnterLocalName => 'Enter local name';

  @override
  String get cropEnterScientificName => 'Enter scientific name';

  @override
  String get cropActualPlan => 'Actual Plan (ha)';

  @override
  String get cropActualCollectedLand => 'Actual Collected Land (Quintal)';

  @override
  String get cropActualCollectedQuintal => 'Actual Collected Quintal';

  @override
  String get cropActualCollectedCombiner => 'Actual Collected by Combiner (ha)';

  @override
  String get cropSowingDetails => 'Sowing Details';

  @override
  String get cropClusterStatus => 'Cluster / Non Cluster Status';

  @override
  String get cropSelectClusterStatus => 'Select Cluster / Non Cluster Status';

  @override
  String get cropSeasonCluster => 'Season (Cluster)';

  @override
  String get cropSelectSeasonCluster => 'Select season (cluster)';

  @override
  String get cropAreaSownCluster => 'Area Sown (ha) (Cluster)';

  @override
  String get cropPestOccurrence => 'Pest / Disease Occurrence';

  @override
  String get cropYes => 'Yes';

  @override
  String get cropNo => 'No';

  @override
  String get cropAreaSown => 'Area Sown (ha)';

  @override
  String get cropActualCropName => 'Actual Crop Name';

  @override
  String get cropSelectActualCrop => 'Select actual crop name';

  @override
  String get cropSowingDateGc => 'Sowing Date (GC)';

  @override
  String get cropSowingDateEc => 'Sowing Date (EC)';

  @override
  String get cropInfestationDetails => 'Infestation Incident Details';

  @override
  String get cropIncidentId => 'Incident Record ID';

  @override
  String get cropEnterIncidentId => 'Enter incident record id';

  @override
  String get cropCropAffected => 'Crop type affected';

  @override
  String get cropSelectCropAffected => 'Select crop type affected';

  @override
  String get cropInfestationType => 'Type of Infestation';

  @override
  String get cropSelectInfestationType => 'Select type of infestation';

  @override
  String get cropPestType => 'Pest Type';

  @override
  String get cropSelectPestType => 'Select pest type';

  @override
  String get cropPestName => 'Pest Name';

  @override
  String get cropSelectPestName => 'Select pest name';

  @override
  String get cropControlPest => 'Method of Control (Pest)';

  @override
  String get cropSelectControlPest => 'Select method of control (pest)';

  @override
  String get cropPesticideType => 'Pesticide Type';

  @override
  String get cropSelectPesticideType => 'Select pesticide type';

  @override
  String get cropPesticideName => 'Pesticide Name';

  @override
  String get cropEnterPesticideName => 'Enter pesticide name';

  @override
  String get cropApplicationFrequency => 'Frequency of Application';

  @override
  String get cropEnterApplicationFrequency => 'Enter frequency of application';

  @override
  String get cropWeedType => 'Weed Type';

  @override
  String get cropSelectWeedType => 'Select weed type';

  @override
  String get cropWeedName => 'Weed Name';

  @override
  String get cropEnterWeedName => 'Enter weed name';

  @override
  String get cropControlWeed => 'Method of Control (Weed)';

  @override
  String get cropSelectControlWeed => 'Select method of control (weed)';

  @override
  String get cropWeedicideType => 'Weedicides Type';

  @override
  String get cropSelectWeedicideType => 'Select weedicides type';

  @override
  String get cropWeedicideName => 'Weedicides Name';

  @override
  String get cropEnterWeedicideName => 'Enter weedicides name';

  @override
  String get cropDiseaseType => 'Disease Type';

  @override
  String get cropSelectDiseaseType => 'Select disease type';

  @override
  String get cropDiseaseName => 'Disease Name';

  @override
  String get cropEnterDiseaseName => 'Enter disease name';

  @override
  String get cropControlDisease => 'Method of Control (Disease)';

  @override
  String get cropSelectControlDisease => 'Select method of control (disease)';

  @override
  String get cropFungicideType => 'Fungicide/Bactericide Type';

  @override
  String get cropSelectFungicideType => 'Select fungicide/bactericide type';

  @override
  String get cropFungicideName => 'Fungicide/Bactericide Name';

  @override
  String get cropEnterFungicideName => 'Enter fungicide/bactericide name';

  @override
  String get cropNutrientType => 'Nutrient Type';

  @override
  String get cropSelectNutrientType => 'Select nutrient type';

  @override
  String get cropNutrientName => 'Nutrient Name';

  @override
  String get cropEnterNutrientName => 'Enter nutrient name';

  @override
  String get cropControlNutrient => 'Method of Control (Nutrient)';

  @override
  String get cropSelectControlNutrient => 'Select method of control (nutrient)';

  @override
  String get cropAmendmentType => 'Fertilizer/Amendment Type';

  @override
  String get cropSelectAmendmentType => 'Select fertilizer/amendment type';

  @override
  String get cropAmendmentName => 'Fertilizer/Amendment Name';

  @override
  String get cropEnterAmendmentName => 'Enter fertilizer/amendment name';

  @override
  String get cropShockType => 'Shock Type';

  @override
  String get cropSelectShockType => 'Select shock type';

  @override
  String get cropShockEvent => 'Shock Event Name/Description';

  @override
  String get cropEnterShockEvent => 'Enter shock event name/description';

  @override
  String get cropControlClimate => 'Method of Control (Climate)';

  @override
  String get cropSelectControlClimate => 'Select method of control (climate)';

  @override
  String get cropRecoveryType => 'Recovery Input Type';

  @override
  String get cropSelectRecoveryType => 'Select recovery input type';

  @override
  String get cropRecoveryName => 'Recovery Input Name';

  @override
  String get cropEnterRecoveryName => 'Enter recovery input name';

  @override
  String get cropGrowthStage => 'Growth Stage';

  @override
  String get cropSelectGrowthStage => 'Select growth stage';

  @override
  String get cropObservationGc => 'Date of Observation(GC)';

  @override
  String get cropObservationEc => 'Date of Observation(EC)';

  @override
  String get cropSeverity => 'Severity Level';

  @override
  String get cropSelectSeverity => 'Select severity level';

  @override
  String get cropEstimatedDamage => 'Estimated Crop Damage (%) or (ha)';

  @override
  String get cropEnterEstimatedDamage =>
      'Enter estimated crop damage (%) or (ha)';

  @override
  String get cropHarvestDetails => 'Harvest Details';

  @override
  String get cropMaturity => 'Crop Maturity Status';

  @override
  String get cropSelectMaturity => 'Select crop maturity status';

  @override
  String get cropHarvestDate => 'Harvest Date';

  @override
  String get cropAreaHarvested => 'Area Harvested (ha)';

  @override
  String get cropQuantityHarvested => 'Quantity Harvested (quintal)';

  @override
  String get cropPostHarvestLoss => 'Post-harvest Loss (%)';

  @override
  String get cropQuantityStored => 'Quantity Stored (quintal)';

  @override
  String get cropQuantitySold => 'Quantity Sold (quintal)';

  @override
  String get cropYieldKg => 'Yield (kg/ha)';

  @override
  String get cropYieldPerformance => 'Yield Performance (%)';

  @override
  String get cropFertilizerEfficiency => 'Fertilizer Efficiency';

  @override
  String get cropLandUtilization => 'Land Utilization Rate';

  @override
  String get cropSeedProductivity => 'Seed Productivity';

  @override
  String get cropSubmitStart => 'Start';

  @override
  String get cropSubmitIntro =>
      'Review the summary below. Auto-filled registry data and your entries will be recorded together.';

  @override
  String get cropRequestSummary => 'REQUEST SUMMARY';

  @override
  String get cropSubmitFarmer => 'Farmer';

  @override
  String get cropSubmitCrop => 'Crop';

  @override
  String get cropSubmitYearSeason => 'Crop year / season';

  @override
  String get cropSubmitRegistry => 'Registry data';

  @override
  String get cropSubmitRegistryValue =>
      'Auto-filled (read-only) from Farmer, Land and Cluster records';

  @override
  String get cropSubmitEntered => 'Fields you entered';

  @override
  String get cropSubmitEnteredValue =>
      'Planning, Cultivation, Sowing and Harvesting details for this crop cycle';

  @override
  String get cropSubmitDate => 'Submission date';

  @override
  String get cropSubmitNotice =>
      'The Woreda office is notified once submitted.';

  @override
  String get cropSubmitAction => 'Submit';

  @override
  String get cropSubmitSuccess => 'Crop report submitted!';

  @override
  String cropSubmitSuccessBody(
    String name,
    String id,
    String crop,
    String year,
    String season,
  ) {
    return 'The Crop Sown report for $name ($id) — $crop, $year $season season — has been submitted and sent to the Woreda office for review.';
  }

  @override
  String get cropSubmitPending => 'Pending Woreda review';

  @override
  String get cropSubmitDone => 'Done';

  @override
  String get cropClusterDetails => 'Cluster Information Details';

  @override
  String get cropEnterClusterId => 'Enter cluster id';

  @override
  String get cropVarietyLabel => 'Variety';

  @override
  String get cropDateSlash => 'dd/mm/yyyy';

  @override
  String get cropLandId => 'Land ID';

  @override
  String get cropPlotCategory => 'Plot Category';

  @override
  String get cropOwnershipType => 'Ownership Type';

  @override
  String get cropTotalLandArea => 'Total Land Area (ha)';

  @override
  String get cropSoilFertility => 'Soil Fertility';

  @override
  String get cropRegion => 'Region';

  @override
  String get cropWoreda => 'Woreda';

  @override
  String get cropGps => 'GPS Coordinate';

  @override
  String get cropSeason => 'Season';

  @override
  String get cropStartGc => 'Start GC';

  @override
  String get cropEndGc => 'End GC';

  @override
  String get cropStartMonth => 'Start Month';

  @override
  String get cropStartDay => 'Start Day';

  @override
  String get cropEndMonth => 'End Month';

  @override
  String get cropEndDay => 'End Day';

  @override
  String get cropDateHint => 'dd-mm-yyyy';

  @override
  String get cropCrop => 'Crop';

  @override
  String get cropVariety => 'Crop Variety';

  @override
  String get cropCategory => 'Crop Category';

  @override
  String get cropLocalName => 'Local Name';

  @override
  String get cropScientificName => 'Scientific Name';

  @override
  String get cropCroppingSystem => 'Cropping System';

  @override
  String get cropSelectCroppingSystem => 'Select cropping system';

  @override
  String get cropPlannedDateGc => 'Planned Date (GC)';

  @override
  String get cropPlannedDateEc => 'Planned Date (EC)';

  @override
  String get cropGrowthDuration => 'Average Growth Duration (days)';

  @override
  String get cropPlannedArea => 'Planned Crop Area (ha)';

  @override
  String get cropExpectedYield => 'Expected Yield (quintals)';

  @override
  String get cropSeedType => 'Seed Type';

  @override
  String get cropSelectSeedType => 'Select seed type';

  @override
  String get cropSeedSource => 'Seed Source';

  @override
  String get cropSelectSeedSource => 'Select seed source';

  @override
  String get cropSeedVariety => 'Seed Variety';

  @override
  String get cropSelectSeedVariety => 'Select seed variety';

  @override
  String get cropSeedQuantity => 'Planned Seed Quantity (kg)';

  @override
  String get cropFertilizerType => 'Planned Fertilizer Type';

  @override
  String get cropSelectFertilizer => 'Select planned fertilizer type';

  @override
  String get cropFertilizerQuantity => 'Planned Fertilizer Quantity (kg)';

  @override
  String get cropPlannedLabour => 'Planned Labour';

  @override
  String get cropWaterSource => 'Water Source';

  @override
  String get cropSelectWater => 'Select water source';

  @override
  String get cropMethod => 'Method';

  @override
  String get cropSelectMethod => 'Select method';

  @override
  String get cropFrequency => 'Frequency';

  @override
  String get cropSelectFrequency => 'Select frequency';

  @override
  String get cropDaName => 'DA Name';

  @override
  String get cropDaMobile => 'DA Mobile Number';

  @override
  String get cropSupervisorName => 'Supervisor Name';

  @override
  String get cropSupervisorMobile => 'Supervisor Mobile Number';

  @override
  String get cropClusterId => 'Cluster ID';

  @override
  String get cropFpcName => 'FPC Name';

  @override
  String get cropEstablishingGc => 'Establishing Date (GC)';

  @override
  String get cropEstablishingEc => 'Establishing Date (EC)';

  @override
  String get cropSubKebele => 'Sub Kebele';

  @override
  String get cropAgroZone => 'Agro-ecological Zone';

  @override
  String get cropPlotLatitude => 'Plot Latitude';

  @override
  String get cropPlotLongitude => 'Plot Longitude';

  @override
  String get cropReference => 'Reference';

  @override
  String get cropReferenceHint => 'Enter reference';

  @override
  String get cropPrimaryCommodity => 'Primary Commodity';

  @override
  String get cropSecondaryCommodity => 'Secondary Commodity';

  @override
  String get cropFpcType => 'FPC Type';

  @override
  String get cropLeader => 'Leader';

  @override
  String get cropCoLeader => 'Co-Leader';

  @override
  String get cropCoordinator => 'Coordinator';

  @override
  String get cropSecretary => 'Secretary';

  @override
  String get cropAreaTimad => 'Total Cultivated Area (Timad)';

  @override
  String get cropAreaHa => 'Total Cultivated Area (ha)';

  @override
  String get cropPlanHa => 'Plan (ha)';

  @override
  String get cropCollectedLand => 'Collected Land (Quintial)';

  @override
  String get cropCollectedQuintal => 'Collected Quintal';

  @override
  String get cropCollectedCombiner => 'Collected by Combiner (ha)';

  @override
  String get cropSmallholders => 'Number of Smallholders';

  @override
  String get cropSaveDraft => 'Save Draft';

  @override
  String get cropAutoSaved => 'Auto-saved';

  @override
  String get cropPreviousStep => 'Previous Step';

  @override
  String get cropNextStep => 'Next Step';

  @override
  String get cropSaveNext => 'Save & Next';

  @override
  String get stageLivestockHolding => 'Livestock Holding';

  @override
  String get stageHerdComposition => 'Herd Composition';

  @override
  String get stageHealthVaccination => 'Health & Vaccination';

  @override
  String get stageFeedingWater => 'Feeding & Water';

  @override
  String get stageProductionSales => 'Production and Sales';

  @override
  String get reportFieldZone => 'Zone';

  @override
  String get reportFieldKebele => 'Kebele';

  @override
  String get reportFieldProvider => 'Service provider';

  @override
  String get reportProviderHint => 'Enter store, bank, market ...';

  @override
  String get visitPlanner => 'Visit Planner';

  @override
  String get logVisitOutcome => 'Log visit outcome';

  @override
  String get planVisit => 'Plan visit';

  @override
  String get visitsUploadEvidence => 'Upload Evidence';

  @override
  String get visitEvidenceSearchHint =>
      'Select a grievance, then upload your documents.';

  @override
  String get visitEvidenceId => 'Grievance ID';

  @override
  String get visitEvidenceIdHint => 'Select a grievance';

  @override
  String get visitEvidencePickerTitle => 'Select grievance';

  @override
  String get visitEvidenceSearchId => 'Search grievance ID';

  @override
  String get visitEvidenceNoGrievances => 'No grievances found';

  @override
  String get visitEvidenceVerified =>
      'Grievance verified. You can now upload documents.';

  @override
  String visitEvidenceFound(String id) {
    return 'Grievance found · $id';
  }

  @override
  String get visitEvidenceSubmittedOn => 'Submitted on';

  @override
  String get visitEvidenceBrowse =>
      'Click to browse or drag and drop documents';

  @override
  String get visitEvidenceResultTitle => 'Evidence submission result';

  @override
  String visitEvidenceResultReview(int count, String ticketId) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'Review the submission status of your $_temp0 for grievance $ticketId.';
  }

  @override
  String visitEvidenceUploadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents uploaded',
      one: '1 document uploaded',
    );
    return '$_temp0';
  }

  @override
  String get visitEvidenceAllAttached =>
      'All documents are attached to the grievance. Each is scanned for viruses and can be opened from the grievance once the scan is complete.';

  @override
  String visitEvidenceSubmissionResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Submission results ($count documents)',
      one: 'Submission results (1 document)',
    );
    return '$_temp0';
  }

  @override
  String get visitEvidenceScanning => 'Uploaded, scanning for viruses';

  @override
  String get visitEvidenceUploaded => 'Uploaded';

  @override
  String get visitTime => 'Time';

  @override
  String get visitVisits => 'Visits';

  @override
  String get visitScheduled => 'SCHEDULED';

  @override
  String get visitDueToday => 'DUE TODAY';

  @override
  String get visitCompleted => 'COMPLETED';

  @override
  String get todaysVisits => 'Today\'s Visits';

  @override
  String get todaysVisitsHint => 'Planning ↔ actual harvest data';

  @override
  String get priorityList => 'Priority List';

  @override
  String get priorityListHint => 'Credit · Market-linked transactions';

  @override
  String get visitNone => 'No visits on this day.';

  @override
  String get visitOutcomeSubtitle =>
      'Visit · Lelise Gudeta · Bako Tibe kebele · 24 Jun 08:30';

  @override
  String get visitType => 'Visit type';

  @override
  String get visitPurpose => 'Visit purpose';

  @override
  String get visitPurposeValue => 'Advisory — teff rust management';

  @override
  String get farmerResponse => 'Farmer response';

  @override
  String get farmerResponseValue => 'Understood — will apply';

  @override
  String get visitObserved => 'What was observed';

  @override
  String get visitObservedValue =>
      'Rust pustules on ~15% of the teff plot; farmer had not yet sprayed. Soil moisture adequate.';

  @override
  String get visitAdvice => 'Advice given';

  @override
  String get visitAdviceValue =>
      'Recommended propiconazole at label rate within 3 days; demonstrated mixing; advised resistant variety next season.';

  @override
  String get visitInputs => 'Inputs/actions logged';

  @override
  String get visitInputsValue => 'Fungicide advisory issued · demo done';

  @override
  String get visitNextNote => 'Note';

  @override
  String get visitNextDate => 'Date';

  @override
  String get visitNextTime => 'Time';

  @override
  String get visitObservedRequired =>
      'Describe what was observed; it becomes the visit\'s outcome.';

  @override
  String get visitNextWhenRequired =>
      'Choose the date and time of the next action.';

  @override
  String get visitAdvisoryQuestion => 'Question';

  @override
  String get visitAdvisoryAnswer => 'Answer';

  @override
  String get visitAdvisoryAdd => 'Add question';

  @override
  String get visitAdvisoryRequired =>
      'Add at least one question the farmer asked on this Advisory visit.';

  @override
  String get visitEvidenceCategory => 'Category';

  @override
  String get visitCategoryCrop => 'Crop';

  @override
  String get visitCategoryLand => 'Land';

  @override
  String get visitCategoryAnimal => 'Animal';

  @override
  String get visitCategoryDocument => 'Document';

  @override
  String get visitNextAction => 'Next action';

  @override
  String get visitNextNone => 'None';

  @override
  String get visitNextFollowUp => 'Follow-up visit';

  @override
  String get visitNextTask => 'Task';

  @override
  String get visitNext => 'Next action & date';

  @override
  String get visitNextValue => 'Follow-up visit · 12 Aug 2026';

  @override
  String get visitPhotos => 'PHOTOS/EVIDENCE (geo-tagged)';

  @override
  String get visitUpload => 'Upload a PDF, JPG, or PNG file';

  @override
  String get visitSaveDraft => 'Save draft';

  @override
  String get visitSubmit => 'Submit visit report';

  @override
  String get visitView => 'View';

  @override
  String get visitReplace => 'Replace';

  @override
  String get visitDiploma => 'Diploma in Plant Science';

  @override
  String get visitDiplomaMeta => 'Jimma University · issued 12 Jul 2018';

  @override
  String get visitClimate => 'Climate-Smart Agriculture';

  @override
  String get visitClimateMeta => 'Agrilearn · completed 03 Jun 2026';

  @override
  String get visitIpm => 'Integrated Pest Management';

  @override
  String get visitIpmMeta => 'Ethiopian Agricultural Transformation Institute';

  @override
  String get visitsCompletedCount => 'Completed';

  @override
  String get visitsPlannedWeek => 'Planned this week';

  @override
  String get visitsPlanned => 'Planned';

  @override
  String get visitsMissed => 'Missed / rescheduled';

  @override
  String get visitsOnTime => 'On-time rate';

  @override
  String get visitsAllDates => 'All dates';

  @override
  String get visitsForToday => 'For today';

  @override
  String get visitsForAllDates => 'For all dates';

  @override
  String get visitsSearchHint => 'Search name, farmer ID, phone ...';

  @override
  String get visitsDownload => 'Download';

  @override
  String visitsListTotal(int count) {
    return 'Visits $count total';
  }

  @override
  String get visitsAdvanced => 'Advanced Filters';

  @override
  String get visitsStart => 'Start';

  @override
  String get visitsReschedule => 'Reschedule';

  @override
  String get visitsCancel => 'Cancel';

  @override
  String get visitsEmpty => 'No visits for this date';

  @override
  String get visitsFarmer => 'Farmer';

  @override
  String get visitsKebele => 'Kebele';

  @override
  String get visitsPurpose => 'Purpose';

  @override
  String get visitsStatus => 'Status';

  @override
  String get visitsDash => '—';

  @override
  String get planFieldVisit => 'Plan a field visit';

  @override
  String get planFieldVisitHint => 'Plan a field visit and notify the farmer';

  @override
  String get planFarmerName => 'Lelise Gudeta';

  @override
  String get planFarmerMeta => 'FR-88466 · Bako Tibe, Bako';

  @override
  String get planChange => 'Change';

  @override
  String get planVisitType => 'Visit type*';

  @override
  String get planTypeAdvisory => 'Advisory';

  @override
  String get planTypeCrop => 'Crop survey';

  @override
  String get planTypeServices => 'Services';

  @override
  String get planTypeFollow => 'Follow-up';

  @override
  String get planPurpose => 'Purpose/objective*';

  @override
  String get planPurposeValue =>
      'Planning-round crop survey — record plot boundary and crop split';

  @override
  String get planDate => 'Date*';

  @override
  String get planTime => 'Time*';

  @override
  String get planTimePast => 'For today, pick the current time or later.';

  @override
  String get planDuration => 'Duration';

  @override
  String get planLocation => 'Location';

  @override
  String get planLocationValue => 'Addis Ababa';

  @override
  String get planPriority => 'Priority';

  @override
  String get planPriorityHigh => 'High';

  @override
  String get planPriorityMedium => 'Medium';

  @override
  String get planPriorityLow => 'Low';

  @override
  String get planAutoCompiled => 'Auto-compiled from submitted visit outcomes';

  @override
  String get planCancel => 'Cancel';

  @override
  String get planVisitGathering => 'Plan visit / gathering';

  @override
  String get planModeVisit => 'Plan a visit (upto 5)';

  @override
  String get planModeGathering => 'Gathering (upto 20)';

  @override
  String get planGatheringTitle => 'Plan a gathering';

  @override
  String get visitsLog => 'Visits log';

  @override
  String dayVisitCount(int count) {
    return '$count visits';
  }

  @override
  String get gatheringBadge => 'GATHERING';

  @override
  String get visitOverdue => 'Overdue';

  @override
  String get visitScheduledLabel => 'Scheduled';

  @override
  String get visitDetailFailed => 'This visit could not be loaded.';

  @override
  String get planInvitedFarmers => 'Invited farmers*';

  @override
  String get planFarmers => 'Farmers*';

  @override
  String get planGatheringName => 'Title*';

  @override
  String get planGatheringTitleHint => 'Enter a gathering title';

  @override
  String get planGatheringPurpose => 'Purpose/objective';

  @override
  String get planGatheringPurposeHint => 'Enter the purpose of the gathering';

  @override
  String get planVenue => 'Venue*';

  @override
  String get planVenueHint => 'Enter the venue';

  @override
  String get planLandmark => 'Landmark';

  @override
  String get planLandmarkHint => 'Enter a landmark';

  @override
  String get planLatitude => 'Latitude';

  @override
  String get planLatitudeHint => 'Enter latitude';

  @override
  String get planLongitude => 'Longitude';

  @override
  String get planLongitudeHint => 'Enter longitude';

  @override
  String get planLatLngBoth =>
      'Enter both latitude and longitude, or leave both empty.';

  @override
  String get planEmptyNa => 'NA';

  @override
  String get planRemove => 'Remove';

  @override
  String get planGatheringAction => 'Plan gathering';

  @override
  String get gatheringPlannedTitle => 'Gathering planned';

  @override
  String get gatheringTime => 'Time';

  @override
  String get gatheringVenue => 'Venue';

  @override
  String get gatheringStatus => 'Status';

  @override
  String gatheringAttendees(int count) {
    return 'Attendees ($count)';
  }

  @override
  String gatheringSmsStatus(String status) {
    return 'SMS $status';
  }

  @override
  String get gatheringMarkCompleted => 'Mark completed';

  @override
  String get gatheringDetailFailed => 'This gathering could not be loaded.';

  @override
  String get planSearchFarmers => 'Search name, phone, kebele...';

  @override
  String get planSearchAction => 'Search';

  @override
  String get planTickFarmers =>
      'Tick the farmers to visit. Select more than one to plan a batch visit.';

  @override
  String get planBatchTypeHint =>
      'The visit type below is the same for every farmer. Date, time, duration, purpose and location are set on each farmer above.';

  @override
  String get planTypeCropSurvey => 'Crop Survey';

  @override
  String get planTypeLivestock => 'Livestock Survey';

  @override
  String get planPurposeObjective => 'Purpose / objective *';

  @override
  String get planPurposeHint => 'Enter the purpose of the visit';

  @override
  String get planTodayOrLater => 'Today or later.';

  @override
  String get planPriorityReason => 'Priority reason';

  @override
  String get planPriorityReasonHint => 'e.g. Overdue by 4 days';

  @override
  String get planPlotReference => 'Plot reference';

  @override
  String get planFromPlots => 'From the farmer\'s registered plots';

  @override
  String get planNoGps => 'This plot has no GPS in its land record';

  @override
  String get planFromPickedPlot => 'From the picked plot';

  @override
  String get planNoPlots => 'No plots registered';

  @override
  String get planNoPlotBlocked =>
      'This farmer has no registered plot, so a visit cannot be planned.';

  @override
  String get planNotifySms => 'Notify the farmer by SMS';

  @override
  String get planSelectPlot => 'Select a plot';

  @override
  String get planSelectedMark => 'Selected ✓';

  @override
  String planHaHeads(String hectares, int heads) {
    return '$hectares ha · — $heads heads';
  }

  @override
  String planSelectedCount(int count, int limit) {
    return '$count of $limit selected · You can select up to $limit farmers';
  }

  @override
  String get activityReport => 'Activity report — 2026-W45';

  @override
  String get activityLog => 'Activity log';

  @override
  String get exportReport => 'Export report';

  @override
  String get visitsCompletedStat => 'Visits completed';

  @override
  String get farmersReached => 'Farmers reached';

  @override
  String get advisoriesIssued => 'Advisories issued';

  @override
  String get issuesRaised => 'Issues raised';

  @override
  String get followUps => 'Follow-ups';

  @override
  String get visitPlannedTitle => 'Visit Planned';

  @override
  String get draftSavedTitle => 'Draft Saved';

  @override
  String get visitSavedBody =>
      'The visit is saved. The farmer is notified by SMS.';

  @override
  String visitPlannedBody(
    String type,
    String farmer,
    String date,
    String time,
    String id,
  ) {
    return '$type visit with $farmer on $date at $time is saved as $id. The farmer is notified by SMS.';
  }

  @override
  String visitPlannedBodyNoId(
    String type,
    String farmer,
    String date,
    String time,
  ) {
    return '$type visit with $farmer on $date at $time is saved. The farmer is notified by SMS.';
  }

  @override
  String get planLocationCodesMissing =>
      'Location codes are missing for this farmer, so the visit cannot be planned.';

  @override
  String get exportCsv => 'CSV file (.csv)';

  @override
  String get exportPdf => 'PDF document (.pdf)';

  @override
  String get exportExcel => 'Excel spreadsheet (.xlsx)';

  @override
  String get exportAction => 'Export';

  @override
  String get todaysVisitsScreen => 'Today\'s visits';

  @override
  String get todaysVisitsArranged =>
      'Visits you\'ve arranged with farmers for Mon 24 June';

  @override
  String todaysVisitsFor(String day) {
    return 'Visits you\'ve arranged with farmers for $day';
  }

  @override
  String get todaysVisitLocations => 'Today\'s Visit Locations';

  @override
  String todaysVisitOrder(int count, String day) {
    return '$count visits · $day · in the order you arranged them';
  }

  @override
  String get visitsNotConfirmed => 'Not yet confirmed';

  @override
  String get viewVisitLocations => 'View visit locations';

  @override
  String get visitsArrangeNote =>
      'You arrange and order visits directly with farmers based on their availability - the app does not assign or optimise routes.';

  @override
  String plannedArrival(String time) {
    return 'Planned arrival · $time';
  }

  @override
  String get confirmedMorning => 'Confirmed · 8:00am';

  @override
  String get confirmedAfternoon => 'Confirmed · after 2 pm';

  @override
  String get tentativeSms => 'Tentative · reconfirm by SMS';

  @override
  String get visitCompletedLabel => 'Completed';

  @override
  String get startVisitFarmer => 'Start visit · Abebe Kebede';

  @override
  String get openInMaps => 'Open in maps';

  @override
  String get visitPlaceBako => 'Bako Tibe, Bako Tibe';

  @override
  String get farmerBontu => 'Bontu Roba';

  @override
  String get farmerChaltu => 'Chaltu Dinkesa';

  @override
  String get farmerAbebe => 'Abebe Kebede';

  @override
  String get farmerTadesse => 'Tadesse Alemu';

  @override
  String get priorityListScreen => 'Priority list';

  @override
  String get priorityListDetail =>
      'Farmers with critical issues flagged for attention';

  @override
  String get prioritySchedule => 'Schedule';

  @override
  String get issueArmyworm => 'Armyworm infestation';

  @override
  String get issueSalinity => 'Soil salinity test';

  @override
  String get issueIrrigation => 'Irrigation audit';

  @override
  String get issueFertilizer => 'Fertilizer delivery delay';

  @override
  String get syncAwaiting => 'Awaiting sync';

  @override
  String get syncConflictsLabel => 'Conflicts';

  @override
  String get syncConflict => 'Conflict';

  @override
  String get syncFailedLabel => 'Failed';

  @override
  String get syncDeviceStorage => 'Device storage';

  @override
  String get syncStorageValue => '71%';

  @override
  String get syncDeviceQueue => 'Device sync queue';

  @override
  String get syncDeviceQueueHint =>
      'Everything captured on this device that hasn\'t reached the server';

  @override
  String get syncSearchHint => 'Search here';

  @override
  String get syncAction => 'Sync';

  @override
  String get syncFarmerUpdate => 'Farmer update';

  @override
  String get syncFarmerDetail => 'Abebe Kebede · abebe-kebede';

  @override
  String get syncVisitOutcome => 'Visit outcome';

  @override
  String get syncVisitDetail => 'Visit 16 Sep · Chaltu Dinkesa';

  @override
  String get syncSurveyResponse => 'Survey response';

  @override
  String get syncSurveyDetail => 'Meher satisfaction · chaltu-dink';

  @override
  String get syncGrievanceItem => 'Grievance';

  @override
  String get syncGrievanceDetail => 'On behalf of Tigist Worku';

  @override
  String get syncAwaitingCount => '4';

  @override
  String get syncConflictCountValue => '1';

  @override
  String get syncFailedCountValue => '1';

  @override
  String get farmersAssignments => 'Assignments';

  @override
  String get farmersAdd => 'Add new farmer';

  @override
  String get farmersSearchHint => 'Search name, farmer ID, phone ...';

  @override
  String get farmersPlanGathering => 'Plan a visit / gathering';

  @override
  String farmersPlanGatheringCount(int count) {
    return 'Plan a visit / gathering ($count)';
  }

  @override
  String farmersAddModel(int count) {
    return 'Add to Model Farmers ($count)';
  }

  @override
  String get farmersAddModelTitle => 'Add to Model Farmers';

  @override
  String get farmersSelectedOne => '1 farmer selected';

  @override
  String farmersSelectedMany(int count) {
    return '$count farmers selected';
  }

  @override
  String get farmersPackageRecord =>
      'The farmer\'s kebele, woreda, zone and region are taken from their Farmer Registry record.';

  @override
  String get farmersLand => 'Land';

  @override
  String get farmersPlots => 'Plots';

  @override
  String get farmersApprovedDate => 'Approved date';

  @override
  String get farmersAction => 'Action';

  @override
  String get farmersView => 'View';

  @override
  String get farmersEmptyTitle => 'No farmers in your area yet';

  @override
  String get farmersEmptyBody => 'Approved farmers in your scope appear here.';

  @override
  String get farmersPlannedWeek => 'Planned this week';

  @override
  String get farmersCompleted => 'Completed';

  @override
  String get farmersMissed => 'Missed /rescheduled';

  @override
  String get farmersOnTime => 'On-time rate';

  @override
  String get farmersPlanned => 'Planned';

  @override
  String get farmersCancelled => 'Cancelled';

  @override
  String get farmersCouldNotLoad => 'Couldn\'t load this list';

  @override
  String get farmersCouldNotLoadBody =>
      'The service did not respond. Retry, or check the sync queue.';

  @override
  String get farmersRetry => 'Retry';

  @override
  String get farmersMyKebele => 'My kebele';

  @override
  String get farmersLinked => 'Linked farmers';

  @override
  String get farmersEffective => 'Effective since';

  @override
  String get farmersAssignedBy => 'Assigned by';

  @override
  String get farmersDash => '-';

  @override
  String farmersWoredaLine(String code) {
    return '$code woreda';
  }

  @override
  String get farmersNoneAssignedYet => 'No farmer assigned to you yet';

  @override
  String get farmersNoFarmers => 'No farmer assigned';

  @override
  String get farmersWoredaSupervisor => 'Woreda supervisor';

  @override
  String get farmersAssignedEmpty => '—';

  @override
  String get farmersAssignmentHeading => 'My assignment from supervisor';

  @override
  String get farmersAssignmentSearch => 'Search Agent, DA-ID, Woreda, ...';

  @override
  String get farmersAssignedToMe => 'Farmers assigned to me';

  @override
  String get farmersSerial => 'S. No.';

  @override
  String farmersAssignedCount(int count) {
    return '$count assigned';
  }

  @override
  String get farmersAssignedSearch =>
      'Search Farmer-ID, Farmer name, Assigned by...';

  @override
  String farmersShowing(int from, int to, int total) {
    return 'Showing $from–$to of $total farmers';
  }

  @override
  String get farmersAgentAssignment => 'Agent assignment';

  @override
  String get farmersAgentAssignmentTitle => 'Agent Assignment';

  @override
  String get farmersAssignFarmer => '+ Assign Farmer';

  @override
  String get farmersAssignKebele => '+ Assign Kebele';

  @override
  String get farmersKebeleTab => 'Kebele assignment';

  @override
  String get farmersFarmerTab => 'Farmer assignment';

  @override
  String get farmersActive => 'Active';

  @override
  String get farmersKebeleAssigned => 'Kebele Assigned';

  @override
  String get farmersFarmerAssigned => 'Farmer Assigned';

  @override
  String get farmersEffectiveDate => 'Effective date';

  @override
  String get farmersFarmerCount => 'Farmer count';

  @override
  String get farmersAssignmentId => 'Assignment';

  @override
  String get farmersAssignedOn => 'Assigned on';

  @override
  String get farmersAssignKebeleTitle => 'Assign Kebele';

  @override
  String get farmersAssignKebeleHint =>
      'Plan a field visit and notify the farmer';

  @override
  String get farmersAssignFarmerTitle => 'Assign Farmer';

  @override
  String get farmersAssignFarmerHint => 'Choose the farmer and the agent';

  @override
  String get farmersRegion => 'Region';

  @override
  String get farmersZone => 'Zone';

  @override
  String get farmersAgent => 'Agent';

  @override
  String get farmersFarmer => 'Farmer';

  @override
  String get farmersReason => 'Reason';

  @override
  String get farmersValidateCommit => 'Validate & Commit';

  @override
  String get farmersAssignCancel => 'Cancel';

  @override
  String get farmersAssignRequired => 'Fill every required field.';

  @override
  String get farmersAssignmentSaved => 'Assignment submitted';

  @override
  String get farmersApprovals => 'Approvals';

  @override
  String get farmersAwaitingVerification => 'Awaiting verification';

  @override
  String get farmersApproved => 'Approved';

  @override
  String get farmersRejected => 'Rejected';

  @override
  String get farmersSelfInitiated => 'Self-initiated';

  @override
  String get farmersSubmittedData => 'Submitted data';

  @override
  String get farmersAgentUser => 'Agent user';

  @override
  String get farmersGeofence => 'Geofence';

  @override
  String get farmersNotChecked => 'Not checked';

  @override
  String get farmersWorkflowState => 'Workflow state';

  @override
  String get farmersPending => 'Pending';

  @override
  String get farmersAuditTrail => 'Audit trail';

  @override
  String get farmersSubmitted => 'Submitted';

  @override
  String get farmersWaitingApproval => 'waiting for approval';

  @override
  String get farmersReviewerNote => 'Reviewer feedback note';

  @override
  String get farmersRemarkHint => 'Add a remark (kept on the assignment)...';

  @override
  String get farmersApprove => 'Approve';

  @override
  String get farmersReject => 'Reject';

  @override
  String get farmersKebeleAssignment => 'Kebele assignment';

  @override
  String get farmersRecentAssignmentActivity => 'RECENT ASSIGNMENT ACTIVITY';

  @override
  String farmersAssignedToYou(String name) {
    return '$name assigned to you';
  }

  @override
  String farmersKebeleAssignedToYou(String kebele) {
    return '$kebele Kebele assigned to you';
  }

  @override
  String farmersSubmittedBy(String name, String id) {
    return 'Submitted by $name (Agent ID: $id)';
  }

  @override
  String get farmersAdvancedFilters => 'Advanced Filters';

  @override
  String get farmersDaId => 'DA-ID';

  @override
  String get farmersWoreda => 'Woreda';

  @override
  String get farmersKebele => 'Kebele';

  @override
  String get farmersFarmers => 'Farmers';

  @override
  String farmersSince(String date) {
    return 'since $date';
  }

  @override
  String get farmersStartTitle => 'Start visit';

  @override
  String get farmersStartBody =>
      'Starting a visit checks you in at the farm. The arrival time and location are saved with the visit.';

  @override
  String get farmersArrival => 'Arrival time';

  @override
  String get farmersArrivalValue => '05:08 PM';

  @override
  String get farmersGps => 'GPS location';

  @override
  String get farmersGpsValue => 'XXXX';

  @override
  String get farmersVisitLabel => 'Visit';

  @override
  String get farmersCheckIn => 'Check in';

  @override
  String farmersPresent(String id) {
    return 'I am at the farm and $id is present for this visit.';
  }

  @override
  String farmersPlannedOn(String id) {
    return '$id · planned Nov 05, 2026';
  }

  @override
  String get farmersVisitWhen => 'Nov 05, 2026';

  @override
  String get farmersVisitClock => '11:30';

  @override
  String get visitsToday => 'Today';

  @override
  String get farmersInProgress => 'In progress';

  @override
  String get farmersMissedStatus => 'Missed';

  @override
  String get farmersLogOutcome => 'Log outcome';

  @override
  String farmersVisitsTotal(int count) {
    return 'Visits $count total';
  }

  @override
  String get farmersAnyDate => 'Any date';

  @override
  String get visitDetailsTitle => 'Visit Details';

  @override
  String get visitInformation => 'Visit Information';

  @override
  String get visitIdLabel => 'Visit ID';

  @override
  String get visitAgent => 'Agent';

  @override
  String get visitWhen => 'Date & time';

  @override
  String get visitPlot => 'Plot reference';

  @override
  String get visitDuration => 'Estimated duration';

  @override
  String get visitTimeline => 'Status timeline';

  @override
  String get visitEvidence => 'Evidence';

  @override
  String get visitDetailPurpose => 'Purpose';

  @override
  String get visitLocation => 'Location (lat, lng)';

  @override
  String visitFarmerPlace(String place) {
    return 'Farmer : $place kebele';
  }

  @override
  String visitMinutes(int count) {
    return '$count min';
  }

  @override
  String visitGeoTag(String lat, String lng) {
    return 'Geo-tag $lat, $lng';
  }

  @override
  String get rescheduleSelect => 'Select a reason';

  @override
  String get beneficiariesAdd => 'Add Model farmer';

  @override
  String get beneficiariesAddSubtitle =>
      'Link farmers from your list to a package';

  @override
  String get beneficiariesEmptyTitle => 'No farmers match the selected filters';

  @override
  String get beneficiariesEmptyBody =>
      'Clear a filter or try a different search.';

  @override
  String beneficiariesRule(String crops) {
    return 'primary crop =${crops}AND land>0.5 ha';
  }

  @override
  String get beneficiariesSubsidyTitle => 'Package 1';

  @override
  String get beneficiariesSubsidyBody => 'MoA input voucher 2026/27';

  @override
  String get beneficiariesPackageCrops => 'Teff, Wheat';

  @override
  String get beneficiariesPackageKebeles => 'Gedo, Adea';

  @override
  String beneficiariesSubsidyRule(String crops) {
    return 'primary crop ∈ $crops AND land ≥ 0.5 ha';
  }

  @override
  String get beneficiariesSubsidyCount => '142';

  @override
  String get beneficiariesCreditTitle => 'Package 2';

  @override
  String get beneficiariesCreditBody => 'Access to Credit (partner banks)';

  @override
  String get beneficiariesCreditRule =>
      'Fayda verified AND no open credit application';

  @override
  String get beneficiariesCreditCount => '123';

  @override
  String get beneficiariesDroughtTitle => 'Package 3';

  @override
  String get beneficiariesDroughtBody => 'Emergency seed distribution';

  @override
  String beneficiariesDroughtRule(String kebeles) {
    return 'kebele ∈ $kebeles';
  }

  @override
  String get beneficiariesDroughtCount => '118';

  @override
  String get beneficiariesWomenTitle => 'Package 4';

  @override
  String get beneficiariesWomenBody => 'Livelihood grant (ATI)';

  @override
  String get beneficiariesWomenRule => 'household head = female';

  @override
  String get beneficiariesWomenCount => '64';

  @override
  String get beneficiariesFarmer => 'Farmers';

  @override
  String get beneficiariesFarmerField => 'Farmer';

  @override
  String get beneficiariesClickToFilter => 'Click to filter';

  @override
  String get beneficiariesFilterActive => 'Filter active';

  @override
  String get beneficiariesSelected => 'Selected';

  @override
  String get beneficiariesAllFarmersFilter => 'All Farmers';

  @override
  String get beneficiariesAllPackages => 'All Packages';

  @override
  String get beneficiariesViewCriteria => 'View criteria';

  @override
  String get beneficiariesNoDescription => 'No package description';

  @override
  String get beneficiariesNoPackageInfo => 'No package info provided';

  @override
  String get beneficiariesCriteriaTitle => 'Eligibility Criteria';

  @override
  String get beneficiariesNoCriteria =>
      'This package has no eligibility criteria yet.\nAn administrator must add them before farmers can be added.';

  @override
  String get beneficiariesSelectFarmers => 'Select farmers';

  @override
  String get beneficiariesSelectAll => 'Select all';

  @override
  String get beneficiariesClearAll => 'Clear all';

  @override
  String get beneficiariesApply => 'Apply';

  @override
  String get beneficiariesLinked => 'Linked';

  @override
  String get beneficiariesAddedBy => 'Added by';

  @override
  String get beneficiariesAllFarmers => 'All farmers';

  @override
  String beneficiariesFarmersChosen(int count) {
    return '$count farmers selected';
  }

  @override
  String get beneficiariesFarmerHint =>
      'Only farmers linked to you appear here (Farmer Registry is the source of records).';

  @override
  String get beneficiariesSegment => 'Package';

  @override
  String get beneficiariesSelectSegment => 'Select from dropdown';

  @override
  String get beneficiariesSegmentHint =>
      'Membership is verified against the package rule before enrolment.';

  @override
  String get beneficiariesAddAction => 'Add';

  @override
  String get beneficiariesConfirmEligibility => 'Confirm eligibility';

  @override
  String beneficiariesFarmerOf(String package, int index, int total) {
    return '$package · Farmer $index of $total';
  }

  @override
  String get beneficiariesTickCriteria =>
      'Tick each criterion this farmer meets:';

  @override
  String get beneficiariesConfirmAndAdd => 'Confirm and add';

  @override
  String get beneficiariesPendingStatus => 'Pending verification';

  @override
  String get beneficiariesLinkedJustNow => 'Just now';

  @override
  String get farmerProfileBar => 'Farmer profile';

  @override
  String farmerProfileTitle(String name) {
    return 'Farmer profile - $name';
  }

  @override
  String get farmerProfileActive => 'Active';

  @override
  String get farmerProfileSource => 'Sourced from Farmer Registry · read-only';

  @override
  String get farmerProfileEmailNa => 'NA';

  @override
  String get farmerProfilePlanVisitBody => 'Schedule a field visit';

  @override
  String get farmerProfileServices => 'Services';

  @override
  String get farmerProfileServicesBody => 'Credit applications';

  @override
  String get farmerServicesIntro =>
      'The farmer\'s credit applications with the partner bank. Assessment and approval happen at the bank; this view mirrors their status.';

  @override
  String farmerServicesTitle(String name) {
    return 'Services - $name';
  }

  @override
  String get farmerServicesEmptyTitle =>
      'No credit applications for this farmer yet';

  @override
  String get farmerServicesEmptyBody =>
      'Applications the partner bank receives for this farmer appear here.';

  @override
  String get farmerServicesCredit => 'Credit applications';

  @override
  String farmerServicesCount(int count, String id) {
    return '$count for $id';
  }

  @override
  String get farmerServicesNew => '+ New Credit Application';

  @override
  String get farmerServicesProduct => 'Product';

  @override
  String get farmerServicesAmount => 'Amount';

  @override
  String get farmerServicesBank => 'Bank';

  @override
  String farmerServicesApplication(String id) {
    return 'Application $id';
  }

  @override
  String get farmerServicesApplicant => 'Applicant';

  @override
  String get farmerServicesStatus => 'Status';

  @override
  String get farmerServicesStage => 'Stage';

  @override
  String get farmerServicesWoreda => 'Woreda';

  @override
  String get farmerServicesKebele => 'Kebele';

  @override
  String get farmerServicesSupportingDoc => 'Supporting doc';

  @override
  String get farmerServicesMore => 'More details';

  @override
  String get farmerServicesMobile => 'Mobile';

  @override
  String get farmerServicesGender => 'Gender';

  @override
  String get farmerServicesLandSize => 'Land size';

  @override
  String get farmerServicesMainCrop => 'Main crop';

  @override
  String get farmerServicesRepayment => 'Repayment period';

  @override
  String get farmerServicesInterest => 'Interest rate';

  @override
  String get farmerServicesSubmittedOn => 'Submitted on';

  @override
  String get farmerServicesLead => 'Lead credit information';

  @override
  String get farmerServicesLoanType => 'Loan type';

  @override
  String get farmerServicesPurpose => 'Purpose';

  @override
  String get farmerServicesStatusDocument => 'Document verification';

  @override
  String get farmerServicesStatusDisbursement => 'Disbursement';

  @override
  String get farmerServicesStatusClosed => 'Closed';

  @override
  String get farmerProfileRaiseBody => 'Via Grievance Service';

  @override
  String get farmerProfileRequestUpdate => 'Request update';

  @override
  String get farmerProfileRequestUpdateBody => 'Routed to Woreda';

  @override
  String get farmerProfileConsent => 'Consent';

  @override
  String get farmerProfileConsentBody => 'View or withdraw';

  @override
  String get farmerProfileTotalPlots => 'Total plots';

  @override
  String get farmerProfileTotalLand => 'Total land';

  @override
  String get farmerProfileVisits => 'Visits';

  @override
  String get farmerProfileLastVisit => 'Last visit';

  @override
  String farmerProfileLandValue(String area) {
    return '$area ha';
  }

  @override
  String farmerProfilePending(int count) {
    return '$count pending updates';
  }

  @override
  String get farmerProfileHoldings => 'Holdings';

  @override
  String get farmerProfileCropSown => 'Crop details';

  @override
  String get farmerProfileLivestock => 'Livestock details';

  @override
  String get farmerProfileVisitHistory => 'Visit history';

  @override
  String get farmerProfileDocuments => 'Documents';

  @override
  String get farmerProfileAdvisory => 'Advisory';

  @override
  String get farmerProfileHoldingsTitle => 'Holdings and Plots';

  @override
  String get farmerProfileNoPlots =>
      'No plots recorded in the Farmer Registry.';

  @override
  String get farmerProfilePlot => 'Plot';

  @override
  String get farmerProfileLandUse => 'Land Use';

  @override
  String get farmerProfileArea => 'Area';

  @override
  String get farmerProfileSoil => 'Soil Fertility';

  @override
  String get farmerProfileKebele => 'Kebele';

  @override
  String get farmerProfileOwnership => 'Ownership';

  @override
  String get farmerProfileCropSownTab => 'Crop Sown';

  @override
  String get farmerProfilePlanning => 'Planning';

  @override
  String get farmerProfileCultivation => 'Cultivation / Land Preparation';

  @override
  String get farmerProfileSowing => 'Sowing';

  @override
  String get farmerProfileHarvest => 'Harvest';

  @override
  String get farmerProfileIdentity => 'Farmer Identity';

  @override
  String get farmerProfileFarmerId => 'Farmer ID';

  @override
  String get farmerProfileFarmerName => 'Farmer name';

  @override
  String get farmerProfileFayda => 'Fayda ID (FAN)';

  @override
  String get farmerProfileCropYear => 'Crop year';

  @override
  String get farmerProfileSeason => 'Production season';

  @override
  String get farmerProfileAddress => 'Address / Location';

  @override
  String get farmerProfileHierarchy => 'Location hierarchy';

  @override
  String get farmerProfileLatitude => 'Geo latitude';

  @override
  String get farmerProfileNoAdvisoryTitle => 'No advisory questions yet';

  @override
  String get farmerProfileNoAdvisoryBody =>
      'Use Plan a visit and choose the Advisory visit type to record the farmer\'s questions and your answers.';

  @override
  String get farmerProfileNoDocuments => 'No documents';

  @override
  String get farmerProfileNoCrops =>
      'No crop has been recorded for this farmer yet.';

  @override
  String get farmerProfileLongitude => 'Geo longitude';

  @override
  String get farmerProfileNoLivestockTitle => 'No livestock on record';

  @override
  String farmerProfileNoLivestockBody(String id) {
    return 'The registry returned no livestock submissions or records for $id. A submitted Livestock survey shows here.';
  }

  @override
  String get farmerProfileLivestockRecord => 'Livestock Record';

  @override
  String get farmerProfileLivestockId => 'Application reference';

  @override
  String get farmerProfileStatus => 'Status';

  @override
  String get farmerProfileNoRecords => 'No records';

  @override
  String get farmerProfileHeadCount => 'Head count (alive)';

  @override
  String get farmerProfileSurveyPersonnel => 'Survey Personnel';

  @override
  String get farmerProfileDaName => 'DA Name';

  @override
  String get farmerProfileDaMobile => 'DA Mobile Number';

  @override
  String get farmerProfileSupervisor => 'Supervisor Name';

  @override
  String get farmerProfileSupervisorMobile => 'Supervisor Mobile Number';

  @override
  String get farmerProfileLocation => 'Location';

  @override
  String get farmerProfileZone => 'Zone';

  @override
  String get farmerProfileWoreda => 'Woreda';

  @override
  String get farmerProfileTabFarmer => 'Farmer';

  @override
  String get farmerProfileTabLivestock => 'Livestock';

  @override
  String get farmerProfileTabHealth => 'Health & Vaccination';

  @override
  String get farmerProfileTabBreeding => 'Breeding & Vital Events';

  @override
  String get farmerProfileTabImports => 'Imports & Audit';

  @override
  String get farmerProfileImportsUnavailable =>
      'The Livestock API does not provide this yet.';

  @override
  String get farmerProfileVisitHistoryTitle => 'Visit History';

  @override
  String get farmerProfileNoVisits => 'No visits with this farmer yet.';

  @override
  String get farmerProfileDocumentsBody =>
      'Documents attached to this farmer\'s visits and grievances';

  @override
  String get farmerProfileDocumentsAll => 'All';

  @override
  String get farmerProfileVisitDocuments => 'Visit documents';

  @override
  String get farmerProfileGrievanceDocuments => 'Grievance documents';

  @override
  String get farmerProfileDash => '—';

  @override
  String get farmerDetailLoadError => 'Could not load these details.';

  @override
  String get farmerDetailRecord => 'Record';

  @override
  String get farmerDetailOffline =>
      'You are offline. Connect to the internet and try again.';

  @override
  String get farmerDetailPartialError => 'Some details could not be loaded.';

  @override
  String get farmerDetailHoldingsSummary => 'Holdings summary';

  @override
  String get farmerDetailOwnedArea => 'Owned land';

  @override
  String get farmerDetailRentedArea => 'Rented land';

  @override
  String get farmerDetailSharedArea => 'Crop-sharing land';

  @override
  String get farmerDetailFarmingType => 'Farming type';

  @override
  String get farmerDetailOtherKebele => 'Other kebele';

  @override
  String get farmerDetailAcquisition => 'Means of acquisition';

  @override
  String get farmerDetailAcquiredOn => 'Year of acquisition';

  @override
  String get farmerDetailCertificate => 'Certificate provided';

  @override
  String get farmerDetailGps => 'GPS (centroid)';

  @override
  String get farmerDetailNotRecorded => 'Not recorded';

  @override
  String get farmerDetailPlusCode => 'Plus code';

  @override
  String get farmerDetailNrlaisStatus => 'NRLAIS status';

  @override
  String get farmerDetailNrlaisChecked => 'NRLAIS checked at';

  @override
  String get farmerDetailRemark => 'Remark';

  @override
  String get farmerDetailProduction => 'Production';

  @override
  String get farmerDetailNoStage =>
      'Nothing has been submitted for this stage.';

  @override
  String get farmerDetailCropRecord => 'Crop sown record';

  @override
  String get farmerDetailCropSownId => 'Crop sown ID';

  @override
  String get farmerDetailCropSelectHint =>
      'Select a record to see its stage details.';

  @override
  String get farmerDetailSelectRecord => 'Select this record';

  @override
  String get farmerDetailCreatedBy => 'Created by';

  @override
  String get farmerDetailCreatedAt => 'Created at';

  @override
  String get farmerDetailApprovedBy => 'Last approved by';

  @override
  String get farmerDetailUpdatedAt => 'Last updated at';

  @override
  String get farmerDetailProductionSummary => 'Production summary';

  @override
  String get farmerDetailProductionId => 'Production ID';

  @override
  String get farmerDetailFaydaFin => 'Fayda FIN';

  @override
  String get farmerDetailRegistryStatus => 'Farmer registry status';

  @override
  String get farmerDetailStagePlanning => 'Crop Planning Details';

  @override
  String get farmerDetailStageCluster => 'Cluster Information Details';

  @override
  String get farmerDetailStageCultivation =>
      'Cultivation / Land Preparation Details';

  @override
  String get farmerDetailStageCultivationCluster =>
      'Cultivation Cluster Information Details';

  @override
  String get farmerDetailStageSowing => 'Sowing Details';

  @override
  String get farmerDetailStageInfestation => 'Infestation Incident Details';

  @override
  String get farmerDetailStageHarvest => 'Harvest Details';

  @override
  String get farmerDetailLivestockId => 'Livestock ID';

  @override
  String get farmerDetailOutcome => 'Outcome';

  @override
  String get farmerDetailSourceVisit => 'Visit';

  @override
  String get farmerDetailSourceGrievance => 'Grievance';

  @override
  String get farmerDetailCapturedOn => 'Captured on';

  @override
  String get farmerDetailAnswered => 'Answered';

  @override
  String get farmerDetailUnanswered => 'Awaiting answer';

  @override
  String get farmerDetailNoAnswer => 'Answer to be added during the visit';

  @override
  String get farmerDetailAskedOn => 'Asked on';

  @override
  String get farmerDetailUpdatedOn => 'Updated on';

  @override
  String get farmerDetailLsHealthEventDetails => 'Health Event Details';

  @override
  String get farmerDetailLsVaccinationDetails => 'Vaccination Details';

  @override
  String get farmerDetailLsBreedingDetails => 'Breeding Details';

  @override
  String get farmerDetailLsVitalEventDetails => 'Vital Event Details';

  @override
  String get farmerDetailLsEarTagReplacement => 'Ear Tag Replacement';

  @override
  String get farmerDetailLsImportBatchDetails => 'Import Batch Details';

  @override
  String get farmerDetailLsAuditLogDetails => 'Audit Log Details';

  @override
  String get farmerDetailLsEarTag => 'Ear tag';

  @override
  String get farmerDetailLsSecondaryIdentifier => 'Secondary identifier';

  @override
  String get farmerDetailLsSpecies => 'Species';

  @override
  String get farmerDetailLsBreed => 'Breed';

  @override
  String get farmerDetailLsQuantity => 'Quantity';

  @override
  String get farmerDetailLsWeight => 'Weight';

  @override
  String get farmerDetailLsAge => 'Age';

  @override
  String get farmerDetailLsSex => 'Sex';

  @override
  String get farmerDetailLsHealthStatus => 'Health status';

  @override
  String get farmerDetailLsVaccinationStatus => 'Vaccination status';

  @override
  String get farmerDetailLsRegistrationDate => 'Registration date';

  @override
  String get farmerDetailLsEarTagSecondaryIdentifier =>
      'Ear tag / secondary identifier';

  @override
  String get farmerDetailLsEventType => 'Event type';

  @override
  String get farmerDetailLsDisease => 'Disease';

  @override
  String get farmerDetailLsDateOfOnset => 'Date of onset';

  @override
  String get farmerDetailLsDateOfResolution => 'Date of resolution';

  @override
  String get farmerDetailLsNotifiableDisease => 'Notifiable disease';

  @override
  String get farmerDetailLsTreatment => 'Treatment';

  @override
  String get farmerDetailLsVeterinarianOfficer => 'Veterinarian / officer';

  @override
  String get farmerDetailLsLocationDetails => 'Location details';

  @override
  String get farmerDetailLsNotes => 'Notes';

  @override
  String get farmerDetailLsVaccine => 'Vaccine';

  @override
  String get farmerDetailLsVaccinationDate => 'Vaccination date';

  @override
  String get farmerDetailLsNextDueDate => 'Next due date';

  @override
  String get farmerDetailLsBatchLotNumber => 'Batch / lot number';

  @override
  String get farmerDetailLsAdministeredBy => 'Administered by';

  @override
  String get farmerDetailLsOldEarTag => 'Old Ear Tag';

  @override
  String get farmerDetailLsNewEarTag => 'New Ear Tag';

  @override
  String get farmerDetailLsReasonForReplacement => 'Reason for Replacement';

  @override
  String get farmerDetailLsDateOfRetagging => 'Date of Retagging';

  @override
  String get farmerDetailLsApprovingOfficer => 'Approving Officer';

  @override
  String get farmerDetailLsJustificationNotes => 'Justification Notes';

  @override
  String get farmerDetailLsAppliedOn => 'Applied On';

  @override
  String get farmerDetailLsEventDate => 'Event date';

  @override
  String get farmerDetailLsCause => 'Cause';

  @override
  String get farmerDetailLsOffspringCount => 'Offspring count';

  @override
  String get farmerDetailLsOffspringGender => 'Offspring gender';

  @override
  String get farmerDetailLsOffspringEarTags => 'Offspring ear tags';

  @override
  String get farmerDetailLsReportingOfficer => 'Reporting officer';

  @override
  String get farmerDetailLsBreedingDate => 'Breeding date';

  @override
  String get farmerDetailLsSireOrSemenId => 'Sire or semen id';

  @override
  String get farmerDetailLsAiTechnician => 'AI technician';

  @override
  String get farmerDetailLsAiTechnique => 'AI technique';

  @override
  String get farmerDetailLsSemenBatchNumber => 'Semen batch number';

  @override
  String get farmerDetailLsExpectedCalvingDate => 'Expected calving date';

  @override
  String get farmerDetailLsPregnancyConfirmed => 'Pregnancy confirmed';

  @override
  String get farmerDetailLsPregnancyConfirmationDate =>
      'Pregnancy confirmation date';

  @override
  String get farmerDetailLsRecordName => 'Record name';

  @override
  String get farmerDetailLsBatchId => 'Batch ID';

  @override
  String get farmerDetailLsSourceSystem => 'Source System';

  @override
  String get farmerDetailLsFileName => 'File Name';

  @override
  String get farmerDetailLsFileDocument => 'File Document';

  @override
  String get farmerDetailLsTotalRows => 'Total Rows';

  @override
  String get farmerDetailLsSucceeded => 'Succeeded';

  @override
  String get farmerDetailLsErrorConflictLog => 'Error / Conflict Log';

  @override
  String get farmerDetailLsProcessedBy => 'Processed By';

  @override
  String get farmerDetailLsProcessedOn => 'Processed On';

  @override
  String get farmerDetailLsRelatedModel => 'Related Model';

  @override
  String get farmerDetailLsRelatedRecord => 'Related Record';

  @override
  String get farmerDetailLsUser => 'User';

  @override
  String get farmerDetailLsUserRole => 'User Role';

  @override
  String get farmerDetailLsChanges => 'Changes';

  @override
  String get farmerDetailLsTimestamp => 'Timestamp';

  @override
  String get farmerDetailLsIpAddress => 'IP Address';

  @override
  String get farmerDetailLsSessionId => 'Session ID';

  @override
  String get grievanceRaise => 'Raise grievance';

  @override
  String get grievanceRaiseTitle => 'Raise a Grievance';

  @override
  String get grievanceRaiseBody =>
      'Submitted to the external OAN Grievance Service — triage, re closure happen there.';

  @override
  String get grievanceReopened => 'Reopened';

  @override
  String get grievanceDuplicates => 'Duplicates';

  @override
  String get grievanceRejected => 'Rejected';

  @override
  String get grievanceResolved => 'Resolved';

  @override
  String get grievanceAllCount => '45';

  @override
  String get grievanceSubmittedCount => '0';

  @override
  String get grievanceAssignedCount => '34';

  @override
  String get grievanceReopenedCount => '1';

  @override
  String get grievanceProgressCount => '5';

  @override
  String get grievanceDuplicatesCount => '0';

  @override
  String get grievanceRejectedCount => '2';

  @override
  String get grievanceResolvedCount => '1';

  @override
  String get grievanceClosedCount => '2';

  @override
  String get grievanceTicketId => 'Ticket ID';

  @override
  String get grievanceTicketValue => '0-004-0002-0';

  @override
  String get grievancePlanned => 'Planned';

  @override
  String get grievanceDetails => 'Details';

  @override
  String get grievanceCategory => 'Category';

  @override
  String get grievanceDetailsValue => 'xxx';

  @override
  String get grievanceLocation => 'Location';

  @override
  String get grievanceSubmittedOn => 'Submitted';

  @override
  String get grievanceAction => 'Action';

  @override
  String get grievanceUpload => 'Upload';

  @override
  String get grievanceUploadTitle => 'Upload evidence';

  @override
  String grievanceUploadHint(String ticketId) {
    return 'Attach supporting documents to grievance $ticketId';
  }

  @override
  String get grievanceEvidenceDocuments => 'Evidence documents';

  @override
  String grievanceEvidenceCount(int count) {
    return 'Evidence documents ($count/10)';
  }

  @override
  String get grievanceVoiceRecording => 'Voice recording';

  @override
  String get grievanceVoiceTitle => 'Voice grievance';

  @override
  String get grievanceVoiceHint =>
      'please listen to the attached audio recording.';

  @override
  String get grievanceDownload => 'Download';

  @override
  String get grievancePlaybackSpeed => 'Playback speed';

  @override
  String get grievanceReady => 'Ready';

  @override
  String get grievanceOpen => 'Open';

  @override
  String get grievanceRefresh => 'Refresh';

  @override
  String grievanceSavedFile(String name) {
    return 'Saved $name';
  }

  @override
  String get grievanceSaveFailed => 'Could not save this file.';

  @override
  String get grievanceOpenFailed => 'Could not open this file.';

  @override
  String grievanceUploadAttach(String ticketId) {
    return 'Selected documents will be attached to $ticketId on submission.';
  }

  @override
  String get grievanceRemove => 'Remove';

  @override
  String get grievanceSubmittedOk => 'Successfully submitted';

  @override
  String get grievanceStatusFailed => 'Failed';

  @override
  String grievanceRetryFailed(int count) {
    return 'Retry failed ($count)';
  }

  @override
  String get grievanceViewDetails => 'View details';

  @override
  String get grievanceLoanTitle => 'Loan amount is high';

  @override
  String get grievanceMark => 'XXXX';

  @override
  String get grievanceSubmittedBy => 'Submitted by';

  @override
  String get grievanceSlaDue => 'SLA due';

  @override
  String get grievanceStatusLabel => 'Status';

  @override
  String get grievanceBadgeSubmitted => 'submitted';

  @override
  String get grievanceBadgeEscalation => 'escalation';

  @override
  String get grievanceBadgePartial => 'Partially resolved';

  @override
  String get grievanceBadgeNote => 'note';

  @override
  String get grievanceActorFarmer => 'sanat Farmer Testest (Indi';

  @override
  String get grievanceActorAdmin => 'Administrator';

  @override
  String get grievanceActorAlmaz => 'Almaz Worku';

  @override
  String get grievanceNoteHigh => 'loan amount is high d';

  @override
  String get grievanceNoteEscalated => 'Case escalated to Senior Nod';

  @override
  String get grievanceNoteAction => 'Action taken: The depar';

  @override
  String get grievanceNoteLower => 'loan amount is not higher';

  @override
  String get grievanceVisitShort => 'DA-VIS-2026-0000145';

  @override
  String get raiseOnBehalf => 'On behalf of a farmer';

  @override
  String get raiseForMyself => 'For myself';

  @override
  String get raiseFarmerId => 'Farmer ID';

  @override
  String get raiseFarmerIdHint => 'FR-...';

  @override
  String get raiseFarmerIdRule => 'Required, e.g. FR-675618129549.';

  @override
  String get raiseFromProfile => 'From the farmer\'s profile.';

  @override
  String get raiseNameHint => 'Full name';

  @override
  String get raiseNameRule => 'At least 2 characters.';

  @override
  String get raiseMobileHint => '09xxxxxxxxx';

  @override
  String get raiseMobileRule => 'Ethiopian mobile, e.g. 0911234567.';

  @override
  String get raiseSelectRegion => 'Select region';

  @override
  String get raiseSelectZone => 'Select zone';

  @override
  String get raiseSelectWoreda => 'Select woreda';

  @override
  String get raiseSelectKebele => 'Select kebele';

  @override
  String get raiseOutcomeHint => 'What resolution the submitter is seeking';

  @override
  String get raiseRequiredNote =>
      'Complete every field marked * to enable Submit.';

  @override
  String get raiseSubmitterHint => '09:00AM';

  @override
  String get raiseSubmitterName => 'Submitter name';

  @override
  String get raiseMobile => 'Contact mobile';

  @override
  String get raiseServiceCategory => 'Service category';

  @override
  String get raiseGrievanceType => 'Grievance type';

  @override
  String raiseFieldRequired(String field) {
    return '$field is required.';
  }

  @override
  String get raiseZone => 'Zone';

  @override
  String get raiseWoreda => 'Woreda';

  @override
  String get raiseKebele => 'Kebele';

  @override
  String get raiseSubject => 'Subject';

  @override
  String get raiseSubjectHint => 'Short title';

  @override
  String get raiseSubjectRule => 'Subject must contain at least 20 characters.';

  @override
  String get raiseRecord => 'Record';

  @override
  String get raiseRecording => 'Recording';

  @override
  String get raiseStop => 'Stop';

  @override
  String get raiseDelete => 'Delete';

  @override
  String get raiseSelect => 'Select...';

  @override
  String get raiseFromRecord => 'From your DA record.';

  @override
  String get raiseKebeleCode => 'Kebele code';

  @override
  String get raiseKebeleName => 'Kebele name';

  @override
  String get raiseIssueHint => 'What happened, where, and when';

  @override
  String get raiseVoiceNote => 'Voice note';

  @override
  String get raiseVoiceHint =>
      'Speak in your own words instead of typing. Officers will listen to the recording and route it to the right department.';

  @override
  String get raiseDescriptionOptional =>
      'Optional: a voice recording is attached.';

  @override
  String get grievanceDuplicateOf => 'Duplicate of';

  @override
  String get grievanceOutsideArea =>
      'You can\'t view this ticket: it is outside your area.';

  @override
  String get grievanceNotFound => 'This ticket was not found.';

  @override
  String get grievanceLoadFailed => 'Could not load this grievance.';

  @override
  String get raiseAttachments => 'Attachments';

  @override
  String get raiseAttachTitle =>
      'Attach photos, voice recordings, or documents';

  @override
  String get raiseAttachRule =>
      'Max 10 MB · JPG, PNG, PDF, MP3, WAV · Up to 10 files';

  @override
  String get grievanceFileTypes => 'Use JPG, PNG, PDF, MP3, or WAV.';

  @override
  String get raiseBrowseFiles => '+ Browse Files';

  @override
  String get raiseAttachTooLarge => 'Each file must be 10 MB or smaller.';

  @override
  String get raiseConsentShare =>
      'The submitter consents to sharing this grievance with the Grievance Service.';

  @override
  String get raiseAnonymous =>
      'Submit anonymously (hide the submitter\'s identity in reports).';

  @override
  String get rescheduleVisit => 'Reschedule visit';

  @override
  String get rescheduleDate => 'Date';

  @override
  String get rescheduleTime => 'Time';

  @override
  String get rescheduleReason => 'Reason of reschedule';

  @override
  String get rescheduleReasonValue => 'XXXXX';

  @override
  String rescheduleNotice(String id) {
    return '$id will be notified of the new time by SMS once confirmed.';
  }

  @override
  String get rescheduleConfirm => 'Confirm';

  @override
  String get cancelVisitTitle => 'Cancel Visit';

  @override
  String get cancelReason => 'Reason for cancel';

  @override
  String get cancelRequired => 'Required. Kept on the visit record.';

  @override
  String get cancelStays =>
      'The visit stays in the record as Cancelled. Plan a new visit if it is still needed.';

  @override
  String get cancelKeep => 'Keep visit';

  @override
  String get cancelVisitAction => 'Cancel visit';

  @override
  String get teamTitle => 'My team';

  @override
  String get teamAdvisors => 'Advisors';

  @override
  String get teamEmptyTitle => 'No team members yet';

  @override
  String get teamEmptyBody =>
      'You will see your Kebele colleagues here once the DA Registry lists them in your Woreda.';

  @override
  String get teamMoaUnit => 'MoA unit';

  @override
  String get teamRegion => 'Region';

  @override
  String get teamContact => 'Contact';

  @override
  String get teamLastUpdated => 'Last updated';

  @override
  String get teamAction => 'Action';

  @override
  String get teamMark => 'xxx';

  @override
  String get teamViewDetails => 'View details';

  @override
  String get teamActive => 'Active';

  @override
  String get teamExpertise => 'Expertise area';

  @override
  String get teamExpertiseValue => 'Livestock health';

  @override
  String get teamUnitValue => 'Animal Health Directorate';

  @override
  String get teamRegionValue => 'Oromia';

  @override
  String get teamKebele => 'Kebele';

  @override
  String get teamWoreda => 'Woreda';

  @override
  String get teamWoredaValue => 'Ambo';

  @override
  String get teamStatus => 'Status';

  @override
  String get teamStatusValue => 'Active • available in directory';

  @override
  String get teamLastUpdate => 'Last update';

  @override
  String get teamLastUpdateValue => '11 Sep 2026, 10:15 EAT';

  @override
  String get teamContactChannels => 'Contact Channels';

  @override
  String get teamPhone => 'Phone';

  @override
  String get teamPhoneValue => '+251 91 245 6630';

  @override
  String get teamEmail => 'Email';

  @override
  String get teamAvailability => 'Availability';

  @override
  String get teamEmailValue => 'getachew.t@moa.gov.et';

  @override
  String get teamCall => 'Call advisor';

  @override
  String get teamEmailAction => 'Email advisor';

  @override
  String get teamAbout => 'About This Directory';

  @override
  String get teamAboutBody =>
      'DAs can reference the expert\'s specialism and geographic coverage. Records are maintained outside this DA view; this is neither the DA registry nor a MoA staff HR record.';

  @override
  String get teamInitials => 'TA';

  @override
  String get teamAdvisorName => 'Dr. Alemayehu Bekele';

  @override
  String get teamAdvisorCode => 'ADV-0101';

  @override
  String get teamCrop => 'Crop protection';

  @override
  String get teamSoil => 'Soil fertility';

  @override
  String get teamLivestock => 'Livestock health';

  @override
  String get teamIrrigation => 'Irrigation';

  @override
  String get teamHorticulture => 'Horticulture';

  @override
  String get advisorAllSpecialisations => 'All Specialisations';

  @override
  String get advisorAllSpecialisationsMenu => 'All specialisations';

  @override
  String get advisorAllStatus => 'All Status';

  @override
  String get advisorSearchSpecialisation => 'Search specialisation...';

  @override
  String get advisorSearchStatus => 'Search status...';

  @override
  String get advisorResetFilters => 'Reset Filters';

  @override
  String get advisorApplyFilters => 'Apply Filters';

  @override
  String get advisorOnLeave => 'On leave';

  @override
  String get advisorAllWoredas => 'All woredas';

  @override
  String get advisorSearchWoreda => 'Search woreda...';

  @override
  String get visitsStatusComplete => 'Completed';

  @override
  String get visitsAllKebele => 'All kebeles';

  @override
  String get visitsSearchKebele => 'Search kebele...';

  @override
  String get visitsCrop => 'Crop';

  @override
  String get visitsAllCrop => 'All crops';

  @override
  String get visitsSearchCrop => 'Search crop...';

  @override
  String get visitsAllStatus => 'All';

  @override
  String get visitsSearchStatus => 'Search status...';

  @override
  String get visitsDateRange => 'Date range';

  @override
  String get visitsDateFrom => 'From';

  @override
  String get visitsDateTo => 'To';

  @override
  String get visitsYesterday => 'Yesterday';

  @override
  String get visitsLast7Days => 'Last 7 days';

  @override
  String get visitsLast30Days => 'Last 30 days';

  @override
  String get notifUnread => 'Unread';

  @override
  String get notifMarkAllRead => 'Mark all read';

  @override
  String get notifSectionToday => 'Today';

  @override
  String get notifSectionEarlier => 'Earlier';

  @override
  String get notifLoadMore => 'Load more';

  @override
  String get notifViewAll => 'View all Notifications';

  @override
  String get notifLast7 => 'Last 7 days';

  @override
  String get notifLast30 => 'Last 30 days';

  @override
  String get notifAnyTime => 'Any time';

  @override
  String get notifIntro => 'Broadcasts, approvals, and updates from your work.';

  @override
  String get notifSearchHint => 'Search notifications here ...';

  @override
  String get notifAllTypes => 'All types';

  @override
  String notifSummary(int count, int unread) {
    return '$count · $unread unread';
  }

  @override
  String get notifJustNow => 'Just now';

  @override
  String get notifMinuteAgo => '1 minute ago';

  @override
  String notifMinutesAgo(int count) {
    return '$count minutes ago';
  }

  @override
  String get notifHourAgo => '1 hour ago';

  @override
  String notifHoursAgo(int count) {
    return '$count hours ago';
  }

  @override
  String profileSubmittedAt(String when) {
    return 'Submitted $when';
  }

  @override
  String get profileCurrentValue => 'Current value';

  @override
  String get profileRequestedValue => 'Requested value';

  @override
  String get profileSubmissionReason => 'Submission reason';

  @override
  String get profileDecision => 'Decision';

  @override
  String get profileRegistryStatus => 'Registry status';

  @override
  String get profileWaitingDecision => 'Waiting for a decision';

  @override
  String get profileQualification => 'Qualification';

  @override
  String get profileFamilyMember => 'Family member';

  @override
  String get requestPortalAccess => 'Request Portal Access';

  @override
  String get requestPortalAccessSubtitle =>
      'Your Woreda or regional administrator will create or restore your account.';

  @override
  String get portalFullNameHint => 'Your full name';

  @override
  String get portalEmailHint => 'name@example.com';

  @override
  String get woredaOffice => 'Woreda / office';

  @override
  String get woredaOfficeHint => 'e.g. Bako Tibe Woreda Agriculture Office';

  @override
  String get woredaOfficeRequired => 'Enter the woreda or office.';

  @override
  String get requestMessage => 'Message';

  @override
  String get requestMessageHelp =>
      'Your role (DA, supervisor...) and DA-ID if you have one.';

  @override
  String get sendRequest => 'Send request';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your username and we\'ll send you a one-time code.';

  @override
  String get forgotPasswordOtpLead =>
      'Enter the 6-digit code we sent and choose a new password.';

  @override
  String forgotCodeSent(String username) {
    return 'If an account exists for $username, a code has been sent to its registered phone number.';
  }

  @override
  String get resetPassword => 'Reset password';

  @override
  String get passwordResetMin => 'Password must be at least 8 characters.';

  @override
  String get passwordChangedDone => 'Your password has been changed.';

  @override
  String get passwordUpdated => 'Password updated';

  @override
  String get signInWithNewPassword => 'Sign in with your new password.';

  @override
  String get invalidOtp => 'Invalid or expired OTP';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'Enter your username';

  @override
  String get usernameRequired => 'Enter your username.';

  @override
  String get sendCode => 'Send code';

  @override
  String get rememberPasswordLead => 'Remember your password?';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get profileSettingsBody =>
      'Language, contrast, notifications, and account.';

  @override
  String get listEmptyTitle => 'No data available';

  @override
  String get listEmptyMessage => 'Nothing to show here yet.';

  @override
  String get todaysVisitsEmptyTitle => 'No visits today';

  @override
  String get todaysVisitsEmptyMessage =>
      'Visits scheduled for today will appear here.';

  @override
  String get priorityEmptyTitle => 'No priority farmers';

  @override
  String get priorityEmptyMessage =>
      'Farmers flagged for attention will appear here.';

  @override
  String get advisorsEmptyTitle => 'No advisors yet';

  @override
  String get advisorsEmptyMessage => 'Advisors in your area will appear here.';

  @override
  String get applicationsEmptyTitle => 'No applications yet';

  @override
  String get applicationsEmptyMessage =>
      'Credit applications will appear here.';

  @override
  String get loansEmptyTitle => 'No loan offers';

  @override
  String get loansEmptyMessage => 'Available loan products will appear here.';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyMessage => 'Items you add will appear here.';

  @override
  String get syncEmptyTitle => 'Nothing waiting to sync';

  @override
  String get syncEmptyMessage =>
      'Offline captures will appear here until they sync.';

  @override
  String get libraryEmptyTitle => 'No resources yet';

  @override
  String get libraryEmptyMessage =>
      'Knowledge articles and videos will appear here.';

  @override
  String get grievanceQueueEmptyTitle => 'No grievances yet';

  @override
  String get grievanceQueueEmptyMessage => 'Grievances you raise show up here.';

  @override
  String get planFarmerEmpty => 'Select a farmer to plan this visit.';

  @override
  String get grievanceAllKebele => 'All Kebele';

  @override
  String get grievanceAllCrop => 'All Crop';

  @override
  String get grievanceAllStatus => 'All Status';

  @override
  String get grievanceAllCategories => 'All Categories';

  @override
  String get grievanceAllStatuses => 'All Statuses';

  @override
  String get grievanceDateRange => 'Date Range';

  @override
  String get grievanceClearDates => 'Clear dates';

  @override
  String get grievanceFromDate => 'From date';

  @override
  String get grievanceToDate => 'To date';

  @override
  String get grievanceLast7Days => 'Last 7 Days';

  @override
  String get grievanceLast30Days => 'Last 30 Days';

  @override
  String raiseYourArea(String area) {
    return 'Your area (from your account): $area';
  }

  @override
  String get grievanceSubmitSuccessTitle =>
      'Submitted to the Grievance Service';

  @override
  String grievanceSubmitSuccessBody(String ticket) {
    return 'External case ID $ticket. Status is sourced from the Grievance Service; the submitter is notified on every change.';
  }

  @override
  String get beneficiariesAddedTitle => 'Model farmer added';

  @override
  String beneficiariesAddedBody(int count) {
    return '$count farmer(s) added to the selected package.';
  }

  @override
  String get familyMemberAddedTitle => 'Family member added';

  @override
  String get familyMemberAddedBody =>
      'The family member was added and sent for approval.';

  @override
  String get certificateAddedTitle => 'Certificate added';

  @override
  String get certificateAddedBody =>
      'The certificate was added and sent for approval.';

  @override
  String get raiseFarmerName => 'Farmer name';

  @override
  String get raiseFarmerSearchHint => 'Search name, Farmer-ID or phone';

  @override
  String get cropChooseLand => 'Choose a land';

  @override
  String get cropUseLocation => 'Use my current location';

  @override
  String get cropUpdateLocation => 'Update to my location';

  @override
  String get cropClearLocation => 'Clear';

  @override
  String get cropLocationHint =>
      'Stand at the crop and use the device\'s location.';

  @override
  String get cropSurveySubmit => 'Submit Crop Sown Survey';

  @override
  String get grievanceNotSubmitted => 'Grievance not submitted';

  @override
  String get grievanceNetworkError =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get grievanceSessionEnded =>
      'Your session has ended. Please sign in again.';

  @override
  String get grievanceSubmitTryAgain =>
      'Could not submit the grievance. Please try again.';

  @override
  String get grievanceSubmitting => 'Submitting…';

  @override
  String get grievanceCategoriesUnavailable => 'Categories unavailable';

  @override
  String get grievanceCategoriesFailed =>
      'Could not load the grievance categories.';

  @override
  String get grievanceQueuedTitle => 'Queued for the Grievance Service';

  @override
  String get grievanceQueuedReason =>
      'The Grievance Service is temporarily unavailable.';

  @override
  String grievanceQueuedBody(String reason) {
    return '$reason It is forwarded automatically; the external case ID is assigned then.';
  }

  @override
  String get grievanceQueuedReference => 'queued';

  @override
  String grievanceReference(String reference) {
    return 'Reference: $reference';
  }

  @override
  String get grievancePinTitle => 'Your status PIN';

  @override
  String get grievancePinHint =>
      'Keep this PIN private. You’ll get a link by SMS or email; open it and enter this PIN to view your grievance.';

  @override
  String grievancePinLabel(String digits) {
    return 'Status PIN $digits';
  }

  @override
  String raiseDescriptionMin(int count) {
    return 'Description must contain at least $count characters.';
  }

  @override
  String get raiseNameFromRecord => 'Your name, from your DA record.';

  @override
  String get raiseEmail => 'Email';

  @override
  String get raiseEmailHint => 'name@example.org';

  @override
  String get raiseEmailRule => 'Optional.';

  @override
  String get raiseEmailInvalid =>
      'Enter a valid email address, e.g. name@example.org.';

  @override
  String get raiseRegionFirst => 'Select the region first';

  @override
  String get raiseZoneFirst => 'Select the zone first';

  @override
  String get raiseWoredaFirst => 'Select the woreda first';

  @override
  String get raiseNoRegion => 'No region found';

  @override
  String get raiseNoZone => 'No zone found';

  @override
  String get raiseNoWoreda => 'No woreda found';

  @override
  String get raiseNoKebele => 'No kebele found';

  @override
  String get raiseAreasFailed => 'Could not load the areas. Please try again.';

  @override
  String get grievanceListFailed => 'Could not load grievances';

  @override
  String get grievanceServiceSilent =>
      'The Grievance Service did not answer. Try again shortly.';

  @override
  String get grievanceNoMatchTitle =>
      'No grievances match the selected filters';

  @override
  String get grievanceNoMatchMessage =>
      'Clear a filter or try a different search.';

  @override
  String get grievanceSearchHint =>
      'Search Ticket ID, Subject, Submitter, Farmer-ID…';

  @override
  String get grievanceServiceUp => 'Grievance Service is Up. Raise a Grievance';

  @override
  String get grievanceServiceDown => 'Currently, Grievance Service is down';

  @override
  String grievanceApiSynced(String time) {
    return 'API: Synced · $time';
  }

  @override
  String get grievanceSyncing => 'Syncing…';

  @override
  String get grievanceAllLocations => 'All Locations';

  @override
  String get grievanceFarmer => 'Farmer';

  @override
  String get grievanceScanBlocked => 'Blocked';

  @override
  String get grievanceScanning => 'Scanning';

  @override
  String get grievanceFileInfected =>
      'Failed the virus scan and cannot be opened.';

  @override
  String get grievanceFileScanning =>
      'Being scanned for viruses. Refresh in a moment.';

  @override
  String get grievanceVoiceInfected =>
      'Failed the virus scan and cannot be played.';

  @override
  String get grievanceVoiceScanning =>
      'Being scanned for viruses. Open the grievance again in a moment.';

  @override
  String get grievanceNoEvidence => 'No evidence documents on this grievance.';

  @override
  String get grievanceEvidenceFailed =>
      'Could not load the evidence documents.';

  @override
  String get grievanceServiceName => 'Grievance Service';

  @override
  String get grievanceResolution => 'Resolution';

  @override
  String get grievanceInternalNote => 'Internal note';

  @override
  String grievanceRemark(String text) {
    return 'Remark: “$text”';
  }

  @override
  String get grievanceUploadPick => 'Tap to choose documents';

  @override
  String get grievanceUploadPickFirst => 'Find a grievance to upload documents';

  @override
  String get grievanceUploadLimitReached => 'Document limit reached';

  @override
  String get grievanceUploadRule =>
      'PDF, PNG, JPG, MP3 Audio · Up to 10 documents a grievance · 10 MB per document';

  @override
  String grievanceUploadHas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return 'This grievance already has $_temp0.';
  }

  @override
  String grievanceUploadCanAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more documents',
      one: '1 more document',
    );
    return 'You can add $_temp0.';
  }

  @override
  String get grievanceUploadAtLimit =>
      'You have reached the limit of 10 documents.';

  @override
  String get grievanceUploadMaxSize =>
      'Each document must be 10 MB or smaller.';

  @override
  String get grievanceUploadAttachLater =>
      'Documents will be attached to the grievance when you submit.';

  @override
  String grievanceSkipEmpty(String name) {
    return '$name: the file is empty';
  }

  @override
  String grievanceSkipLarge(String name) {
    return '$name: larger than 10 MB';
  }

  @override
  String grievanceSkipSelected(String name) {
    return '$name: already selected';
  }

  @override
  String grievanceSkipLimit(String name) {
    return '$name: limit of 10 documents reached';
  }

  @override
  String grievanceSkipType(String name) {
    return '$name: file type not allowed (PDF, PNG, JPG, MP3 Audio only)';
  }

  @override
  String grievanceSelectedDocuments(int count, int limit) {
    return 'Selected documents ($count/$limit)';
  }

  @override
  String grievanceReadyToSubmit(String size) {
    return '$size · Ready to submit';
  }

  @override
  String get grievanceSelectOne => 'Select at least one document to submit.';

  @override
  String get grievanceSavedDocuments => 'Documents on this grievance';

  @override
  String get grievanceNotAttached =>
      'The document was not attached. Try again.';

  @override
  String grievanceFailedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '1 document',
    );
    return '$_temp0 failed to upload. See the reason on each, then retry.';
  }

  @override
  String get grievanceEachScanned =>
      'Each is scanned for viruses and can be opened from the grievance once the scan is complete.';

  @override
  String grievanceRetrySaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count documents uploaded are saved.',
      one: 'The 1 document uploaded is saved.',
    );
    return '$_temp0';
  }

  @override
  String grievanceRetryOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retrying will only resend the failed documents; uploaded documents will not be duplicated.',
      one: 'Retrying will only resend the failed document; uploaded documents will not be duplicated.',
    );
    return '$_temp0';
  }

  @override
  String visitEvidenceNotFound(String id) {
    return 'No grievance found with ID $id.';
  }

  @override
  String get visitEvidenceSearchFailed =>
      'Could not search the grievance. Please try again.';

  @override
  String get visitEvidencePickFirst =>
      'Search a valid Grievance ID before submitting.';

  @override
  String get grievanceOneLocation => 'One location at a time.';

  @override
  String get grievanceSubmitter => 'Submitter';

  @override
  String get grievanceEvidenceTitle => 'Evidence documents';

  @override
  String cropSurveySubmitTitle(String name) {
    return 'Submit Crop Sown Survey for $name?';
  }
}
