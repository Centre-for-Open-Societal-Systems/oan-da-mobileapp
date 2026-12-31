// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'ኦፕን አግሪ ኔት';

  @override
  String get homeTitle => 'የእርሻ መዝገቦች';

  @override
  String get emptyRecords =>
      'እስካሁን መዝገብ የለም። የሚጨምሩት ሁሉ በዚህ መሣሪያ ላይ ይቆያል፣ ያለ ግንኙነትም ይሠራል።';

  @override
  String get addRecord => 'መዝገብ ጨምር';

  @override
  String get noteHint => 'የሰብል ወይም የማሳ ማስታወሻ';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get savedLocally => 'በዚህ መሣሪያ ላይ ተቀምጧል';

  @override
  String get pendingSync => 'ለማመሳሰል በመጠበቅ ላይ';

  @override
  String pendingCount(int count) {
    return '$count ለማመሳሰል በመጠበቅ ላይ';
  }

  @override
  String get syncing => 'በማመሳሰል ላይ';

  @override
  String get synced => 'ተመሳስሏል';

  @override
  String get offlineStatus => 'ከመስመር ውጭ። ሁሉም አገልግሎቶች ይሠራሉ።';

  @override
  String get onlineStatus => 'በመስመር ላይ። ማመሳሰል ከበስተጀርባ ይሠራል።';

  @override
  String get syncFailed => 'ማመሳሰል ቆሟል። መዝገቦቹ በዚህ መሣሪያ ላይ ተቀምጠዋል።';

  @override
  String get language => 'ቋንቋ';

  @override
  String get english => 'English';

  @override
  String get amharic => 'አማርኛ';

  @override
  String get englishShort => 'EN';

  @override
  String get amharicShort => 'አማ';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get close => 'ዝጋ';

  @override
  String get searchClear => 'ፍለጋ አጽዳ';

  @override
  String get storageError => 'የአካባቢ ማከማቻን መክፈት አልተቻለም። መተግበሪያውን እንደገና ይክፈቱ።';

  @override
  String get noteRequired => 'ከማስቀመጥዎ በፊት ማስታወሻ ያስገቡ።';

  @override
  String get noteTooLong => 'ማስታወሻ እስከ 500 ቁምፊዎች ብቻ ነው።';

  @override
  String get savedOnDevice => 'በዚህ መሣሪያ ላይ ተቀምጧል';

  @override
  String get awaitingSync => 'ለማመሳሰል በመጠበቅ ላይ';

  @override
  String get syncingState => 'በማመሳሰል ላይ';

  @override
  String get syncedValidated => 'ተመሳስሏል';

  @override
  String get needsCorrection => 'እርማት ያስፈልጋል';

  @override
  String get conflictNeedsReview => 'ግጭት ግምገማ ያስፈልጋል';

  @override
  String get keepMine => 'የኔን አቆይ';

  @override
  String get keepServer => 'የሰርቨሩን አቆይ';

  @override
  String get merge => 'አዋህድ';

  @override
  String get brandTitle => 'ኢትዮጵያ ኦአን';

  @override
  String get welcomeBack => 'እንኳን ደህና መጡ፣ አበበ!';

  @override
  String welcomeBackNamed(String name) {
    return 'እንኳን ደህና መጡ፣ $name!';
  }

  @override
  String get woredaLine => 'ወረዳ፡ አቃቂ ቃሊቲ፣ አዲስ አበባ';

  @override
  String get liveWeather => 'የቀጥታ የአየር ሁኔታ';

  @override
  String get weatherClock => '09:20 PM';

  @override
  String get weatherCity => 'አዲስ አበባ';

  @override
  String get weatherTemp => '18°C';

  @override
  String get weatherCondition => 'በከፊል ደመናማ';

  @override
  String get humidityLine => 'እርጥበት፡ 40%';

  @override
  String get rainChanceLine => 'ዝናብ፡ 0%';

  @override
  String get quickActions => 'አገልግሎቶች';

  @override
  String get weatherForecast => 'የአየር ሁኔታ ትንበያ';

  @override
  String get pestId => 'የተባይ መለያ';

  @override
  String get marketAction => 'ገበያ';

  @override
  String get assistantAction => 'ረዳት';

  @override
  String get dataConsents => 'የውሂብ ፈቃዶች';

  @override
  String get grievances => 'ቅሬታዎች';

  @override
  String get library => 'ቤተ መጻሕፍት';

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get reviewDataSharing => 'የውሂብ ማጋራት ቅንብሮችዎን ይገምግሙ';

  @override
  String get checkCreditEligibility => 'የብድር ብቁነትዎን ያረጋግጡ';

  @override
  String get trendingPrices => 'ተወዳጅ ዋጋዎች';

  @override
  String get viewAll => 'ሁሉንም ይመልከቱ';

  @override
  String get priceUnit => 'ብር/ኩንታል';

  @override
  String get priceTeffTitle => 'ጤፍ';

  @override
  String get priceTeffSubtitle => 'ነጭ · አዲስ አበባ (NMIS)';

  @override
  String get priceTeffAmount => '7,800';

  @override
  String get priceTeffChange => '+2.4%';

  @override
  String get priceMaizeTitle => 'በቆሎ';

  @override
  String get priceMaizeSubtitle => 'ነጭ · አዳማ';

  @override
  String get priceMaizeAmount => '3,150';

  @override
  String get priceMaizeChange => '-1.1%';

  @override
  String get priceWheatTitle => 'ስንዴ';

  @override
  String get priceWheatSubtitle => 'ዳቦ · ባህር ዳር';

  @override
  String get priceWheatAmount => '4,600';

  @override
  String get priceWheatChange => '+0.8%';

  @override
  String get marketPrices => 'የገበያ ዋጋዎች';

  @override
  String get refresh => 'አድስ';

  @override
  String get pricesAsOf => 'ዋጋዎች እስከ 5 ኦክቶ 2026 · NMIS';

  @override
  String get pricesFeedLine => 'NMIS · ዋጋዎች እስከ 5 ኦክቶ 2026';

  @override
  String get regionAll => 'ሁሉም ክልሎች';

  @override
  String get regionAddisAbaba => 'አዲስ አበባ';

  @override
  String get regionOromia => 'ኦሮሚያ';

  @override
  String get regionAmhara => 'አማራ';

  @override
  String get regionTigray => 'ትግራይ';

  @override
  String get regionSidama => 'ሲዳማ';

  @override
  String get regionDireDawa => 'ድሬዳዋ';

  @override
  String get sellCrop => 'ሰብል ሽጥ';

  @override
  String get cropField => 'ሰብል';

  @override
  String get cart => 'ጋሪ';

  @override
  String get checkout => 'ክፍያ';

  @override
  String get totalLabel => 'ጠቅላላ';

  @override
  String get postListing => 'ማስታወቂያ ለጥፍ';

  @override
  String get selectCrop => 'ሰብል ይምረጡ';

  @override
  String get selectMarketplace => 'ገበያ ይምረጡ';

  @override
  String get varietyGrade => 'ዓይነት / ደረጃ';

  @override
  String get quantityQt => 'ብዛት (ኩንታል)';

  @override
  String get pricePerQt => 'ዋጋ በኩንታል (ብር)';

  @override
  String get marketplaceField => 'ገበያ';

  @override
  String get selectCropHint => 'ሰብል ይምረጡ';

  @override
  String get selectMarketplaceHint => 'ገበያ ይምረጡ';

  @override
  String get addPhotos => 'ፎቶዎችን ጨምር';

  @override
  String get removePhoto => 'ፎቶ አስወግድ';

  @override
  String get setPriceAlert => 'የዋጋ ማንቂያ ያዘጋጁ';

  @override
  String get priceAlertSaved => 'የዋጋ ማንቂያ በዚህ ስልክ ተቀምጧል';

  @override
  String get nearbyMarkets => 'በአቅራቢያ ያሉ ገበያዎች';

  @override
  String get marketField => 'ገበያ';

  @override
  String get priceField => 'ዋጋ';

  @override
  String get weeklyChange => 'ሳምንታዊ ለውጥ';

  @override
  String get regionField => 'ክልል';

  @override
  String get lastUpdated => 'ለመጨረሻ ጊዜ የታደሰው';

  @override
  String get browseMarkets => 'በክልል፣ በወረዳ እና በቀበሌ ይቃኙ';

  @override
  String get hintQuantity => 'ለምሳሌ 12';

  @override
  String get hintPrice => 'ለምሳሌ 7,800';

  @override
  String cartLineDetail(int qty, String price) {
    return '$qty ኩንታል × $price';
  }

  @override
  String totalWithUnit(String amount) {
    return '$amount ብር';
  }

  @override
  String get navHome => 'መነሻ';

  @override
  String get navCredit => 'ብድር';

  @override
  String get needLoans => 'ብድር ይፈልጋሉ?';

  @override
  String get creditIntro =>
      'ከኢትዮጵያ ንግድ ባንክ የግብርና ብድር። ብድሮችን ይመልከቱ፣ ብቁነትን ያረጋግጡ እና ማመልከቻ ያስተዳድሩ';

  @override
  String get browseLoanOffers => 'የብድር አቅርቦቶችን ይመልከቱ';

  @override
  String get browseLoanOffersHint => '3 የንግድ ባንክ ምርቶች';

  @override
  String get checkEligibility => 'ብቁነት ያረጋግጡ';

  @override
  String get creditScoreLine => 'የብድር ነጥብዎ፦ 682';

  @override
  String get startApplication => 'ማመልከቻ ይጀምሩ';

  @override
  String get applyInSteps => 'በ3 ደረጃዎች ያመልክቱ';

  @override
  String get manageDataSharing => 'የውሂብ መጋራት ያስተዳድሩ';

  @override
  String get lendersNeed => 'አበዳሪዎች እነዚህን ነጥብ ለመስጠት ይፈልጋሉ';

  @override
  String get yourApplications => 'ማመልከቻዎችዎ';

  @override
  String get viewHistory => 'ታሪክ ይመልከቱ';

  @override
  String get loanOffers => 'የብድር አቅርቦቶች';

  @override
  String get loanFilterSeed => 'ዘር';

  @override
  String get loanFilterInput => 'ግብዓት';

  @override
  String get loanEligible => 'ብቁ';

  @override
  String get consentNeeded => 'ፈቃድ ያስፈልጋል';

  @override
  String get creditScoreTitle => 'የብድር ነጥብ 682';

  @override
  String eligibleCount(int count, int total) {
    return 'ከ$total ምርቶች $count ብቁ ነዎት';
  }

  @override
  String get eligibleForYou => 'ለእርስዎ የሚሆኑ';

  @override
  String get incomeConsentBanner =>
      'የንግድ ባንክ የግብርና ግብዓት ፋይናንስ የገቢ ውሂብ ፈቃድዎን ይፈልጋል።';

  @override
  String get grantIncomeConsent => 'የገቢ ፈቃድ ይስጡ';

  @override
  String get browseOffers => 'አቅርቦቶችን ይመልከቱ';

  @override
  String get requirements => 'መስፈርቶች';

  @override
  String get cropDataConsent => 'የሰብል ውሂብ ፈቃድ (CBO)';

  @override
  String get landRegistryConsent => 'የመሬት መዝገብ ፈቃድ';

  @override
  String get faydaVerified => 'የፋይዳ መታወቂያ ተረጋግጧል';

  @override
  String get eligibleBanner => 'ብቁ ነዎት — የብድር ነጥብ 682።';

  @override
  String get applyNow => 'አሁን ያመልክቱ';

  @override
  String get loanAmount => 'መጠን';

  @override
  String get loanInterest => 'ወለድ';

  @override
  String get loanTenure => 'ጊዜ';

  @override
  String get loanProvider => 'አቅራቢ';

  @override
  String get loanCategory => 'ምድብ';

  @override
  String get loanBank => 'የኢትዮጵያ ንግድ ባንክ';

  @override
  String applicationStepTitle(int step) {
    return 'ማመልከቻ · ደረጃ $step ከ3';
  }

  @override
  String get stepDetails => 'ዝርዝር';

  @override
  String get stepLoan => 'ብድር';

  @override
  String get stepReview => 'ግምገማ';

  @override
  String get prefilledFayda => 'ከፋይዳ መገለጫዎ ተሞልቷል።';

  @override
  String get fieldFullName => 'ሙሉ ስም';

  @override
  String get fieldPhone => 'ስልክ';

  @override
  String get fieldWoreda => 'ወረዳ / ቀበሌ';

  @override
  String get fieldLandSize => 'የመሬት ስፋት';

  @override
  String get fieldId => 'መታወቂያ';

  @override
  String get fieldLoanProduct => 'የብድር ምርት';

  @override
  String get fieldAmountEtb => 'መጠን (ብር)';

  @override
  String get fieldPurpose => 'ዓላማ';

  @override
  String get fieldDuration => 'ጊዜ';

  @override
  String get fieldPrimaryCrop => 'ዋና ሰብል';

  @override
  String get continueAction => 'ቀጥል';

  @override
  String get reviewApplication => 'ማመልከቻውን ይገምግሙ';

  @override
  String get submitApplicationAction => 'ማመልከቻ ያስገቡ';

  @override
  String get loanPurpose => 'የብድር ዓላማ';

  @override
  String get purposeSeeds => 'ዘሮች';

  @override
  String get purposeFertilizer => 'ማዳበሪያ';

  @override
  String get purposeEquipment => 'መሣሪያ';

  @override
  String get purposeOther => 'ሌላ';

  @override
  String get applicantName => 'አበበ በቀለ ታደሰ';

  @override
  String get applicantPhone => '+251 987 654 3210';

  @override
  String get applicantPlace => 'ብሾፍቱ · ብሾፍቱ 03';

  @override
  String get applicantLand => '12 ኤከር';

  @override
  String get applicantFayda => 'ፋይዳ - 29838928923';

  @override
  String get applicantShort => 'አበበ ብ. ታደሰ';

  @override
  String get applicationAmount => '20,000';

  @override
  String get applicationDuration => '6 ወራት';

  @override
  String get applicationCrop => 'ጤፍ';

  @override
  String get applicationNote => 'የጤፍ እና የስንዴ ወቅት ዝግጅት';

  @override
  String get reviewAmount => 'መጠን';

  @override
  String get reviewProduct => 'ምርት';

  @override
  String get reviewPurpose => 'ዓላማ';

  @override
  String get reviewDuration => 'ጊዜ';

  @override
  String get reviewApplicant => 'አመልካች';

  @override
  String get reviewBank => 'ባንክ';

  @override
  String applicationNoteLabel(String note) {
    return 'ማስታወሻ፦ $note';
  }

  @override
  String get cbeDecision => 'የመጨረሻ ውሳኔ እና ክፍያ በንግድ ባንክ ይከናወናል።';

  @override
  String get applicationStatus => 'የማመልከቻ ሁኔታ';

  @override
  String get loanTypeLabel => 'የብድር አይነት';

  @override
  String get loanProductLabel => 'የብድር ምርት';

  @override
  String get applicationCreated => 'የተፈጠረበት';

  @override
  String get applicationHistory => 'የማመልከቻ ታሪክ';

  @override
  String get underReview => 'በግምገማ ላይ';

  @override
  String get statusApproved => 'ጸድቋል';

  @override
  String get statusRepaid => 'ተመልሷል';

  @override
  String get progress => 'ሂደት';

  @override
  String get progressSubmitted => 'ገብቷል';

  @override
  String get progressSubmittedDetail => '10 ጁላይ 2026 · ማመልከቻ';

  @override
  String get progressReviewDetail => '11 ጁላይ 2026 · ሰነዶች';

  @override
  String get progressAssessment => 'ግምገማ';

  @override
  String get progressApproval => 'ማጽደቅ';

  @override
  String get progressDisbursement => 'ክፍያ';

  @override
  String get progressPending => 'በመጠባበቅ ላይ';

  @override
  String get disbursementNote => 'ከተፈቀደ በኋላ ክፍያው በንግድ ባንክ ይከናወናል።';

  @override
  String get seedLoanCategory => 'የዘር ብድር';

  @override
  String get inputLoanCategory => 'የግብዓት ብድር';

  @override
  String get livestockLoanCategory => 'የእንስሳት ብድር';

  @override
  String get navMarket => 'ገበያ';

  @override
  String get navFaq => 'ጥያቄዎች';

  @override
  String get navMore => 'ተጨማሪ';

  @override
  String get weatherAlerts => 'የአየር ሁኔታ ማንቂያዎች';

  @override
  String get weatherAlertBanner => 'ከባድ ዝናብ በአካባቢዎ ከ12 እስከ 14 ኦክቶበር ይጠበቃል';

  @override
  String get myLocation => 'የእኔ አካባቢ';

  @override
  String get otherCities => 'ሌሎች ከተሞች';

  @override
  String get addCity => 'ከተማ ጨምር +';

  @override
  String get homeSuffix => '· ቤት';

  @override
  String get selectCity => 'ከተማ ይምረጡ';

  @override
  String removeCity(String name) {
    return '$nameን አስወግድ';
  }

  @override
  String get searchCities => '30 ከተሞችን ይፈልጉ...';

  @override
  String get noCitiesFound => 'ከተማ አልተገኘም';

  @override
  String get sevenDayForecast => 'የ7 ቀናት ትንበያ';

  @override
  String get humidityLabel => 'እርጥበት';

  @override
  String get rainLabel => 'ዝናብ';

  @override
  String updatedMinutesAgo(int minutes) {
    return 'ከ$minutes ደቂቃ በፊት የተዘመነ';
  }

  @override
  String get weatherLoadError => 'የአየር ሁኔታን መጫን አልተቻለም።';

  @override
  String get retry => 'እንደገና ይሞክሩ';

  @override
  String get activeAdvisories => 'ንቁ ማሳሰቢያዎች';

  @override
  String get alertsFooter => 'ማሳሰቢያዎቹ የተገኙት ከብሔራዊ የሜትሮሎጂ ኤጀንሲ ነው።';

  @override
  String get weatherSeverityHigh => 'ከፍተኛ';

  @override
  String get severityHigh => 'ክብደት፦ ከፍተኛ';

  @override
  String get severityMedium => 'መካከለኛ';

  @override
  String get severityLow => 'ዝቅተኛ';

  @override
  String get notifications => 'ማሳወቂያዎች';

  @override
  String get profile => 'መገለጫ';

  @override
  String get brandMark => 'oan';

  @override
  String get farmerName => 'አበበ ከበደ';

  @override
  String get farmerPlace => 'አቃቂ ቃሊቲ፣ አዲስ አበባ';

  @override
  String get aiAssistant => 'AI ረዳት';

  @override
  String get myProfile => 'የእኔ መገለጫ';

  @override
  String get about => 'ስለ';

  @override
  String get logOut => 'ውጣ';

  @override
  String get editProfile => 'መገለጫ አርትዕ';

  @override
  String get personalInfo => 'የግል መረጃ';

  @override
  String get personalInformation => 'የግል መረጃ';

  @override
  String get accountInfo => 'የመለያ መረጃ';

  @override
  String get accountInformation => 'የመለያ መረጃ';

  @override
  String get gender => 'ጾታ';

  @override
  String get phoneNumber => 'ስልክ ቁጥር';

  @override
  String get userRole => 'የተጠቃሚ ሚና';

  @override
  String get organization => 'ድርጅት';

  @override
  String get employeeEmail => 'የሰራተኛ ኢሜይል';

  @override
  String get notProvided => 'አልተሰጠም';

  @override
  String get memberSince => 'አባል ከ';

  @override
  String get faydaId => 'የፋይዳ መታወቂያ';

  @override
  String get faydaIdValue => 'FY-2026-XXXX';

  @override
  String get landSize => 'የመሬት ይዞታ';

  @override
  String get sourceOfIncome => 'የገቢ ምንጭ';

  @override
  String get cropsGrown => 'የሚበቅሉ ሰብሎች';

  @override
  String get livestockOwned => 'የቤት እንስሳት';

  @override
  String get hectareUnit => 'ሄክ';

  @override
  String get tapToChangePhoto => 'ፎቶ ለመቀየር ይንኩ';

  @override
  String get fullName => 'ሙሉ ስም';

  @override
  String get profileLocation => 'አካባቢ';

  @override
  String get landSizeHa => 'የመሬት መጠን (ሄክታር)';

  @override
  String get crops => 'ሰብሎች';

  @override
  String get livestock => 'እንስሳት';

  @override
  String get saveChanges => 'ለውጦችን አስቀምጥ';

  @override
  String get nameRequired => 'ስም ያስገቡ።';

  @override
  String get preferences => 'ምርጫዎች';

  @override
  String get accessibility => 'ተደራሽነት';

  @override
  String get readScreenHint => 'በቋንቋዎ የማያ ጽሑፍን ይስሙ';

  @override
  String get deleteAccount => 'መለያ ሰርዝ';

  @override
  String get deleteAccountQuestion => 'መለያ ይሰረዝ?';

  @override
  String get deleteAccountMessage =>
      'ይህ መገለጫዎን እና ተዛማጅ ከመስመር ውጭ ውሂብ ከዚህ መሣሪያ ያስወግዳል።';

  @override
  String get profileUpdated => 'መገለጫ ታድሷል';

  @override
  String get profileUpdatedMessage => 'የመገለጫ መረጃዎ በተሳካ ሁኔታ ተቀምጧል።';

  @override
  String get viewProfile => 'መገለጫ ይመልከቱ';

  @override
  String get makeMoreChanges => 'ተጨማሪ ለውጦች ያድርጉ';

  @override
  String get noGrievancesYet => 'እስካሁን ቅሬታ የለም';

  @override
  String get noGrievancesMessage => 'ጉዳይ ሲያቀርቡ እዚህ ይታያል።';

  @override
  String get applicationSubmitted => 'ማመልከቻ ቀርቧል';

  @override
  String applicationSubmittedMessage(String reference) {
    return '$reference · ለዝማኔዎች እናሳውቅዎታለን።';
  }

  @override
  String get viewStatus => 'ሁኔታ ይመልከቱ';

  @override
  String get backToCredit => 'ወደ ብድር ተመለስ';

  @override
  String get listingPosted => 'ዝርዝር ተለጥፏል';

  @override
  String listingPostedMessage(String crop) {
    return 'የ$crop ዝርዝርዎ አሁን በገበያ ላይ ነው።';
  }

  @override
  String get viewListing => 'ዝርዝር ይመልከቱ';

  @override
  String get backToMarket => 'ወደ ገበያ ተመለስ';

  @override
  String get somethingWentWrong => 'የሆነ ስህተት ተፈጥሯል';

  @override
  String get tryAgainMoment => 'እባክዎ ከቅጽበት በኋላ እንደገና ይሞክሩ።';

  @override
  String get loadingEllipsis => 'በመጫን ላይ...';

  @override
  String get noResults => 'ውጤት የለም';

  @override
  String get noResultsMessage => 'ሌላ ክልል ወይም ሰብል ያጣሩ።';

  @override
  String get clearFilters => 'ማጣሪያዎችን አጽዳ';

  @override
  String get helpAndSupport => 'እገዛ እና ድጋፍ';

  @override
  String get homeScreenLayout => 'የመነሻ ማያ አቀማመጥ';

  @override
  String get homeScreenLayoutHint => 'አገልግሎቶች በመነሻ ማያ እንዴት እንደሚታዩ ይምረጡ';

  @override
  String get threePerRow => 'በረድፍ 3';

  @override
  String get threePerRowHint => 'ትልቅ ምልክቶች፣ ለማንበብ ቀላል';

  @override
  String get fourPerRow => 'በረድፍ 4';

  @override
  String get fourPerRowHint => 'በአንድ እይታ ተጨማሪ አገልግሎቶች';

  @override
  String get highContrast => 'ከፍተኛ ንፅፅር';

  @override
  String get highContrastHint => 'የጽሑፍ ታይነትን ያሻሽላል';

  @override
  String get darkMode => 'ጨለማ ሁነታ';

  @override
  String get darkModeHint => 'በሌሊት ለዓይን ቀላል';

  @override
  String get notificationsHint => 'የአየር ሁኔታ፣ ዋጋ እና እቅድ ማሳወቂያዎች';

  @override
  String get dataAndAccount => 'ውሂብ እና መለያ';

  @override
  String get exportMyData => 'ውሂቤን ላክ';

  @override
  String get exportMyDataHint => 'የመዝገብዎን ቅጂ ያውርዱ';

  @override
  String get security => 'ደህንነት';

  @override
  String get securityHint => 'የይለፍ ቃልዎን ያስተዳድሩ';

  @override
  String get changePassword => 'የይለፍ ቃል ቀይር';

  @override
  String get changePasswordHint =>
      'ለእርስዎ ቀላል፣ ለሌሎች ግን ለመገመት የሚያስቸግር የይለፍ ቃል ይምረጡ።';

  @override
  String get changePasswordLead => 'የአሁኑን የይለፍ ቃል ያስገቡ እና አዲስ ይምረጡ።';

  @override
  String get changePasswordOtpLead => 'ወደ ስልክዎ የላክነውን ባለ 6 አሃዝ ኮድ ያስገቡ።';

  @override
  String get newPassword => 'አዲስ የይለፍ ቃል';

  @override
  String get confirmNewPassword => 'አዲሱን የይለፍ ቃል ያረጋግጡ';

  @override
  String get passwordTooShort => 'አዲሱ የይለፍ ቃል ቢያንስ 8 ቁምፊ መሆን አለበት።';

  @override
  String get passwordMustDiffer => 'አዲሱ የይለፍ ቃል ከአሁኑ የተለየ መሆን አለበት።';

  @override
  String passwordCodeSent(String destination) {
    return 'ኮድ ወደ $destination፣ ወደ ተመዘገበው ስልክ ቁጥርዎ ተልኳል።';
  }

  @override
  String get oneTimeCode => 'የአንድ ጊዜ ኮድ';

  @override
  String get sixDigitCode => 'ባለ 6 አሃዝ ኮድ';

  @override
  String get otpSixDigits => 'ባለ 6 አሃዝ ኮዱን ያስገቡ።';

  @override
  String get resendCodeAction => 'ኮድ እንደገና ላክ';

  @override
  String resendCodeIn(int seconds) {
    return 'ኮድ እንደገና ላክ በ $secondsሰ';
  }

  @override
  String get passwordChangedTitle => 'የይለፍ ቃል ተቀይሯል';

  @override
  String get passwordChangedSignOut => 'ለደህንነትዎ ይወጣሉ። በአዲሱ የይለፍ ቃል እንደገና ይግቡ።';

  @override
  String get signInAgain => 'እንደገና ይግቡ';

  @override
  String get enterPasswordsAgain => 'አዲስ ኮድ ለማግኘት የይለፍ ቃሎችዎን እንደገና ያስገቡ።';

  @override
  String get currentPassword => 'የአሁኑ የይለፍ ቃል';

  @override
  String get createPassword => 'የይለፍ ቃል ይፍጠሩ';

  @override
  String get confirmPassword => 'የይለፍ ቃል ያረጋግጡ';

  @override
  String get enterPassword => 'የይለፍ ቃል ያስገቡ';

  @override
  String get reenterPassword => 'የይለፍ ቃል እንደገና ያስገቡ';

  @override
  String get passwordRuleLengthSentence => 'ቢያንስ 8 ቁምፊዎች።';

  @override
  String get passwordRuleNumberSentence => 'ቁጥር ያካትቱ።';

  @override
  String get passwordRuleLetterSentence => 'ፊደል ያካትቱ።';

  @override
  String get updatePassword => 'የይለፍ ቃል ያዘምኑ';

  @override
  String get passwordChanged => 'የይለፍ ቃሉ በተሳካ ሁኔታ ተቀይሯል።';

  @override
  String get passwordChangeFailed => 'የይለፍ ቃሉን መቀየር አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get doneAction => 'ተጠናቋል';

  @override
  String get okAction => 'እሺ';

  @override
  String get passwordOtpNote => 'ቁጥርዎን ለማረጋገጥ የአንድ ጊዜ ኮድ እንልካለን።';

  @override
  String get aboutApp => 'ስለ OpenAgriNet';

  @override
  String get aboutTagline => 'የኢትዮጵያ ገበሬ መድረክ';

  @override
  String appVersion(String version) {
    return 'ስሪት $version';
  }

  @override
  String get aboutBody =>
      'OpenAgriNet የኢትዮጵያ ገበሬዎችን ከአየር ሁኔታ፣ ገበያ፣ ብድር፣ ምክር እና ቅሬታ አገልግሎቶች ጋር ያገናኛል።';

  @override
  String get termsOfService => 'የአገልግሎት ውል';

  @override
  String get privacyPolicy => 'የግላዊነት ፖሊሲ';

  @override
  String get licenses => 'ፈቃዶች';

  @override
  String get cropTeff => 'ጤፍ';

  @override
  String get cropMaize => 'በቆሎ';

  @override
  String get cropWheat => 'ስንዴ';

  @override
  String get cropSorghum => 'ማሽላ';

  @override
  String get cropBarley => 'ገብስ';

  @override
  String get cropCoffee => 'ቡና';

  @override
  String get cropSesame => 'ሰሊጥ';

  @override
  String get cropChickpea => 'ሽምብራ';

  @override
  String get livestockCattle => 'ከብት';

  @override
  String get livestockSheep => 'በግ';

  @override
  String get livestockGoat => 'ፍየል';

  @override
  String get livestockPoultry => 'ዶሮ';

  @override
  String get cancel => 'ይቅር';

  @override
  String get logOutQuestion => 'ይውጡ?';

  @override
  String get logOutMessage => 'መልሰው ለመግባት ስልክ ቁጥርዎ ያስፈልጋል።';

  @override
  String get allowCameraTitle => 'የካሜራ ፈቃድ ይስጡ';

  @override
  String get allowCameraMessage =>
      'የተባይ መለያ ተባዮችን እና በሽታዎችን ለማንሳት ካሜራዎን ይፈልጋል።';

  @override
  String get allow => 'ፍቀድ';

  @override
  String get notNow => 'አሁን አይደለም';

  @override
  String get allowLocationTitle => 'የአካባቢ ፈቃድ ይስጡ';

  @override
  String get allowLocationMessage =>
      'በአቅራቢያዎ ያለውን የአየር ሁኔታ እና የገበያ ዋጋ ለማሳየት ይውላል።';

  @override
  String get enableNotificationsTitle => 'ማሳወቂያዎችን ያንቁ';

  @override
  String get enableNotificationsMessage =>
      'የአየር ሁኔታ ማሳሰቢያ፣ የዋጋ ዝመና እና የቅሬታ ምላሽ ያግኙ።';

  @override
  String get enable => 'አንቃ';

  @override
  String get submitApplicationTitle => 'ማመልከቻ ይቅርቡ?';

  @override
  String get submitApplicationMessage => 'የሲቢኦ የግብርና ግብዓት ብድር · 30,000 ብር';

  @override
  String get submit => 'አስገባ';

  @override
  String get reviewAgain => 'እንደገና ይገምግሙ';

  @override
  String get selectLanguage => 'ቋንቋ ይምረጡ';

  @override
  String get selectLanguageHint =>
      'የሚፈልጉትን ቋንቋ ይምረጡ። ይህን በማንኛውም ጊዜ ከቅንብሮች መቀየር ይችላሉ።';

  @override
  String get faqSubtitle =>
      'የእርሻ መሳሪያዎች እና መረጃ።\nለተለመዱ የእርሻ ጥያቄዎች ቀላል መልሶችን ያግኙ።';

  @override
  String get cropFaq => 'የሰብል ጥያቄዎች';

  @override
  String get livestockFaq => 'የእንስሳት ጥያቄዎች';

  @override
  String get cropFaqSubtitle => 'ጤፍ፣ በቆሎ፣ ስንዴ፣ ሩዝ';

  @override
  String get livestockFaqSubtitle => 'የወተት፣ ንብ፣ ዓሣ';

  @override
  String get pestFaqSubtitle => 'ለመለየት ፎቶ ያንሱ';

  @override
  String get marketplaces => 'ገበያዎች';

  @override
  String get marketplacesSubtitle => 'በክልል፣ በወረዳ እና በቀበሌ';

  @override
  String get marketPlace => 'የገበያ ቦታ';

  @override
  String get marketPlaceTitle => 'ጥራት ያላቸው የእርሻ ግብዓቶችን ይግዙ እና ምርትዎን ይሽጡ';

  @override
  String get marketPlaceSubtitle => 'ትክክለኛ ዋጋ እና የታመኑ ሻጮች።';

  @override
  String get cropsHint => 'እህል፣ ጥራጥሬ ወዘተ.';

  @override
  String get livestockHint => 'እንስሳት፣ ወተት ወዘተ.';

  @override
  String get marketPlaces => 'የገበያ ቦታዎች';

  @override
  String get marketPlacesHint => 'በአቅራቢያ ያሉ ገበያዎችን ይመልከቱ።';

  @override
  String get sellProduce => 'ምርት ሽጥ';

  @override
  String get viewCart => 'ጋሪ ይመልከቱ';

  @override
  String get priceUnitHead => 'ብር/ራስ';

  @override
  String get priceUnitBird => 'ብር/ወፍ';

  @override
  String get livestockOx => 'በሬ';

  @override
  String get livestockCow => 'ላም';

  @override
  String get livestockChicken => 'ዶሮ';

  @override
  String get livestockCamel => 'ግመል';

  @override
  String get relatedQuestions => 'ተዛማጅ ጥያቄዎች';

  @override
  String get askAssistant => 'ረዳቱን ይጠይቁ';

  @override
  String get identifyPest => 'ተባይ ይለዩ';

  @override
  String get pestHomeTitle => 'በሰብሎችዎ ውስጥ ተባዮችን እና በሽታዎችን ይለዩ';

  @override
  String get pestHomeSubtitle => 'የሰብልዎን ፎቶ ያንሱ እና ወዲያውኑ መለያ እና ምክር ያግኙ።';

  @override
  String get identifyNewPest => 'አዲስ ተባይ ይለዩ';

  @override
  String get identifyNewPestHint => 'ፎቶ ያንሱ ወይም ከማዕከለ ሥዕላት ይምረጡ';

  @override
  String get viewPreviousResults => 'ያለፉ ውጤቶችን ይመልከቱ';

  @override
  String get viewPreviousHint => 'ያለፉ መለያዎችዎን ይመልከቱ';

  @override
  String get pestQuickTipTitle => 'ፈጣን ምክር';

  @override
  String get pestQuickTipBody =>
      'የተጎዳውን ቅጠል፣ ግንድ ወይም ፍሬ ግልጽ ፎቶ ያንሱ። ተባዩን ወይም ጉዳቱን በትኩረት ያቆዩ።';

  @override
  String get pestWorksOffline => 'ያለ ኢንተርኔት ይሰራል · ኢንተርኔት አያስፈልግም';

  @override
  String get pestSavedOnDevice => 'ያለ ኢንተርኔት ይሰራል · በስልክዎ ተቀምጧል';

  @override
  String get identifyPestHint =>
      'ካሜራዎን ወደ ተጎዳው ቅጠል ወይም ፍሬ ያቅኑ። ተባዩን በትኩረት ያቆዩ።';

  @override
  String get holdSteady => 'አትንቀሳቀሱ — ፍሬሙን በተባዩ ይሙሉ';

  @override
  String get capturePhoto => 'ፎቶ ያንሱ';

  @override
  String get takeClearPhoto => 'ግልጽ ፎቶ ያንሱ';

  @override
  String get capture => 'ያንሱ';

  @override
  String get uploadFromGallery => 'ከማዕከለ ሥዕላት ይጫኑ';

  @override
  String get identifying => 'በመለየት ላይ';

  @override
  String get readScreen => 'ማያ ያንብቡ';

  @override
  String get analyzingImage => 'ምስሉን በመተንተን ላይ...';

  @override
  String matchingClasses(int count) {
    return 'ከ$count የተባይ እና የበሽታ ክፍሎች ጋር በማወዳደር ላይ';
  }

  @override
  String get onDeviceModel => 'በስልኩ ላይ ያለ ሞዴል · Pest-ID v4';

  @override
  String get pestKeepOpen => 'ይህ ጥቂት ሰከንዶች ሊወስድ ይችላል። መተግበሪያውን ክፍት ያድርጉ።';

  @override
  String get viewResult => 'ውጤት ይመልከቱ';

  @override
  String get pestResults => 'የተባይ ውጤቶች';

  @override
  String get pestSeverityBadge => 'ከፍተኛ ክብደት';

  @override
  String matchPercent(int percent) {
    return '$percent% ተዛማጅ';
  }

  @override
  String get podBorerName => 'የፍሬ ቦረር (ሄሊኮቨርፓ)';

  @override
  String get podBorerScientific => 'Helicoverpa armigera';

  @override
  String get podBorerSummary =>
      'አባጨጓሬዎች ወደ ፍሬዎች ገብተው እየበቀሉ ያሉትን ዘሮች ይበላሉ፣ ይህም ቀጥተኛ የምርት ኪሳራ ያመጣል።';

  @override
  String get recommendedAction => 'የሚመከር እርምጃ';

  @override
  String get actionMonitorTitle => 'በፌሮሞን ወጥመድ ይከታተሉ';

  @override
  String get actionMonitorDetail => 'እንቁላል እና እጭ ይፈልጉ';

  @override
  String get actionHandPick => 'እጮችን በሚቻልበት ቦታ በእጅ ይለቅሙ';

  @override
  String get actionNaturalTitle => 'ተፈጥሯዊ ጠላቶችን ያበረታቱ';

  @override
  String get actionNaturalDetail => 'NPV ወይም ባዮ-ፀረ-ተባይ ያስቡ';

  @override
  String get actionConsult => 'ከኬሚካል ፀረ-ተባይ በፊት የልማት ወኪልዎን ያማክሩ';

  @override
  String get highSeverityBanner => 'ከፍተኛ ክብደት — በጥቂት ቀናት ውስጥ እርምጃ ይውሰዱ።';

  @override
  String get saveToHistory => 'ወደ ታሪክ ያስቀምጡ';

  @override
  String get savedToHistory => 'በዚህ ስልክ ተቀምጧል';

  @override
  String get postToIdentify => 'ለመለየት ይለጥፉ';

  @override
  String get photoUnavailable =>
      'ካሜራውን ወይም የፎቶ ቤተ-መጽሐፍት መክፈት አልተቻለም። ፈቃድ ይስጡ እና እንደገና ይሞክሩ።';

  @override
  String get pestNotIdentified => 'በዚህ ፎቶ ተባይ አልተለየም። የጉዳቱን ቅርብ ፎቶ ያንሱ።';

  @override
  String get pestTryAnotherPhoto => 'ሌላ ፎቶ ይሞክሩ';

  @override
  String get pestSeverityMediumBanner => 'መካከለኛ ክብደት — እርሻውን መከታተል ይቀጥሉ።';

  @override
  String get pestSeverityLowBanner => 'ዝቅተኛ ክብደት — ሰብሉን መከታተል ይቀጥሉ።';

  @override
  String assistantHello(String name) {
    return 'ሰላም $name!';
  }

  @override
  String get assistantHelpTitle => 'ዛሬ እርሻዎን እንዴት ልረዳዎ?';

  @override
  String get assistantSubtitle => 'ጥያቄ ይጠይቁ፣ ይናገሩ ወይም የእርሻ ችግር ፎቶ ያጋሩ';

  @override
  String get recentChats => 'የቅርብ ጊዜ ውይይቶች';

  @override
  String get newChat => 'አዲስ ውይይት';

  @override
  String get askQuestionHint => 'ጥያቄ ይጠይቁ...';

  @override
  String get send => 'ላክ';

  @override
  String get assistantOfflineReply => 'በዚህ ስልክ ተቀምጧል። ውይይቶች ያለ ግንኙነት እዚህ ይቆያሉ።';

  @override
  String get chatTeffTitle => 'የጤፍ የዝራት ወቅት';

  @override
  String get chatTeffPreview => 'ለጤፍ ተስማሚው የዝራት ጊዜ ከሰኔ መጨረሻ እስከ ሐምሌ ነው።';

  @override
  String get chatTeffDate => 'ኤፕሪ 19';

  @override
  String get chatTeffQuestion1 => 'ጤፍን በኦሮሚያ መቼ ልዝራ?';

  @override
  String get chatTeffAnswer1 =>
      'ጤፍ በዋናው ዝናብ መጀመሪያ (ከሰኔ መጨረሻ እስከ ሐምሌ) ይዘራል። ለጥሩ ማብቀል ጥሩና ጠንካራ የዘር አልጋ ያዘጋጁ እና ዘሩን በሄክታር 25–30 ኪ.ግ እኩል ይበትኑ።';

  @override
  String get chatTeffQuestion2 => 'ምን ያህል ማዳበሪያ?';

  @override
  String get chatTeffAnswer2 =>
      'በመዝራት ወቅት በሄክታር 100 ኪ.ግ ዳፕ እና በእርሻ ወቅት በሄክታር 50 ኪ.ግ ዩሪያ ይጨምሩ። መጠኑን ከአፈር ምርመራዎ ጋር ያስተካክሉ።';

  @override
  String get chatLivestockTitle => 'የእንስሳት ክትባት';

  @override
  String get chatLivestockPreview => 'ከዝናብ በፊት ከብቶችን ለብላክሌግ ይከትቡ።';

  @override
  String get chatLivestockDate => 'ኤፕሪ 17';

  @override
  String get chatLivestockQuestion1 => 'ከብቶቼን መቼ ልከትብ?';

  @override
  String get chatLivestockAnswer1 =>
      'ከዝናብ ወቅት በፊት ከብቶችን ለላምፒ ስኪን በሽታ እና ለአንትራክስ ይከትቡ። የአካባቢውን ቀን መቁጠሪያ ከወረዳው የእንስሳት ሐኪም ይጠይቁ።';

  @override
  String get chatLivestockQuestion2 => 'አንድ ክትባት ካመለጠኝስ?';

  @override
  String get chatLivestockAnswer2 =>
      'የእንስሳት ሐኪሙ ሲችል ወዲያውኑ ይከትቡ። የታመሙ እንስሳትን ለይተው ያቆዩ እና ቀኑን በዚህ ስልክ ይመዝግቡ።';

  @override
  String get chatSoilTitle => 'የአፈር ምርመራ';

  @override
  String get chatSoilPreview => 'የአፈር ምርመራ በወረዳ ጽሕፈት ቤትዎ ማግኘት ይችላሉ።';

  @override
  String get chatSoilDate => 'ኤፕሪ 14';

  @override
  String get chatSoilQuestion1 => 'አፈሬን የት ልመረምር?';

  @override
  String get chatSoilAnswer1 =>
      'የአፈር ምርመራ በወረዳ የግብርና ጽሕፈት ቤት ወይም በአቅራቢያ የምርምር ጣቢያ ማግኘት ይችላሉ። ከእርሻው ከበርካታ ቦታዎች ናሙና ይውሰዱ።';

  @override
  String get chatSoilQuestion2 => 'ምን እንዲመረመር ልጠይቅ?';

  @override
  String get chatSoilAnswer2 =>
      'ፒኤች፣ ናይትሮጅን፣ ፎስፈረስ እና ፖታሲየም እንዲመረመር ይጠይቁ። ዳፕ ወይም ዩሪያ ከመግዛትዎ በፊት ውጤቱን ይጠቀሙ።';

  @override
  String get pestHistory => 'የተባይ ታሪክ';

  @override
  String get pestHistoryEmpty => 'በዚህ ስልክ ላይ የተቀመጠ መለያ የለም።';

  @override
  String get previousResults => 'ያለፉ ውጤቶች';

  @override
  String get searchPestHistory => 'በተባይ፣ በሰብል ወይም በቀን ይፈልጉ ....';

  @override
  String get pestFilterAll => 'ሁሉም';

  @override
  String get fallArmyworm => 'ፎል አርሚዎርም';

  @override
  String get leafSpotDisease => 'የቅጠል ነጠብጣብ በሽታ';

  @override
  String get aphidName => 'አፊድ';

  @override
  String get rustDisease => 'የዝገት በሽታ';

  @override
  String get cropCowpea => 'አወጣ';

  @override
  String get onboardingWelcomeTitle => 'ወደ OpenAgriNet እንኳን በደህና መጡ';

  @override
  String get onboardingWelcomeBody => 'የዲጂታል ግብርና አጋርዎ';

  @override
  String get onboardingWeatherTitle => 'የአየር ሁኔታ እና የገበያ ዋጋ';

  @override
  String get onboardingWeatherBody => 'የ7 ቀን ትንበያ እና የዕለት NMIS የሰብል ዋጋ';

  @override
  String get onboardingCreditTitle => 'ብድር እና ቅሬታ';

  @override
  String get onboardingCreditBody =>
      'የCBE ብድር ያመልክቱ እና ጉዳዮችን ለትክክለኛው ጽሕፈት ቤት ያቅርቡ';

  @override
  String get onboardingDataTitle => 'መረጃዎን እርስዎ ይቆጣጠራሉ';

  @override
  String get onboardingDataBody => 'ከዳታ ፈቃዶች ጋር ምን እንደሚጋሩ በትክክል ይምረጡ';

  @override
  String get onboardingNext => 'ቀጣይ';

  @override
  String get onboardingGetStarted => 'ይጀምሩ';

  @override
  String get onboardingSkip => 'ዝለል';

  @override
  String get consentHeroTitle => 'የእርስዎ መረጃ። የእርስዎ ምርጫ።';

  @override
  String get consentHeroBody =>
      'ለመረጃ ማጋራት የሰጡት እያንዳንዱ ፈቃድ። ንቁ ፈቃድን በማንኛውም ጊዜ መሻር ይችላሉ። ማጋራት ወዲያውኑ ይቆማል እና ሁሉም ወገኖች ይነገራሉ።';

  @override
  String get consentWaiting => 'መዳረሻዎን በመጠበቅ ላይ';

  @override
  String get consentReview => 'ይገምግሙ';

  @override
  String get consentYours => 'የእርስዎ ፈቃዶች';

  @override
  String get consentWithdraw => 'ፈቃድ ይሻሩ';

  @override
  String get consentRevoked => 'ተሽሯል';

  @override
  String get consentManagerTitle => 'የፈቃድ አስተዳዳሪ';

  @override
  String get consentShareQuestion => 'መረጃዎን ያጋሩ?';

  @override
  String get consentAccessBySource => 'በምንጭ መዳረሻ ያገኛሉ';

  @override
  String get consentFarmerRegistry => 'farmer_registry';

  @override
  String get consentFarmerDetails => 'የገበሬ የግል ዝርዝር';

  @override
  String get consentGrantNotice =>
      'በመስጠት ይህን ማጋራት ለተገለጸው ዓላማ ብቻ ይፈቅዳሉ። ከፈቃድ ዳሽቦርድዎ በማንኛውም ጊዜ መሻር ይችላሉ።';

  @override
  String get consentGrant => 'ፈቃድ ይስጡ';

  @override
  String get consentDecline => 'አትቀበል';

  @override
  String get revokeAccessAsk => 'መዳረሻ ይሻር?';

  @override
  String get setUpConsents => 'ፈቃዶችን ያዘጋጁ';

  @override
  String get consentList => 'የፈቃድ ዝርዝር';

  @override
  String get consentHistory => 'ታሪክ';

  @override
  String get consentSafe => 'መረጃዎ ደህንነቱ የተጠበቀ ነው። ፈቃድዎን በማንኛውም ጊዜ መቀየር ይችላሉ።';

  @override
  String get consentActive => 'ንቁ';

  @override
  String get consentInactive => 'ንቁ ያልሆነ';

  @override
  String consentCountStatus(int granted, int total, String status) {
    return '$granted/$total · $status';
  }

  @override
  String consentGrantedLine(int granted, int total) {
    return '$granted ከ $total ተሰጥቷል';
  }

  @override
  String get lastDataShared => 'ለመጨረሻ ጊዜ የተጋራ';

  @override
  String get consentStatusLabel => 'የፈቃድ ሁኔታ';

  @override
  String get dataYouShare => 'የሚያጋሩት መረጃ';

  @override
  String get requiredForCredit => 'ለብድር ያስፈልጋል';

  @override
  String get optionalData => 'አማራጭ';

  @override
  String get grantIncomeHistory => 'የገቢ ታሪክ ይስጡ';

  @override
  String get incomeHistoryBanner => 'ሙሉ የብድር ብቁነት ለመክፈት የገቢ ታሪክ ይስጡ።';

  @override
  String get revokeAllAccess => 'ሁሉንም መዳረሻ ይሻሩ';

  @override
  String get revokeAccessTitle => 'መዳረሻ ይሻሩ';

  @override
  String revokeAccessQuestion(String name) {
    return 'የ$name መዳረሻ ይሻር?';
  }

  @override
  String get revokeAccessBody => 'ንቁ ማመልከቻዎች ሊነኩ ይችላሉ።';

  @override
  String get revokeAccess => 'መዳረሻ ይሻሩ';

  @override
  String get grantAccessTitle => 'መዳረሻ ይስጡ';

  @override
  String grantRequest(String name) {
    return '$name የሚከተለውን መረጃ መዳረሻ እየጠየቀ ነው። ይህንን በዳታ ፈቃዶች ውስጥ በማንኛውም ጊዜ መቀየር ይችላሉ።';
  }

  @override
  String get requestedData => 'የተጠየቀ መረጃ';

  @override
  String get confirmWithOtp => 'በ OTP ያረጋግጡ';

  @override
  String get otpSent => 'ወደ +251 9XX XXX XXX የተላከውን ባለ 6 አሃዝ ኮድ ያስገቡ';

  @override
  String get grantAccess => 'መዳረሻ ይስጡ';

  @override
  String get resendCode => 'ኮዱን እንደገና ላክ በ 00:24';

  @override
  String get sharingHistory => 'የማጋራት ታሪክ';

  @override
  String get setupConsentsTitle => 'ፈቃዶችን ያዘጋጁ';

  @override
  String get chooseWhatToShare => 'ምን እንደሚጋሩ ይምረጡ';

  @override
  String get chooseWhatBody => 'የትኞቹ ድርጅቶች መረጃዎን መድረስ እንደሚችሉ እርስዎ ይቆጣጠራሉ።';

  @override
  String get consentOn => 'በርቷል';

  @override
  String get consentOff => 'ጠፍቷል';

  @override
  String get consentCboName => 'የኦሮሚያ ህብረት ስራ ባንክ';

  @override
  String get consentCboDetailName => 'የኦሮሚያ ህብረት ስራ ባንክ';

  @override
  String get consentCboSubtitle => 'የብድር ነጥብ እና የብድር ብቁነት';

  @override
  String get consentCboDetailSubtitle => 'የግብርና ብድር ነጥብ እና የብድር ብቁነት';

  @override
  String get consentCboShort => 'CBO';

  @override
  String get consentCboLastShared => '15 ኤፕሪ 2026';

  @override
  String get consentAwashName => 'አዋሽ ባንክ';

  @override
  String get consentAwashSubtitle => 'የሞባይል ባንክ እና ቁጠባ';

  @override
  String get consentAwashLastShared => '8 ሴፕቴ 2026';

  @override
  String get consentAtaName => 'ATA የገዢዎች አውታረ መረብ';

  @override
  String get consentAtaSubtitle => 'የተረጋገጡ የምርት ገዢዎች';

  @override
  String get consentAtaShort => 'ATA';

  @override
  String get consentAtaLastShared => '2 ሴፕቴ 2026';

  @override
  String get consentEthioName => 'ኢትዮ ቴሌኮም አግሪኤስኤምኤስ';

  @override
  String get consentEthioSubtitle => 'የኤስኤምኤስ የገበያ ዋጋ ማንቂያ';

  @override
  String get consentEthioShort => 'ኢትዮ ቴሌኮም';

  @override
  String get consentEthioLastShared => '2 ሴፕቴ 2026';

  @override
  String get consentNmisName => 'NMIS መዝገብ';

  @override
  String get consentNmisSubtitle => 'ብሔራዊ የገበያ መረጃ ስርዓት';

  @override
  String get consentNmisShort => 'NMIS';

  @override
  String get consentNmisLastShared => 'ገና አልተጋራም';

  @override
  String get consentShareCrop => 'የሰብል ምርት መረጃ';

  @override
  String get consentShareLand => 'የመሬት ባለቤትነት';

  @override
  String get consentShareIncome => 'የገቢ ታሪክ';

  @override
  String get consentShareFayda => 'የፋይዳ መታወቂያ ማረጋገጫ';

  @override
  String get consentShareTransaction => 'የግብይት ታሪክ';

  @override
  String get consentShareBuyer => 'የገዢ ማንነት';

  @override
  String get consentShareCommodity => 'የምርት መዝገቦች';

  @override
  String get consentShareContact => 'የመገኛ ቁጥር';

  @override
  String get consentSharePhone => 'ስልክ ቁጥር';

  @override
  String get consentShareAlerts => 'የገበያ ዋጋ ማንቂያ';

  @override
  String get consentSharePrices => 'የዋጋ ማቅረቢያ';

  @override
  String get consentShareLocation => 'የእርሻ ቦታ';

  @override
  String get consentCategoryCredit => 'ብድር እና ብድሮች';

  @override
  String get consentCategoryCreditHint => 'ባንኮች እና ማይክሮፋይናንስ';

  @override
  String get consentCategoryMarket => 'ገበያ እና ገዢዎች';

  @override
  String get consentCategoryMarketHint => 'የምርት አውታረ መረብ';

  @override
  String get consentCategorySms => 'የኤስኤምኤስ ማንቂያ';

  @override
  String get consentCategorySmsHint => 'የአየር ሁኔታ እና ዋጋ';

  @override
  String get consentHistoryFarm => 'ተሰጥቷል · የእርሻ መገለጫ';

  @override
  String get consentHistoryFarmWhen => 'CBO · 12 ሴፕቴ 2026';

  @override
  String get consentHistoryRevoked => 'ተሽሯል · የግብይት ታሪክ';

  @override
  String get consentHistoryRevokedWhen => 'አዋሽ · 8 ሴፕቴ 2026';

  @override
  String get consentHistoryAlerts => 'ተሰጥቷል · የገበያ ማንቂያ';

  @override
  String get consentHistoryAlertsWhen => 'ኢትዮ ቴሌኮም · 2 ሴፕቴ 2026';

  @override
  String get grievanceHelpTitle => 'እኛ ለመርዳት እዚህ ነን!';

  @override
  String get grievanceHelpBody => 'አስተያየት ያጋሩ፣ ችግኝ ይግለጹ ወይም ስጋት ያቅርቡ።';

  @override
  String get grievanceFilterAll => 'ሁሉም';

  @override
  String get grievanceFilterSubmitted => 'ገብቷል';

  @override
  String get grievanceFilterResolved => 'ተፈትቷል';

  @override
  String get submitGrievance => 'ቅሬታ ያቅርቡ';

  @override
  String get submitGrievanceTitle => 'ቅሬታ ያቅርቡ';

  @override
  String get trackGrievance => 'ቅሬታ ይከታተሉ';

  @override
  String get trackGrievanceTitle => 'ቅሬታ ይከታተሉ';

  @override
  String get trackByReference => 'በማጣቀሻ ይከታተሉ';

  @override
  String get trackIdHint => 'የመከታተያ መለያ ያስገቡ';

  @override
  String get trackAction => 'ተከታተል';

  @override
  String get trackNotFound => 'ለዚህ ማጣቀሻ ቅሬታ አልተገኘም።';

  @override
  String get trackStatus => 'ሁኔታ';

  @override
  String get trackLastUpdate => 'የመጨረሻ ዝመና';

  @override
  String get grievanceStatusInProgress => 'በሂደት ላይ';

  @override
  String get grievanceStatusAssigned => 'ተመድቧል';

  @override
  String get grievanceStatusSubmitted => 'ተልኳል';

  @override
  String get grievanceStatusMoreInfo => 'ተጨማሪ መረጃ';

  @override
  String get grievanceStatusAwaiting => 'እርስዎን በመጠባበቅ ላይ';

  @override
  String get grievanceStatusClosed => 'ተዘግቷል';

  @override
  String get grievanceUnauthorized => 'ያልተፈቀደ የመረጃ መጋራት';

  @override
  String get grievanceSeedBatch => 'የዘር ስብስብ ማብቀል';

  @override
  String get grievanceWeatherAlert => 'የአየር ማንቂያ';

  @override
  String get grievanceSchemePayout => 'የእቅድ ክፍያ';

  @override
  String get grievanceFertilizer => 'የማዳበሪያ ድጎማ';

  @override
  String get grievanceIncorrectPrice => 'የተሳሳተ የገበያ ዋጋ';

  @override
  String get grievanceUnauthorizedBody =>
      'የሰብል ምርቴ መረጃ ያለፍቃዴ ለሦስተኛ ወገን ተጋርቷል። አበዳሪ እኔ በቀጥታ ያልሰጠሁትን አሃዝ ሲጠቅስ ነው ያወቅሁት።';

  @override
  String get grievanceSeedBody =>
      'የዘር ስብስቡ በእኩል አልበቀለም። የቀረውን ከመትከሌ በፊት የግብዓት ጥራቱ እንዲመረመር እፈልጋለሁ።';

  @override
  String get grievanceWeatherBody =>
      'የገበያ የአየር ማንቂያው በአገልግሎት ቦታው ካለው ሁኔታ ጋር አልተዛመደም።';

  @override
  String get grievanceSchemeBody => 'የእቅዱ ክፍያ ወደ ሂሳቤ አልደረሰም።';

  @override
  String get grievanceFertilizerBody =>
      'የማዳበሪያ ድጎማ ጥቅሙ እስካሁን እንዲረጋገጥ እየጠበቅሁ ነው።';

  @override
  String get grievancePriceBody => 'የተለጠፈው የገበያ ዋጋ ከተከፈለኝ ዋጋ ጋር አልተዛመደም።';

  @override
  String get grievanceCatInputs => 'ግብዓቶች';

  @override
  String get grievanceCatInputsHint => 'ዘር፣ ማዳበሪያ፣ አግሮ-ኬሚካል';

  @override
  String get grievanceCatSchemes => 'እቅዶች';

  @override
  String get grievanceCatSchemesHint => 'ድጎማ እና የጥቅም ፕሮግራሞች';

  @override
  String get grievanceCatPayments => 'ክፍያዎች';

  @override
  String get grievanceCatPaymentsHint => 'ክፍያዎች እና ዝውውሮች';

  @override
  String get grievanceCatCredit => 'ብድር';

  @override
  String get grievanceCatCreditHint => 'ብድር እና የመረጃ መጋራት';

  @override
  String get grievanceCatMarkets => 'ገበያዎች';

  @override
  String get grievanceCatMarketsHint => 'ዋጋዎች እና አገልግሎቶች';

  @override
  String get grievanceTypeRejected => 'ማመልከቻ ያለፍትሃዊነት ተቀባይነት አላገኘም';

  @override
  String get grievanceTypeDelay => 'የክፍያ መዘግየት';

  @override
  String get grievanceTypeTerms => 'የብድር ውል ክርክር';

  @override
  String get grievanceTypeMisuse => 'የመረጃ አላግባብ መጠቀም / የፈቃድ ጥሰት';

  @override
  String get grievanceTypeOther => 'ሌላ';

  @override
  String get grievanceTypeQuality => 'የግብዓት ጥራት';

  @override
  String get grievanceTypeGermination => 'የማብቀል ውድቀት';

  @override
  String get grievanceTypeExpired => 'ጊዜው ያለፈበት ስብስብ';

  @override
  String get grievanceTypeBenefit => 'የጥቅም መዘግየት';

  @override
  String get grievanceTypeEligibility => 'የብቁነት ክርክር';

  @override
  String get grievanceTypeMissing => 'አልደረሰም';

  @override
  String get grievanceTypeAmount => 'የተሳሳተ መጠን';

  @override
  String get grievanceTypeService => 'የአገልግሎት ችግኝ';

  @override
  String get grievanceTypePrice => 'የዋጋ ክርክር';

  @override
  String get grievanceRegionAddis => 'አዲስ አበባ';

  @override
  String get grievanceRegionOromia => 'ኦሮሚያ';

  @override
  String get grievanceRegionAmhara => 'አማራ';

  @override
  String get grievanceRegionTigray => 'ትግራይ';

  @override
  String get grievanceRegionSidama => 'ሲዳማ';

  @override
  String get grievanceWoredaAkaki => 'አቃቂ ቃሊቲ';

  @override
  String get grievanceWoredaBole => 'ቦሌ';

  @override
  String get grievanceWoredaYeka => 'የካ';

  @override
  String get grievanceWoredaKolfe => 'ኮልፌ ቀራኒዮ';

  @override
  String get grievanceWoredaAdama => 'አዳማ';

  @override
  String get grievanceWoredaBishoftu => 'ብሾፍቱ';

  @override
  String get grievanceWoredaJimma => 'ጅማ';

  @override
  String get grievanceWoredaAmbo => 'አምቦ';

  @override
  String get grievanceWoredaBahirdar => 'ባህር ዳር';

  @override
  String get grievanceWoredaGondar => 'ጎንደር';

  @override
  String get grievanceWoredaDebre => 'ደብረ ማርቆስ';

  @override
  String get grievanceWoredaDessie => 'ደሴ';

  @override
  String get grievanceWoredaMekelle => 'መቐለ';

  @override
  String get grievanceWoredaAdwa => 'አድዋ';

  @override
  String get grievanceWoredaAxum => 'አክሱም';

  @override
  String get grievanceWoredaShire => 'ሽሬ';

  @override
  String get grievanceWoredaHawassa => 'ሀዋሳ';

  @override
  String get grievanceWoredaYirgalem => 'ይርጋለም';

  @override
  String get grievanceWoredaAleta => 'አለታ ወንዶ';

  @override
  String get grievanceWoredaBensa => 'በንሳ';

  @override
  String get grievanceFieldCategory => 'የአገልግሎት ምድብ';

  @override
  String get grievanceFieldType => 'ዓይነት';

  @override
  String get grievanceDetailsType => 'የቅሬታ ዓይነት';

  @override
  String get grievanceFieldRegion => 'ክልል';

  @override
  String get grievanceFieldWoreda => 'ወረዳ';

  @override
  String get grievanceFieldKebele => 'ቀበሌ / መንደር';

  @override
  String get grievanceFieldSubject => 'ርዕስ';

  @override
  String get grievanceFieldDescription => 'መግለጫ';

  @override
  String get grievanceSubjectHint => 'አጭር ርዕስ';

  @override
  String get grievanceDescriptionHint => 'ችግኙን ይግለጹ...';

  @override
  String get grievanceKebeleDefault => 'ቀበሌ 01';

  @override
  String grievanceKebeleNamed(String number) {
    return 'ቀበሌ $number';
  }

  @override
  String get grievanceStepIdentity => 'የአቅራቢ መታወቂያ';

  @override
  String get grievanceStepDetails => 'የቅሬታ ዝርዝር';

  @override
  String get grievanceStepReview => 'ይገምግሙ እና ያስገቡ';

  @override
  String get grievanceSaveContinue => 'ያስቀምጡ እና ይቀጥሉ';

  @override
  String get grievanceTicketNotice => 'ሲያስገቡ ቲኬትዎ ይሰጣል';

  @override
  String get grievanceFieldSubmitterType => 'የአቅራቢ ዓይነት';

  @override
  String get grievanceFieldChannel => 'የማስገቢያ መንገድ';

  @override
  String get grievanceFieldContactNumber => 'የመገኛ ቁጥር';

  @override
  String get grievanceFieldContactEmail => 'የመገኛ ኢሜይል መታወቂያ';

  @override
  String get grievanceEmailHint => 'ኢሜይል ያስገቡ';

  @override
  String get grievanceFieldZone => 'ዞን / ክፍለ ከተማ';

  @override
  String get grievanceFieldProvider => 'አገልግሎት ሰጪ / ቅርንጫፍ / የቢሮ ስም';

  @override
  String get grievanceFieldOutcome => 'የሚፈለግ ውጤት';

  @override
  String get grievanceFieldEvidence => 'ደጋፊ ሰነዶች / ማስረጃ';

  @override
  String get grievanceEvidenceHint =>
      'JPG፣ PNG፣ PDF፣ MP3 ወይም WAV እስከ 10ሜባ · እስከ 10 ፋይሎች';

  @override
  String get grievanceNameHint => 'ሙሉ ስም ያስገቡ';

  @override
  String get grievanceFaydaHint => 'የ16 አሃዝ ፋይዳ መታወቂያ ያስገቡ';

  @override
  String get grievanceZoneHint => 'ዞን ይምረጡ';

  @override
  String get grievanceWoredaHint => 'ወረዳ ይምረጡ';

  @override
  String get grievanceKebeleHint => 'ቀበሌ ይምረጡ';

  @override
  String get grievanceProviderHint => 'የግብዓት ሱቅ፣ ኮኦፕሬቲቭ፣ ባንክ ወይም ገበያ ይፈልጉ (ካለ)';

  @override
  String get grievanceProviderEmpty =>
      'ተመሳሳይ አገልግሎት ሰጪ አልተገኘም። ይህን ባዶ ይተዉት እና አገልግሎት ሰጪውን በመግለጫው ይግለጹ።';

  @override
  String get grievanceOutcomeHint => 'ውጤት...';

  @override
  String get grievanceReviewChannel => 'መንገድ';

  @override
  String get grievanceReviewEmail => 'የመገኛ ኢሜይል መታወቂያ';

  @override
  String get grievanceReviewService => 'አገልግሎት እና ምድብ';

  @override
  String get grievanceReviewType => 'የቅሬታ ዓይነት';

  @override
  String get grievanceReviewLocation => 'አካባቢ';

  @override
  String get grievanceReviewProvider => 'አገልግሎት ሰጪ / ቢሮ';

  @override
  String get grievanceReviewOutcome => 'የሚፈለግ ውጤት';

  @override
  String get grievanceReviewAttachments => 'አባሪዎች';

  @override
  String get grievanceNoFile => 'ምንም ፋይል አልተያያዘም';

  @override
  String get grievanceAnonymous =>
      'ስሜን ደብቀህ አስገባ — ስሜ እና የመገኛ መረጃዬ ከቅሬታው ኃላፊዎች ይደበቅ።';

  @override
  String get grievanceContactMe =>
      'ስለዚህ ቅሬታ ተጨማሪ መረጃ ከፈለጉ ባለሙያዎች ሊያነጋግሩኝ ይችላሉ።';

  @override
  String get grievanceConsentShare =>
      'ይህ ቅሬታ ለመፍትሔ ወደ ተገቢው መምሪያ እንዲጋራ ፈቃዴን እሰጣለሁ። ከላይ ያለው መረጃ እውነት እና ትክክል መሆኑን በእውቀቴ አረጋግጣለሁ።';

  @override
  String get grievanceSubmitFailed => 'መላክ አልተሳካም';

  @override
  String get grievanceSubmitterTitle => 'የአቅራቢ ዓይነት';

  @override
  String get grievanceChannelTitle => 'የአቅራቢ መንገድ';

  @override
  String get grievanceSubmitterAgent => 'የልማት ወኪል';

  @override
  String get grievanceSubmitterFarmer => 'ግለሰብ ገበሬ';

  @override
  String get grievanceSubmitterFpo => 'ኤፍፒኦ';

  @override
  String get grievanceSubmitterCooperative => 'ኮኦፕሬቲቭ';

  @override
  String get grievanceSubmitterNgo => 'ኤንጂኦ';

  @override
  String get grievanceSubmitterWoreda => 'የወረዳ/ቀበሌ አካል';

  @override
  String get grievanceChannelMobile => 'የሞባይል መተግበሪያ';

  @override
  String get grievanceChannelWeb => 'የድር ፖርታል';

  @override
  String get grievancePhoneSample => '+19-3456678990';

  @override
  String get grievancePhoneHint => 'የመገኛ ቁጥር ያስገቡ';

  @override
  String get grievanceEmailMasked => '*********@gmail.com';

  @override
  String get attachEvidence => 'ማስረጃ ያያይዙ';

  @override
  String get grievanceCategoryTitle => 'ምድብ';

  @override
  String grievanceTypeTitle(String category) {
    return 'ዓይነት · $category';
  }

  @override
  String grievanceTypeHint(String category) {
    return 'ለ$category ምድብ ያሉ ዓይነቶች';
  }

  @override
  String get grievanceRegionTitle => 'ክልል';

  @override
  String grievanceWoredaTitle(String region) {
    return 'ወረዳ · $region';
  }

  @override
  String get grievanceDescriptionHeading => 'መግለጫ';

  @override
  String get grievanceTimeline => 'የጊዜ መስመር';

  @override
  String get grievanceSynced => 'ከብሔራዊ የቅሬታ አገልግሎት ጋር ተመሳስሏል።';

  @override
  String get grievanceAddComment => 'አስተያየት ያክሉ';

  @override
  String get grievanceCommentLabel => 'አስተያየት';

  @override
  String get grievanceCommentHint => 'አስተያየት ይጻፉ';

  @override
  String grievanceFiledLine(String region, String woreda, String date) {
    return '$region / $woreda · የገባው $date';
  }

  @override
  String grievancePlaceLine(String place, String date) {
    return '$place · የገባው $date';
  }

  @override
  String get grievanceEventSubmitted => 'ገብቷል';

  @override
  String get grievanceEventAssigned => 'ለባለሙያ ተመድቧል';

  @override
  String get grievanceEventInProgress => 'በሂደት ላይ';

  @override
  String get grievanceEventUnderReview => 'በግምገማ ላይ';

  @override
  String get grievanceDate12Apr => '12 ኤፕሪ 2026';

  @override
  String get grievanceDate14Apr => '14 ኤፕሪ 2026';

  @override
  String get libraryHeading => 'የመረጃ ቤተ መጻሕፍት';

  @override
  String get libraryIntro => 'ለእርሻዎ እና ለተግባራትዎ ተግባራዊ መመሪያ።';

  @override
  String get libraryContent => 'የቤተ መጻሕፍት ይዘት';

  @override
  String get libraryFilterAll => 'ሁሉም';

  @override
  String get libraryFilterGuides => 'መመሪያዎች';

  @override
  String get libraryFilterVideos => 'ቪዲዮዎች';

  @override
  String get libraryFilterTips => 'ምክሮች';

  @override
  String get libraryGuide => 'መመሪያ';

  @override
  String get libraryVideo => 'ቪዲዮ';

  @override
  String get libraryTip => 'ምክር';

  @override
  String get libraryQuickTip => 'ፈጣን ምክር';

  @override
  String get libraryLowQuality => 'ዝቅተኛ ጥራት';

  @override
  String get libraryHd => 'HD';

  @override
  String get libraryPlay => 'አጫውት';

  @override
  String get libraryPause => 'አቁም';

  @override
  String get libraryTeff => 'የጤፍ ተከላ መመሪያ';

  @override
  String get libraryCompost => 'ለጀማሪዎች ኮምፖስት';

  @override
  String get libraryMaize => 'የበቆሎ ተባይ አያያዝ';

  @override
  String get librarySoil => 'የአፈር ጥበቃ';

  @override
  String get libraryDrip => 'የጠብታ መስኖ ዝግጅት';

  @override
  String get libraryCoffee => 'የቡና ማድረቂያ ልምዶች';

  @override
  String get libraryMaizeHeadline => 'በቆሎን ከተባይ ይጠብቁ';

  @override
  String get libraryCoffeeHeadline => 'ቡናን በእኩል ያድርቁ';

  @override
  String get libraryTeffBody =>
      'ጤፍ በደንብ በሚፈስ አፈር ይበቅላል። ጥሩ የዘር አልጋ ያዘጋጁ፣ በሄክታር 25-30 ኪ.ግ ዘር ይበትኑ፣ እና ለተሻለ ምርት በዋናው ዝናብ መጀመሪያ ይትከሉ።';

  @override
  String get libraryMaizeBody =>
      'በቆሎ በግንድ ቦረር እና በፎል አርሚዎርም ሊጎዳ ይችላል። ተክሎችዎን በየጊዜው ይመልከቱ እና ሰብልዎን ለመጠበቅ ቀላልና ደህና ዘዴዎችን ይጠቀሙ።';

  @override
  String get librarySoilBody =>
      'ዝናብ እንዳይወስደው አፈሩን የተሸፈነ እና የተተከለ ያድርጉት። ሕያው ሽፋን እርሻውን በወቅቶች መካከል ይጠብቃል።';

  @override
  String get libraryDripBody =>
      'የጠብታ መስመሮች ውሃን ወደ ሥሩ ያደርሳሉ እና ከጎርፍ ያነሰ ያባክናሉ። መስመሮቹን በሰብል ረድፎች ያስቀምጡ እና ፍሳሽ ይመልከቱ።';

  @override
  String get libraryCoffeeBody =>
      'የቡና ፍሬዎችን በቀጭን ንብርብር ያድርቁ እንዳይበላሹ። ብዙ ጊዜ ያዙሯቸው እና ከአፈር ይራቁ።';

  @override
  String get libraryCompostTranscript =>
      'ኮምፖስት ኦርጋኒክ ቆሻሻን ወደ ለም አፈር ይለውጠዋል። በደረቁ ቅጠሎች እና በኩሽና ቅሪት ይጀምሩ። ክምርውን እርጥብ ያድርጉት፣ በጣም እርጥብ አይሁን። በየ2-3 ሳምንቱ ያዙሩት። በ2-3 ወራት ውስጥ ለእርሻዎ ዝግጁ ኮምፖስት ይኖርዎታል።';

  @override
  String get libraryStepSeedbed => 'ጥሩ የዘር አልጋ ያዘጋጁ';

  @override
  String get libraryStepSeedbedBody =>
      'አረሞችን እና ድንጋዮችን ያስወግዱ። አፈሩን ለስላሳ እና ደረጃ ያድርጉት።';

  @override
  String get libraryStepSow => 'እርጥበቱ ተስማሚ ሲሆን ይዝሩ';

  @override
  String get libraryStepSowBody =>
      'በአፈር ውስጥ በቂ እርጥበት ሲኖር ይትከሉ፣ ብዙውን ጊዜ ከቀላል ዝናብ በኋላ።';

  @override
  String get libraryStepLocal => 'በአካባቢው የሚመከረውን ይጠቀሙ';

  @override
  String get libraryStepLocalBody => 'በሄክታር 25-30 ኪ.ግ ዘር ይጨምሩ (እንደ ዝርያው)።';

  @override
  String get libraryMaizeStep1 =>
      'በተክሎች ላይ ጉድጓድ፣ የተኘከ ቅጠል ወይም ድር ያለ መሆኑን ይመልከቱ።';

  @override
  String get libraryMaizeStep2 => 'የሚመከሩ የቁጥጥር ዘዴዎችን ይጠቀሙ';

  @override
  String get libraryMaizeStep2Body =>
      'አረሞችን እና ድንጋዮችን ያስወግዱ። አፈሩን ለስላሳ እና ደረጃ ያድርጉት።';

  @override
  String get libraryMaizeStep3 => 'እርሻዎን ንጹህ ያድርጉ';

  @override
  String get libraryMaizeStep3Body => 'አረሞችን እና የተክል ቅሪትን ከእርሻው ዙሪያ ያስወግዱ።';

  @override
  String get librarySoilStep1 => 'ባዶ አፈርን ይሸፍኑ';

  @override
  String get librarySoilStep1Body => 'ከመኸት በኋላ የሰብል ቅሪት ይተዉ ወይም የሽፋን ሰብል ይትከሉ።';

  @override
  String get librarySoilStep2 => 'ዳገቱን አቋርጠው ይትከሉ';

  @override
  String get librarySoilStep2Body => 'ቅርጹን የሚከተሉ ረድፎች ውሃውን ያቀዛቅዛሉ።';

  @override
  String get librarySoilStep3 => 'ኮምፖስት ይጨምሩ';

  @override
  String get librarySoilStep3Body =>
      'ኮምፖስት አፈሩ ውሃ እንዲይዝ እና መሸርሸርን እንዲቋቋም ይረዳል።';

  @override
  String get libraryCoffeeStep1 => 'ከፍ ያለ አልጋ ይጠቀሙ';

  @override
  String get libraryCoffeeStep1Body => 'ፍሬዎቹን ከመሬት በላይ በመረብ ወይም በንጣፍ ያድርጓቸው።';

  @override
  String get libraryCoffeeStep2 => 'ፍሬዎቹን ያዙሩ';

  @override
  String get libraryCoffeeStep2Body => 'በእኩል እንዲደርቁ በቀን ሁለት ወይም ሦስት ጊዜ ያዙሯቸው።';

  @override
  String get libraryCoffeeStep3 => 'ሌሊት ይሸፍኑ';

  @override
  String get libraryCoffeeStep3Body => 'ዝናብ የሚመጣ ከሆነ አልጋውን ይሸፍኑ።';

  @override
  String get libraryPracticalSteps => 'ተግባራዊ እርምጃዎች';

  @override
  String get libraryDownloadOffline => 'ከመስመር ውጭ ለማየት ያውርዱ';

  @override
  String get libraryDownloadVideo => 'ቪዲዮ ያውርዱ';

  @override
  String get librarySave => 'አስቀምጥ';

  @override
  String get librarySaveTip => 'ምክሩን አስቀምጥ';

  @override
  String get libraryTranscript => 'ጽሑፍ';

  @override
  String get libraryStreamNotice =>
      'መልቀቅ በይነመረብ ይፈልጋል። የወረዱ ቪዲዮዎች ከመስመር ውጭ ሊታዩ ይችላሉ።';

  @override
  String get libraryChannelTitle => 'የግብርና ሚኒስቴር ቪዲዮዎች';

  @override
  String get libraryLoadMore => 'ተጨማሪ ቪዲዮዎች ይጫኑ';

  @override
  String get libraryMoreVideos => 'ተጨማሪ ቪዲዮዎች';

  @override
  String get libraryVideosError =>
      'ቪዲዮዎችን መጫን አልተቻለም። ግንኙነትዎን ያረጋግጡ እና እንደገና ይሞክሩ።';

  @override
  String get ethiopiaOpenAgriNet => 'Ethiopia OpenAgriNet';

  @override
  String get accessToCredit => 'የብድር መዳረሻ';

  @override
  String get farmerPortal => 'የገበሬ መግቢያ';

  @override
  String get createAccount => 'መለያ ፍጠር';

  @override
  String get createAccountSubtitle => 'ብድር ለማመልከት እንደ ገበሬ ይመዝገቡ።';

  @override
  String get fullNameRequired => 'ሙሉ ስም *';

  @override
  String get email => 'ኢሜይል';

  @override
  String get emailAddress => 'የኢሜይል አድራሻ';

  @override
  String get emailRequiredLabel => 'ኢሜይል *';

  @override
  String get emailSignInHint => 'በዚህ አድራሻ ይገባሉ።';

  @override
  String get emailHint => 'የኢሜይል አድራሻዎን ያስገቡ';

  @override
  String get phoneRequiredLabel => 'ስልክ ቁጥር *';

  @override
  String get password => 'የይለፍ ቃል';

  @override
  String get passwordHint => '••••••••';

  @override
  String get passwordRequiredLabel => 'የይለፍ ቃል *';

  @override
  String get confirmPasswordRequired => 'የይለፍ ቃል ያረጋግጡ *';

  @override
  String get passwordRuleLength => 'ቢያንስ 8 ቁምፊዎች';

  @override
  String get passwordRuleLetter => 'ፊደል';

  @override
  String get passwordRuleNumber => 'ቁጥር';

  @override
  String get passwordRuleSymbol => 'ምልክት';

  @override
  String get alreadyHaveAccount => 'መለያ አለዎት?';

  @override
  String get logIn => 'ይግቡ';

  @override
  String get farmerSignIn => 'ወደ መለያዎ ይግቡ';

  @override
  String get signInSubtitle => 'የ DA ፖርታል ለመድረስ የመግቢያ መረጃዎን ያስገቡ።';

  @override
  String get rememberMe => 'አስታውሰኝ';

  @override
  String get forgotPassword => 'የይለፍ ቃል ረሱ?';

  @override
  String get forgotPasswordMessage =>
      'የዚህ ኢሜይል የይለፍ ቃል ዳግም ማስጀመር ኢሜይል እስኪገኝ ድረስ በዚህ ስልክ ላይ ይቆያል።';

  @override
  String get continueToSignIn => 'ግባ';

  @override
  String get newToOan => 'መለያ የለዎትም?';

  @override
  String get registerAccount => 'አስተዳዳሪዎን ያነጋግሩ።';

  @override
  String get ministryOfAgriculture => 'የእርሻ ሚኒስቴር';

  @override
  String get federalDemocraticRepublic => 'የኢትዮጵያ ፌዴራላዊ ዴሞክራሲያዊ ሪፐብሊክ';

  @override
  String get signInHeroTitle => 'ወደ OpenAgriNet ኢትዮጵያ\nእንኳን በደህና መጡ';

  @override
  String get signInPortalName => 'OpenAgriNet — የልማት ወኪል ፖርታል';

  @override
  String get signInHeroBody => 'ወደ OAN ሞጁሎችና ተግባራት የሚያደርስዎ መግቢያ።';

  @override
  String get signInCta => 'ግባ';

  @override
  String get officialSecurePortal => 'ኦፊሴላዊ የመንግስት ደህንነቱ የተጠበቀ ፖርታል';

  @override
  String get ethiopiaAgentPortal => 'የኢትዮጵያ ወኪል ፖርታል';

  @override
  String get openAgriNetBrand => 'OpenAgriNet';

  @override
  String get ministryFooter => 'የእርሻ ሚኒስቴር — ኢትዮጵያ';

  @override
  String get contactAdministratorMessage =>
      'የፖርታል መዳረሻ ለማግኘት የቀበሌ ወይም የወረዳ አስተዳዳሪዎን ይጠይቁ።';

  @override
  String get partnerBanks => 'አጋር ባንኮች';

  @override
  String get emailRequired => 'የሚገቡበትን ኢሜይል ያስገቡ።';

  @override
  String get passwordRequired => 'የይለፍ ቃልዎን ያስገቡ።';

  @override
  String get phoneRequired => 'ስልክ ቁጥር ያስገቡ።';

  @override
  String get passwordsDoNotMatch => 'የይለፍ ቃሎች አይዛመዱም።';

  @override
  String get authNoSavedAccount =>
      'በዚህ ስልክ ላይ የተቀመጠ መለያ የለም። ለመግባት አንድ ጊዜ ይገናኙ፣ ወይም እዚህ መለያ ይፍጠሩ።';

  @override
  String get authUnreachable => 'አገልግሎቱ አልተደረሰም። መረጃዎ በዚህ ስልክ ላይ ይቆያል።';

  @override
  String get authRejected => 'መግባት አልተቀበለም። ዝርዝሩን ይመልከቱ እና እንደገና ይሞክሩ።';

  @override
  String get authSessionExpired => 'እንደገና ይግቡ፣ ከዚያ ይፈልጉ። የመዝገቡ ክፍለ ጊዜ አልተቀመጠም።';

  @override
  String get sessionExpiredTitle => 'ክፍለ ጊዜ አልፏል';

  @override
  String get sessionExpiredMessage => 'ክፍለ ጊዜዎ አልፏል። ለመቀጠል እባክዎ እንደገና ይግቡ።';

  @override
  String get sessionExpiredAction => 'እንደገና ይግቡ';

  @override
  String get authUnavailable => 'አገልግሎቱ አሁን አይገኝም። መረጃዎ በዚህ ስልክ ላይ ይቆያል።';

  @override
  String get authStorageFailed => 'ይህ ስልክ መለያውን ማስቀመጥ አልቻለም። እንደገና ይሞክሩ።';

  @override
  String get notifFilterAll => 'ሁሉም';

  @override
  String get notifWeather => 'የአየር ሁኔታ';

  @override
  String get notifSystem => 'ሥርዓት';

  @override
  String get actionNeeded => 'እርምጃ ያስፈልጋል';

  @override
  String get newUpdates => 'አዲስ ዝመናዎች';

  @override
  String get notifHeavyRain => 'ከባድ ዝናብ ይጠበቃል';

  @override
  String get notifHeavyRainBody => 'በአካባቢዎ ዝናብ ይጠበቃል። ይህ ሰብልዎን ሊነካ ይችላል።';

  @override
  String get notifTeffPrice => 'የጤፍ ዋጋ ጨምሯል';

  @override
  String get notifTeffPriceBody => 'በአካባቢዎ የጤፍ ዋጋ ጨምሯል።';

  @override
  String get notifDataUpdated => 'መረጃዎ ተዘምኗል';

  @override
  String get notifDataUpdatedBody => 'በዚህ ስልክ ላይ ያለው መረጃ ተዘምኗል።';

  @override
  String get notifConsentTitle => 'የውሂብ መጋራትዎን ይገምግሙ';

  @override
  String get notifConsentBody => 'አቅራቢ የእርሻ መረጃዎን ለመጠቀም እየጠበቀ ነው።';

  @override
  String get notifEmptyTitle => 'ማሳወቂያ የለም';

  @override
  String get notifEmptyMessage => 'በዚህ ማጣሪያ ምንም የለም።';

  @override
  String get faqAnswerOffline => 'መልሱ ስልኩ ሲገናኝ ይጫናል። ከዚያ በኋላ በዚህ ስልክ ላይ ይቆያል።';

  @override
  String onboardingPageLabel(int page, int total) {
    return 'ገጽ $page ከ $total';
  }

  @override
  String get consentManagement => 'የስምምነት አስተዳደር';

  @override
  String get faydaIdHint => 'ፋይዳ · 29838928923';

  @override
  String get searchAction => 'ፈልግ';

  @override
  String get verifyOtpHint => 'በተላከው OTP አሁን ያረጋግጡ።';

  @override
  String get sendOtp => 'OTP ይላኩ';

  @override
  String get otpCode => 'OTP';

  @override
  String get verifyOtp => 'OTP ያረጋግጡ';

  @override
  String get faydaIdRequired => 'የፋይዳ መታወቂያ ያስገቡ።';

  @override
  String faydaMatched(String name, String phone) {
    return 'ተገኝቷል፦ $name ($phone)';
  }

  @override
  String faydaMatchedName(String name) {
    return 'ተገኝቷል፦ $name';
  }

  @override
  String get faydaNotFound => 'ለዚህ የፋይዳ መታወቂያ ገበሬ አልተገኘም።';

  @override
  String get consentRequestFailed => 'የስምምነት አገልግሎቱ አልተደረሰም። እንደገና ይሞክሩ።';

  @override
  String get pdfRequired => 'የተፈረመ የስምምነት PDF ያያይዙ።';

  @override
  String get applicationSubmitFailed => 'ማመልከቻውን ማስገባት አልተቻለም። እንደገና ይሞክሩ።';

  @override
  String get otpRequired => 'ወደ ስልክዎ የተላከውን OTP ያስገቡ።';

  @override
  String otpExpiresIn(String time) {
    return 'OTP በ $time ያበቃል';
  }

  @override
  String verifyOtpHintPhone(String phone) {
    return 'ወደ $phone በተላከው OTP አሁን ያረጋግጡ።';
  }

  @override
  String get consentRequiredBanner => 'ከማመልከት በፊት የስምምነት ፈቃድ ያስፈልጋል።';

  @override
  String get requirementCropData => 'የሰብል ውሂብ ስምምነት';

  @override
  String get creditInformation => 'የብድር መረጃ';

  @override
  String get requestedAmount => 'የተጠየቀ መጠን';

  @override
  String get requestedAmountValue => '17,000 ብር';

  @override
  String get consentDetails => 'የስምምነት ዝርዝር';

  @override
  String get consentApplicantName => 'አበበ';

  @override
  String get consentApplicantPhoneLine => 'ስልክ፦ +18289997752';

  @override
  String get consentReason => 'የስምምነት ምክንያት';

  @override
  String get selectReason => 'ምክንያት ይምረጡ';

  @override
  String get reasonLoanApplication => 'የብድር ማመልከቻ';

  @override
  String get reasonCreditScoring => 'የብድር ነጥብ አሰጣጥ';

  @override
  String get reasonEligibility => 'የብቁነት ማረጋገጫ';

  @override
  String get consentType => 'የስምምነት አይነት';

  @override
  String get specificConsent => 'የተወሰነ ስምምነት';

  @override
  String get baselineConsent => 'መሠረታዊ ስምምነት';

  @override
  String get consentDuration => 'የስምምነት ተቀባይነት ጊዜ';

  @override
  String get duration1Month => '1 ወር';

  @override
  String get duration2Month => '2 ወር';

  @override
  String get duration6Month => '6 ወር';

  @override
  String get duration1Year => '1 ዓመት';

  @override
  String get uploadConsentForm => 'የተፈረመ የስምምነት ቅጽ ይስቀሉ';

  @override
  String get evidenceAttached => 'የስምምነት ቅጽ ተያይዟል';

  @override
  String get permittedRegistryFields => 'የተፈቀዱ የመዝገብ መስኮች';

  @override
  String get creditAccess => 'የብድር መዳረሻ';

  @override
  String get confirmSubmitConsent => 'ስምምነቱን ያረጋግጡ እና ያስገቡ';

  @override
  String get searchHere => 'እዚህ ይፈልጉ';

  @override
  String get agentName => 'ታደሰ አለሙ';

  @override
  String get agentPlace => 'ባኮ ቲቤ';

  @override
  String get agentKebele => 'ባኮ ቲቤ ቀበሌ';

  @override
  String get agentRegion => 'ኦሮሚያ';

  @override
  String agentWelcome(String name) {
    return 'እንኳን ደህና መጡ፣ $name';
  }

  @override
  String placeKebele(String name) {
    return '$name ቀበሌ';
  }

  @override
  String placeWoreda(String name) {
    return '$name ወረዳ';
  }

  @override
  String agentRole(String place) {
    return 'የልማት ወኪል · $place';
  }

  @override
  String get meherSeason => 'የመኸር ወቅት';

  @override
  String get homeAttendance => 'የዛሬ መገኘት';

  @override
  String get homeAttendanceEmpty => 'እስካሁን የመገኘት መዝገብ የለም';

  @override
  String get homeNotStarted => 'አልተጀመረም';

  @override
  String get homeCheckIn => 'መግቢያ';

  @override
  String get homeCheckInHint => 'የዛሬውን የመስክ ስራ ሰዓት ይመዝግቡ';

  @override
  String get homeTimeSheet => 'የሰዓት ሰሌዳ';

  @override
  String get homeTimeSheetHint => 'የመገኘት ታሪክዎን ይመልከቱ';

  @override
  String get timesheetThisMonth => 'በዚህ ወር';

  @override
  String get timesheetWorkingDays => 'የስራ ቀናት';

  @override
  String get timesheetRecent => 'የቅርብ መዝገቦች';

  @override
  String timesheetCheckInAt(String time) {
    return 'መግቢያ : $time';
  }

  @override
  String timesheetCheckOutAt(String time) {
    return 'መውጫ : $time';
  }

  @override
  String get homeCheckInTitle => 'ለዛሬ መግቢያ?';

  @override
  String get homeCheckInBody => 'ቦታዎ ከመግቢያ ሰዓቱ ጋር ይያዛል';

  @override
  String get homeCheckedIn => 'ገብተዋል';

  @override
  String get homeCheckedOut => 'ወጥተዋል';

  @override
  String get homeWorked => 'የሰሩት';

  @override
  String get homeWorkStarted => 'ስራ የተጀመረው';

  @override
  String get homeCheckOut => 'መውጫ';

  @override
  String get homeCheckOutHint => 'የመስክ ስራ ሲጨርሱ ይንኩ';

  @override
  String get homeCheckOutTitle => 'ለዛሬ መውጫ?';

  @override
  String get homeCheckOutBody => 'የስራ ሰዓቶችዎ በራስ-ሰር ይመዘገባሉ';

  @override
  String get homeAttendanceRecorded => 'መገኘት ተመዝግቧል';

  @override
  String get homeWorkedFor => 'ዛሬ የሰሩት';

  @override
  String get homeCheckInLabel => 'መግቢያ';

  @override
  String get homeCheckOutLabel => 'መውጫ';

  @override
  String get summaryTitle => 'ማጠቃለያ';

  @override
  String get summaryLast30 => 'ማጠቃለያ · ያለፉ 30 ቀናት';

  @override
  String get summaryLast7 => 'ማጠቃለያ · ያለፉ 7 ቀናት';

  @override
  String get summaryLast90 => 'ማጠቃለያ · ያለፉ 90 ቀናት';

  @override
  String get summaryThisQuarter => 'ማጠቃለያ · ይህ ሩብ ዓመት';

  @override
  String get summaryThisYear => 'ማጠቃለያ · ይህ ዓመት';

  @override
  String get summaryRange7 => 'ያለፉ 7 ቀናት';

  @override
  String get summaryRange30 => 'ያለፉ 30 ቀናት';

  @override
  String get summaryRange90 => 'ያለፉ 90 ቀናት';

  @override
  String get summaryRangeQuarter => 'ይህ ሩብ ዓመት';

  @override
  String get summaryRangeYear => 'ይህ ዓመት';

  @override
  String get summaryApply => 'ተግብር';

  @override
  String visitsOfPlanned(int count) {
    return 'ከ $count የታቀደ';
  }

  @override
  String tasksOpenDone(int done) {
    return 'ክፍት · $done ተጠናቋል';
  }

  @override
  String get tasksAllClear => 'አስቸኳይ ወይም ለዛሬ የሚደርስ የለም';

  @override
  String tasksUrgentCount(int count) {
    return '$count አስቸኳይ';
  }

  @override
  String tasksDueCount(int count) {
    return '$count ለዛሬ';
  }

  @override
  String get syncAllClear => 'ሁሉም መረጃ ተመሳስሏል';

  @override
  String syncPendingCount(int count) {
    return '$count በመጠባበቅ ላይ';
  }

  @override
  String syncFailedCount(int count) {
    return '$count አልተሳካም';
  }

  @override
  String syncConflictCount(int count) {
    return '$count ግጭት';
  }

  @override
  String syncLastReceived(String when) {
    return 'መጨረሻ የደረሰው $when';
  }

  @override
  String get syncJustNow => 'አሁን';

  @override
  String syncMinutesAgo(int count) {
    return 'ከ $count ደቂቃ በፊት';
  }

  @override
  String syncHoursAgo(int count) {
    return 'ከ $count ሰዓት በፊት';
  }

  @override
  String syncDaysAgo(int count) {
    return 'ከ $count ቀናት በፊት';
  }

  @override
  String get farmVisits => 'ጉብኝቶች';

  @override
  String get tasksLabel => 'ተግባራት';

  @override
  String get homeVisitsCompleted => 'የተጠናቀቁ ጉብኝቶች';

  @override
  String get homeFollowUpsCompleted => 'የተጠናቀቁ ክትትሎች';

  @override
  String get homeAdvisoriesCompleted => 'የተጠናቀቁ ምክሮች';

  @override
  String get homeRaisedGrievances => 'የተነሱ ቅሬታዎች';

  @override
  String get syncStatus => 'የማመሳሰል ሁኔታ';

  @override
  String get todaysPlan => 'የዛሬ እቅድ';

  @override
  String get viewCalendar => 'ቀን መቁጠሪያ ይመልከቱ';

  @override
  String get nothingPlanned => 'ለዛሬ የታቀደ ነገር የለም';

  @override
  String get planEmptyBody => 'ለዛሬ የተያዙ ጉብኝቶች እና ተግባራት እዚህ ይታያሉ።';

  @override
  String get agentQuickActions => 'ፈጣን እርምጃዎች';

  @override
  String get yourServices => 'የእርስዎ አገልግሎቶች';

  @override
  String get submitCropReport => 'የተዘራ ሰብል ዳሰሳ';

  @override
  String get submitCropReportHint => 'ምርት እና የተባይ ዳሰሳ ይመዝግቡ';

  @override
  String get submitLivestockReport => 'የእንስሳት ዳሰሳ';

  @override
  String get submitLivestockReportHint => 'የመንጋ ብዛት እና ክትባቶችን ይመዝግቡ';

  @override
  String get startFarmVisit => 'የእርሻ ጉብኝት ይጀምሩ';

  @override
  String get startFarmVisitHint => 'የጂፒኤስ መስመሮችን እና የምርመራ መዝገቦችን ያንቁ';

  @override
  String get syncQueue => 'የማመሳሰል ወረፋ';

  @override
  String get syncQueueHint => 'ከመስመር ውጭ የተያዙ እና ግጭቶች';

  @override
  String get myFarmers => 'የእኔ ገበሬዎች';

  @override
  String get beneficiaries => 'ሞዴል ገበሬ';

  @override
  String get myTeams => 'የእኔ ቡድኖች';

  @override
  String get lifecycleMng => 'የዑደት አስተዳደር';

  @override
  String get myLeave => 'የእኔ ፈቃድ';

  @override
  String get teamLeave => 'የቡድን ፈቃድ';

  @override
  String get knowledge => 'እውቀት';

  @override
  String get knowledgeBase => 'የእውቀት ማዕከል';

  @override
  String get knowledgeSearch => 'እዚህ ይፈልጉ...';

  @override
  String get knowledgeYoutube => 'YouTube';

  @override
  String get knowledgeArticles => 'ጽሑፎች';

  @override
  String get knowledgeYoutubeVideos => 'የYouTube ቪዲዮዎች';

  @override
  String get knowledgeNoVideos => 'ቪዲዮ የለም';

  @override
  String get knowledgeAll => 'ሁሉም';

  @override
  String knowledgeSends(int count) {
    return '$count ተልኳል';
  }

  @override
  String get knowledgeBack => 'ወደ እውቀት ማዕከል ተመለስ';

  @override
  String knowledgePublished(String date) {
    return 'የታተመው $date';
  }

  @override
  String get knowledgeSmsTitle => 'ለኤስኤምኤስ ዝግጁ ጽሑፍ';

  @override
  String knowledgeCharacters(int count) {
    return '$count ቁምፊዎች';
  }

  @override
  String knowledgeSegment(int count) {
    return '$count ክፍል';
  }

  @override
  String knowledgeSegments(int count) {
    return '$count ክፍሎች';
  }

  @override
  String knowledgeSmsSegment(int count) {
    return '$count የኤስኤምኤስ ክፍል';
  }

  @override
  String knowledgeSmsSegments(int count) {
    return '$count የኤስኤምኤስ ክፍሎች';
  }

  @override
  String get knowledgeSendFarmers => 'ለገበሬዎች ላክ';

  @override
  String get knowledgeDispatchedNote => 'በስርጭት ሞተር ተልኮ ተመዝግቧል።';

  @override
  String get knowledgeDissemination => 'ስርጭት';

  @override
  String get knowledgeTotalSends => 'ጠቅላላ ተልኳል';

  @override
  String get knowledgeLanguages => 'ቋንቋዎች';

  @override
  String get knowledgeAudience => 'ታዳሚ';

  @override
  String get knowledgeAllRegions => 'ሁሉም ክልሎች';

  @override
  String get knowledgeSendTitle => 'ለገበሬዎች ላክ';

  @override
  String get knowledgeMessage => 'መልዕክት';

  @override
  String get knowledgeLanguage => 'ቋንቋ';

  @override
  String get knowledgeChannels => 'ቻናሎች';

  @override
  String get knowledgeSms => 'ኤስኤምኤስ';

  @override
  String get knowledgeTelegram => 'ቴሌግራም';

  @override
  String get knowledgeLivePreview => 'የቀጥታ ኤስኤምኤስ ቅድመ እይታ';

  @override
  String get knowledgePreviewBrand => 'OPENAGRINET';

  @override
  String knowledgePreviewNow(String segments) {
    return 'አሁን · $segments';
  }

  @override
  String get knowledgeSend => 'ላክ';

  @override
  String get knowledgeDispatchedTitle => 'በስርጭት ሞተር ተልኳል';

  @override
  String get knowledgeDispatchedBody =>
      'ጽሑፉ በኤስኤምኤስ ተልኳል። ስርጭቱ በታሪክ ይመዘገባል፤ ግንኙነት የሌላቸው ገበሬዎች በኤስኤምኤስ ይቀበሉታል።';

  @override
  String get profileMine => 'የእኔ መገለጫ';

  @override
  String get profileOwnRecord => 'የራስ መዝገብ';

  @override
  String get profileYears => 'የአገልግሎት ዓመታት';

  @override
  String profileSince(String when) {
    return 'ከ $when ጀምሮ';
  }

  @override
  String get profileKebeleAssigned => 'የተመደቡ ቀበሌዎች';

  @override
  String get profileCertification => 'ማረጋገጫዎች';

  @override
  String get profileDevelopmentAgent => 'የልማት ወኪል';

  @override
  String get profileDemographics => 'የስነ ሕዝብ እና የግል ዝርዝር';

  @override
  String get profileDemographicsBody => 'የማንነት ዝርዝርዎ በልማት ወኪል መዝገብ እንደተያዘ።';

  @override
  String get profileChangeRequests => 'የእኔ የለውጥ ጥያቄዎች';

  @override
  String get profileChangeRequestsBody => 'እያንዳንዱ ማሻሻያ ወደ ወረዳዎ ተቆጣጣሪ ይላካል።';

  @override
  String profileChangeRequestsLead(int count) {
    return 'እያንዳንዱ ማሻሻያ ወደ ወረዳ ተቆጣጣሪ ከዚያም ወደ መዝገቡ ይላካል · $count ጥያቄዎች';
  }

  @override
  String get profileChangeRequestsHint =>
      'የመገናኛ ወይም የብቃት ለውጥ ለመጠየቅ \"መገለጫ አርትዕ\" ይጠቀሙ።';

  @override
  String get profileAllStatuses => 'ሁሉም ሁኔታዎች';

  @override
  String get profilePending => 'በመጠባበቅ ላይ';

  @override
  String get profileApproved => 'ጸድቋል';

  @override
  String get profileApplied => 'ተተግብሯል';

  @override
  String get profileChangesRequested => 'ለውጦች ተጠይቀዋል';

  @override
  String get profileRejected => 'ተቀባይነት አላገኘም';

  @override
  String get profileCancelled => 'ተሰርዟል';

  @override
  String profileRegistryBadge(String status) {
    return 'መዝገብ: $status';
  }

  @override
  String profileSubmittedLine(String name, String when) {
    return '$name · የቀረበው $when';
  }

  @override
  String get profileReason => 'ምክንያት';

  @override
  String get profileField => 'መስክ';

  @override
  String get profileCurrent => 'አሁን ያለው';

  @override
  String get profileRequested => 'የተጠየቀው';

  @override
  String get profileSupervisorDecision => 'የተቆጣጣሪ ውሳኔ';

  @override
  String get profileAppliedBy => 'የተገበረው በ';

  @override
  String profileOnDate(String when) {
    return 'በ $when';
  }

  @override
  String get profileSupervisorNote => 'የተቆጣጣሪ ማስታወሻ';

  @override
  String get profileDaRegistry => 'የልማት ወኪል መዝገብ';

  @override
  String get profileRegistryDecision => 'የመዝገብ ውሳኔ';

  @override
  String get profileFamily => 'የቤተሰብ አባላት / ጥገኞች';

  @override
  String get profileFamilyBody => 'ጥገኞችን ይጨምሩ ወይም ያዘምኑ። አዲስ ግቤት ማጽደቅ ይፈልጋል።';

  @override
  String get profileQualifications => 'ብቃት እና ትምህርት';

  @override
  String get profileQualificationsBody => 'የትምህርት ማጠናቀቅ ከመዝገቡ ይንጸባረቃል።';

  @override
  String get profileAddMember => 'አባል ጨምር';

  @override
  String get profileNoFamily => 'እስካሁን የቤተሰብ አባል የለም።';

  @override
  String get profileNewDependentsNote =>
      'አዲስ ጥገኞች እዚህ ተጨምረው ለማጽደቅ ወደ ወረዳ ኤክስቴንሽን መኮንንዎ ይላካሉ።';

  @override
  String get profileRelationship => 'ዝምድና';

  @override
  String get profileDateOfBirth => 'የልደት ቀን';

  @override
  String get profileDob => 'የልደት ቀን';

  @override
  String get profileSelect => 'ከዝርዝር ይምረጡ';

  @override
  String get profileMembershipNote => 'አባልነት ከመመዝገቡ በፊት በክፍል ህጉ ይረጋገጣል።';

  @override
  String get profileUploadCertificate => 'የምስክር ወረቀት ይጫኑ';

  @override
  String get profileCertificates => 'የምስክር ወረቀቶች እና ሰነዶች';

  @override
  String get profileCertificatesHint =>
      'የአግሪለርን ምስክር ወረቀቶች በራስ-ሰር ይታያሉ። የውጭ ምስክር ወረቀት ይጫኑ።';

  @override
  String get profileNoCertificates => 'እስካሁን የምስክር ወረቀት የለም።';

  @override
  String get profileExternalCertificate => 'የውጭ ምስክር ወረቀት';

  @override
  String get profileAgrilearn => 'አግሪለርን';

  @override
  String get profileCertificateFile => 'የምስክር ወረቀት ፋይል';

  @override
  String get profileCertificateName => 'የምስክር ወረቀት ስም';

  @override
  String get profileIssuingOrganisation => 'የሰጠ ተቋም';

  @override
  String get profileCertificateType => 'የምስክር ወረቀት አይነት';

  @override
  String get profileIssueDate => 'የተሰጠበት ቀን';

  @override
  String get profileExpiryDate => 'የሚያበቃበት ቀን';

  @override
  String get profileReferenceId => 'የማጣቀሻ መታወቂያ';

  @override
  String get profileNote => 'ማስታወሻ';

  @override
  String get profileAddRecord => 'መዝገብ ጨምር';

  @override
  String get profileUploadFile => 'ፋይል ይጫኑ PDF/ JPG/ PNG';

  @override
  String get profileEditingNote => 'ማስተካከል — ለውጦች ወደ ወረዳ ተቆጣጣሪዎ ይላካሉ።';

  @override
  String get profilePhoto => 'የመገለጫ ፎቶ';

  @override
  String get profilePhotoDrop => 'ፎቶዎን እዚህ ይጎትቱ እና ይጣሉ';

  @override
  String get profilePhotoHint => 'JPG፣ PNG እስከ 5MB። ዝቅተኛ 200×200px።';

  @override
  String get profileUploadPhoto => 'ፎቶ ይጫኑ';

  @override
  String get profilePhotoType => 'JPG ወይም PNG ፋይሎች ብቻ ይፈቀዳሉ።';

  @override
  String get profilePhotoSize => 'ፋይሉ 5MB ወይም ከዚያ ያነሰ መሆን አለበት።';

  @override
  String profileFieldRequired(String field) {
    return '$field ባዶ መሆን አይችልም።';
  }

  @override
  String get profileSalutation => 'ማዕረግ';

  @override
  String get profileGivenName => 'ስም';

  @override
  String get profileFatherName => 'የአባት ስም';

  @override
  String get profileMarital => 'የጋብቻ ሁኔታ';

  @override
  String get profileBirthMonth => 'የልደት ወር (የኢትዮጵያ ዘመን አቆጣጠር)';

  @override
  String get profileBirthYear => 'የልደት ዓመት (የኢትዮጵያ ዘመን አቆጣጠር)';

  @override
  String get profileEducation => 'የትምህርት ደረጃ';

  @override
  String get profilePosition => 'የስራ መደብ';

  @override
  String get profileSpecialisation => 'ልዩ ሙያ';

  @override
  String get profileTelegram => 'የቴሌግራም ቁጥር';

  @override
  String get profileCountry => 'ሀገር';

  @override
  String get profileRegion => 'ክልል';

  @override
  String get profileNoChanges => 'የለውጥ ጥያቄ የለም';

  @override
  String get broadcast => 'ስርጭት';

  @override
  String get broadcastSignal => 'የምልክት ምንጭ';

  @override
  String get broadcastWoreda => 'ወረዳ';

  @override
  String get broadcastKebele => 'ቀበሌ';

  @override
  String get broadcastRecipients => 'ተቀባዮች';

  @override
  String get broadcastTitle => 'ርዕስ';

  @override
  String get broadcastTitleHint => 'የማሳወቂያ ርዕስ ሆኖ ይታያል (ከ3 እስከ 140 ቁምፊዎች)።';

  @override
  String get broadcastMessage => 'መልዕክት';

  @override
  String get broadcastAtLeast => 'ቢያንስ 5 ቁምፊዎች';

  @override
  String get broadcastLanguagesNote => 'አማርኛ + እንግሊዝኛ ይደገፋል';

  @override
  String get broadcastChannel => 'ቻናሎች';

  @override
  String get broadcastInApp => 'በመተግበሪያ';

  @override
  String get broadcastEvidence => 'ማስረጃ (አማራጭ)';

  @override
  String get broadcastEvidenceHint => 'ፋይል ይጫኑ PDF/ JPG/ PNG';

  @override
  String get broadcastCompose => 'አዘጋጅ';

  @override
  String get broadcastWeatherNote => 'የአየር ሁኔታ ለዚህ ሞተር ምንጭ ብቻ ነው።';

  @override
  String get broadcastOwnWoreda => 'ወደ የራስዎ ወረዳ ይልካሉ።';

  @override
  String broadcastAgentsIn(String woreda) {
    return 'በ$woreda ወረዳ ያሉ የልማት ወኪሎች';
  }

  @override
  String broadcastFarmersIn(String woreda) {
    return 'በ$woreda ወረዳ ያሉ ገበሬዎች';
  }

  @override
  String get broadcastTitlePlaceholder => 'ለምሳሌ የማዳበሪያ ስርጭት ሰኞ ይጀምራል';

  @override
  String get broadcastMessageHint => 'ገበሬዎች ወይም ወኪሎች የሚቀበሉትን መልዕክት ይጻፉ...';

  @override
  String get broadcastChannelsNote =>
      'በመተግበሪያ መላክ የልማት ወኪሎችን የማሳወቂያ ደወል ይደርሳል። ኤስኤምኤስ / ቴሌግራም ገና አልተገናኙም።';

  @override
  String get broadcastEvidenceTitle => 'ማስረጃ ይጫኑ ወይም ይጎትቱ';

  @override
  String get broadcastEvidenceFiles =>
      'የመስክ ፎቶዎች ወይም ሰነዶች · PDF፣ JPG ወይም PNG እስከ 5 ሜባ';

  @override
  String get broadcastComplete => 'ለመላክ በ * ምልክት የተደረጉ መስኮችን ይሙሉ።';

  @override
  String get broadcastClear => 'አጽዳ';

  @override
  String broadcastSendTo(int count) {
    return 'ለ$count ላክ';
  }

  @override
  String get broadcastReach => 'ስርጭት ሙሉ ወረዳ ይደርሳል።';

  @override
  String broadcastFarmerLine(String count, String woreda) {
    return 'በ$woreda ወረዳ $count ገበሬዎች። በመተግበሪያ ማድረስ የልማት ወኪሎችን ብቻ ይደርሳል።';
  }

  @override
  String get broadcastAgentsOnly => 'በመተግበሪያ ማድረስ የልማት ወኪሎችን ብቻ ይደርሳል።';

  @override
  String get broadcastPreviewPlaceholder => 'የመልዕክት ቅድመ እይታ';

  @override
  String broadcastPreviewPlace(String name) {
    return '$name ቀበሌ';
  }

  @override
  String broadcastPreviewNow(String segments) {
    return 'አሁን · $segments';
  }

  @override
  String get broadcastInformational => 'መረጃ';

  @override
  String get broadcastKnowledge => 'እውቀት';

  @override
  String get broadcastEmergency => 'አደጋ';

  @override
  String get broadcastWeather => 'የአየር ሁኔታ';

  @override
  String get broadcastAllFarmers => 'ሁሉም ገበሬዎች';

  @override
  String get broadcastAllAgents => 'ሁሉም የልማት ወኪሎች';

  @override
  String get broadcastRegion => 'ክልል';

  @override
  String get broadcastZone => 'ዞን';

  @override
  String get broadcastReachAll => 'ስርጭት ሁሉንም የልማት ወኪሎች ይደርሳል።';

  @override
  String get broadcastReachRegion => 'ስርጭት ይህን ክልል ይደርሳል።';

  @override
  String get broadcastReachZone => 'ስርጭት ይህን ዞን ይደርሳል።';

  @override
  String get broadcastPreviewAll => 'ሁሉም የልማት ወኪሎች';

  @override
  String broadcastPreviewRegion(String name) {
    return '$name ክልል';
  }

  @override
  String broadcastPreviewZone(String name) {
    return '$name ዞን';
  }

  @override
  String get broadcastSendAll => 'ለሁሉም የልማት ወኪሎች ላክ';

  @override
  String broadcastSent(int count) {
    return 'ስርጭት ለ$count የልማት ወኪሎች ተልኳል።';
  }

  @override
  String get broadcastChooseArea => 'ከመላክ በፊት አካባቢ ይምረጡ።';

  @override
  String get broadcastInvalid =>
      'ከ3 እስከ 140 ቁምፊዎች ያለው ርዕስ እና ቢያንስ 5 ቁምፊዎች ያለው መልዕክት ያስገቡ።';

  @override
  String get broadcastReceived => 'የተቀበሉ ስርጭቶች';

  @override
  String get broadcastReceivedHint =>
      'ወደ እርስዎ የተላኩ ስርጭቶች፣ አዲሱ መጀመሪያ። አንዱን ይክፈቱ እና እንደተነበበ ምልክት ያድርጉ።';

  @override
  String get broadcastSearch => 'ስርጭትን በርዕስ ይፈልጉ ...';

  @override
  String get broadcastNew => 'አዲስ';

  @override
  String get broadcastRead => 'ተነብቧል';

  @override
  String get broadcastSentOn => 'ተልኳል';

  @override
  String get broadcastReceivedOn => 'ተቀብሏል';

  @override
  String get broadcastSource => 'ምንጭ';

  @override
  String get broadcastEvidenceLabel => 'ማስረጃ';

  @override
  String get broadcastDownload => 'አውርድ';

  @override
  String broadcastSavedFile(String name) {
    return '$name ተቀምጧል';
  }

  @override
  String get broadcastSaveFailed => 'ፋይሉ አልተቀመጠም።';

  @override
  String get broadcastTelegramUnavailable =>
      'የቴሌግራም ማድረስ ገና አይገኝም፤ በመተግበሪያ ወይም SMS ይጠቀሙ።';

  @override
  String get broadcastShowing => 'በማሳየት ላይ';

  @override
  String broadcastOfCount(int count) {
    return 'ከ$count ስርጭቶች';
  }

  @override
  String get broadcastPrevious => 'ቀዳሚ';

  @override
  String get broadcastNext => 'ቀጣይ';

  @override
  String get broadcastEmpty => 'ስርጭት የለም';

  @override
  String get performance => 'አፈጻጸም';

  @override
  String get survey => 'ዳሰሳ';

  @override
  String get surveySearch => 'መስኮት፣ ዳሰሳ፣ ቋንቋ ይፈልጉ...';

  @override
  String surveyTemplate(String version) {
    return 'ቴምፕሌት $version';
  }

  @override
  String get surveyWindow => 'መስኮት';

  @override
  String get surveyLanguage => 'ቋንቋ';

  @override
  String get surveyResponses => 'ምላሾች';

  @override
  String surveyResponsesOf(int collected, int target) {
    return '$collected ከ $target';
  }

  @override
  String get surveyAction => 'እርምጃ';

  @override
  String get surveyCollect => 'ምላሽ ይሰብስቡ';

  @override
  String get surveyOpen => 'ክፍት';

  @override
  String get surveyClosing => 'ሊዘጋ ነው';

  @override
  String get surveyClosed => 'ተዘግቷል';

  @override
  String get surveyEmpty => 'ዳሰሳ የለም';

  @override
  String get surveySelectFarmer => 'ገበሬ ይምረጡ...';

  @override
  String get surveyBegin => 'ለመጀመር ገበሬ ይምረጡ';

  @override
  String surveyQuestionsConsent(int count) {
    return '$count ጥያቄዎች · ፈቃድ መጀመሪያ ይወሰዳል።';
  }

  @override
  String surveyResponseFor(String name) {
    return 'ለ $name ምላሽ';
  }

  @override
  String get surveyResponseHint =>
      'ቀዳሚ / ቀጣይ ወይም የጥያቄ ቁጥሮችን ይጠቀሙ። በ * ምልክት የተደረጉ ጥያቄዎች መመለስ አለባቸው።';

  @override
  String surveyAnsweredOf(int answered, int total) {
    return '$answered ከ $total ተመልሷል';
  }

  @override
  String get surveyConsentContinue => 'ገበሬው ተስማምቷል — ይቀጥሉ';

  @override
  String get surveyConsentDecline => 'ገበሬው አልተስማማም — ምላሹን ያብቁ';

  @override
  String get surveyDeclinedNote =>
      'ገበሬው አልተስማማም፣ ስለዚህ ሌሎች ጥያቄዎች አይጠየቁም። ማብቂያው ያልተሰጠውን ፈቃድ ብቻ ይመዘግባል።';

  @override
  String get surveyPrevious => 'ቀዳሚ';

  @override
  String get surveyNext => 'ቀጣይ';

  @override
  String get surveySubmit => 'ምላሽ ያስገቡ';

  @override
  String get surveyEnd => 'ምላሹን ያብቁ';

  @override
  String surveyQuestionOf(int current, int total) {
    return 'ጥያቄ $current ከ $total';
  }

  @override
  String surveyQuestionLabel(int number) {
    return 'ጥያቄ $number:';
  }

  @override
  String get surveyNeedsAnswer => 'ይህ ጥያቄ መልስ ያስፈልገዋል።';

  @override
  String get surveyMissingTitle => 'አንዳንድ ጥያቄዎች አሁንም መልስ ያስፈልጋቸዋል';

  @override
  String get surveyMissingOne =>
      '1 አስፈላጊ ጥያቄ ገና አልተመለሰም። ቁጥሮቻቸው በቀይ ምልክት ተደርገዋል።';

  @override
  String surveyMissingMany(int count) {
    return '$count አስፈላጊ ጥያቄዎች ገና አልተመለሱም። ቁጥሮቻቸው በቀይ ምልክት ተደርገዋል።';
  }

  @override
  String surveyProgressFarmers(int collected, int total) {
    return '$collected ከ $total ገበሬዎች';
  }

  @override
  String surveyMinutes(int minutes) {
    return '~$minutes ደቂቃ';
  }

  @override
  String surveyTemplateChip(String version) {
    return 'ቴምፕሌት $version';
  }

  @override
  String get surveyLanguages => 'ቋንቋዎች';

  @override
  String get surveyProgress => 'ሂደት';

  @override
  String get surveySubmitted => 'ምላሽ ገብቷል';

  @override
  String get surveyFarmerAnswered => 'መልሷል';

  @override
  String get training => 'ስልጠና';

  @override
  String get homeSearchEmpty => 'ከዚህ ፍለጋ ጋር የሚዛመድ የለም';

  @override
  String get cropReportTitle => 'የተዘራ ሰብል ዳሰሳ';

  @override
  String get livestockReportTitle => 'የእንስሳት ዳሰሳ';

  @override
  String get submitCropReportTitle => 'የተዘራ ሰብል ዳሰሳ';

  @override
  String get submitLivestockReportTitle => 'የእንስሳት ዳሰሳ';

  @override
  String get cropReportIntro =>
      'ገበሬ ይምረጡ። የመዝገብ ዝርዝሮች በራስ-ሰር ይሞላሉ፤ እያንዳንዱን የተዘራ ሰብል ደረጃ ይሙሉ እና ያስገቡ።';

  @override
  String get cropFarmerLabel => 'ገበሬ';

  @override
  String get cropSelectFarmer => 'ገበሬ ይምረጡ';

  @override
  String get cropSelectForm => 'ቅጽ ይምረጡ';

  @override
  String get cropFarmerPickTitle => 'ገበሬ ይምረጡ';

  @override
  String get cropFarmersEmpty => 'ገበሬ አልተገኘም።';

  @override
  String get cropFormsUnavailable => 'የተዘራ ሰብል ቅጾችን መጫን አልተቻለም።';

  @override
  String get cropStartOver => 'እንደገና ጀምር';

  @override
  String get cropFilledByForm => 'በቅጹ ተሞልቷል';

  @override
  String get cropFieldRequired => 'ይህ መስክ ያስፈልጋል';

  @override
  String get cropRemove => 'አስወግድ';

  @override
  String get cropAddCultivation => 'እርሻ ጨምር';

  @override
  String get cropAddCluster => 'የእርሻ ክላስተር ጨምር';

  @override
  String get cropConfirmSubmit => 'አረጋግጥ እና አስገባ';

  @override
  String get cropSubmitBody => 'ለማጽደቅ ይሄዳል እና ከዚህ መቀየር አይቻልም።';

  @override
  String cropSubmitTitle(String name) {
    return 'የሰብል ሪፖርት ለ$name ይላክ?';
  }

  @override
  String cropRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መዝገቦች',
      one: '1 መዝገብ',
    );
    return '$_temp0';
  }

  @override
  String cropSelectNamed(String label) {
    return '$label ይምረጡ';
  }

  @override
  String cropEnterNamed(String label) {
    return '$label ያስገቡ';
  }

  @override
  String get livestockReportIntro =>
      'ገበሬውን ይምረጡ፣ እንስሳትን፣ ጤናን፣ ክትባትን፣ ማዳቀልን እና ወሳኝ ክስተቶችን ይመዝግቡ፣ ቅጹንም ለማጽደቅ ይላኩ።';

  @override
  String get livestockFindFarmerHint =>
      'ከዝርዝርዎ ገበሬ ይምረጡ፣ ወይም ለመፈለግ ስም ወይም የገበሬ መታወቂያ ይተይቡ።';

  @override
  String get livestockFormsUnavailable => 'የእንስሳት ቅጾችን መጫን አልተቻለም።';

  @override
  String get intakeConfirmForm => 'ቅጽ';

  @override
  String get intakeConfirmCluster => 'ክላስተር';

  @override
  String get intakeConfirmEntered => 'የገቡ ዝርዝሮች';

  @override
  String intakeConfirmMore(String items, int count) {
    return '$items እና ሌሎች $count';
  }

  @override
  String get livestockNothingToSend => 'የሚላክ የለም';

  @override
  String livestockSubmitTitle(String name) {
    return 'የ$name የእንስሳት ዳሰሳ ይገባ?';
  }

  @override
  String get findFarmer => 'ገበሬ ያግኙ';

  @override
  String get findFarmerHint => 'የተመደበ ቦታ፣ የቀበሌ ዝርዝር እና የክልል አቀማመጥ';

  @override
  String get farmerIdLabel => 'የገበሬ መታወቂያ';

  @override
  String get farmerIdHint => 'የገበሬ መታወቂያ ያስገቡ...';

  @override
  String get editAction => 'አርትዕ';

  @override
  String get changeAction => 'ቀይር';

  @override
  String get cropFarmerEdit => 'የሰብል ገበሬ አርትዕ';

  @override
  String get livestockFarmerEdit => 'የእንስሳት ገበሬ አርትዕ';

  @override
  String livestockAnimal(int number) {
    return 'እንስሳ $number';
  }

  @override
  String get livestockRemove => 'አስወግድ';

  @override
  String livestockSelect(String level) {
    return '$level ይምረጡ';
  }

  @override
  String get livestockRegion => 'ክልል';

  @override
  String get livestockZone => 'ዞን';

  @override
  String get livestockWoreda => 'ወረዳ';

  @override
  String get livestockKebele => 'ቀበሌ';

  @override
  String get livestockHoldingLatitude => 'የይዞታ ኬክሮስ';

  @override
  String get livestockHoldingLongitude => 'የይዞታ ኬንትሮስ';

  @override
  String livestockAge(String years, String months) {
    return '$years ዓመት፣ $months ወር';
  }

  @override
  String get farmerAutoAssigned => 'ከKPIዎች በማጠቃለያ ሞተር በራስ-ሰር ተመድቧል (ባክኤንድ)';

  @override
  String fieldsAutofilled(String name) {
    return 'ለ$name 12 መስኮች በራስ-ሰር ተሞልተዋል';
  }

  @override
  String get fieldsAutofilledBody =>
      'ከገበሬው የመዝገብ መረጃ እና ካለፈው የእንስሳት ቆጠራ የተወሰደ (በራስ-ሰር የተሞላ፣ ለንባብ ብቻ)። የቀሩትን መስኮች ያስገቡ።';

  @override
  String get farmerIdRequired => 'የገበሬ መታወቂያ ያስገቡ።';

  @override
  String get farmerNotFound => 'ለዚህ መታወቂያ ገበሬ አልተገኘም።';

  @override
  String get cropRecords => 'የሰብል መዝገቦች';

  @override
  String get stagePlanning => 'እቅድ';

  @override
  String get stageCultivation => 'እርሻ / የመሬት ዝግጅት';

  @override
  String get stageSowing => 'መዝራት';

  @override
  String get stageHarvesting => 'መከር';

  @override
  String get cropSownTab => 'የተዘራ ሰብል';

  @override
  String get cropCultivationTab => 'እርሻ';

  @override
  String get cropAutoFilled => 'በራስ-ሰር የተሞላ';

  @override
  String get cropFarmerIdentity => 'የገበሬ ማንነት';

  @override
  String get cropAddressLocation => 'አድራሻ / ቦታ';

  @override
  String get cropPlanningDetails => 'የሰብል እቅድ ዝርዝር';

  @override
  String get cropFarmerName => 'የገበሬ ስም';

  @override
  String get cropFaydaId => 'የፋይዳ መታወቂያ (FAN)';

  @override
  String get cropYear => 'የሰብል ዓመት';

  @override
  String get cropYearHint => 'የሰብል ዓመት ያስገቡ';

  @override
  String get cropProductionSeason => 'የምርት ወቅት';

  @override
  String get cropSelectProductionSeason => 'የምርት ወቅት ይምረጡ';

  @override
  String get cropSelectSeason => 'ወቅት ይምረጡ';

  @override
  String get cropLocationHierarchy => 'የቦታ ተዋረድ';

  @override
  String get cropGeoLatitude => 'ኬክሮስ';

  @override
  String get cropGeoLongitude => 'ኬንትሮስ';

  @override
  String get cropEnterLatitude => 'ኬክሮስ ያስገቡ';

  @override
  String get cropEnterLongitude => 'ኬንትሮስ ያስገቡ';

  @override
  String get cropSeasonMeher => 'መኸር';

  @override
  String get cropSeasonBelg => 'በልግ';

  @override
  String get cropSeasonIrrigation => 'መስኖ';

  @override
  String get cropPlotNotRegistered => 'እርሻው አልተመዘገበም?';

  @override
  String get cropPlotRegistered => 'እርሻው ተመዝግቧል';

  @override
  String get cropSelectPlotRegistered => 'እርሻው የተመዘገበ መሆኑን ይምረጡ';

  @override
  String get cropSelectPlotCategory => 'የእርሻ ምድብ ይምረጡ';

  @override
  String get cropSelectOwnership => 'የባለቤትነት አይነት ይምረጡ';

  @override
  String get cropSelectSoil => 'የአፈር ለምነት ይምረጡ';

  @override
  String get cropSelectCrop => 'ሰብል ይምረጡ';

  @override
  String get cropSelectCategory => 'የሰብል ምድብ ይምረጡ';

  @override
  String get cropSelectVariety => 'ዝርያ ይምረጡ';

  @override
  String get cropSelectPrimary => 'ዋና ምርት ይምረጡ';

  @override
  String get cropSelectSecondary => 'ሁለተኛ ምርት ይምረጡ';

  @override
  String get cropSelectFpcType => 'የኤፍፒሲ አይነት ይምረጡ';

  @override
  String get cropSelectAgro => 'የግብርና ሥነ-ምህዳር ዞን ይምረጡ';

  @override
  String get cropSelectLeader => 'መሪ ይምረጡ';

  @override
  String get cropSelectCoLeader => 'ምክትል መሪ ይምረጡ';

  @override
  String get cropSelectCoordinator => 'አስተባባሪ ይምረጡ';

  @override
  String get cropSelectSecretary => 'ጸሐፊ ይምረጡ';

  @override
  String get cropCultivationDetails => 'የእርሻ / የመሬት ዝግጅት ዝርዝር';

  @override
  String get cropActualCultivationGc => 'ትክክለኛ የእርሻ ቀን (እ.ኤ.አ)';

  @override
  String get cropActualCultivationEc => 'ትክክለኛ የእርሻ ቀን (ኢት)';

  @override
  String get cropActualGrowth => 'ትክክለኛ የእድገት ጊዜ (ቀናት)';

  @override
  String get cropActualArea => 'ትክክለኛ የሰብል ስፋት (ሄክታር)';

  @override
  String get cropActualYield => 'ትክክለኛ ምርት (ኩንታል)';

  @override
  String get cropCultivationType => 'የእርሻ አይነት';

  @override
  String get cropSelectCultivationType => 'የእርሻ አይነት ይምረጡ';

  @override
  String get cropLandPrepMethod => 'የመሬት ዝግጅት ዘዴ';

  @override
  String get cropSelectLandPrep => 'የመሬት ዝግጅት ዘዴ ይምረጡ';

  @override
  String get cropActualSeedQty => 'ትክክለኛ የዘር መጠን (ኪ.ግ)';

  @override
  String get cropActualFertilizerType => 'ትክክለኛ የማዳበሪያ አይነት';

  @override
  String get cropSelectActualFertilizer => 'ትክክለኛ የማዳበሪያ አይነት ይምረጡ';

  @override
  String get cropActualFertilizerQty => 'ትክክለኛ የማዳበሪያ መጠን (ኪ.ግ)';

  @override
  String get cropCultivationCluster => 'የእርሻ ክላስተር መረጃ ዝርዝር';

  @override
  String get cropEnterLandId => 'የመሬት መታወቂያ ያስገቡ';

  @override
  String get cropEnterFpcName => 'የኤፍፒሲ ስም ያስገቡ';

  @override
  String get cropEnterDaName => 'የልማት ወኪል ስም ያስገቡ';

  @override
  String get cropEnterDaMobile => 'የልማት ወኪል ሞባይል ያስገቡ';

  @override
  String get cropEnterSupervisorName => 'የተቆጣጣሪ ስም ያስገቡ';

  @override
  String get cropEnterSupervisorMobile => 'የተቆጣጣሪ ሞባይል ያስገቡ';

  @override
  String get cropEnterPlotLat => 'የእርሻ ኬክሮስ ያስገቡ';

  @override
  String get cropEnterPlotLng => 'የእርሻ ኬንትሮስ ያስገቡ';

  @override
  String get cropEnterLocalName => 'የአካባቢ ስም ያስገቡ';

  @override
  String get cropEnterScientificName => 'ሳይንሳዊ ስም ያስገቡ';

  @override
  String get cropActualPlan => 'ትክክለኛ እቅድ (ሄክታር)';

  @override
  String get cropActualCollectedLand => 'ትክክለኛ የተሰበሰበ መሬት (ኩንታል)';

  @override
  String get cropActualCollectedQuintal => 'ትክክለኛ የተሰበሰበ ኩንታል';

  @override
  String get cropActualCollectedCombiner => 'በኮምባይነር የተሰበሰበ (ሄክታር)';

  @override
  String get cropSowingDetails => 'የዘር ዝርዝር';

  @override
  String get cropClusterStatus => 'የክላስተር / ክላስተር ያልሆነ ሁኔታ';

  @override
  String get cropSelectClusterStatus => 'የክላስተር ሁኔታ ይምረጡ';

  @override
  String get cropSeasonCluster => 'ወቅት (ክላስተር)';

  @override
  String get cropSelectSeasonCluster => 'የክላስተር ወቅት ይምረጡ';

  @override
  String get cropAreaSownCluster => 'የተዘራ ስፋት (ሄክታር) (ክላስተር)';

  @override
  String get cropPestOccurrence => 'ተባይ / በሽታ መኖር';

  @override
  String get cropYes => 'አዎ';

  @override
  String get cropNo => 'አይ';

  @override
  String get cropAreaSown => 'የተዘራ ስፋት (ሄክታር)';

  @override
  String get cropActualCropName => 'ትክክለኛ የሰብል ስም';

  @override
  String get cropSelectActualCrop => 'ትክክለኛ የሰብል ስም ይምረጡ';

  @override
  String get cropSowingDateGc => 'የዘር ቀን (እ.ኤ.አ)';

  @override
  String get cropSowingDateEc => 'የዘር ቀን (ኢት)';

  @override
  String get cropInfestationDetails => 'የተባይ ክስተት ዝርዝር';

  @override
  String get cropIncidentId => 'የክስተት መዝገብ መታወቂያ';

  @override
  String get cropEnterIncidentId => 'የክስተት መዝገብ መታወቂያ ያስገቡ';

  @override
  String get cropCropAffected => 'የተጎዳ የሰብል አይነት';

  @override
  String get cropSelectCropAffected => 'የተጎዳ የሰብል አይነት ይምረጡ';

  @override
  String get cropInfestationType => 'የተባይ አይነት';

  @override
  String get cropSelectInfestationType => 'የተባይ አይነት ይምረጡ';

  @override
  String get cropPestType => 'የተባይ ምድብ';

  @override
  String get cropSelectPestType => 'የተባይ ምድብ ይምረጡ';

  @override
  String get cropPestName => 'የተባይ ስም';

  @override
  String get cropSelectPestName => 'የተባይ ስም ይምረጡ';

  @override
  String get cropControlPest => 'የመቆጣጠሪያ ዘዴ (ተባይ)';

  @override
  String get cropSelectControlPest => 'የመቆጣጠሪያ ዘዴ (ተባይ) ይምረጡ';

  @override
  String get cropPesticideType => 'የፀረ-ተባይ አይነት';

  @override
  String get cropSelectPesticideType => 'የፀረ-ተባይ አይነት ይምረጡ';

  @override
  String get cropPesticideName => 'የፀረ-ተባይ ስም';

  @override
  String get cropEnterPesticideName => 'የፀረ-ተባይ ስም ያስገቡ';

  @override
  String get cropApplicationFrequency => 'የአጠቃቀም ድግግሞሽ';

  @override
  String get cropEnterApplicationFrequency => 'የአጠቃቀም ድግግሞሽ ያስገቡ';

  @override
  String get cropWeedType => 'የአረም አይነት';

  @override
  String get cropSelectWeedType => 'የአረም አይነት ይምረጡ';

  @override
  String get cropWeedName => 'የአረም ስም';

  @override
  String get cropEnterWeedName => 'የአረም ስም ያስገቡ';

  @override
  String get cropControlWeed => 'የመቆጣጠሪያ ዘዴ (አረም)';

  @override
  String get cropSelectControlWeed => 'የመቆጣጠሪያ ዘዴ (አረም) ይምረጡ';

  @override
  String get cropWeedicideType => 'የአረም መድኃኒት አይነት';

  @override
  String get cropSelectWeedicideType => 'የአረም መድኃኒት አይነት ይምረጡ';

  @override
  String get cropWeedicideName => 'የአረም መድኃኒት ስም';

  @override
  String get cropEnterWeedicideName => 'የአረም መድኃኒት ስም ያስገቡ';

  @override
  String get cropDiseaseType => 'የበሽታ አይነት';

  @override
  String get cropSelectDiseaseType => 'የበሽታ አይነት ይምረጡ';

  @override
  String get cropDiseaseName => 'የበሽታ ስም';

  @override
  String get cropEnterDiseaseName => 'የበሽታ ስም ያስገቡ';

  @override
  String get cropControlDisease => 'የመቆጣጠሪያ ዘዴ (በሽታ)';

  @override
  String get cropSelectControlDisease => 'የመቆጣጠሪያ ዘዴ (በሽታ) ይምረጡ';

  @override
  String get cropFungicideType => 'የፈንገስ / ባክቴሪያ መድኃኒት አይነት';

  @override
  String get cropSelectFungicideType => 'የፈንገስ / ባክቴሪያ መድኃኒት አይነት ይምረጡ';

  @override
  String get cropFungicideName => 'የፈንገስ / ባክቴሪያ መድኃኒት ስም';

  @override
  String get cropEnterFungicideName => 'የፈንገስ / ባክቴሪያ መድኃኒት ስም ያስገቡ';

  @override
  String get cropNutrientType => 'የንጥረ ነገር አይነት';

  @override
  String get cropSelectNutrientType => 'የንጥረ ነገር አይነት ይምረጡ';

  @override
  String get cropNutrientName => 'የንጥረ ነገር ስም';

  @override
  String get cropEnterNutrientName => 'የንጥረ ነገር ስም ያስገቡ';

  @override
  String get cropControlNutrient => 'የመቆጣጠሪያ ዘዴ (ንጥረ ነገር)';

  @override
  String get cropSelectControlNutrient => 'የመቆጣጠሪያ ዘዴ (ንጥረ ነገር) ይምረጡ';

  @override
  String get cropAmendmentType => 'የማዳበሪያ / ማሻሻያ አይነት';

  @override
  String get cropSelectAmendmentType => 'የማዳበሪያ / ማሻሻያ አይነት ይምረጡ';

  @override
  String get cropAmendmentName => 'የማዳበሪያ / ማሻሻያ ስም';

  @override
  String get cropEnterAmendmentName => 'የማዳበሪያ / ማሻሻያ ስም ያስገቡ';

  @override
  String get cropShockType => 'የድንጋጤ አይነት';

  @override
  String get cropSelectShockType => 'የድንጋጤ አይነት ይምረጡ';

  @override
  String get cropShockEvent => 'የድንጋጤ ክስተት ስም / መግለጫ';

  @override
  String get cropEnterShockEvent => 'የድንጋጤ ክስተት ስም / መግለጫ ያስገቡ';

  @override
  String get cropControlClimate => 'የመቆጣጠሪያ ዘዴ (የአየር ንብረት)';

  @override
  String get cropSelectControlClimate => 'የመቆጣጠሪያ ዘዴ (የአየር ንብረት) ይምረጡ';

  @override
  String get cropRecoveryType => 'የማገገሚያ ግብዓት አይነት';

  @override
  String get cropSelectRecoveryType => 'የማገገሚያ ግብዓት አይነት ይምረጡ';

  @override
  String get cropRecoveryName => 'የማገገሚያ ግብዓት ስም';

  @override
  String get cropEnterRecoveryName => 'የማገገሚያ ግብዓት ስም ያስገቡ';

  @override
  String get cropGrowthStage => 'የእድገት ደረጃ';

  @override
  String get cropSelectGrowthStage => 'የእድገት ደረጃ ይምረጡ';

  @override
  String get cropObservationGc => 'የምልከታ ቀን (እ.ኤ.አ)';

  @override
  String get cropObservationEc => 'የምልከታ ቀን (ኢት)';

  @override
  String get cropSeverity => 'የክብደት ደረጃ';

  @override
  String get cropSelectSeverity => 'የክብደት ደረጃ ይምረጡ';

  @override
  String get cropEstimatedDamage => 'የሚገመተው የሰብል ጉዳት (%) ወይም (ሄክታር)';

  @override
  String get cropEnterEstimatedDamage => 'የሚገመተው የሰብል ጉዳት ያስገቡ';

  @override
  String get cropHarvestDetails => 'የመኽር ዝርዝር';

  @override
  String get cropMaturity => 'የሰብል ብስለት ሁኔታ';

  @override
  String get cropSelectMaturity => 'የሰብል ብስለት ሁኔታ ይምረጡ';

  @override
  String get cropHarvestDate => 'የመኽር ቀን';

  @override
  String get cropAreaHarvested => 'የተሰበሰበ ስፋት (ሄክታር)';

  @override
  String get cropQuantityHarvested => 'የተሰበሰበ መጠን (ኩንታል)';

  @override
  String get cropPostHarvestLoss => 'ከመኽር በኋላ ኪሳራ (%)';

  @override
  String get cropQuantityStored => 'የተቀመጠ መጠን (ኩንታል)';

  @override
  String get cropQuantitySold => 'የተሸጠ መጠን (ኩንታል)';

  @override
  String get cropYieldKg => 'ምርት (ኪ.ግ/ሄክታር)';

  @override
  String get cropYieldPerformance => 'የምርት አፈጻጸም (%)';

  @override
  String get cropFertilizerEfficiency => 'የማዳበሪያ ብቃት';

  @override
  String get cropLandUtilization => 'የመሬት አጠቃቀም መጠን';

  @override
  String get cropSeedProductivity => 'የዘር ምርታማነት';

  @override
  String get cropSubmitStart => 'ጀምር';

  @override
  String get cropSubmitIntro =>
      'ከታች ያለውን ማጠቃለያ ይመልከቱ። በራስ የተሞላ የመዝገብ መረጃ እና ያስገቡት አብረው ይመዘገባሉ።';

  @override
  String get cropRequestSummary => 'የጥያቄ ማጠቃለያ';

  @override
  String get cropSubmitFarmer => 'ገበሬ';

  @override
  String get cropSubmitCrop => 'ሰብል';

  @override
  String get cropSubmitYearSeason => 'የሰብል ዓመት / ወቅት';

  @override
  String get cropSubmitRegistry => 'የመዝገብ መረጃ';

  @override
  String get cropSubmitRegistryValue =>
      'ከገበሬ፣ ከመሬት እና ከክላስተር መዝገቦች በራስ የተሞላ (ለንባብ ብቻ)';

  @override
  String get cropSubmitEntered => 'ያስገቡት መስኮች';

  @override
  String get cropSubmitEnteredValue =>
      'ለዚህ የሰብል ዑደት የእቅድ፣ የእርሻ፣ የዘር እና የመኽር ዝርዝር';

  @override
  String get cropSubmitDate => 'የማስገቢያ ቀን';

  @override
  String get cropSubmitNotice => 'ከተላከ በኋላ የወረዳ ጽሕፈት ቤት ማሳወቂያ ይደርሰዋል።';

  @override
  String get cropSubmitAction => 'ላክ';

  @override
  String get cropSubmitSuccess => 'የሰብል ሪፖርት ተልኳል!';

  @override
  String cropSubmitSuccessBody(
    String name,
    String id,
    String crop,
    String year,
    String season,
  ) {
    return 'የ$name ($id) የተዘራ ሰብል ሪፖርት — $crop፣ $year $season ወቅት — ተልኮ ለወረዳ ጽሕፈት ቤት ግምገማ ቀርቧል።';
  }

  @override
  String get cropSubmitPending => 'የወረዳ ግምገማ በመጠበቅ ላይ';

  @override
  String get cropSubmitDone => 'ተጠናቋል';

  @override
  String get cropClusterDetails => 'የክላስተር መረጃ ዝርዝር';

  @override
  String get cropEnterClusterId => 'የክላስተር መታወቂያ ያስገቡ';

  @override
  String get cropVarietyLabel => 'ዝርያ';

  @override
  String get cropDateSlash => 'dd/mm/yyyy';

  @override
  String get cropLandId => 'የመሬት መታወቂያ';

  @override
  String get cropPlotCategory => 'የእርሻ ምድብ';

  @override
  String get cropOwnershipType => 'የባለቤትነት አይነት';

  @override
  String get cropTotalLandArea => 'ጠቅላላ የመሬት ስፋት (ሄክ)';

  @override
  String get cropSoilFertility => 'የአፈር ለምነት';

  @override
  String get cropRegion => 'ክልል';

  @override
  String get cropWoreda => 'ወረዳ';

  @override
  String get cropGps => 'የጂፒኤስ መጋጠሚያ';

  @override
  String get cropSeason => 'ወቅት';

  @override
  String get cropStartGc => 'መጀመሪያ (GC)';

  @override
  String get cropEndGc => 'መጨረሻ (GC)';

  @override
  String get cropStartMonth => 'የመጀመሪያ ወር';

  @override
  String get cropStartDay => 'የመጀመሪያ ቀን';

  @override
  String get cropEndMonth => 'የመጨረሻ ወር';

  @override
  String get cropEndDay => 'የመጨረሻ ቀን';

  @override
  String get cropDateHint => 'dd-mm-yyyy';

  @override
  String get cropCrop => 'ሰብል';

  @override
  String get cropVariety => 'የሰብል ዝርያ';

  @override
  String get cropCategory => 'የሰብል ምድብ';

  @override
  String get cropLocalName => 'የአካባቢ ስም';

  @override
  String get cropScientificName => 'ሳይንሳዊ ስም';

  @override
  String get cropCroppingSystem => 'የአዝመራ ስርዓት';

  @override
  String get cropSelectCroppingSystem => 'የአዝመራ ስርዓት ይምረጡ';

  @override
  String get cropPlannedDateGc => 'የታቀደ ቀን (GC)';

  @override
  String get cropPlannedDateEc => 'የታቀደ ቀን (EC)';

  @override
  String get cropGrowthDuration => 'አማካይ የእድገት ጊዜ (ቀናት)';

  @override
  String get cropPlannedArea => 'የታቀደ የሰብል ስፋት (ሄክ)';

  @override
  String get cropExpectedYield => 'የሚጠበቅ ምርት (ኩንታል)';

  @override
  String get cropSeedType => 'የዘር አይነት';

  @override
  String get cropSelectSeedType => 'የዘር አይነት ይምረጡ';

  @override
  String get cropSeedSource => 'የዘር ምንጭ';

  @override
  String get cropSelectSeedSource => 'የዘር ምንጭ ይምረጡ';

  @override
  String get cropSeedVariety => 'የዘር ዝርያ';

  @override
  String get cropSelectSeedVariety => 'የዘር ዝርያ ይምረጡ';

  @override
  String get cropSeedQuantity => 'የታቀደ የዘር መጠን (ኪግ)';

  @override
  String get cropFertilizerType => 'የታቀደ የማዳበሪያ አይነት';

  @override
  String get cropSelectFertilizer => 'የማዳበሪያ አይነት ይምረጡ';

  @override
  String get cropFertilizerQuantity => 'የታቀደ የማዳበሪያ መጠን (ኪግ)';

  @override
  String get cropPlannedLabour => 'የታቀደ ጉልበት';

  @override
  String get cropWaterSource => 'የውሃ ምንጭ';

  @override
  String get cropSelectWater => 'የውሃ ምንጭ ይምረጡ';

  @override
  String get cropMethod => 'ዘዴ';

  @override
  String get cropSelectMethod => 'ዘዴ ይምረጡ';

  @override
  String get cropFrequency => 'ድግግሞሽ';

  @override
  String get cropSelectFrequency => 'ድግግሞሽ ይምረጡ';

  @override
  String get cropDaName => 'የልማት ወኪል ስም';

  @override
  String get cropDaMobile => 'የልማት ወኪል ስልክ';

  @override
  String get cropSupervisorName => 'የተቆጣጣሪ ስም';

  @override
  String get cropSupervisorMobile => 'የተቆጣጣሪ ስልክ';

  @override
  String get cropClusterId => 'የክላስተር መታወቂያ';

  @override
  String get cropFpcName => 'የኤፍፒሲ ስም';

  @override
  String get cropEstablishingGc => 'የተቋቋመበት ቀን (GC)';

  @override
  String get cropEstablishingEc => 'የተቋቋመበት ቀን (EC)';

  @override
  String get cropSubKebele => 'ንዑስ ቀበሌ';

  @override
  String get cropAgroZone => 'አግሮ-ኢኮሎጂ ዞን';

  @override
  String get cropPlotLatitude => 'የእርሻ ኬክሮስ';

  @override
  String get cropPlotLongitude => 'የእርሻ ኬንትሮስ';

  @override
  String get cropReference => 'ማጣቀሻ';

  @override
  String get cropReferenceHint => 'ማጣቀሻ ያስገቡ';

  @override
  String get cropPrimaryCommodity => 'ዋና ምርት';

  @override
  String get cropSecondaryCommodity => 'ሁለተኛ ምርት';

  @override
  String get cropFpcType => 'የኤፍፒሲ አይነት';

  @override
  String get cropLeader => 'መሪ';

  @override
  String get cropCoLeader => 'ምክትል መሪ';

  @override
  String get cropCoordinator => 'አስተባባሪ';

  @override
  String get cropSecretary => 'ጸሐፊ';

  @override
  String get cropAreaTimad => 'ጠቅላላ የታረሰ ስፋት (ትማድ)';

  @override
  String get cropAreaHa => 'ጠቅላላ የታረሰ ስፋት (ሄክ)';

  @override
  String get cropPlanHa => 'እቅድ (ሄክ)';

  @override
  String get cropCollectedLand => 'የተሰበሰበ መሬት (ኩንታል)';

  @override
  String get cropCollectedQuintal => 'የተሰበሰበ ኩንታል';

  @override
  String get cropCollectedCombiner => 'በኮምባይነር የተሰበሰበ (ሄክ)';

  @override
  String get cropSmallholders => 'የአነስተኛ ገበሬዎች ብዛት';

  @override
  String get cropSaveDraft => 'ረቂቅ አስቀምጥ';

  @override
  String get cropAutoSaved => 'በራስ-ሰር ተቀምጧል';

  @override
  String get cropPreviousStep => 'ቀዳሚ ደረጃ';

  @override
  String get cropNextStep => 'ቀጣይ ደረጃ';

  @override
  String get cropSaveNext => 'አስቀምጥ እና ቀጥል';

  @override
  String get stageLivestockHolding => 'የእንስሳት ይዞታ';

  @override
  String get stageHerdComposition => 'የመንጋ ስብጥር';

  @override
  String get stageHealthVaccination => 'ጤና እና ክትባት';

  @override
  String get stageFeedingWater => 'መኖ እና ውሃ';

  @override
  String get stageProductionSales => 'ምርት እና ሽያጭ';

  @override
  String get reportFieldZone => 'ዞን';

  @override
  String get reportFieldKebele => 'ቀበሌ';

  @override
  String get reportFieldProvider => 'አገልግሎት ሰጪ';

  @override
  String get reportProviderHint => 'መደብር፣ ባንክ፣ ገበያ ያስገቡ...';

  @override
  String get visitPlanner => 'የጉብኝት እቅድ';

  @override
  String get logVisitOutcome => 'የጉብኝት ውጤት ይመዝግቡ';

  @override
  String get planVisit => 'ጉብኝት ያቅዱ';

  @override
  String get visitsUploadEvidence => 'የማስረጃ ስቀላ';

  @override
  String get visitEvidenceSearchHint => 'አቤቱታ ይምረጡ፣ ከዚያ ሰነዶችዎን ይስቀሉ።';

  @override
  String get visitEvidenceId => 'የአቤቱታ መታወቂያ';

  @override
  String get visitEvidenceIdHint => 'አቤቱታ ይምረጡ';

  @override
  String get visitEvidencePickerTitle => 'አቤቱታ ይምረጡ';

  @override
  String get visitEvidenceSearchId => 'የአቤቱታ መታወቂያ ይፈልጉ';

  @override
  String get visitEvidenceNoGrievances => 'አቤቱታ አልተገኘም';

  @override
  String get visitEvidenceVerified => 'አቤቱታው ተረጋግጧል። አሁን ሰነዶችን መስቀል ይችላሉ።';

  @override
  String visitEvidenceFound(String id) {
    return 'አቤቱታ ተገኝቷል · $id';
  }

  @override
  String get visitEvidenceSubmittedOn => 'የቀረበበት';

  @override
  String get visitEvidenceBrowse => 'ለማሰስ ጠቅ ያድርጉ ወይም ሰነዶችን ይጎትቱ';

  @override
  String get visitEvidenceResultTitle => 'የማስረጃ ማስገቢያ ውጤት';

  @override
  String visitEvidenceResultReview(int count, String ticketId) {
    return 'ለአቤቱታ $ticketId የ$count ሰነድ ማስገቢያ ሁኔታ ይገምግሙ።';
  }

  @override
  String visitEvidenceUploadedCount(int count) {
    return '$count ሰነድ ተሰቅሏል';
  }

  @override
  String get visitEvidenceAllAttached =>
      'ሁሉም ሰነዶች ከአቤቱታው ጋር ተያይዘዋል። እያንዳንዱ ለቫይረስ ይቃኛል እና ቅኝቱ ከተጠናቀቀ በኋላ ከአቤቱታው መክፈት ይቻላል።';

  @override
  String visitEvidenceSubmissionResults(int count) {
    return 'የማስገቢያ ውጤቶች ($count ሰነድ)';
  }

  @override
  String get visitEvidenceScanning => 'ተሰቅሏል፣ ለቫይረስ በመቃኘት ላይ';

  @override
  String get visitEvidenceUploaded => 'ተሰቅሏል';

  @override
  String get visitTime => 'ሰዓት';

  @override
  String get visitVisits => 'ጉብኝቶች';

  @override
  String get visitScheduled => 'የተያዘ';

  @override
  String get visitDueToday => 'ዛሬ የሚደርስ';

  @override
  String get visitCompleted => 'ተጠናቋል';

  @override
  String get todaysVisits => 'የዛሬ ጉብኝቶች';

  @override
  String get todaysVisitsHint => 'እቅድ ↔ ትክክለኛ የመከር መረጃ';

  @override
  String get priorityList => 'ቅድሚያ ዝርዝር';

  @override
  String get priorityListHint => 'ብድር · ከገበያ ጋር የተያያዙ ግብይቶች';

  @override
  String get visitNone => 'በዚህ ቀን ጉብኝት የለም።';

  @override
  String get visitOutcomeSubtitle => 'ጉብኝት · ሌሊሴ ጉደታ · ባኮ ቲቤ ቀበሌ · 24 ሰኔ 08:30';

  @override
  String get visitType => 'የጉብኝት አይነት';

  @override
  String get visitPurpose => 'የጉብኝት ዓላማ';

  @override
  String get visitPurposeValue => 'ምክር — የጤፍ ዝገት አያያዝ';

  @override
  String get farmerResponse => 'የገበሬ ምላሽ';

  @override
  String get farmerResponseValue => 'ተረድቷል — ይተገብራል';

  @override
  String get visitObserved => 'የታየው';

  @override
  String get visitObservedValue =>
      'በጤፍ ማሳው ~15% ላይ የዝገት እብጠቶች፤ ገበሬው ገና አልረጨም። የአፈር እርጥበት በቂ ነው።';

  @override
  String get visitAdvice => 'የተሰጠ ምክር';

  @override
  String get visitAdviceValue =>
      'ፕሮፒኮናዞልን በመለያ መጠን በ3 ቀናት ውስጥ ይጠቀሙ፤ መቀላቀል ታይቷል፤ በሚቀጥለው ወቅት የሚቋቋም ዝርያ ይመከራል።';

  @override
  String get visitInputs => 'የተመዘገቡ ግብዓቶች/እርምጃዎች';

  @override
  String get visitInputsValue => 'የፈንገስ መድኃኒት ምክር ተሰጥቷል · ማሳያ ተጠናቋል';

  @override
  String get visitNextNote => 'ማስታወሻ';

  @override
  String get visitNextDate => 'ቀን';

  @override
  String get visitNextTime => 'ሰዓት';

  @override
  String get visitObservedRequired => 'የታየውን ይግለጹ፤ ይህ የጉብኝቱ ውጤት ይሆናል።';

  @override
  String get visitNextWhenRequired => 'የቀጣዩ እርምጃ ቀን እና ሰዓት ይምረጡ።';

  @override
  String get visitAdvisoryQuestion => 'ጥያቄ';

  @override
  String get visitAdvisoryAnswer => 'መልስ';

  @override
  String get visitAdvisoryAdd => 'ጥያቄ ጨምር';

  @override
  String get visitAdvisoryRequired =>
      'በዚህ የምክር ጉብኝት ገበሬው የጠየቀውን ቢያንስ አንድ ጥያቄ ያክሉ።';

  @override
  String get visitEvidenceCategory => 'ምድብ';

  @override
  String get visitCategoryCrop => 'ሰብል';

  @override
  String get visitCategoryLand => 'መሬት';

  @override
  String get visitCategoryAnimal => 'እንስሳ';

  @override
  String get visitCategoryDocument => 'ሰነድ';

  @override
  String get visitNextAction => 'ቀጣይ እርምጃ';

  @override
  String get visitNextNone => 'የለም';

  @override
  String get visitNextFollowUp => 'ተከታይ ጉብኝት';

  @override
  String get visitNextTask => 'ተግባር';

  @override
  String get visitNext => 'ቀጣይ እርምጃ እና ቀን';

  @override
  String get visitNextValue => 'ተከታይ ጉብኝት · 12 ነሐሴ 2026';

  @override
  String get visitPhotos => 'ፎቶዎች/ማስረጃ (ቦታ የተመዘገበ)';

  @override
  String get visitUpload => 'ፋይል ይጫኑ PDF/ JPG/ PNG';

  @override
  String get visitSaveDraft => 'ረቂቅ ያስቀምጡ';

  @override
  String get visitSubmit => 'የጉብኝት ሪፖርት ያስገቡ';

  @override
  String get visitView => 'ይመልከቱ';

  @override
  String get visitReplace => 'ይተኩ';

  @override
  String get visitDiploma => 'በእፅዋት ሳይንስ ዲፕሎማ';

  @override
  String get visitDiplomaMeta => 'ጅማ ዩኒቨርሲቲ · የተሰጠው 12 ሐምሌ 2018';

  @override
  String get visitClimate => 'የአየር ንብረት-ብልህ ግብርና';

  @override
  String get visitClimateMeta => 'አግሪለርን · የተጠናቀቀው 03 ሰኔ 2026';

  @override
  String get visitIpm => 'የተቀናጀ ተባይ አያያዝ';

  @override
  String get visitIpmMeta => 'የኢትዮጵያ የግብርና ለውጥ ተቋም';

  @override
  String get visitsCompletedCount => 'ተጠናቋል';

  @override
  String get visitsPlannedWeek => 'በዚህ ሳምንት የታቀደ';

  @override
  String get visitsPlanned => 'የታቀደ';

  @override
  String get visitsMissed => 'ያመለጠ / የተቀየረ';

  @override
  String get visitsOnTime => 'በሰዓቱ የደረሰ መጠን';

  @override
  String get visitsAllDates => 'ሁሉም ቀናት';

  @override
  String get visitsForToday => 'ለዛሬ';

  @override
  String get visitsForAllDates => 'ለሁሉም ቀናት';

  @override
  String get visitsSearchHint => 'ስም፣ የገበሬ መታወቂያ፣ ስልክ ይፈልጉ...';

  @override
  String get visitsDownload => 'አውርድ';

  @override
  String visitsListTotal(int count) {
    return 'ጉብኝቶች $count በጠቅላላ';
  }

  @override
  String get visitsAdvanced => 'ተጨማሪ ማጣሪያ';

  @override
  String get visitsStart => 'ጀምር';

  @override
  String get visitsReschedule => 'ቀን ይቀይሩ';

  @override
  String get visitsCancel => 'ይሰርዙ';

  @override
  String get visitsEmpty => 'በዚህ ቀን ጉብኝት የለም';

  @override
  String get visitsFarmer => 'ገበሬ';

  @override
  String get visitsKebele => 'ቀበሌ';

  @override
  String get visitsPurpose => 'ዓላማ';

  @override
  String get visitsStatus => 'ሁኔታ';

  @override
  String get visitsDash => '—';

  @override
  String get planFieldVisit => 'የእርሻ ጉብኝት ያቅዱ';

  @override
  String get planFieldVisitHint => 'የእርሻ ጉብኝት ያቅዱ እና ገበሬውን ያሳውቁ';

  @override
  String get planFarmerName => 'ሌሊሴ ጉደታ';

  @override
  String get planFarmerMeta => 'FR-88466 · ባኮ ቲቤ፣ ባኮ';

  @override
  String get planChange => 'ቀይር';

  @override
  String get planVisitType => 'የጉብኝት አይነት*';

  @override
  String get planTypeAdvisory => 'ምክር';

  @override
  String get planTypeCrop => 'የሰብል ዳሰሳ';

  @override
  String get planTypeServices => 'አገልግሎቶች';

  @override
  String get planTypeFollow => 'ክትትል';

  @override
  String get planPurpose => 'ዓላማ*';

  @override
  String get planPurposeValue =>
      'የእቅድ ዙር የሰብል ዳሰሳ — የማሳ ወሰን እና የሰብል ክፍፍል ይመዝግቡ';

  @override
  String get planDate => 'ቀን*';

  @override
  String get planTime => 'ሰዓት*';

  @override
  String get planTimePast => 'ለዛሬ የአሁኑን ሰዓት ወይም ከዚያ በኋላ ይምረጡ።';

  @override
  String get planDuration => 'የቆይታ ጊዜ';

  @override
  String get planLocation => 'ቦታ';

  @override
  String get planLocationValue => 'አዲስ አበባ';

  @override
  String get planPriority => 'ቅድሚያ';

  @override
  String get planPriorityHigh => 'ከፍተኛ';

  @override
  String get planPriorityMedium => 'መካከለኛ';

  @override
  String get planPriorityLow => 'ዝቅተኛ';

  @override
  String get planAutoCompiled => 'ከገቡ የጉብኝት ውጤቶች በራስ ተጠናቅሯል';

  @override
  String get planCancel => 'ይሰርዙ';

  @override
  String get planVisitGathering => 'ጉብኝት / ስብሰባ ያቅዱ';

  @override
  String get planModeVisit => 'ጉብኝት ያቅዱ (እስከ 5)';

  @override
  String get planModeGathering => 'ስብሰባ (እስከ 20)';

  @override
  String get planGatheringTitle => 'ስብሰባ ያቅዱ';

  @override
  String get visitsLog => 'የጉብኝት መዝገብ';

  @override
  String dayVisitCount(int count) {
    return '$count ጉብኝቶች';
  }

  @override
  String get gatheringBadge => 'ስብሰባ';

  @override
  String get visitOverdue => 'ጊዜው ያለፈ';

  @override
  String get visitScheduledLabel => 'የታቀደ';

  @override
  String get visitDetailFailed => 'ጉብኝቱን መጫን አልተቻለም።';

  @override
  String get planInvitedFarmers => 'የተጋበዙ ገበሬዎች*';

  @override
  String get planFarmers => 'ገበሬዎች*';

  @override
  String get planGatheringName => 'ርዕስ*';

  @override
  String get planGatheringTitleHint => 'የስብሰባ ርዕስ ያስገቡ';

  @override
  String get planGatheringPurpose => 'ዓላማ/ግብ';

  @override
  String get planGatheringPurposeHint => 'የስብሰባውን ዓላማ ያስገቡ';

  @override
  String get planVenue => 'ቦታ*';

  @override
  String get planVenueHint => 'ቦታውን ያስገቡ';

  @override
  String get planLandmark => 'ምልክት';

  @override
  String get planLandmarkHint => 'ምልክት ያስገቡ';

  @override
  String get planLatitude => 'ኬክሮስ';

  @override
  String get planLatitudeHint => 'ኬክሮስ ያስገቡ';

  @override
  String get planLongitude => 'ኬንትሮስ';

  @override
  String get planLongitudeHint => 'ኬንትሮስ ያስገቡ';

  @override
  String get planLatLngBoth => 'ኬክሮስ እና ኬንትሮስ ሁለቱንም ያስገቡ፣ ወይም ሁለቱንም ባዶ ይተዉ።';

  @override
  String get planEmptyNa => 'NA';

  @override
  String get planRemove => 'አስወግድ';

  @override
  String get planGatheringAction => 'ስብሰባ ያቅዱ';

  @override
  String get gatheringPlannedTitle => 'ስብሰባ ታቅዷል';

  @override
  String get gatheringTime => 'ጊዜ';

  @override
  String get gatheringVenue => 'ቦታ';

  @override
  String get gatheringStatus => 'ሁኔታ';

  @override
  String gatheringAttendees(int count) {
    return 'ተሳታፊዎች ($count)';
  }

  @override
  String gatheringSmsStatus(String status) {
    return 'SMS $status';
  }

  @override
  String get gatheringMarkCompleted => 'እንደተጠናቀቀ ምልክት አድርግ';

  @override
  String get gatheringDetailFailed => 'ስብሰባውን መጫን አልተቻለም።';

  @override
  String get planSearchFarmers => 'ስም፣ ስልክ፣ ቀበሌ ይፈልጉ...';

  @override
  String get planSearchAction => 'ፈልግ';

  @override
  String get planTickFarmers =>
      'የሚጎበኙትን ገበሬዎች ምልክት ያድርጉ። የቡድን ጉብኝት ለማቀድ ከአንድ በላይ ይምረጡ።';

  @override
  String get planBatchTypeHint =>
      'ከታች ያለው የጉብኝት አይነት ለእያንዳንዱ ገበሬ አንድ ነው። ቀን፣ ሰዓት፣ ቆይታ፣ ዓላማ እና ቦታ በእያንዳንዱ ገበሬ ላይ ይቀመጣሉ።';

  @override
  String get planTypeCropSurvey => 'የሰብል ዳሰሳ';

  @override
  String get planTypeLivestock => 'የእንስሳት ዳሰሳ';

  @override
  String get planPurposeObjective => 'ዓላማ / ግብ *';

  @override
  String get planPurposeHint => 'የጉብኝቱን ዓላማ ያስገቡ';

  @override
  String get planTodayOrLater => 'ዛሬ ወይም በኋላ።';

  @override
  String get planPriorityReason => 'የቅድሚያ ምክንያት';

  @override
  String get planPriorityReasonHint => 'ለምሳሌ በ 4 ቀናት ዘግይቷል';

  @override
  String get planPlotReference => 'የመሬት ማጣቀሻ';

  @override
  String get planFromPlots => 'ከገበሬው የተመዘገቡ መሬቶች';

  @override
  String get planNoGps => 'ይህ መሬት በመሬት መዝገቡ ውስጥ GPS የለውም';

  @override
  String get planFromPickedPlot => 'ከተመረጠው መሬት';

  @override
  String get planNoPlots => 'የተመዘገበ መሬት የለም';

  @override
  String get planNoPlotBlocked =>
      'ይህ ገበሬ የተመዘገበ መሬት የለውም፣ ስለዚህ ጉብኝት ሊታቀድ አይችልም።';

  @override
  String get planNotifySms => 'ገበሬውን በኤስኤምኤስ ያሳውቁ';

  @override
  String get planSelectPlot => 'መሬት ይምረጡ';

  @override
  String get planSelectedMark => 'ተመርጧል ✓';

  @override
  String planHaHeads(String hectares, int heads) {
    return '$hectares ሄክታር · — $heads ራሶች';
  }

  @override
  String planSelectedCount(int count, int limit) {
    return '$count ከ $limit ተመርጧል · እስከ $limit ገበሬዎች መምረጥ ይችላሉ';
  }

  @override
  String get activityReport => 'የእንቅስቃሴ ሪፖርት — 2026-W45';

  @override
  String get activityLog => 'የእንቅስቃሴ መዝገብ';

  @override
  String get exportReport => 'ሪፖርት ላክ';

  @override
  String get visitsCompletedStat => 'የተጠናቀቁ ጉብኝቶች';

  @override
  String get farmersReached => 'የተደረሱ ገበሬዎች';

  @override
  String get advisoriesIssued => 'የተሰጡ ምክሮች';

  @override
  String get issuesRaised => 'የተነሱ ጉዳዮች';

  @override
  String get followUps => 'ክትትሎች';

  @override
  String get visitPlannedTitle => 'ጉብኝት ታቅዷል';

  @override
  String get draftSavedTitle => 'ረቂቅ ተቀምጧል';

  @override
  String get visitSavedBody => 'ጉብኝቱ ተቀምጧል። ገበሬው በኤስኤምኤስ ይሳወቃል።';

  @override
  String visitPlannedBody(
    String type,
    String farmer,
    String date,
    String time,
    String id,
  ) {
    return '$type ጉብኝት ከ$farmer ጋር በ$date በ$time እንደ $id ተቀምጧል። ገበሬው በኤስኤምኤስ ይሳወቃል።';
  }

  @override
  String visitPlannedBodyNoId(
    String type,
    String farmer,
    String date,
    String time,
  ) {
    return '$type ጉብኝት ከ$farmer ጋር በ$date በ$time ተቀምጧል። ገበሬው በኤስኤምኤስ ይሳወቃል።';
  }

  @override
  String get planLocationCodesMissing =>
      'የዚህ ገበሬ የአካባቢ ኮዶች ጠፍተዋል፣ ስለዚህ ጉብኝቱ ሊታቀድ አይችልም።';

  @override
  String get exportCsv => 'የCSV ፋይል (.csv)';

  @override
  String get exportPdf => 'የPDF ሰነድ (.pdf)';

  @override
  String get exportExcel => 'የኤክሴል ሰንጠረዥ (.xlsx)';

  @override
  String get exportAction => 'ላክ';

  @override
  String get todaysVisitsScreen => 'የዛሬ ጉብኝቶች';

  @override
  String get todaysVisitsArranged => 'ከገበሬዎች ጋር ለሰኞ 24 ሰኔ ያዘጋጇቸው ጉብኝቶች';

  @override
  String todaysVisitsFor(String day) {
    return 'ከገበሬዎች ጋር ለ$day ያዘጋጇቸው ጉብኝቶች';
  }

  @override
  String get todaysVisitLocations => 'የዛሬ የጉብኝት ቦታዎች';

  @override
  String todaysVisitOrder(int count, String day) {
    return '$count ጉብኝቶች · $day · በየዘረጋችሁት ቅደም ተከተል';
  }

  @override
  String get visitsNotConfirmed => 'ገና አልተረጋገጠም';

  @override
  String get viewVisitLocations => 'የጉብኝት ቦታዎችን ይመልከቱ';

  @override
  String get visitsArrangeNote =>
      'ጉብኝቶችን ከገበሬዎች መገኘት ጋር በቀጥታ ያዘጋጃሉ እና ይደራጃሉ - መተግበሪያው መንገድ አይመድብም ወይም አያመቻችም።';

  @override
  String plannedArrival(String time) {
    return 'የታቀደ መድረሻ · $time';
  }

  @override
  String get confirmedMorning => 'ተረጋግጧል · 8:00 ጠዋት';

  @override
  String get confirmedAfternoon => 'ተረጋግጧል · ከ2 ሰዓት በኋላ';

  @override
  String get tentativeSms => 'ጊዜያዊ · በኤስኤምኤስ ያረጋግጡ';

  @override
  String get visitCompletedLabel => 'ተጠናቋል';

  @override
  String get startVisitFarmer => 'ጉብኝት ጀምር · አበበ ከበደ';

  @override
  String get openInMaps => 'በካርታ ክፈት';

  @override
  String get visitPlaceBako => 'ባኮ ቲቤ፣ ባኮ ቲቤ';

  @override
  String get farmerBontu => 'ቦንቱ ሮባ';

  @override
  String get farmerChaltu => 'ቻልቱ ዲንኬሳ';

  @override
  String get farmerAbebe => 'አበበ ከበደ';

  @override
  String get farmerTadesse => 'ታደሰ አለሙ';

  @override
  String get priorityListScreen => 'ቅድሚያ ዝርዝር';

  @override
  String get priorityListDetail => 'ወሳኝ ጉዳይ የተመዘገበባቸው ገበሬዎች';

  @override
  String get prioritySchedule => 'ቀጠሮ';

  @override
  String get issueArmyworm => 'የሰራዊት ትል ወረርሽኝ';

  @override
  String get issueSalinity => 'የአፈር ጨዋማነት ምርመራ';

  @override
  String get issueIrrigation => 'የመስኖ ኦዲት';

  @override
  String get issueFertilizer => 'የማዳበሪያ አቅርቦት መዘግየት';

  @override
  String get syncAwaiting => 'ማመሳሰል በመጠበቅ ላይ';

  @override
  String get syncConflictsLabel => 'ግጭቶች';

  @override
  String get syncConflict => 'ግጭት';

  @override
  String get syncFailedLabel => 'አልተሳካም';

  @override
  String get syncDeviceStorage => 'የመሣሪያ ማከማቻ';

  @override
  String get syncStorageValue => '71%';

  @override
  String get syncDeviceQueue => 'የመሣሪያ ማመሳሰል ወረፋ';

  @override
  String get syncDeviceQueueHint => 'በዚህ መሣሪያ የተያዘ እና ወደ አገልጋዩ ያልደረሰ ሁሉ';

  @override
  String get syncSearchHint => 'እዚህ ይፈልጉ';

  @override
  String get syncAction => 'አመሳስል';

  @override
  String get syncFarmerUpdate => 'የገበሬ ማዘመኛ';

  @override
  String get syncFarmerDetail => 'አበበ ከበደ · abebe-kebede';

  @override
  String get syncVisitOutcome => 'የጉብኝት ውጤት';

  @override
  String get syncVisitDetail => 'ጉብኝት 16 መስከረም · ቻልቱ ዲንኬሳ';

  @override
  String get syncSurveyResponse => 'የዳሰሳ ምላሽ';

  @override
  String get syncSurveyDetail => 'የመኸር እርካታ · chaltu-dink';

  @override
  String get syncGrievanceItem => 'ቅሬታ';

  @override
  String get syncGrievanceDetail => 'በትግስት ወርቁ ስም';

  @override
  String get syncAwaitingCount => '4';

  @override
  String get syncConflictCountValue => '1';

  @override
  String get syncFailedCountValue => '1';

  @override
  String get farmersAssignments => 'ምደባዎች';

  @override
  String get farmersAdd => 'አዲስ ገበሬ ጨምር';

  @override
  String get farmersSearchHint => 'ስም፣ የገበሬ መታወቂያ፣ ስልክ ይፈልጉ ...';

  @override
  String get farmersPlanGathering => 'ጉብኝት / ስብሰባ ያቅዱ';

  @override
  String farmersPlanGatheringCount(int count) {
    return 'ጉብኝት / ስብሰባ ያቅዱ ($count)';
  }

  @override
  String farmersAddModel(int count) {
    return 'ወደ ሞዴል ገበሬዎች ጨምር ($count)';
  }

  @override
  String get farmersAddModelTitle => 'ወደ ሞዴል ገበሬዎች ጨምር';

  @override
  String get farmersSelectedOne => '1 ገበሬ ተመርጧል';

  @override
  String farmersSelectedMany(int count) {
    return '$count ገበሬዎች ተመርጠዋል';
  }

  @override
  String get farmersPackageRecord =>
      'የገበሬው ቀበሌ፣ ወረዳ፣ ዞን እና ክልል ከገበሬ መዝገብ ይወሰዳሉ።';

  @override
  String get farmersLand => 'መሬት';

  @override
  String get farmersPlots => 'እርሻዎች';

  @override
  String get farmersApprovedDate => 'የጸደቀበት ቀን';

  @override
  String get farmersAction => 'እርምጃ';

  @override
  String get farmersView => 'ይመልከቱ';

  @override
  String get farmersEmptyTitle => 'በአካባቢዎ ገበሬ የለም';

  @override
  String get farmersEmptyBody => 'በስልጣንዎ ውስጥ የጸደቁ ገበሬዎች እዚህ ይታያሉ።';

  @override
  String get farmersPlannedWeek => 'በዚህ ሳምንት የታቀዱ';

  @override
  String get farmersCompleted => 'የተጠናቀቁ';

  @override
  String get farmersMissed => 'ያመለጡ / የተቀየሩ';

  @override
  String get farmersOnTime => 'በሰዓቱ የተጠናቀቀ';

  @override
  String get farmersPlanned => 'የታቀደ';

  @override
  String get farmersCancelled => 'ተሰርዟል';

  @override
  String get farmersCouldNotLoad => 'ይህን ዝርዝር መጫን አልተቻለም';

  @override
  String get farmersCouldNotLoadBody =>
      'አገልግሎቱ ምላሽ አልሰጠም። እንደገና ይሞክሩ ወይም የማመሳሰል ወረፋውን ይመልከቱ።';

  @override
  String get farmersRetry => 'እንደገና ሞክር';

  @override
  String get farmersMyKebele => 'የእኔ ቀበሌ';

  @override
  String get farmersLinked => 'የተያያዙ ገበሬዎች';

  @override
  String get farmersEffective => 'የጀመረበት ቀን';

  @override
  String get farmersAssignedBy => 'የመደበው';

  @override
  String get farmersDash => '-';

  @override
  String farmersWoredaLine(String code) {
    return '$code ወረዳ';
  }

  @override
  String get farmersNoneAssignedYet => 'እስካሁን ለእርስዎ የተመደበ ገበሬ የለም';

  @override
  String get farmersNoFarmers => 'ምንም ገበሬ አልተመደበም';

  @override
  String get farmersWoredaSupervisor => 'የወረዳ ተቆጣጣሪ';

  @override
  String get farmersAssignedEmpty => '—';

  @override
  String get farmersAssignmentHeading => 'ከተቆጣጣሪ የተሰጠኝ ምደባ';

  @override
  String get farmersAssignmentSearch => 'ወኪል፣ DA-ID፣ ወረዳ ይፈልጉ ...';

  @override
  String get farmersAssignedToMe => 'ለእኔ የተመደቡ ገበሬዎች';

  @override
  String get farmersSerial => 'ተ.ቁ.';

  @override
  String farmersAssignedCount(int count) {
    return '$count ተመድበዋል';
  }

  @override
  String get farmersAssignedSearch => 'የገበሬ መታወቂያ፣ ስም፣ የመደበው ሰው ይፈልጉ...';

  @override
  String farmersShowing(int from, int to, int total) {
    return '$total ገበሬዎች ውስጥ $from–$to በማሳየት ላይ';
  }

  @override
  String get farmersAgentAssignment => 'የወኪል ምደባ';

  @override
  String get farmersAgentAssignmentTitle => 'የወኪል ምደባ';

  @override
  String get farmersAssignFarmer => '+ ገበሬ መድብ';

  @override
  String get farmersAssignKebele => '+ ቀበሌ መድብ';

  @override
  String get farmersKebeleTab => 'የቀበሌ ምደባ';

  @override
  String get farmersFarmerTab => 'የገበሬ ምደባ';

  @override
  String get farmersActive => 'ንቁ';

  @override
  String get farmersKebeleAssigned => 'የተመደበ ቀበሌ';

  @override
  String get farmersFarmerAssigned => 'የተመደበ ገበሬ';

  @override
  String get farmersEffectiveDate => 'የሚጀምርበት ቀን';

  @override
  String get farmersFarmerCount => 'የገበሬ ብዛት';

  @override
  String get farmersAssignmentId => 'ምደባ';

  @override
  String get farmersAssignedOn => 'የተመደበበት ቀን';

  @override
  String get farmersAssignKebeleTitle => 'ቀበሌ መድብ';

  @override
  String get farmersAssignKebeleHint => 'የመስክ ጉብኝት ያቅዱ እና ገበሬውን ያሳውቁ';

  @override
  String get farmersAssignFarmerTitle => 'ገበሬ መድብ';

  @override
  String get farmersAssignFarmerHint => 'ገበሬውን እና ወኪሉን ይምረጡ';

  @override
  String get farmersRegion => 'ክልል';

  @override
  String get farmersZone => 'ዞን';

  @override
  String get farmersAgent => 'ወኪል';

  @override
  String get farmersFarmer => 'ገበሬ';

  @override
  String get farmersReason => 'ምክንያት';

  @override
  String get farmersValidateCommit => 'አረጋግጥ እና አስገባ';

  @override
  String get farmersAssignCancel => 'ይቅር';

  @override
  String get farmersAssignRequired => 'ሁሉንም አስፈላጊ መስኮች ይሙሉ።';

  @override
  String get farmersAssignmentSaved => 'ምደባው ተልኳል';

  @override
  String get farmersApprovals => 'ማጽደቂያዎች';

  @override
  String get farmersAwaitingVerification => 'ማረጋገጫ በመጠበቅ ላይ';

  @override
  String get farmersApproved => 'ጸድቋል';

  @override
  String get farmersRejected => 'ተቀባይነት አላገኘም';

  @override
  String get farmersSelfInitiated => 'በራስ የተጀመረ';

  @override
  String get farmersSubmittedData => 'የገባ መረጃ';

  @override
  String get farmersAgentUser => 'የወኪል ተጠቃሚ';

  @override
  String get farmersGeofence => 'ጂኦፌንስ';

  @override
  String get farmersNotChecked => 'አልተረጋገጠም';

  @override
  String get farmersWorkflowState => 'የስራ ሂደት';

  @override
  String get farmersPending => 'በመጠባበቅ ላይ';

  @override
  String get farmersAuditTrail => 'የኦዲት መዝገብ';

  @override
  String get farmersSubmitted => 'ገብቷል';

  @override
  String get farmersWaitingApproval => 'ማጽደቅ በመጠበቅ ላይ';

  @override
  String get farmersReviewerNote => 'የገምጋሚ አስተያየት';

  @override
  String get farmersRemarkHint => 'አስተያየት ያክሉ (በምደባው ላይ ይቀመጣል)...';

  @override
  String get farmersApprove => 'አጽድቅ';

  @override
  String get farmersReject => 'ውድቅ አድርግ';

  @override
  String get farmersKebeleAssignment => 'የቀበሌ ምደባ';

  @override
  String get farmersRecentAssignmentActivity => 'የቅርብ ጊዜ የምደባ እንቅስቃሴ';

  @override
  String farmersAssignedToYou(String name) {
    return '$name ለእርስዎ ተመድበዋል';
  }

  @override
  String farmersKebeleAssignedToYou(String kebele) {
    return '$kebele ቀበሌ ለእርስዎ ተመድቧል';
  }

  @override
  String farmersSubmittedBy(String name, String id) {
    return 'የላከው $name (የወኪል መታወቂያ: $id)';
  }

  @override
  String get farmersAdvancedFilters => 'የላቀ ማጣሪያ';

  @override
  String get farmersDaId => 'DA-ID';

  @override
  String get farmersWoreda => 'ወረዳ';

  @override
  String get farmersKebele => 'ቀበሌ';

  @override
  String get farmersFarmers => 'ገበሬዎች';

  @override
  String farmersSince(String date) {
    return 'ከ $date ጀምሮ';
  }

  @override
  String get farmersStartTitle => 'ጉብኝት ጀምር';

  @override
  String get farmersStartBody =>
      'ጉብኝት መጀመር በእርሻው ላይ መግባትዎን ይመዘግባል። የመድረሻ ሰዓት እና ቦታ ከጉብኝቱ ጋር ይቀመጣሉ።';

  @override
  String get farmersArrival => 'የመድረሻ ሰዓት';

  @override
  String get farmersArrivalValue => '05:08 ከሰዓት';

  @override
  String get farmersGps => 'የጂፒኤስ ቦታ';

  @override
  String get farmersGpsValue => 'XXXX';

  @override
  String get farmersVisitLabel => 'ጉብኝት';

  @override
  String get farmersCheckIn => 'ይግቡ';

  @override
  String farmersPresent(String id) {
    return 'በእርሻው ላይ ነኝ እና $id ለዚህ ጉብኝት ተገኝቷል።';
  }

  @override
  String farmersPlannedOn(String id) {
    return '$id · የታቀደ ኅዳር 05፣ 2026';
  }

  @override
  String get farmersVisitWhen => 'ኅዳር 05፣ 2026';

  @override
  String get farmersVisitClock => '11:30';

  @override
  String get visitsToday => 'ዛሬ';

  @override
  String get farmersInProgress => 'በሂደት ላይ';

  @override
  String get farmersMissedStatus => 'ያመለጠ';

  @override
  String get farmersLogOutcome => 'ውጤት ይመዝግቡ';

  @override
  String farmersVisitsTotal(int count) {
    return 'ጉብኝቶች $count ጠቅላላ';
  }

  @override
  String get farmersAnyDate => 'ማንኛውም ቀን';

  @override
  String get visitDetailsTitle => 'የጉብኝት ዝርዝር';

  @override
  String get visitInformation => 'የጉብኝት መረጃ';

  @override
  String get visitIdLabel => 'የጉብኝት መለያ';

  @override
  String get visitAgent => 'ወኪል';

  @override
  String get visitWhen => 'ቀን እና ሰዓት';

  @override
  String get visitPlot => 'የእርሻ ማጣቀሻ';

  @override
  String get visitDuration => 'የሚገመተው ቆይታ';

  @override
  String get visitTimeline => 'የሁኔታ ታሪክ';

  @override
  String get visitEvidence => 'ማስረጃ';

  @override
  String get visitDetailPurpose => 'ዓላማ';

  @override
  String get visitLocation => 'አካባቢ (ላት, ሎንግ)';

  @override
  String visitFarmerPlace(String place) {
    return 'ገበሬ : $place ቀበሌ';
  }

  @override
  String visitMinutes(int count) {
    return '$count ደቂቃ';
  }

  @override
  String visitGeoTag(String lat, String lng) {
    return 'ጂኦ-ታግ $lat, $lng';
  }

  @override
  String get rescheduleSelect => 'ምክንያት ይምረጡ';

  @override
  String get beneficiariesAdd => 'ሞዴል ገበሬ ጨምር';

  @override
  String get beneficiariesAddSubtitle => 'ገበሬዎችን ከዝርዝርዎ ወደ ጥቅል ያገናኙ';

  @override
  String get beneficiariesEmptyTitle => 'ከተመረጡት ማጣሪያዎች ጋር የሚዛመድ ገበሬ የለም';

  @override
  String get beneficiariesEmptyBody => 'ማጣሪያ ያጥፉ ወይም ሌላ ፍለጋ ይሞክሩ።';

  @override
  String beneficiariesRule(String crops) {
    return 'primary crop =${crops}AND land>0.5 ha';
  }

  @override
  String get beneficiariesSubsidyTitle => 'ጥቅል 1';

  @override
  String get beneficiariesSubsidyBody => 'የእርሻ ሚኒስቴር የግብአት ቫውቸር 2026/27';

  @override
  String get beneficiariesPackageCrops => 'ጤፍ፣ ስንዴ';

  @override
  String get beneficiariesPackageKebeles => 'ገዶ፣ አደአ';

  @override
  String beneficiariesSubsidyRule(String crops) {
    return 'ዋና ሰብል ∈ $crops እና መሬት ≥ 0.5 ሄ';
  }

  @override
  String get beneficiariesSubsidyCount => '142';

  @override
  String get beneficiariesCreditTitle => 'ጥቅል 2';

  @override
  String get beneficiariesCreditBody => 'የብድር ተደራሽነት (አጋር ባንኮች)';

  @override
  String get beneficiariesCreditRule => 'ፋይዳ የተረጋገጠ እና ክፍት የብድር ማመልከቻ የለም';

  @override
  String get beneficiariesCreditCount => '123';

  @override
  String get beneficiariesDroughtTitle => 'ጥቅል 3';

  @override
  String get beneficiariesDroughtBody => 'የአደጋ ጊዜ ዘር ስርጭት';

  @override
  String beneficiariesDroughtRule(String kebeles) {
    return 'ቀበሌ ∈ $kebeles';
  }

  @override
  String get beneficiariesDroughtCount => '118';

  @override
  String get beneficiariesWomenTitle => 'ጥቅል 4';

  @override
  String get beneficiariesWomenBody => 'የኑሮ ድጋፍ (ATI)';

  @override
  String get beneficiariesWomenRule => 'የቤተሰብ ራስ = ሴት';

  @override
  String get beneficiariesWomenCount => '64';

  @override
  String get beneficiariesFarmer => 'ገበሬዎች';

  @override
  String get beneficiariesFarmerField => 'ገበሬ';

  @override
  String get beneficiariesClickToFilter => 'ለማጣራት ይጫኑ';

  @override
  String get beneficiariesFilterActive => 'ማጣሪያ ንቁ ነው';

  @override
  String get beneficiariesSelected => 'ተመርጧል';

  @override
  String get beneficiariesAllFarmersFilter => 'ሁሉም ገበሬዎች';

  @override
  String get beneficiariesAllPackages => 'ሁሉም ጥቅሎች';

  @override
  String get beneficiariesViewCriteria => 'መስፈርቶችን ይመልከቱ';

  @override
  String get beneficiariesNoDescription => 'የጥቅል መግለጫ የለም';

  @override
  String get beneficiariesNoPackageInfo => 'የጥቅል መረጃ አልተሰጠም';

  @override
  String get beneficiariesCriteriaTitle => 'የብቁነት መስፈርቶች';

  @override
  String get beneficiariesNoCriteria =>
      'ይህ ጥቅል እስካሁን የብቁነት መስፈርት የለውም።\nገበሬዎች ከመጨመራቸው በፊት አስተዳዳሪ መጨመር አለበት።';

  @override
  String get beneficiariesSelectFarmers => 'ገበሬዎችን ይምረጡ';

  @override
  String get beneficiariesSelectAll => 'ሁሉንም ይምረጡ';

  @override
  String get beneficiariesClearAll => 'ሁሉንም አጽዳ';

  @override
  String get beneficiariesApply => 'ተግብር';

  @override
  String get beneficiariesLinked => 'የተገናኘ';

  @override
  String get beneficiariesAddedBy => 'የጨመረው';

  @override
  String get beneficiariesAllFarmers => 'ሁሉም ገበሬዎች';

  @override
  String beneficiariesFarmersChosen(int count) {
    return '$count ገበሬዎች ተመርጠዋል';
  }

  @override
  String get beneficiariesFarmerHint =>
      'እዚህ የሚታዩት ከእርስዎ ጋር የተገናኙ ገበሬዎች ብቻ ናቸው (የገበሬ መዝገብ የመዝገቦቹ ምንጭ ነው)።';

  @override
  String get beneficiariesSegment => 'ጥቅል';

  @override
  String get beneficiariesSelectSegment => 'ከዝርዝር ይምረጡ';

  @override
  String get beneficiariesSegmentHint => 'አባልነት ከምዝገባ በፊት በጥቅሉ ህግ ይረጋገጣል።';

  @override
  String get beneficiariesAddAction => 'ጨምር';

  @override
  String get beneficiariesConfirmEligibility => 'ብቁነትን ያረጋግጡ';

  @override
  String beneficiariesFarmerOf(String package, int index, int total) {
    return '$package · ገበሬ $index ከ $total';
  }

  @override
  String get beneficiariesTickCriteria =>
      'ይህ ገበሬ የሚያሟላውን እያንዳንዱን መስፈርት ምልክት ያድርጉ:';

  @override
  String get beneficiariesConfirmAndAdd => 'አረጋግጥ እና ጨምር';

  @override
  String get beneficiariesPendingStatus => 'ማረጋገጫ በመጠባበቅ ላይ';

  @override
  String get beneficiariesLinkedJustNow => 'አሁን';

  @override
  String get farmerProfileBar => 'የገበሬ መገለጫ';

  @override
  String farmerProfileTitle(String name) {
    return 'የገበሬ መገለጫ - $name';
  }

  @override
  String get farmerProfileActive => 'ንቁ';

  @override
  String get farmerProfileSource => 'ከገበሬ መዝገብ የተወሰደ · ለንባብ ብቻ';

  @override
  String get farmerProfileEmailNa => 'የለም';

  @override
  String get farmerProfilePlanVisitBody => 'የመስክ ጉብኝት ያቅዱ';

  @override
  String get farmerProfileServices => 'አገልግሎቶች';

  @override
  String get farmerProfileServicesBody => 'የብድር ማመልከቻዎች';

  @override
  String get farmerServicesIntro =>
      'ከአጋር ባንክ ጋር ያሉ የገበሬው የብድር ማመልከቻዎች። ግምገማ እና ፈቃድ በባንኩ ይከናወናሉ፤ ይህ እይታ ሁኔታቸውን ያሳያል።';

  @override
  String farmerServicesTitle(String name) {
    return 'አገልግሎቶች - $name';
  }

  @override
  String get farmerServicesEmptyTitle => 'ለዚህ ገበሬ እስካሁን የብድር ማመልከቻ የለም';

  @override
  String get farmerServicesEmptyBody =>
      'አጋር ባንኩ ለዚህ ገበሬ የሚቀበላቸው ማመልከቻዎች እዚህ ይታያሉ።';

  @override
  String get farmerServicesCredit => 'የብድር ማመልከቻዎች';

  @override
  String farmerServicesCount(int count, String id) {
    return '$count ለ $id';
  }

  @override
  String get farmerServicesNew => '+ አዲስ የብድር ማመልከቻ';

  @override
  String get farmerServicesProduct => 'ምርት';

  @override
  String get farmerServicesAmount => 'መጠን';

  @override
  String get farmerServicesBank => 'ባንክ';

  @override
  String farmerServicesApplication(String id) {
    return 'ማመልከቻ $id';
  }

  @override
  String get farmerServicesApplicant => 'አመልካች';

  @override
  String get farmerServicesStatus => 'ሁኔታ';

  @override
  String get farmerServicesStage => 'ደረጃ';

  @override
  String get farmerServicesWoreda => 'ወረዳ';

  @override
  String get farmerServicesKebele => 'ቀበሌ';

  @override
  String get farmerServicesSupportingDoc => 'ደጋፊ ሰነድ';

  @override
  String get farmerServicesMore => 'ተጨማሪ ዝርዝር';

  @override
  String get farmerServicesMobile => 'ሞባይል';

  @override
  String get farmerServicesGender => 'ጾታ';

  @override
  String get farmerServicesLandSize => 'የመሬት መጠን';

  @override
  String get farmerServicesMainCrop => 'ዋና ሰብል';

  @override
  String get farmerServicesRepayment => 'የመክፈያ ጊዜ';

  @override
  String get farmerServicesInterest => 'የወለድ መጠን';

  @override
  String get farmerServicesSubmittedOn => 'የገባበት ቀን';

  @override
  String get farmerServicesLead => 'የመሪ ብድር መረጃ';

  @override
  String get farmerServicesLoanType => 'የብድር ዓይነት';

  @override
  String get farmerServicesPurpose => 'ዓላማ';

  @override
  String get farmerServicesStatusDocument => 'የሰነድ ማረጋገጫ';

  @override
  String get farmerServicesStatusDisbursement => 'ክፍያ';

  @override
  String get farmerServicesStatusClosed => 'ተዘግቷል';

  @override
  String get farmerProfileRaiseBody => 'በቅሬታ አገልግሎት';

  @override
  String get farmerProfileRequestUpdate => 'ማሻሻያ ይጠይቁ';

  @override
  String get farmerProfileRequestUpdateBody => 'ወደ ወረዳ ይላካል';

  @override
  String get farmerProfileConsent => 'ስምምነት';

  @override
  String get farmerProfileConsentBody => 'ይመልከቱ ወይም ያንሱ';

  @override
  String get farmerProfileTotalPlots => 'ጠቅላላ እርሻዎች';

  @override
  String get farmerProfileTotalLand => 'ጠቅላላ መሬት';

  @override
  String get farmerProfileVisits => 'ጉብኝቶች';

  @override
  String get farmerProfileLastVisit => 'የመጨረሻ ጉብኝት';

  @override
  String farmerProfileLandValue(String area) {
    return '$area ሄክታር';
  }

  @override
  String farmerProfilePending(int count) {
    return '$count ማሻሻያዎች በመጠባበቅ ላይ';
  }

  @override
  String get farmerProfileHoldings => 'ይዞታዎች';

  @override
  String get farmerProfileCropSown => 'የሰብል ዝርዝር';

  @override
  String get farmerProfileLivestock => 'የከብት ዝርዝር';

  @override
  String get farmerProfileVisitHistory => 'የጉብኝት ታሪክ';

  @override
  String get farmerProfileDocuments => 'ሰነዶች';

  @override
  String get farmerProfileAdvisory => 'ምክር';

  @override
  String get farmerProfileHoldingsTitle => 'ይዞታዎች እና እርሻዎች';

  @override
  String get farmerProfileNoPlots => 'በገበሬ መዝገብ ላይ የተመዘገበ እርሻ የለም።';

  @override
  String get farmerProfilePlot => 'እርሻ';

  @override
  String get farmerProfileLandUse => 'የመሬት አጠቃቀም';

  @override
  String get farmerProfileArea => 'ስፋት';

  @override
  String get farmerProfileSoil => 'የአፈር ለምነት';

  @override
  String get farmerProfileKebele => 'ቀበሌ';

  @override
  String get farmerProfileOwnership => 'ባለቤትነት';

  @override
  String get farmerProfileCropSownTab => 'የተዘራ ሰብል';

  @override
  String get farmerProfilePlanning => 'እቅድ';

  @override
  String get farmerProfileCultivation => 'እርሻ / የመሬት ዝግጅት';

  @override
  String get farmerProfileSowing => 'መዝራት';

  @override
  String get farmerProfileHarvest => 'መከር';

  @override
  String get farmerProfileIdentity => 'የገበሬ ማንነት';

  @override
  String get farmerProfileFarmerId => 'የገበሬ መታወቂያ';

  @override
  String get farmerProfileFarmerName => 'የገበሬ ስም';

  @override
  String get farmerProfileFayda => 'የፋይዳ መታወቂያ (FAN)';

  @override
  String get farmerProfileCropYear => 'የሰብል ዓመት';

  @override
  String get farmerProfileSeason => 'የምርት ወቅት';

  @override
  String get farmerProfileAddress => 'አድራሻ / ቦታ';

  @override
  String get farmerProfileHierarchy => 'የቦታ ተዋረድ';

  @override
  String get farmerProfileLatitude => 'ጂኦ ኬክሮስ';

  @override
  String get farmerProfileNoAdvisoryTitle => 'እስካሁን የምክር ጥያቄ የለም';

  @override
  String get farmerProfileNoAdvisoryBody =>
      'ጉብኝት ያቅዱ እና የምክር ጉብኝት አይነት ይምረጡ የገበሬውን ጥያቄ እና መልስዎን ለመመዝገብ።';

  @override
  String get farmerProfileNoDocuments => 'ሰነድ የለም';

  @override
  String get farmerProfileNoCrops => 'ለዚህ ገበሬ እስካሁን ሰብል አልተመዘገበም።';

  @override
  String get farmerProfileLongitude => 'ጂኦ ሎንግቲዩድ';

  @override
  String get farmerProfileNoLivestockTitle => 'የተመዘገበ ከብት የለም';

  @override
  String farmerProfileNoLivestockBody(String id) {
    return 'መዝገቡ ለ $id የከብት ማስረከቢያ ወይም መዝገብ አልመለሰም። የቀረበ የከብት ጥናት እዚህ ይታያል።';
  }

  @override
  String get farmerProfileLivestockRecord => 'የከብት መዝገብ';

  @override
  String get farmerProfileLivestockId => 'የማመልከቻ ማጣቀሻ';

  @override
  String get farmerProfileStatus => 'ሁኔታ';

  @override
  String get farmerProfileNoRecords => 'መዝገብ የለም';

  @override
  String get farmerProfileHeadCount => 'የቁጥር ብዛት (በሕይወት)';

  @override
  String get farmerProfileSurveyPersonnel => 'የጥናት ሰራተኞች';

  @override
  String get farmerProfileDaName => 'የልማት ወኪል ስም';

  @override
  String get farmerProfileDaMobile => 'የልማት ወኪል ሞባይል';

  @override
  String get farmerProfileSupervisor => 'የተቆጣጣሪ ስም';

  @override
  String get farmerProfileSupervisorMobile => 'የተቆጣጣሪ ሞባይል';

  @override
  String get farmerProfileLocation => 'ቦታ';

  @override
  String get farmerProfileZone => 'ዞን';

  @override
  String get farmerProfileWoreda => 'ወረዳ';

  @override
  String get farmerProfileTabFarmer => 'ገበሬ';

  @override
  String get farmerProfileTabLivestock => 'ከብት';

  @override
  String get farmerProfileTabHealth => 'ጤና እና ክትባት';

  @override
  String get farmerProfileTabBreeding => 'መራባት እና ወሳኝ ክስተቶች';

  @override
  String get farmerProfileTabImports => 'ማስመጣት እና ኦዲት';

  @override
  String get farmerProfileImportsUnavailable => 'የከብት ኤፒአይ ይህን ገና አያቀርብም።';

  @override
  String get farmerProfileVisitHistoryTitle => 'የጉብኝት ታሪክ';

  @override
  String get farmerProfileNoVisits => 'ከዚህ ገበሬ ጋር እስካሁን ጉብኝት የለም።';

  @override
  String get farmerProfileDocumentsBody =>
      'ከዚህ ገበሬ ጉብኝቶች እና ቅሬታዎች ጋር የተያያዙ ሰነዶች';

  @override
  String get farmerProfileDocumentsAll => 'ሁሉም';

  @override
  String get farmerProfileVisitDocuments => 'የጉብኝት ሰነዶች';

  @override
  String get farmerProfileGrievanceDocuments => 'የቅሬታ ሰነዶች';

  @override
  String get farmerProfileDash => '—';

  @override
  String get farmerDetailLoadError => 'እነዚህን ዝርዝሮች መጫን አልተቻለም።';

  @override
  String get farmerDetailRecord => 'መዝገብ';

  @override
  String get farmerDetailOffline =>
      'ከመስመር ውጭ ነዎት። ከኢንተርኔት ጋር ይገናኙ እና እንደገና ይሞክሩ።';

  @override
  String get farmerDetailPartialError => 'አንዳንድ ዝርዝሮችን መጫን አልተቻለም።';

  @override
  String get farmerDetailHoldingsSummary => 'የይዞታ ማጠቃለያ';

  @override
  String get farmerDetailOwnedArea => 'የግል መሬት';

  @override
  String get farmerDetailRentedArea => 'የኪራይ መሬት';

  @override
  String get farmerDetailSharedArea => 'የእኩል አራሽ መሬት';

  @override
  String get farmerDetailFarmingType => 'የእርሻ ዓይነት';

  @override
  String get farmerDetailOtherKebele => 'ሌላ ቀበሌ';

  @override
  String get farmerDetailAcquisition => 'የተገኘበት መንገድ';

  @override
  String get farmerDetailAcquiredOn => 'የተገኘበት ዓመት';

  @override
  String get farmerDetailCertificate => 'የይዞታ ማረጋገጫ ቀርቧል';

  @override
  String get farmerDetailGps => 'ጂፒኤስ (መሃል ነጥብ)';

  @override
  String get farmerDetailNotRecorded => 'አልተመዘገበም';

  @override
  String get farmerDetailPlusCode => 'ፕላስ ኮድ';

  @override
  String get farmerDetailNrlaisStatus => 'የNRLAIS ሁኔታ';

  @override
  String get farmerDetailNrlaisChecked => 'በNRLAIS የተረጋገጠበት ጊዜ';

  @override
  String get farmerDetailRemark => 'ማስታወሻ';

  @override
  String get farmerDetailProduction => 'ምርት';

  @override
  String get farmerDetailNoStage => 'ለዚህ ደረጃ እስካሁን ምንም አልቀረበም።';

  @override
  String get farmerDetailCropRecord => 'የተዘራ ሰብል መዝገብ';

  @override
  String get farmerDetailCropSownId => 'የተዘራ ሰብል መታወቂያ';

  @override
  String get farmerDetailCropSelectHint => 'የደረጃ ዝርዝሮቹን ለማየት መዝገብ ይምረጡ።';

  @override
  String get farmerDetailSelectRecord => 'ይህን መዝገብ ይምረጡ';

  @override
  String get farmerDetailCreatedBy => 'የፈጠረው';

  @override
  String get farmerDetailCreatedAt => 'የተፈጠረበት ጊዜ';

  @override
  String get farmerDetailApprovedBy => 'ለመጨረሻ ጊዜ ያጸደቀው';

  @override
  String get farmerDetailUpdatedAt => 'ለመጨረሻ ጊዜ የተሻሻለበት ጊዜ';

  @override
  String get farmerDetailProductionSummary => 'የምርት ማጠቃለያ';

  @override
  String get farmerDetailProductionId => 'የምርት መታወቂያ';

  @override
  String get farmerDetailFaydaFin => 'የፋይዳ FIN';

  @override
  String get farmerDetailRegistryStatus => 'የገበሬ መዝገብ ሁኔታ';

  @override
  String get farmerDetailStagePlanning => 'የሰብል እቅድ ዝርዝር';

  @override
  String get farmerDetailStageCluster => 'የክላስተር መረጃ ዝርዝር';

  @override
  String get farmerDetailStageCultivation => 'የእርሻ / የመሬት ዝግጅት ዝርዝር';

  @override
  String get farmerDetailStageCultivationCluster => 'የእርሻ ክላስተር መረጃ ዝርዝር';

  @override
  String get farmerDetailStageSowing => 'የዘር ዝርዝር';

  @override
  String get farmerDetailStageInfestation => 'የተባይ ወረራ ክስተት ዝርዝር';

  @override
  String get farmerDetailStageHarvest => 'የመከር ዝርዝር';

  @override
  String get farmerDetailLivestockId => 'የከብት መታወቂያ';

  @override
  String get farmerDetailOutcome => 'ውጤት';

  @override
  String get farmerDetailSourceVisit => 'ጉብኝት';

  @override
  String get farmerDetailSourceGrievance => 'ቅሬታ';

  @override
  String get farmerDetailCapturedOn => 'የተያዘበት ቀን';

  @override
  String get farmerDetailAnswered => 'የተመለሱ';

  @override
  String get farmerDetailUnanswered => 'መልስ የሚጠብቁ';

  @override
  String get farmerDetailNoAnswer => 'መልሱ በጉብኝቱ ወቅት ይጨመራል';

  @override
  String get farmerDetailAskedOn => 'የተጠየቀበት ቀን';

  @override
  String get farmerDetailUpdatedOn => 'የተሻሻለበት ቀን';

  @override
  String get farmerDetailLsHealthEventDetails => 'የጤና ክስተት ዝርዝር';

  @override
  String get farmerDetailLsVaccinationDetails => 'የክትባት ዝርዝር';

  @override
  String get farmerDetailLsBreedingDetails => 'የመራባት ዝርዝር';

  @override
  String get farmerDetailLsVitalEventDetails => 'የወሳኝ ክስተት ዝርዝር';

  @override
  String get farmerDetailLsEarTagReplacement => 'የጆሮ መለያ መተካት';

  @override
  String get farmerDetailLsImportBatchDetails => 'የማስመጫ ስብስብ ዝርዝር';

  @override
  String get farmerDetailLsAuditLogDetails => 'የኦዲት መዝገብ ዝርዝር';

  @override
  String get farmerDetailLsEarTag => 'የጆሮ መለያ';

  @override
  String get farmerDetailLsSecondaryIdentifier => 'ተጨማሪ መለያ';

  @override
  String get farmerDetailLsSpecies => 'ዝርያ';

  @override
  String get farmerDetailLsBreed => 'አይነት';

  @override
  String get farmerDetailLsQuantity => 'ብዛት';

  @override
  String get farmerDetailLsWeight => 'ክብደት';

  @override
  String get farmerDetailLsAge => 'ዕድሜ';

  @override
  String get farmerDetailLsSex => 'ጾታ';

  @override
  String get farmerDetailLsHealthStatus => 'የጤና ሁኔታ';

  @override
  String get farmerDetailLsVaccinationStatus => 'የክትባት ሁኔታ';

  @override
  String get farmerDetailLsRegistrationDate => 'የምዝገባ ቀን';

  @override
  String get farmerDetailLsEarTagSecondaryIdentifier => 'የጆሮ መለያ / ተጨማሪ መለያ';

  @override
  String get farmerDetailLsEventType => 'የክስተት ዓይነት';

  @override
  String get farmerDetailLsDisease => 'በሽታ';

  @override
  String get farmerDetailLsDateOfOnset => 'የተጀመረበት ቀን';

  @override
  String get farmerDetailLsDateOfResolution => 'የዳነበት ቀን';

  @override
  String get farmerDetailLsNotifiableDisease => 'ሪፖርት የሚደረግ በሽታ';

  @override
  String get farmerDetailLsTreatment => 'ሕክምና';

  @override
  String get farmerDetailLsVeterinarianOfficer => 'የእንስሳት ሐኪም / ባለሙያ';

  @override
  String get farmerDetailLsLocationDetails => 'የቦታ ዝርዝር';

  @override
  String get farmerDetailLsNotes => 'ማስታወሻዎች';

  @override
  String get farmerDetailLsVaccine => 'ክትባት';

  @override
  String get farmerDetailLsVaccinationDate => 'የክትባት ቀን';

  @override
  String get farmerDetailLsNextDueDate => 'ቀጣይ ቀጠሮ';

  @override
  String get farmerDetailLsBatchLotNumber => 'የባች ቁጥር';

  @override
  String get farmerDetailLsAdministeredBy => 'የሰጠው';

  @override
  String get farmerDetailLsOldEarTag => 'የቀድሞ የጆሮ መለያ';

  @override
  String get farmerDetailLsNewEarTag => 'አዲስ የጆሮ መለያ';

  @override
  String get farmerDetailLsReasonForReplacement => 'የመተኪያ ምክንያት';

  @override
  String get farmerDetailLsDateOfRetagging => 'መለያ የተተካበት ቀን';

  @override
  String get farmerDetailLsApprovingOfficer => 'ያጸደቀው ባለሙያ';

  @override
  String get farmerDetailLsJustificationNotes => 'የማብራሪያ ማስታወሻዎች';

  @override
  String get farmerDetailLsAppliedOn => 'የተተገበረበት ቀን';

  @override
  String get farmerDetailLsEventDate => 'የክስተት ቀን';

  @override
  String get farmerDetailLsCause => 'ምክንያት';

  @override
  String get farmerDetailLsOffspringCount => 'የልጆች ብዛት';

  @override
  String get farmerDetailLsOffspringGender => 'የልጆች ጾታ';

  @override
  String get farmerDetailLsOffspringEarTags => 'የልጆች የጆሮ መለያዎች';

  @override
  String get farmerDetailLsReportingOfficer => 'ሪፖርት ያደረገው ባለሙያ';

  @override
  String get farmerDetailLsBreedingDate => 'የመራባት ቀን';

  @override
  String get farmerDetailLsSireOrSemenId => 'አባት ወይም የዘር ፈሳሽ ምንጭ';

  @override
  String get farmerDetailLsAiTechnician => 'የሰው ሰራሽ ማዳቀል ባለሙያ';

  @override
  String get farmerDetailLsAiTechnique => 'ጥቅም ላይ የዋለ ዘዴ';

  @override
  String get farmerDetailLsSemenBatchNumber => 'የዘር ፈሳሽ ባች ቁጥር';

  @override
  String get farmerDetailLsExpectedCalvingDate => 'የሚጠበቅ የመውለጃ ቀን';

  @override
  String get farmerDetailLsPregnancyConfirmed => 'እርግዝና ተረጋግጧል';

  @override
  String get farmerDetailLsPregnancyConfirmationDate => 'እርግዝና የተረጋገጠበት ቀን';

  @override
  String get farmerDetailLsRecordName => 'የመዝገብ ስም';

  @override
  String get farmerDetailLsBatchId => 'የስብስብ መታወቂያ';

  @override
  String get farmerDetailLsSourceSystem => 'ምንጭ ሥርዓት';

  @override
  String get farmerDetailLsFileName => 'የፋይል ስም';

  @override
  String get farmerDetailLsFileDocument => 'የፋይል ሰነድ';

  @override
  String get farmerDetailLsTotalRows => 'ጠቅላላ ረድፎች';

  @override
  String get farmerDetailLsSucceeded => 'ተሳክቷል';

  @override
  String get farmerDetailLsErrorConflictLog => 'የስህተት / የግጭት መዝገብ';

  @override
  String get farmerDetailLsProcessedBy => 'ያከናወነው';

  @override
  String get farmerDetailLsProcessedOn => 'የተከናወነበት ቀን';

  @override
  String get farmerDetailLsRelatedModel => 'ተዛማጅ ሞዴል';

  @override
  String get farmerDetailLsRelatedRecord => 'ተዛማጅ መዝገብ';

  @override
  String get farmerDetailLsUser => 'ተጠቃሚ';

  @override
  String get farmerDetailLsUserRole => 'የተጠቃሚ ሚና';

  @override
  String get farmerDetailLsChanges => 'ለውጦች';

  @override
  String get farmerDetailLsTimestamp => 'የጊዜ ማህተም';

  @override
  String get farmerDetailLsIpAddress => 'የአይፒ አድራሻ';

  @override
  String get farmerDetailLsSessionId => 'የክፍለ ጊዜ መታወቂያ';

  @override
  String get grievanceRaise => 'ቅሬታ አቅርብ';

  @override
  String get grievanceRaiseTitle => 'ቅሬታ አቅርብ';

  @override
  String get grievanceRaiseBody =>
      'ወደ ውጫዊው የOAN የቅሬታ አገልግሎት ይላካል — ምደባ እና መዝጋት እዚያው ይከናወናሉ።';

  @override
  String get grievanceReopened => 'እንደገና የተከፈተ';

  @override
  String get grievanceDuplicates => 'የተደጋገሙ';

  @override
  String get grievanceRejected => 'ውድቅ የተደረገ';

  @override
  String get grievanceResolved => 'የተፈታ';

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
  String get grievanceTicketId => 'የቲኬት መታወቂያ';

  @override
  String get grievanceTicketValue => '0-004-0002-0';

  @override
  String get grievancePlanned => 'የታቀደ';

  @override
  String get grievanceDetails => 'ዝርዝር';

  @override
  String get grievanceCategory => 'ምድብ';

  @override
  String get grievanceDetailsValue => 'xxx';

  @override
  String get grievanceLocation => 'ቦታ';

  @override
  String get grievanceSubmittedOn => 'የገባበት';

  @override
  String get grievanceAction => 'እርምጃ';

  @override
  String get grievanceUpload => 'ስቀላ';

  @override
  String get grievanceUploadTitle => 'የማስረጃ ስቀላ';

  @override
  String grievanceUploadHint(String ticketId) {
    return 'ለቅሬታ $ticketId ደጋፊ ሰነዶችን ያያይዙ';
  }

  @override
  String get grievanceEvidenceDocuments => 'የማስረጃ ሰነዶች';

  @override
  String grievanceEvidenceCount(int count) {
    return 'የማስረጃ ሰነዶች ($count/10)';
  }

  @override
  String get grievanceVoiceRecording => 'የድምጽ ቅጂ';

  @override
  String get grievanceVoiceTitle => 'የድምጽ ቅሬታ';

  @override
  String get grievanceVoiceHint => 'እባክዎ የተያያዘውን የድምጽ ቅጂ ያዳምጡ።';

  @override
  String get grievanceDownload => 'አውርድ';

  @override
  String get grievancePlaybackSpeed => 'የመልሶ ማጫወት ፍጥነት';

  @override
  String get grievanceReady => 'ዝግጁ';

  @override
  String get grievanceOpen => 'ክፈት';

  @override
  String get grievanceRefresh => 'አድስ';

  @override
  String grievanceSavedFile(String name) {
    return '$name ተቀምጧል';
  }

  @override
  String get grievanceSaveFailed => 'ፋይሉ አልተቀመጠም።';

  @override
  String get grievanceOpenFailed => 'ፋይሉ አልተከፈተም።';

  @override
  String grievanceUploadAttach(String ticketId) {
    return 'የተመረጡ ሰነዶች ሲላኩ ከ$ticketId ጋር ይያያዛሉ።';
  }

  @override
  String get grievanceRemove => 'አስወግድ';

  @override
  String get grievanceSubmittedOk => 'በተሳካ ሁኔታ ተልኳል';

  @override
  String get grievanceStatusFailed => 'አልተሳካም';

  @override
  String grievanceRetryFailed(int count) {
    return 'ያልተሳካውን እንደገና ሞክር ($count)';
  }

  @override
  String get grievanceViewDetails => 'ዝርዝር ይመልከቱ';

  @override
  String get grievanceLoanTitle => 'የብድር መጠን ከፍተኛ ነው';

  @override
  String get grievanceMark => 'XXXX';

  @override
  String get grievanceSubmittedBy => 'ያስገባው';

  @override
  String get grievanceSlaDue => 'የSLA ጊዜ';

  @override
  String get grievanceStatusLabel => 'ሁኔታ';

  @override
  String get grievanceBadgeSubmitted => 'ገብቷል';

  @override
  String get grievanceBadgeEscalation => 'ማባባስ';

  @override
  String get grievanceBadgePartial => 'በከፊል ተፈቷል';

  @override
  String get grievanceBadgeNote => 'ማስታወሻ';

  @override
  String get grievanceActorFarmer => 'sanat Farmer Testest (Indi';

  @override
  String get grievanceActorAdmin => 'አስተዳዳሪ';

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
  String get raiseOnBehalf => 'በገበሬ ስም';

  @override
  String get raiseForMyself => 'ለራሴ';

  @override
  String get raiseFarmerId => 'የገበሬ መታወቂያ';

  @override
  String get raiseFarmerIdHint => 'FR-...';

  @override
  String get raiseFarmerIdRule => 'ያስፈልጋል፣ ለምሳሌ FR-675618129549.';

  @override
  String get raiseFromProfile => 'ከገበሬው መገለጫ።';

  @override
  String get raiseNameHint => 'ሙሉ ስም';

  @override
  String get raiseNameRule => 'ቢያንስ 2 ቁምፊዎች።';

  @override
  String get raiseMobileHint => '09xxxxxxxxx';

  @override
  String get raiseMobileRule => 'የኢትዮጵያ ሞባይል፣ ለምሳሌ 0911234567።';

  @override
  String get raiseSelectRegion => 'ክልል ይምረጡ';

  @override
  String get raiseSelectZone => 'ዞን ይምረጡ';

  @override
  String get raiseSelectWoreda => 'ወረዳ ይምረጡ';

  @override
  String get raiseSelectKebele => 'ቀበሌ ይምረጡ';

  @override
  String get raiseOutcomeHint => 'አቅራቢው የሚፈልገው መፍትሄ';

  @override
  String get raiseRequiredNote => 'ለመላክ በ* የተመለከቱትን ሁሉ ይሙሉ።';

  @override
  String get raiseSubmitterHint => '09:00AM';

  @override
  String get raiseSubmitterName => 'የአቅራቢ ስም';

  @override
  String get raiseMobile => 'የመገኛ ሞባይል';

  @override
  String get raiseServiceCategory => 'የአገልግሎት ምድብ';

  @override
  String get raiseGrievanceType => 'የቅሬታ ዓይነት';

  @override
  String raiseFieldRequired(String field) {
    return '$field ያስፈልጋል።';
  }

  @override
  String get raiseZone => 'ዞን';

  @override
  String get raiseWoreda => 'ወረዳ';

  @override
  String get raiseKebele => 'ቀበሌ';

  @override
  String get raiseSubject => 'ርዕስ';

  @override
  String get raiseSubjectHint => 'አጭር ርዕስ';

  @override
  String get raiseSubjectRule => 'ርዕስ ቢያንስ 20 ቁምፊዎች መያዝ አለበት።';

  @override
  String get raiseRecord => 'ቅዳ';

  @override
  String get raiseRecording => 'በመቅዳት ላይ';

  @override
  String get raiseStop => 'አቁም';

  @override
  String get raiseDelete => 'ሰርዝ';

  @override
  String get raiseSelect => 'ይምረጡ...';

  @override
  String get raiseFromRecord => 'ከእርስዎ የልማት ወኪል መዝገብ።';

  @override
  String get raiseKebeleCode => 'የቀበሌ ኮድ';

  @override
  String get raiseKebeleName => 'የቀበሌ ስም';

  @override
  String get raiseIssueHint => 'ምን እንደተከሰተ፣ የት እና መቼ';

  @override
  String get raiseVoiceNote => 'የድምጽ ማስታወሻ';

  @override
  String get raiseVoiceHint =>
      'ከመጻፍ ይልቅ በራስዎ ቃላት ይናገሩ። ኃላፊዎች ቅጂውን ያዳምጣሉ እና ወደ ተገቢው ክፍል ይመራሉ።';

  @override
  String get raiseDescriptionOptional => 'አማራጭ፦ የድምፅ ቅጂ ተያይዟል።';

  @override
  String get grievanceDuplicateOf => 'የተደገመበት ቅሬታ';

  @override
  String get grievanceOutsideArea => 'ይህን ቅሬታ ማየት አይችሉም፦ ከእርስዎ አካባቢ ውጭ ነው።';

  @override
  String get grievanceNotFound => 'ይህ ቅሬታ አልተገኘም።';

  @override
  String get grievanceLoadFailed => 'ይህን ቅሬታ መጫን አልተቻለም።';

  @override
  String get raiseAttachments => 'አባሪዎች';

  @override
  String get raiseAttachTitle => 'ፎቶዎችን፣ የድምጽ ቅጂዎችን ወይም ሰነዶችን ያያይዙ';

  @override
  String get raiseAttachRule =>
      'ከፍተኛ 10 ሜባ · JPG, PNG, PDF, MP3, WAV · እስከ 10 ፋይሎች';

  @override
  String get grievanceFileTypes => 'JPG፣ PNG፣ PDF፣ MP3 ወይም WAV ይጠቀሙ።';

  @override
  String get raiseBrowseFiles => '+ ፋይሎችን ይምረጡ';

  @override
  String get raiseAttachTooLarge => 'እያንዳንዱ ፋይል ከ10 ሜባ መብለጥ የለበትም።';

  @override
  String get raiseConsentShare => 'አቅራቢው ይህን ቅሬታ ለቅሬታ አገልግሎቱ ማጋራት ይፈቅዳል።';

  @override
  String get raiseAnonymous => 'ስም ሳይገለጽ አስገባ (የአቅራቢውን ማንነት በሪፖርቶች ደብቅ)።';

  @override
  String get rescheduleVisit => 'ጉብኝት ቀይር';

  @override
  String get rescheduleDate => 'ቀን';

  @override
  String get rescheduleTime => 'ሰዓት';

  @override
  String get rescheduleReason => 'የመቀየሪያ ምክንያት';

  @override
  String get rescheduleReasonValue => 'XXXXX';

  @override
  String rescheduleNotice(String id) {
    return '$id አዲሱ ሰዓት ከተረጋገጠ በኋላ በኤስኤምኤስ ይሳወቃል።';
  }

  @override
  String get rescheduleConfirm => 'አረጋግጥ';

  @override
  String get cancelVisitTitle => 'ጉብኝት ሰርዝ';

  @override
  String get cancelReason => 'የመሰረዣ ምክንያት';

  @override
  String get cancelRequired => 'ያስፈልጋል። በጉብኝት መዝገብ ላይ ይቆያል።';

  @override
  String get cancelStays =>
      'ጉብኝቱ በመዝገብ ላይ እንደተሰረዘ ይቆያል። አሁንም ከተፈለገ አዲስ ጉብኝት ያቅዱ።';

  @override
  String get cancelKeep => 'ጉብኝቱን አቆይ';

  @override
  String get cancelVisitAction => 'ጉብኝት ሰርዝ';

  @override
  String get teamTitle => 'የእኔ ቡድን';

  @override
  String get teamAdvisors => 'አማካሪዎች';

  @override
  String get teamEmptyTitle => 'እስካሁን የቡድን አባላት የሉም';

  @override
  String get teamEmptyBody =>
      'የልማት ወኪል መዝገብ በወረዳዎ ውስጥ ከዘረዘራቸው በኋላ የቀበሌ ባልደረቦችዎን እዚህ ያያሉ።';

  @override
  String get teamMoaUnit => 'የሚኒስቴር ክፍል';

  @override
  String get teamRegion => 'ክልል';

  @override
  String get teamContact => 'መገኛ';

  @override
  String get teamLastUpdated => 'መጨረሻ የተዘመነው';

  @override
  String get teamAction => 'እርምጃ';

  @override
  String get teamMark => 'xxx';

  @override
  String get teamViewDetails => 'ዝርዝር ይመልከቱ';

  @override
  String get teamActive => 'ንቁ';

  @override
  String get teamExpertise => 'የብቃት መስክ';

  @override
  String get teamExpertiseValue => 'የእንስሳት ጤና';

  @override
  String get teamUnitValue => 'የእንስሳት ጤና ዳይሬክቶሬት';

  @override
  String get teamRegionValue => 'ኦሮሚያ';

  @override
  String get teamKebele => 'ቀበሌ';

  @override
  String get teamWoreda => 'ወረዳ';

  @override
  String get teamWoredaValue => 'አምቦ';

  @override
  String get teamStatus => 'ሁኔታ';

  @override
  String get teamStatusValue => 'ንቁ • በማውጫ ውስጥ ይገኛል';

  @override
  String get teamLastUpdate => 'መጨረሻ ዝማኔ';

  @override
  String get teamLastUpdateValue => '11 Sep 2026, 10:15 EAT';

  @override
  String get teamContactChannels => 'የመገኛ መንገዶች';

  @override
  String get teamPhone => 'ስልክ';

  @override
  String get teamPhoneValue => '+251 91 245 6630';

  @override
  String get teamEmail => 'ኢሜይል';

  @override
  String get teamAvailability => 'ተገኝነት';

  @override
  String get teamEmailValue => 'getachew.t@moa.gov.et';

  @override
  String get teamCall => 'አማካሪውን ደውል';

  @override
  String get teamEmailAction => 'ለአማካሪው ኢሜይል ላክ';

  @override
  String get teamAbout => 'ስለዚህ ማውጫ';

  @override
  String get teamAboutBody =>
      'የልማት ወኪሎች የባለሙያውን ልዩ ሙያ እና የቦታ ሽፋን ማየት ይችላሉ። መዝገቦቹ ከዚህ እይታ ውጭ ይያዛሉ፤ ይህ የልማት ወኪል መዝገብም የሚኒስቴር የሰራተኛ መዝገብም አይደለም።';

  @override
  String get teamInitials => 'TA';

  @override
  String get teamAdvisorName => 'Dr. Alemayehu Bekele';

  @override
  String get teamAdvisorCode => 'ADV-0101';

  @override
  String get teamCrop => 'የሰብል ጥበቃ';

  @override
  String get teamSoil => 'የአፈር ለምነት';

  @override
  String get teamLivestock => 'የእንስሳት ጤና';

  @override
  String get teamIrrigation => 'መስኖ';

  @override
  String get teamHorticulture => 'የአትክልት ልማት';

  @override
  String get advisorAllSpecialisations => 'ሁሉም ልዩ ሙያዎች';

  @override
  String get advisorAllSpecialisationsMenu => 'ሁሉም ልዩ ሙያዎች';

  @override
  String get advisorAllStatus => 'ሁሉም ሁኔታ';

  @override
  String get advisorSearchSpecialisation => 'ልዩ ሙያ ፈልግ...';

  @override
  String get advisorSearchStatus => 'ሁኔታ ፈልግ...';

  @override
  String get advisorResetFilters => 'ማጣሪያዎችን አጽዳ';

  @override
  String get advisorApplyFilters => 'ማጣሪያዎችን ተግብር';

  @override
  String get advisorOnLeave => 'በእረፍት ላይ';

  @override
  String get advisorAllWoredas => 'ሁሉም ወረዳዎች';

  @override
  String get advisorSearchWoreda => 'ወረዳ ፈልግ...';

  @override
  String get visitsStatusComplete => 'ተጠናቋል';

  @override
  String get visitsAllKebele => 'ሁሉም ቀበሌዎች';

  @override
  String get visitsSearchKebele => 'ቀበሌ ፈልግ...';

  @override
  String get visitsCrop => 'ሰብል';

  @override
  String get visitsAllCrop => 'ሁሉም ሰብሎች';

  @override
  String get visitsSearchCrop => 'ሰብል ፈልግ...';

  @override
  String get visitsAllStatus => 'ሁሉም';

  @override
  String get visitsSearchStatus => 'ሁኔታ ፈልግ...';

  @override
  String get visitsDateRange => 'የቀን ክልል';

  @override
  String get visitsDateFrom => 'ከ';

  @override
  String get visitsDateTo => 'እስከ';

  @override
  String get visitsYesterday => 'ትናንት';

  @override
  String get visitsLast7Days => 'ባለፉት 7 ቀናት';

  @override
  String get visitsLast30Days => 'ባለፉት 30 ቀናት';

  @override
  String get notifUnread => 'ያልተነበበ';

  @override
  String get notifMarkAllRead => 'ሁሉንም እንደተነበበ ምልክት አድርግ';

  @override
  String get notifSectionToday => 'ዛሬ';

  @override
  String get notifSectionEarlier => 'ቀደም ብሎ';

  @override
  String get notifLoadMore => 'ተጨማሪ ጫን';

  @override
  String get notifViewAll => 'ሁሉንም ማሳወቂያዎች ይመልከቱ';

  @override
  String get notifLast7 => 'ባለፉት 7 ቀናት';

  @override
  String get notifLast30 => 'ባለፉት 30 ቀናት';

  @override
  String get notifAnyTime => 'ማንኛውም ጊዜ';

  @override
  String get notifIntro => 'ስርጭቶች፣ ማጽደቂያዎች እና ከስራዎ የሚመጡ ዝማኔዎች።';

  @override
  String get notifSearchHint => 'ማሳወቂያዎችን እዚህ ይፈልጉ ...';

  @override
  String get notifAllTypes => 'ሁሉም ዓይነቶች';

  @override
  String notifSummary(int count, int unread) {
    return '$count · $unread ያልተነበበ';
  }

  @override
  String get notifJustNow => 'አሁን';

  @override
  String get notifMinuteAgo => 'ከ1 ደቂቃ በፊት';

  @override
  String notifMinutesAgo(int count) {
    return 'ከ$count ደቂቃ በፊት';
  }

  @override
  String get notifHourAgo => 'ከ1 ሰዓት በፊት';

  @override
  String notifHoursAgo(int count) {
    return 'ከ$count ሰዓት በፊት';
  }

  @override
  String profileSubmittedAt(String when) {
    return 'የቀረበው $when';
  }

  @override
  String get profileCurrentValue => 'አሁን ያለው እሴት';

  @override
  String get profileRequestedValue => 'የተጠየቀው እሴት';

  @override
  String get profileSubmissionReason => 'የማቅረቢያ ምክንያት';

  @override
  String get profileDecision => 'ውሳኔ';

  @override
  String get profileRegistryStatus => 'የመዝገብ ሁኔታ';

  @override
  String get profileWaitingDecision => 'ውሳኔ በመጠባበቅ ላይ';

  @override
  String get profileQualification => 'ብቃት';

  @override
  String get profileFamilyMember => 'የቤተሰብ አባል';

  @override
  String get requestPortalAccess => 'የፖርታል መዳረሻ ይጠይቁ';

  @override
  String get requestPortalAccessSubtitle =>
      'የወረዳዎ ወይም የክልል አስተዳዳሪ መለያዎን ይፈጥራል ወይም ይመልሳል።';

  @override
  String get portalFullNameHint => 'ሙሉ ስምዎ';

  @override
  String get portalEmailHint => 'name@example.com';

  @override
  String get woredaOffice => 'ወረዳ / ቢሮ';

  @override
  String get woredaOfficeHint => 'ለምሳሌ ባኮ ቲቤ ወረዳ ግብርና ቢሮ';

  @override
  String get woredaOfficeRequired => 'ወረዳ ወይም ቢሮ ያስገቡ።';

  @override
  String get requestMessage => 'መልዕክት';

  @override
  String get requestMessageHelp => 'ሚናዎ (DA፣ ተቆጣጣሪ...) እና DA-ID ካለዎት።';

  @override
  String get sendRequest => 'ጥያቄ ላክ';

  @override
  String get forgotPasswordSubtitle =>
      'የተጠቃሚ ስምዎን ያስገቡ እና የአንድ ጊዜ ኮድ እንልክልዎታለን።';

  @override
  String get forgotPasswordOtpLead =>
      'የላክነውን ባለ 6 አሃዝ ኮድ ያስገቡ እና አዲስ የይለፍ ቃል ይምረጡ።';

  @override
  String forgotCodeSent(String username) {
    return 'ለ $username መለያ ካለ፣ ኮድ ወደ ተመዘገበው ስልክ ቁጥር ተልኳል።';
  }

  @override
  String get resetPassword => 'የይለፍ ቃል ዳግም አስጀምር';

  @override
  String get passwordResetMin => 'የይለፍ ቃል ቢያንስ 8 ቁምፊ መሆን አለበት።';

  @override
  String get passwordChangedDone => 'የይለፍ ቃልዎ ተቀይሯል።';

  @override
  String get passwordUpdated => 'የይለፍ ቃል ተዘምኗል';

  @override
  String get signInWithNewPassword => 'በአዲሱ የይለፍ ቃል ይግቡ።';

  @override
  String get invalidOtp => 'ኮዱ ልክ አይደለም ወይም ጊዜው አልፏል';

  @override
  String get username => 'የተጠቃሚ ስም';

  @override
  String get usernameHint => 'የተጠቃሚ ስምዎን ያስገቡ';

  @override
  String get usernameRequired => 'የተጠቃሚ ስም ያስገቡ።';

  @override
  String get sendCode => 'ኮድ ላክ';

  @override
  String get rememberPasswordLead => 'የይለፍ ቃልዎን አስታውሰዋል?';

  @override
  String get backToSignIn => 'ወደ መግቢያ ተመለስ';

  @override
  String get profileSettingsBody => 'ቋንቋ፣ ንፅፅር፣ ማሳወቂያ እና መለያ።';

  @override
  String get listEmptyTitle => 'መረጃ የለም';

  @override
  String get listEmptyMessage => 'እስካሁን የሚታይ ነገር የለም።';

  @override
  String get todaysVisitsEmptyTitle => 'ዛሬ ጉብኝት የለም';

  @override
  String get todaysVisitsEmptyMessage => 'ለዛሬ የታቀዱ ጉብኝቶች እዚህ ይታያሉ።';

  @override
  String get priorityEmptyTitle => 'ቅድሚያ የሚሰጣቸው ገበሬዎች የሉም';

  @override
  String get priorityEmptyMessage => 'ትኩረት የሚፈልጉ ገበሬዎች እዚህ ይታያሉ።';

  @override
  String get advisorsEmptyTitle => 'እስካሁን አማካሪ የለም';

  @override
  String get advisorsEmptyMessage => 'በአካባቢዎ ያሉ አማካሪዎች እዚህ ይታያሉ።';

  @override
  String get applicationsEmptyTitle => 'እስካሁን ማመልከቻ የለም';

  @override
  String get applicationsEmptyMessage => 'የብድር ማመልከቻዎች እዚህ ይታያሉ።';

  @override
  String get loansEmptyTitle => 'የብድር ቅናሾች የሉም';

  @override
  String get loansEmptyMessage => 'ያሉ የብድር ምርቶች እዚህ ይታያሉ።';

  @override
  String get cartEmptyTitle => 'ጋሪዎ ባዶ ነው';

  @override
  String get cartEmptyMessage => 'የሚጨምሯቸው እቃዎች እዚህ ይታያሉ።';

  @override
  String get syncEmptyTitle => 'ለማመሳሰል የሚጠብቅ ነገር የለም';

  @override
  String get syncEmptyMessage => 'ከመስመር ውጭ የተያዙ መዝገቦች እስኪመሳሰሉ ድረስ እዚህ ይታያሉ።';

  @override
  String get libraryEmptyTitle => 'እስካሁን ግብዓት የለም';

  @override
  String get libraryEmptyMessage => 'የእውቀት ጽሑፎች እና ቪዲዮዎች እዚህ ይታያሉ።';

  @override
  String get grievanceQueueEmptyTitle => 'እስካሁን ቅሬታ የለም';

  @override
  String get grievanceQueueEmptyMessage => 'የሚያቀርቧቸው ቅሬታዎች እዚህ ይታያሉ።';

  @override
  String get planFarmerEmpty => 'ይህን ጉብኝት ለማቀድ ገበሬ ይምረጡ።';

  @override
  String get grievanceAllKebele => 'ሁሉም ቀበሌ';

  @override
  String get grievanceAllCrop => 'ሁሉም ሰብል';

  @override
  String get grievanceAllStatus => 'ሁሉም ሁኔታ';

  @override
  String get grievanceAllCategories => 'ሁሉም ምድቦች';

  @override
  String get grievanceAllStatuses => 'ሁሉም ሁኔታዎች';

  @override
  String get grievanceDateRange => 'የቀን ክልል';

  @override
  String get grievanceClearDates => 'ቀኖችን አጽዳ';

  @override
  String get grievanceFromDate => 'ከቀን';

  @override
  String get grievanceToDate => 'እስከ ቀን';

  @override
  String get grievanceLast7Days => 'ባለፉት 7 ቀናት';

  @override
  String get grievanceLast30Days => 'ባለፉት 30 ቀናት';

  @override
  String raiseYourArea(String area) {
    return 'የእርስዎ አካባቢ (ከመለያዎ): $area';
  }

  @override
  String get grievanceSubmitSuccessTitle => 'ወደ ቅሬታ አገልግሎት ገብቷል';

  @override
  String grievanceSubmitSuccessBody(String ticket) {
    return 'የውጭ መያዣ መታወቂያ $ticket። ሁኔታው ከቅሬታ አገልግሎቱ ይመጣል፤ አቅራቢው በእያንዳንዱ ለውጥ ይነገራል።';
  }

  @override
  String get beneficiariesAddedTitle => 'ሞዴል ገበሬ ታክሏል';

  @override
  String beneficiariesAddedBody(int count) {
    return '$count ገበሬ(ዎች) ወደተመረጠው ጥቅል ታክለዋል።';
  }

  @override
  String get familyMemberAddedTitle => 'የቤተሰብ አባል ታክሏል';

  @override
  String get familyMemberAddedBody => 'የቤተሰብ አባሉ ታክሎ ለማጽደቅ ተልኳል።';

  @override
  String get certificateAddedTitle => 'የምስክር ወረቀት ታክሏል';

  @override
  String get certificateAddedBody => 'የምስክር ወረቀቱ ታክሎ ለማጽደቅ ተልኳል።';

  @override
  String get raiseFarmerName => 'የገበሬ ስም';

  @override
  String get raiseFarmerSearchHint => 'ስም፣ የገበሬ መታወቂያ ወይም ስልክ ይፈልጉ';

  @override
  String get cropChooseLand => 'መሬት ይምረጡ';

  @override
  String get cropUseLocation => 'አሁን ያለሁበትን ቦታ ተጠቀም';

  @override
  String get cropUpdateLocation => 'ወደ አሁኑ ቦታዬ አዘምን';

  @override
  String get cropClearLocation => 'አጽዳ';

  @override
  String get cropLocationHint => 'በሰብሉ ቦታ ላይ ቆመው የመሣሪያውን አካባቢ ይጠቀሙ።';

  @override
  String get cropSurveySubmit => 'የተዘራ ሰብል ዳሰሳ ላክ';

  @override
  String get grievanceNotSubmitted => 'ቅሬታው አልገባም';

  @override
  String get grievanceNetworkError =>
      'አገልጋዩን ማግኘት አልተቻለም። ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get grievanceSessionEnded => 'ክፍለ ጊዜዎ አብቅቷል። እባክዎ እንደገና ይግቡ።';

  @override
  String get grievanceSubmitTryAgain => 'ቅሬታውን ማስገባት አልተቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get grievanceSubmitting => 'በማስገባት ላይ…';

  @override
  String get grievanceCategoriesUnavailable => 'ምድቦች አይገኙም';

  @override
  String get grievanceCategoriesFailed => 'የቅሬታ ምድቦችን መጫን አልተቻለም።';

  @override
  String get grievanceQueuedTitle => 'ለቅሬታ አገልግሎት ወረፋ ላይ ነው';

  @override
  String get grievanceQueuedReason => 'የቅሬታ አገልግሎቱ ለጊዜው አይገኝም።';

  @override
  String grievanceQueuedBody(String reason) {
    return '$reason በራሱ ይተላለፋል፤ የውጭ መያዣ መታወቂያው ያኔ ይሰጣል።';
  }

  @override
  String get grievanceQueuedReference => 'ወረፋ ላይ';

  @override
  String grievanceReference(String reference) {
    return 'ማጣቀሻ: $reference';
  }

  @override
  String get grievancePinTitle => 'የሁኔታ መከታተያ ፒንዎ';

  @override
  String get grievancePinHint =>
      'ይህን ፒን በሚስጥር ይያዙ። በኤስኤምኤስ ወይም በኢሜይል አገናኝ ይደርስዎታል፤ ቅሬታዎን ለማየት ይክፈቱትና ይህን ፒን ያስገቡ።';

  @override
  String grievancePinLabel(String digits) {
    return 'የሁኔታ ፒን $digits';
  }

  @override
  String raiseDescriptionMin(int count) {
    return 'መግለጫ ቢያንስ $count ቁምፊዎች መያዝ አለበት።';
  }

  @override
  String get raiseNameFromRecord => 'ስምዎ፣ ከDA መዝገብዎ።';

  @override
  String get raiseEmail => 'ኢሜይል';

  @override
  String get raiseEmailHint => 'name@example.org';

  @override
  String get raiseEmailRule => 'አማራጭ።';

  @override
  String get raiseEmailInvalid =>
      'ትክክለኛ የኢሜይል አድራሻ ያስገቡ፣ ለምሳሌ name@example.org።';

  @override
  String get raiseRegionFirst => 'መጀመሪያ ክልል ይምረጡ';

  @override
  String get raiseZoneFirst => 'መጀመሪያ ዞን ይምረጡ';

  @override
  String get raiseWoredaFirst => 'መጀመሪያ ወረዳ ይምረጡ';

  @override
  String get raiseNoRegion => 'ክልል አልተገኘም';

  @override
  String get raiseNoZone => 'ዞን አልተገኘም';

  @override
  String get raiseNoWoreda => 'ወረዳ አልተገኘም';

  @override
  String get raiseNoKebele => 'ቀበሌ አልተገኘም';

  @override
  String get raiseAreasFailed => 'አካባቢዎቹን መጫን አልተቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get grievanceListFailed => 'ቅሬታዎችን መጫን አልተቻለም';

  @override
  String get grievanceServiceSilent =>
      'የቅሬታ አገልግሎቱ አልመለሰም። ከጥቂት ጊዜ በኋላ እንደገና ይሞክሩ።';

  @override
  String get grievanceNoMatchTitle => 'ከተመረጡት ማጣሪያዎች ጋር የሚዛመድ ቅሬታ የለም';

  @override
  String get grievanceNoMatchMessage => 'ማጣሪያ ያጽዱ ወይም ሌላ ፍለጋ ይሞክሩ።';

  @override
  String get grievanceSearchHint => 'የቲኬት መታወቂያ፣ ርዕስ፣ አቅራቢ፣ የገበሬ መታወቂያ ይፈልጉ…';

  @override
  String get grievanceServiceUp => 'የቅሬታ አገልግሎቱ እየሰራ ነው። ቅሬታ ያቅርቡ';

  @override
  String get grievanceServiceDown => 'በአሁኑ ጊዜ የቅሬታ አገልግሎቱ አይሰራም';

  @override
  String grievanceApiSynced(String time) {
    return 'API: ተመሳስሏል · $time';
  }

  @override
  String get grievanceSyncing => 'በማመሳሰል ላይ…';

  @override
  String get grievanceAllLocations => 'ሁሉም ቦታዎች';

  @override
  String get grievanceFarmer => 'ገበሬ';

  @override
  String get grievanceScanBlocked => 'ታግዷል';

  @override
  String get grievanceScanning => 'በመቃኘት ላይ';

  @override
  String get grievanceFileInfected => 'የቫይረስ ቅኝቱን አላለፈም፤ መክፈት አይቻልም።';

  @override
  String get grievanceFileScanning => 'ለቫይረስ በመቃኘት ላይ ነው። ከጥቂት ጊዜ በኋላ ያድሱ።';

  @override
  String get grievanceVoiceInfected => 'የቫይረስ ቅኝቱን አላለፈም፤ ማጫወት አይቻልም።';

  @override
  String get grievanceVoiceScanning =>
      'ለቫይረስ በመቃኘት ላይ ነው። ከጥቂት ጊዜ በኋላ ቅሬታውን እንደገና ይክፈቱ።';

  @override
  String get grievanceNoEvidence => 'በዚህ ቅሬታ ላይ የማስረጃ ሰነድ የለም።';

  @override
  String get grievanceEvidenceFailed => 'የማስረጃ ሰነዶቹን መጫን አልተቻለም።';

  @override
  String get grievanceServiceName => 'የቅሬታ አገልግሎት';

  @override
  String get grievanceResolution => 'መፍትሄ';

  @override
  String get grievanceInternalNote => 'የውስጥ ማስታወሻ';

  @override
  String grievanceRemark(String text) {
    return 'አስተያየት፦ “$text”';
  }

  @override
  String get grievanceUploadPick => 'ሰነዶችን ለመምረጥ ይንኩ';

  @override
  String get grievanceUploadPickFirst => 'ሰነዶችን ለመስቀል ቅሬታ ያግኙ';

  @override
  String get grievanceUploadLimitReached => 'የሰነድ ገደብ ላይ ደርሷል';

  @override
  String get grievanceUploadRule =>
      'PDF፣ PNG፣ JPG፣ MP3 ድምፅ · በአንድ ቅሬታ እስከ 10 ሰነዶች · በሰነድ 10 ሜባ';

  @override
  String grievanceUploadHas(int count) {
    return 'ይህ ቅሬታ አስቀድሞ $count ሰነድ አለው።';
  }

  @override
  String grievanceUploadCanAdd(int count) {
    return 'ተጨማሪ $count ሰነድ ማከል ይችላሉ።';
  }

  @override
  String get grievanceUploadAtLimit => 'የ10 ሰነዶች ገደብ ላይ ደርሰዋል።';

  @override
  String get grievanceUploadMaxSize => 'እያንዳንዱ ሰነድ 10 ሜባ ወይም ከዚያ ያነሰ መሆን አለበት።';

  @override
  String get grievanceUploadAttachLater => 'ሲያስገቡ ሰነዶቹ ከቅሬታው ጋር ይያያዛሉ።';

  @override
  String grievanceSkipEmpty(String name) {
    return '$name፦ ፋይሉ ባዶ ነው';
  }

  @override
  String grievanceSkipLarge(String name) {
    return '$name፦ ከ10 ሜባ ይበልጣል';
  }

  @override
  String grievanceSkipSelected(String name) {
    return '$name፦ አስቀድሞ ተመርጧል';
  }

  @override
  String grievanceSkipLimit(String name) {
    return '$name፦ የ10 ሰነዶች ገደብ ላይ ደርሷል';
  }

  @override
  String grievanceSkipType(String name) {
    return '$name፦ የፋይል ዓይነቱ አይፈቀድም (PDF፣ PNG፣ JPG፣ MP3 ድምፅ ብቻ)';
  }

  @override
  String grievanceSelectedDocuments(int count, int limit) {
    return 'የተመረጡ ሰነዶች ($count/$limit)';
  }

  @override
  String grievanceReadyToSubmit(String size) {
    return '$size · ለማስገባት ዝግጁ';
  }

  @override
  String get grievanceSelectOne => 'ለማስገባት ቢያንስ አንድ ሰነድ ይምረጡ።';

  @override
  String get grievanceSavedDocuments => 'በዚህ ቅሬታ ላይ ያሉ ሰነዶች';

  @override
  String get grievanceNotAttached => 'ሰነዱ አልተያያዘም። እንደገና ይሞክሩ።';

  @override
  String grievanceFailedCount(int count) {
    return '$count ሰነድ አልተሰቀለም። የእያንዳንዱን ምክንያት ይመልከቱና እንደገና ይሞክሩ።';
  }

  @override
  String get grievanceEachScanned =>
      'እያንዳንዱ ለቫይረስ ይቃኛል፤ ቅኝቱ ሲጠናቀቅ ከቅሬታው መክፈት ይቻላል።';

  @override
  String grievanceRetrySaved(int count) {
    return 'የተሰቀለው $count ሰነድ ተቀምጧል።';
  }

  @override
  String grievanceRetryOnly(int count) {
    return 'እንደገና መሞከር ያልተሳካውን $count ሰነድ ብቻ ይልካል፤ የተሰቀሉት አይደገሙም።';
  }

  @override
  String visitEvidenceNotFound(String id) {
    return 'በመታወቂያ $id ቅሬታ አልተገኘም።';
  }

  @override
  String get visitEvidenceSearchFailed => 'ቅሬታውን መፈለግ አልተቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get visitEvidencePickFirst => 'ከማስገባትዎ በፊት ትክክለኛ የቅሬታ መታወቂያ ይፈልጉ።';

  @override
  String get grievanceOneLocation => 'በአንድ ጊዜ አንድ ቦታ ብቻ።';

  @override
  String get grievanceSubmitter => 'አቅራቢ';

  @override
  String get grievanceEvidenceTitle => 'የማስረጃ ሰነዶች';

  @override
  String cropSurveySubmitTitle(String name) {
    return 'የ$name የተዘራ ሰብል ዳሰሳ ይገባ?';
  }
}
