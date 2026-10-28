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
  String get grievanceStatusSubmitted => 'ገብቷል';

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
      'JPG፣ PNG፣ PDF ወይም MP3 እስከ 10ሜባ · እስከ 10 ፋይሎች';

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
  String get grievanceSubmitFailed => 'ቅሬታውን ማስገባት አልተሳካም። እንደገና ይሞክሩ።';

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
  String get emailRequiredLabel => 'ኢሜይል *';

  @override
  String get emailSignInHint => 'በዚህ አድራሻ ይገባሉ።';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get phoneRequiredLabel => 'ስልክ ቁጥር *';

  @override
  String get password => 'የይለፍ ቃል';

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
  String get farmerSignIn => 'እንኳን በደህና ተመለሱ !';

  @override
  String get signInSubtitle => 'የእርሻ አገልግሎቶችን፣ የገበያ ዋጋዎችን እና ሌሎችንም ለማግኘት ይግቡ።';

  @override
  String get rememberMe => 'አስታውሰኝ';

  @override
  String get forgotPassword => 'የይለፍ ቃል ረሱ?';

  @override
  String get forgotPasswordMessage =>
      'የዚህ ኢሜይል የይለፍ ቃል ዳግም ማስጀመር ኢሜይል እስኪገኝ ድረስ በዚህ ስልክ ላይ ይቆያል።';

  @override
  String get continueToSignIn => 'ለመግባት ይቀጥሉ';

  @override
  String get newToOan => 'አዲስ ወደ OAN?';

  @override
  String get registerAccount => 'መለያ ይመዝገቡ';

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
}
