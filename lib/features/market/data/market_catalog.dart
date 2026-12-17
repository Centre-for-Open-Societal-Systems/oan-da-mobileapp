import '../../../core/l10n/app_localizations.dart';
import '../../profile/application/farmer_profile.dart';

/// One NMIS grade. Names that are not already in the catalogs stay here.
class MarketGrade {
  const MarketGrade({
    required this.id,
    required this.cropId,
    required this.variety,
    required this.varietyAm,
    required this.market,
    required this.marketAm,
    required this.place,
    required this.placeAm,
    required this.regionId,
    required this.crop,
    required this.price,
    required this.weeklyChange,
    required this.updated,
    required this.updatedAm,
    this.unit = 'qt',
    this.nearby = const <NearbyMarket>[],
  });

  final String id;
  final String cropId;
  final String variety;
  final String varietyAm;
  final String market;
  final String marketAm;
  final String place;
  final String placeAm;
  final String regionId;
  final bool crop;
  final int price;
  final double weeklyChange;
  final String updated;
  final String updatedAm;

  /// `qt`, `head`, or `bird`.
  final String unit;
  final List<NearbyMarket> nearby;

  String varietyOf(bool amharic) => amharic ? varietyAm : variety;

  String marketOf(bool amharic) => amharic ? marketAm : market;

  String placeOf(bool amharic) => amharic ? placeAm : place;

  String updatedOf(bool amharic) => amharic ? updatedAm : updated;
}

class NearbyMarket {
  const NearbyMarket({
    required this.name,
    required this.nameAm,
    required this.hub,
    required this.hubAm,
    required this.price,
  });

  final String name;
  final String nameAm;
  final String hub;
  final String hubAm;
  final int price;

  String nameOf(bool amharic) => amharic ? nameAm : name;

  String hubOf(bool amharic) => amharic ? hubAm : hub;
}

class Marketplace {
  const Marketplace({
    required this.id,
    required this.name,
    required this.nameAm,
    required this.regionId,
    required this.kind,
    required this.kindAm,
    this.days = '',
    this.daysAm = '',
  });

  final String id;
  final String name;
  final String nameAm;
  final String regionId;
  final String kind;
  final String kindAm;
  final String days;
  final String daysAm;

  String nameOf(bool amharic) => amharic ? nameAm : name;

  String kindOf(bool amharic) => amharic ? kindAm : kind;

  String daysOf(bool amharic) => amharic ? daysAm : days;
}

const List<MarketGrade> marketGrades = <MarketGrade>[
  MarketGrade(
    id: 'teff-white',
    cropId: 'teff',
    variety: 'White',
    varietyAm: 'ነጭ',
    market: 'Ehil Berenda',
    marketAm: 'እህል በረንዳ',
    place: 'Addis',
    placeAm: 'አዲስ',
    regionId: 'addis-ababa',
    crop: true,
    price: 7800,
    weeklyChange: 2.4,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    nearby: <NearbyMarket>[
      NearbyMarket(
        name: 'Adama/Nazret',
        nameAm: 'አዳማ/ናዝሬት',
        hub: 'Wheat hub',
        hubAm: 'የስንዴ ማዕከል',
        price: 4500,
      ),
      NearbyMarket(
        name: 'Bahir Dar',
        nameAm: 'ባህር ዳር',
        hub: 'Maize hub',
        hubAm: 'የበቆሎ ማዕከል',
        price: 2600,
      ),
    ],
  ),
  MarketGrade(
    id: 'teff-red',
    cropId: 'teff',
    variety: 'Red/Mixed',
    varietyAm: 'ቀይ/ድብልቅ',
    market: 'Ehil Berenda',
    marketAm: 'እህል በረንዳ',
    place: '',
    placeAm: '',
    regionId: 'addis-ababa',
    crop: true,
    price: 6300,
    weeklyChange: 1.8,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'maize-white',
    cropId: 'maize',
    variety: 'White',
    varietyAm: 'ነጭ',
    market: 'Bahir Dar',
    marketAm: 'ባህር ዳር',
    place: '',
    placeAm: '',
    regionId: 'amhara',
    crop: true,
    price: 2600,
    weeklyChange: -3.5,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'wheat-bread',
    cropId: 'wheat',
    variety: 'Bread',
    varietyAm: 'ዳቦ',
    market: 'Adama/Nazret',
    marketAm: 'አዳማ/ናዝሬት',
    place: '',
    placeAm: '',
    regionId: 'oromia',
    crop: true,
    price: 4500,
    weeklyChange: 1.2,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'sorghum-red',
    cropId: 'sorghum',
    variety: 'Red',
    varietyAm: 'ቀይ',
    market: 'Mekelle',
    marketAm: 'መቀሌ',
    place: '',
    placeAm: '',
    regionId: 'tigray',
    crop: true,
    price: 3300,
    weeklyChange: -0.8,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'barley-food',
    cropId: 'barley',
    variety: 'Food',
    varietyAm: 'ምግብ',
    market: 'Hawassa',
    marketAm: 'ሀዋሳ',
    place: '',
    placeAm: '',
    regionId: 'sidama',
    crop: true,
    price: 3600,
    weeklyChange: 1.4,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'coffee-washed',
    cropId: 'coffee',
    variety: 'Washed',
    varietyAm: 'የታጠበ',
    market: 'Jimma',
    marketAm: 'ጅማ',
    place: '',
    placeAm: '',
    regionId: 'oromia',
    crop: true,
    price: 21000,
    weeklyChange: 4.1,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'coffee-unwashed',
    cropId: 'coffee',
    variety: 'Unwashed',
    varietyAm: 'ያልታጠበ',
    market: 'Jimma',
    marketAm: 'ጅማ',
    place: '',
    placeAm: '',
    regionId: 'oromia',
    crop: true,
    price: 17500,
    weeklyChange: 3.6,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'sesame-white',
    cropId: 'sesame',
    variety: 'White',
    varietyAm: 'ነጭ',
    market: 'Dire Dawa',
    marketAm: 'ድሬዳዋ',
    place: '',
    placeAm: '',
    regionId: 'dire-dawa',
    crop: true,
    price: 10500,
    weeklyChange: 2.2,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'chickpea-desi',
    cropId: 'chickpea',
    variety: 'Desi',
    varietyAm: 'ደሲ',
    market: 'Shashemene',
    marketAm: 'ሻሸመኔ',
    place: '',
    placeAm: '',
    regionId: 'oromia',
    crop: true,
    price: 6600,
    weeklyChange: 1.1,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
  ),
  MarketGrade(
    id: 'ox',
    cropId: 'ox',
    variety: 'Live animal',
    varietyAm: 'ሕያው እንስሳ',
    market: 'Ehil Berenda',
    marketAm: 'እህል በረንዳ',
    place: 'Addis',
    placeAm: 'አዲስ',
    regionId: 'addis-ababa',
    crop: false,
    price: 7800,
    weeklyChange: 2.4,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    unit: 'head',
  ),
  MarketGrade(
    id: 'cow',
    cropId: 'cow',
    variety: 'Adult',
    varietyAm: 'ጎልማሳ',
    market: 'Bahir Dar',
    marketAm: 'ባህር ዳር',
    place: '',
    placeAm: '',
    regionId: 'amhara',
    crop: false,
    price: 2600,
    weeklyChange: -3.5,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    unit: 'head',
  ),
  MarketGrade(
    id: 'sheep',
    cropId: 'sheep',
    variety: 'Adult',
    varietyAm: 'ጎልማሳ',
    market: 'Adama/Nazret',
    marketAm: 'አዳማ/ናዝሬት',
    place: '',
    placeAm: '',
    regionId: 'oromia',
    crop: false,
    price: 4500,
    weeklyChange: 1.2,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    unit: 'head',
  ),
  MarketGrade(
    id: 'goat',
    cropId: 'goat',
    variety: 'Adult',
    varietyAm: 'ጎልማሳ',
    market: 'Jimma',
    marketAm: 'ጅማ',
    place: '',
    placeAm: '',
    regionId: 'oromia',
    crop: false,
    price: 21000,
    weeklyChange: 4.1,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    unit: 'head',
  ),
  MarketGrade(
    id: 'chicken',
    cropId: 'chicken',
    variety: 'Live bird',
    varietyAm: 'ሕያው ወፍ',
    market: 'Mekelle',
    marketAm: 'መቀሌ',
    place: '',
    placeAm: '',
    regionId: 'tigray',
    crop: false,
    price: 650,
    weeklyChange: -0.8,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    unit: 'bird',
  ),
  MarketGrade(
    id: 'camel',
    cropId: 'camel',
    variety: 'Live animal',
    varietyAm: 'ሕያው እንስሳ',
    market: 'Hawassa',
    marketAm: 'ሀዋሳ',
    place: '',
    placeAm: '',
    regionId: 'sidama',
    crop: false,
    price: 3600,
    weeklyChange: 1.4,
    updated: '18 Sep 2026',
    updatedAm: '18 ሴፕቴ 2026',
    unit: 'head',
  ),
];

const List<Marketplace> marketplaces = <Marketplace>[
  Marketplace(
    id: 'ehil-berenda',
    name: 'Ehil Berenda Grain Market',
    nameAm: 'እህል በረንዳ የእህል ገበያ',
    regionId: 'addis-ababa',
    kind: 'Crops',
    kindAm: 'ሰብሎች',
    days: 'Daily',
    daysAm: 'በየቀኑ',
  ),
  Marketplace(
    id: 'kara-alo',
    name: 'Kara Alo Cattle Market',
    nameAm: 'ቃራ አሎ የከብት ገበያ',
    regionId: 'addis-ababa',
    kind: 'Livestock',
    kindAm: 'እንስሳት',
    days: 'Tue/Sat',
    daysAm: 'ማክ/ቅዳ',
  ),
  Marketplace(
    id: 'adama-central',
    name: 'Adama Central Market',
    nameAm: 'አዳማ ማዕከላዊ ገበያ',
    regionId: 'oromia',
    kind: 'Mixed',
    kindAm: 'ድብልቅ',
    days: 'Tue/Fri',
    daysAm: 'ማክ/አርብ',
  ),
  Marketplace(
    id: 'jimma-coffee',
    name: 'Jimma Coffee Market',
    nameAm: 'ጅማ የቡና ገበያ',
    regionId: 'oromia',
    kind: 'Crops',
    kindAm: 'ሰብሎች',
    days: 'Wed',
    daysAm: 'ረቡዕ',
  ),
  Marketplace(
    id: 'bahir-dar',
    name: 'Bahir Dar Open Market',
    nameAm: 'ባህር ዳር ክፍት ገበያ',
    regionId: 'amhara',
    kind: 'Mixed',
    kindAm: 'ድብልቅ',
    days: 'Sat',
    daysAm: 'ቅዳሜ',
  ),
  Marketplace(
    id: 'mekelle',
    name: 'Mekelle Grain & Livestock Market',
    nameAm: 'መቀሌ የእህል እና የእንስሳት ገበያ',
    regionId: 'tigray',
    kind: 'Mixed',
    kindAm: 'ድብልቅ',
    days: 'Wed/Sat',
    daysAm: 'ረቡዕ/ቅዳ',
  ),
  Marketplace(
    id: 'hawassa',
    name: 'Hawassa Daily Market',
    nameAm: 'ሀዋሳ ዕለታዊ ገበያ',
    regionId: 'sidama',
    kind: 'Crops',
    kindAm: 'ሰብሎች',
    days: 'Mon/Thu',
    daysAm: 'ሰኞ/ሐሙስ',
  ),
];

const List<String> marketRegionIds = <String>[
  'addis-ababa',
  'oromia',
  'amhara',
  'tigray',
  'sidama',
  'dire-dawa',
];

/// Region chips on the price lists.
const List<String> priceFilterRegionIds = <String>[
  'addis-ababa',
  'oromia',
  'amhara',
];

String formatGrouped(int value) {
  final String digits = value.abs().toString();
  final StringBuffer out = StringBuffer();
  if (value < 0) {
    out.write('-');
  }
  for (int index = 0; index < digits.length; index++) {
    final int remaining = digits.length - index;
    if (index > 0 && remaining % 3 == 0) {
      out.write(',');
    }
    out.write(digits[index]);
  }
  return out.toString();
}

String formatChange(double value) {
  final String number = value.abs().toStringAsFixed(1);
  return value >= 0 ? '+$number%' : '-$number%';
}

bool marketAmharic(AppLocalizations l10n) => l10n.localeName.startsWith('am');

String regionName(AppLocalizations l10n, String regionId) {
  return switch (regionId) {
    'addis-ababa' => l10n.regionAddisAbaba,
    'oromia' => l10n.regionOromia,
    'amhara' => l10n.regionAmhara,
    'tigray' => l10n.regionTigray,
    'sidama' => l10n.regionSidama,
    'dire-dawa' => l10n.regionDireDawa,
    _ => regionId,
  };
}

String gradeName(AppLocalizations l10n, MarketGrade grade) {
  if (grade.crop) {
    return cropLabel(l10n, grade.cropId);
  }
  return switch (grade.cropId) {
    'ox' => l10n.livestockOx,
    'cow' => l10n.livestockCow,
    'sheep' => l10n.livestockSheep,
    'goat' => l10n.livestockGoat,
    'chicken' => l10n.livestockChicken,
    'camel' => l10n.livestockCamel,
    _ => grade.cropId,
  };
}

String gradeUnit(AppLocalizations l10n, MarketGrade grade) {
  return switch (grade.unit) {
    'head' => l10n.priceUnitHead,
    'bird' => l10n.priceUnitBird,
    _ => l10n.priceUnit,
  };
}

String gradeTitle(AppLocalizations l10n, MarketGrade grade) {
  final bool amharic = marketAmharic(l10n);
  return '${gradeName(l10n, grade)} — ${grade.varietyOf(amharic)}';
}

String gradeSubtitle(AppLocalizations l10n, MarketGrade grade) {
  final bool amharic = marketAmharic(l10n);
  final String variety = grade.varietyOf(amharic);
  final String market = grade.marketOf(amharic);
  final String place = grade.placeOf(amharic);
  if (place.isEmpty) {
    return '$variety · $market';
  }
  return '$variety · $market, $place';
}

String gradeMarketLine(AppLocalizations l10n, MarketGrade grade) {
  final bool amharic = marketAmharic(l10n);
  final String market = grade.marketOf(amharic);
  final String place = grade.placeOf(amharic);
  if (place.isEmpty) {
    return market;
  }
  return '$market, $place';
}

String marketplaceLine(
  AppLocalizations l10n,
  Marketplace market, {
  required bool withDays,
}) {
  final bool amharic = marketAmharic(l10n);
  final String region = regionName(l10n, market.regionId);
  final String kind = market.kindOf(amharic);
  final String days = market.daysOf(amharic);
  if (withDays && days.isNotEmpty) {
    return '$region · $kind · $days';
  }
  return '$region · $kind';
}

MarketGrade? gradeById(String? id) {
  if (id == null) {
    return null;
  }
  for (final MarketGrade grade in marketGrades) {
    if (grade.id == id) {
      return grade;
    }
  }
  return null;
}

Marketplace? marketplaceById(String? id) {
  if (id == null) {
    return null;
  }
  for (final Marketplace market in marketplaces) {
    if (market.id == id) {
      return market;
    }
  }
  return null;
}

List<NearbyMarket> nearbyFor(MarketGrade grade) {
  if (grade.nearby.isNotEmpty) {
    return grade.nearby;
  }
  return <NearbyMarket>[
    for (final MarketGrade other in marketGrades)
      if (other.id != grade.id && other.crop == grade.crop)
        NearbyMarket(
          name: other.market,
          nameAm: other.marketAm,
          hub: '${other.variety} hub',
          hubAm: other.varietyAm,
          price: other.price,
        ),
  ].take(2).toList();
}
