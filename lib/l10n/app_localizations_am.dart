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
  String get welcomeBack => 'እንኳን ደህና መጡ፣ አበበ';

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
  String get navHome => 'መነሻ';

  @override
  String get navCredit => 'ብድር';

  @override
  String get navMarket => 'ገበያ';

  @override
  String get navFaq => 'ጥያቄዎች';

  @override
  String get navMore => 'ተጨማሪ';

  @override
  String get weatherAlerts => 'ማንቂያዎች';

  @override
  String get searchCities => '30 ከተሞችን ይፈልጉ...';

  @override
  String get noCitiesFound => 'ከተማ አልተገኘም';

  @override
  String get sevenDayForecast => 'የ7 ቀን ትንበያ';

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
  String get severityHigh => 'ከፍተኛ';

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
  String get faydaId => 'የፋይዳ መታወቂያ';

  @override
  String get faydaIdValue => 'FY-2026-XXXX';

  @override
  String get landSize => 'የመሬት መጠን';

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
  String get faqSubtitle => 'የእርሻ መሳሪያዎች እና መረጃ';

  @override
  String get cropFaq => 'የሰብል ጥያቄዎች';

  @override
  String get livestockFaq => 'የእንስሳት ጥያቄዎች';

  @override
  String get cropFaqSubtitle => 'ጤፍ፣ በቆሎ፣ ስንዴ፣ ሩዝ';

  @override
  String get livestockFaqSubtitle => 'የወተት ላም፣ ንብ፣ የዓሣ እርባታ';

  @override
  String get pestFaqSubtitle => 'ተባዮችን ለመለየት ፎቶ ያንሱ';

  @override
  String get marketplaces => 'ገበያዎች';

  @override
  String get marketplacesSubtitle => 'በክልል፣ በወረዳ እና በገበያ';

  @override
  String get relatedQuestions => 'ተዛማጅ ጥያቄዎች';

  @override
  String get askAssistant => 'ረዳቱን ይጠይቁ';
}
