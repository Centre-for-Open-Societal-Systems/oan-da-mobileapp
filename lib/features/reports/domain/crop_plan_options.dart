import 'crop_geo.dart';
import 'farmer_crops.dart';

const String cropPlanningSection = 'cropsown_planning_details_section_01';
const String cropClusterSection = 'cropsown_cluster_details_section_01';

/// Text and dropdown values for the Planning tab, taken from one submission.
class CropPlanFill {
  const CropPlanFill({
    this.text = const <String, String>{},
    this.picked = const <String, String>{},
  });

  final Map<String, String> text;
  final Map<String, String> picked;

  bool get isEmpty => text.isEmpty && picked.isEmpty;
}

/// Maps a saved planning and cluster record onto the Planning form.
CropPlanFill cropPlanFromValues(CropFieldValues values) {
  final Map<String, String> text = <String, String>{};
  final Map<String, String> picked = <String, String>{};

  void write(String key, String raw, {bool date = false}) {
    final String value = date ? cropPlanDate(raw) : raw.trim();
    if (value.isNotEmpty) {
      text[key] = value;
    }
  }

  void choose(String key, String raw, List<String> options) {
    final String value = cropPlanChoice(raw, options);
    if (value.isNotEmpty) {
      picked[key] = value;
    }
  }

  String plan(String field) => _known(values, cropPlanningSection, field);
  String cluster(String field) => _known(values, cropClusterSection, field);

  write('landId', plan('land_id'));
  write('landArea', plan('land_area'));
  write(
    'gps',
    plan('gps_coordinate').isNotEmpty
        ? plan('gps_coordinate')
        : _pair(plan('latitude'), plan('longitude')),
  );
  write('startGc', plan('start_gc'), date: true);
  write('endGc', plan('end_gc'), date: true);
  write('startMonth', plan('start_month'));
  write('startDay', plan('start_day'));
  write('endMonth', plan('end_month'));
  write('endDay', plan('end_day'));
  write('localName', plan('local_name'));
  write('scientific', plan('scientific_name'));
  write('plannedGc', plan('planned_date'), date: true);
  write('growth', plan('growth_duration_days'));
  write('plannedArea', plan('planned_area'));
  write('yield', plan('expected_yield'));
  write('seedQty', plan('planned_seed_qty'));
  write('fertQty', plan('planned_fertilizer_qty'));
  write('labour', plan('planned_labor'));
  write('daName', plan('da_name'));
  write('daPhone', plan('da_mobile_number'));
  write('supervisorName', plan('supervisor_name'));
  write('supervisorPhone', plan('supervisor_mobile_number'));

  final String registered = _plotRegistered(plan('is_plot_not_registered'));
  if (registered.isNotEmpty) {
    picked['plotRegistered'] = registered;
  }
  choose('plotCategory', plan('plot_category'), cropPlotCategoryOptions);
  choose('ownership', plan('ownership_type'), cropOwnershipOptions);
  choose('soil', plan('soil_fertility_type'), cropSoilOptions);
  choose('planRegion', plan('region'), const <String>[]);
  choose('planZone', plan('zone'), const <String>[]);
  choose('planWoreda', plan('woreda'), const <String>[]);
  choose('planKebele', plan('kebele'), const <String>[]);
  write('latitude', values.value('', 'latitude'));
  write('longitude', values.value('', 'longitude'));
  final String season = cropPlanSeason(
    plan('season').isNotEmpty
        ? plan('season')
        : values.value('', 'production_season'),
  );
  if (season.isNotEmpty) {
    picked['season'] = season;
  }
  choose('crop', plan('commodity'), cropCommodityOptions);
  choose('category', plan('crop_category'), cropCategoryOptions);
  choose('croppingSystem', plan('cropping_system'), cropCroppingSystemOptions);
  choose('seedType', plan('seed_class'), cropSeedTypeOptions);
  choose('seedSource', plan('seed_source'), cropSeedSourceOptions);
  choose('variety', plan('seed_variety'), cropVarietyOptions);
  choose('fertilizer', plan('planned_fertilizer_type'), cropFertilizerOptions);
  choose('water', plan('water_source'), cropWaterOptions);
  choose('method', plan('water_source_method'), cropMethodOptions);
  choose('frequency', plan('water_source_frequency'), cropFrequencyOptions);

  write('clusterId', cluster('cluster_id'));
  write('fpcName', cluster('cluster_name'));
  write('establishedGc', cluster('establishing_date'), date: true);
  write('subKebele', cluster('sub_kebele'));
  write('plotLat', cluster('latitude'));
  write('plotLng', cluster('longitude'));
  write('reference', cluster('reference'));
  write('timad', cluster('cluster_area_timad'));
  write('planHa', cluster('cluster_plan'));
  write('collectedLand', cluster('collected_land'));
  write('collectedQuintal', cluster('collected_quintal'));
  write('collectedHa', cluster('collected_by_combiner'));
  write('smallholders', cluster('number_of_smallholders'));
  choose('agro', cluster('agro_ecological_zone'), const <String>[]);
  choose('primary', cluster('primary_commodity'), cropCommodityOptions);
  choose('secondary', cluster('secondary_commodity'), cropCommodityOptions);
  choose('fpcType', cluster('fpc_type'), cropFpcTypeOptions);
  choose('leader', cluster('leader'), const <String>[]);
  choose('coLeader', cluster('co_leader'), const <String>[]);
  choose('coordinator', cluster('coordinator'), const <String>[]);
  choose('secretary', cluster('secretary'), const <String>[]);
  final String clusterSeason = cropPlanSeason(cluster('season'));
  if (clusterSeason.isNotEmpty) {
    picked['season'] = clusterSeason;
  }
  spreadCropFields(text, picked);

  return CropPlanFill(text: text, picked: picked);
}

/// Copies a saved value into the same field on the later crop tabs.
void spreadCropFields(Map<String, String> text, Map<String, String> picked) {
  void copyText(String from, List<String> targets) {
    final String value = text[from] ?? '';
    if (value.isEmpty) {
      return;
    }
    for (final String target in targets) {
      final String current = text[target] ?? '';
      if (current.isEmpty || current == '0') {
        text[target] = value;
      }
    }
  }

  void copyPick(String from, List<String> targets) {
    final String value = picked[from] ?? '';
    if (value.isEmpty) {
      return;
    }
    for (final String target in targets) {
      if ((picked[target] ?? '').isEmpty) {
        picked[target] = value;
      }
    }
  }

  copyText('landId', <String>[
    'cultLandId',
    'sowLandId',
    'harLandId',
    'cultClusterLand',
  ]);
  copyText('landArea', <String>['cultLandArea']);
  copyText('startGc', <String>['cultStartGc', 'cultClusterStartGc']);
  copyText('endGc', <String>['cultEndGc', 'cultClusterEndGc']);
  copyText('startMonth', <String>['cultStartMonth', 'cultClusterStartMonth']);
  copyText('startDay', <String>['cultStartDay', 'cultClusterStartDay']);
  copyText('endMonth', <String>['cultEndMonth', 'cultClusterEndMonth']);
  copyText('endDay', <String>['cultEndDay', 'cultClusterEndDay']);
  copyText('localName', <String>['cultLocalName']);
  copyText('scientific', <String>['cultScientific']);
  copyText('growth', <String>['cultGrowth']);
  copyText('plannedArea', <String>['cultArea', 'sowArea']);
  copyText('yield', <String>['cultYield']);
  copyText('seedQty', <String>['cultSeedQty']);
  copyText('fertQty', <String>['cultFertQty', 'sowFertQty']);
  copyText('daName', <String>['cultDaName', 'sowDaName', 'harDaName']);
  copyText('daPhone', <String>['cultDaPhone', 'sowDaPhone', 'harDaPhone']);
  copyText('supervisorName', <String>[
    'cultSupervisorName',
    'sowSupervisorName',
    'harSupervisorName',
  ]);
  copyText('supervisorPhone', <String>[
    'cultSupervisorPhone',
    'sowSupervisorPhone',
    'harSupervisorPhone',
  ]);
  copyText('fpcName', <String>['cultFpcName', 'sowFpcName', 'harFpcName']);
  copyText('plotLat', <String>['cultLat', 'latitude']);
  copyText('plotLng', <String>['cultLng', 'longitude']);
  copyText('subKebele', <String>['cultSubKebele']);
  copyText('reference', <String>['cultReference']);
  copyText('establishedGc', <String>['cultEstablishedGc']);
  copyPick('season', <String>[
    'cultSeason',
    'sowSeason',
    'sowClusterSeason',
    'cultClusterSeason',
  ]);
  copyPick('crop', <String>['cultCrop', 'sowCrop', 'harCrop']);
  copyPick('category', <String>['cultCategory']);
  copyPick('croppingSystem', <String>['cultSystem']);
  copyPick('seedType', <String>['cultSeedType']);
  copyPick('seedSource', <String>['cultSeedSource']);
  copyPick('variety', <String>['cultVariety']);
  copyPick('fertilizer', <String>['cultFertilizer', 'sowFertilizer']);
  copyPick('water', <String>['cultWater', 'cultClusterWater']);
  copyPick('method', <String>['cultMethod', 'cultClusterMethod']);
  copyPick('frequency', <String>['cultFrequency', 'cultClusterFrequency']);
  copyPick('plotRegistered', <String>['cultPlotRegistered']);
  copyPick('planRegion', <String>['cultRegion']);
  copyPick('planZone', <String>['cultZone']);
  copyPick('planWoreda', <String>['cultWoreda']);
  copyPick('planKebele', <String>['cultKebele']);
  copyPick('primary', <String>['cultPrimary']);
  copyPick('secondary', <String>['cultSecondary']);
  copyPick('agro', <String>['cultAgro', 'sowAgro']);
  copyPick('fpcType', <String>['cultFpcType']);
  copyPick('leader', <String>['cultLeader']);
  copyPick('coLeader', <String>['cultCoLeader']);
  copyPick('coordinator', <String>['cultCoordinator']);
  copyPick('secretary', <String>['cultSecretary']);
}

/// `2026-01-01` becomes `01/01/2026`. Other text is kept.
String cropPlanDate(String raw) {
  final RegExpMatch? match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})')
      .firstMatch(raw.trim());
  if (match == null) {
    return raw.trim();
  }
  return '${match.group(3)}/${match.group(2)}/${match.group(1)}';
}

/// Season codes from the submission, stored as the Planning menu ids.
String cropPlanSeason(String raw) {
  final String value = raw.trim().toUpperCase();
  if (value.contains('BELG')) {
    return 'belg';
  }
  if (value.contains('IRRIGATION')) {
    return 'irrigation';
  }
  if (value.contains('MEHER')) {
    return 'meher';
  }
  return '';
}

/// Turns a stored code into the label shown in the matching dropdown.
String cropPlanChoice(String raw, List<String> options) {
  final String value = raw.trim();
  if (value.isEmpty) {
    return '';
  }
  if (options.contains(value)) {
    return value;
  }
  String body = value;
  for (final String prefix in const <String>[
    'CROPCAT_',
    'SEEDSRC_',
    'CROP_',
    'SEED_',
    'FERT_',
    'VAR_',
    'WS_',
    'SF_',
  ]) {
    if (body.startsWith(prefix) && body.length > prefix.length) {
      body = body.substring(prefix.length);
      break;
    }
  }
  final String titled = body
      .split('_')
      .where((String part) => part.isNotEmpty)
      .map((String part) {
        final String lower = part.toLowerCase();
        return '${lower[0].toUpperCase()}${lower.substring(1)}';
      })
      .join(' ');
  if (options.contains(titled)) {
    return titled;
  }
  return value;
}

String _section(CropFieldValues values, String section, String field) {
  return values.bySectionField['$section.$field'] ?? '';
}

String _known(CropFieldValues values, String section, String field) {
  final String specific = _section(values, section, field);
  if (specific.isNotEmpty) {
    return specific;
  }
  return values.byField[field] ?? '';
}

String _pair(String latitude, String longitude) {
  if (latitude.isEmpty || longitude.isEmpty) {
    return '';
  }
  return '$latitude,$longitude';
}

String _plotRegistered(String raw) {
  if (raw == 'true') {
    return 'false';
  }
  if (raw == 'false') {
    return 'true';
  }
  return raw;
}

/// Dropdown choices for the Planning tab, matching the web menus.
List<CropGeoValue> cropPlanChoices(List<String> names) {
  return <CropGeoValue>[
    for (final String name in names) CropGeoValue(id: name, name: name),
  ];
}

const List<CropGeoValue> cropPlotRegisteredChoices = <CropGeoValue>[
  CropGeoValue(id: 'true', name: 'Yes'),
  CropGeoValue(id: 'false', name: 'No'),
];

const List<String> cropPlotCategoryOptions = <String>[
  'ANNUAL_CROP',
  'PERENNIAL_CROP',
  'BIENNIAL_CROP',
];

const List<String> cropOwnershipOptions = <String>[
  'OWNER',
  'Crop Sharing',
  'Family Gift',
  'Owner',
  'Tenant',
];

const List<String> cropSoilOptions = <String>['High', 'Medium', 'Low'];

const List<String> cropCategoryOptions = <String>[
  'Cereal',
  'Food Legume',
  'Oilseed',
  'Fruit Vegetable',
  'Root Tuber',
  'Stimulant',
  'Industrial',
  'Spice Medicinal Aromatic',
  'Other',
];

const List<String> cropCroppingSystemOptions = <String>[
  'MONO_CROPPING',
  'INTER_CROPPING',
];

const List<String> cropSeedTypeOptions = <String>['LOCAL', 'IMPROVED'];

const List<String> cropSeedSourceOptions = <String>[
  'GOVERNMENT / WOREDS AGRICULTURE',
  'AGRICULTURE COOPERATIVE / UNION',
  'PRIVATE SEED ENTERPRISE',
  'FARMER-TO-FARMER EXCHANGE / SAVED',
];

const List<String> cropVarietyOptions = <String>['Teff Quncho'];

const List<String> cropFpcTypeOptions = <String>['GREEN'];

const List<String> cropAgroOptions = <String>[
  'KOLLA',
  'WOINA_DEGA',
  'DEGA',
  'WURCH',
  'BEREHA',
];

const List<String> cropCultivationTypeOptions = <String>[
  'OXEN_TILLAGE',
  'EQUINE_OTHER',
  'TRACTOR_PLOUGHING',
  'POWER_TILLER',
  'COMBINE_HARVESTER',
  'THRASHING_MACHINE',
  'FAMILY_LABOR',
  'DEBO_JIGI',
  'HIRED_LABOR',
  'TRACTOR_OXEN',
  'OXEN_MANUAL',
];

const List<String> cropClusterStatusOptions = <String>[
  'CLUSTER',
  'INDEPENDENT',
];

const List<String> cropPesticideTypeOptions = <String>[
  'insecticide',
  'fungicide',
  'herbicide',
  'rodenticide',
  'bactericide',
  'nematicide',
  'acaricide',
  'molluscicide',
  'termiticide',
  'avicide',
  'piscicide',
  'algicide',
  'virucide',
];

const List<String> cropControlMethodOptions = <String>[
  'chemical_spray',
  'hand_picking',
  'early_harvesting',
];

const List<String> cropWeedicideTypeOptions = <String>[
  'pre_emergent',
  'post_emergent',
  'systemic',
  'contact',
  'graminicide',
  'broadleaf',
  'sedge',
  'aquatic',
  'foliar',
  'soil',
];

const List<String> cropFungicideTypeOptions = <String>[
  'fungicide',
  'bactericide',
];

const List<String> cropNutrientTypeOptions = <String>[
  'macronutrient',
  'secondary_nutrient',
  'micronutrient',
];

const List<String> cropNutrientControlOptions = <String>[
  'soil_application',
  'foliar_spray',
  'organic_amendment',
  'cultural',
];

const List<String> cropAmendmentTypeOptions = <String>['organic', 'inorganic'];

const List<String> cropShockTypeOptions = <String>[
  'frost',
  'flood',
  'hail',
  'drought',
];

const List<String> cropClimateControlOptions = <String>[
  'drainage',
  'irrigation',
  'shelter',
  'replanting',
  'windbreak',
  'none',
];

const List<String> cropRecoveryTypeOptions = <String>[
  'soil_conditioner',
  'replanting_material',
  'irrigation_equipment',
  'none',
];

const List<String> cropGrowthStageOptions = <String>[
  'EMERGENCE',
  'VEGETATIVE',
  'FLOWERING',
  'MATURITY',
];

const List<String> cropSeverityOptions = <String>['LOW', 'MEDIUM', 'HIGH'];

const List<String> cropFertilizerOptions = <String>[
  'Urea',
  'Dap',
  'Nps',
  'Npsb',
  'Npsznb',
  'Compost',
  'Manure',
  'Bio Rhizo',
  'Zinc Boron',
  'Lime',
];

const List<String> cropWaterOptions = <String>[
  'Rainfed',
  'Irrigation Ground',
  'Irrigation Surface',
  'Well Ground',
  'Water Harvesting',
  'Surface Water',
];

const List<String> cropMethodOptions = <String>[
  'SURFACE',
  'Drip',
  'Manual',
  'Other',
  'Sprinkler',
  'Surface',
];

const List<String> cropFrequencyOptions = <String>[
  'DAILY',
  'WEEKLY',
  'BIWEEKLY',
  'MONTHLY',
  'AS_NEEDED',
  'OTHER',
];

const List<String> cropCommodityOptions = <String>[
  'Teff',
  'Quinoa',
  'Bread Wheat',
  'Durum Wheat',
  'Triticale',
  'Emmer Wheat',
  'Buckwheat',
  'Barley',
  'Malt Barley',
  'Sorghum',
  'Finger Millet',
  'Pearl Millet',
  'Foxtail Millet',
  'Maize',
  'Rice',
  'Faba Bean',
  'Chickpea',
  'Lentil',
  'Field Pea',
  'Dekoko',
  'Cowpea',
  'Haricot Bean',
  'Grass Pea',
  'Mung Bean',
  'Adzuki Bean',
  'Lima Bean',
  'Common Bean',
  'Noug',
  'Linseed',
  'Rapeseed',
  'Ethiopian Mustard',
  'Sunflower',
  'Safflower',
  'Soybean',
  'Sesame',
  'Groundnut',
  'Wine Grape',
  'Peach',
  'Banana',
  'Mango',
  'Pineapple',
  'Avocado',
  'Ziziphus',
  'Fig',
  'Papaya',
  'Date Palm',
  'Garlic',
  'Shallot',
  'Carrot',
  'Lettuce',
  'Snap Bean',
  'Cauliflower',
  'Snow Pea',
  'Pepper',
  'Tomato',
  'Onion',
  'Cabbage',
  'Watermelon',
  'Muskmelon',
  'Green Courgette',
  'Yellow Courgette',
  'Broccoli',
  'Snap Pea',
  'Sweet Corn',
  'Fine Bush Bean',
  'Okra',
  'Anchote',
  'Amaranth',
  'Pak Choi',
  'Eggplant',
  'Cucumber',
  'Summer Squash',
  'Potato',
  'Sweet Potato',
  'Red Beet',
  'Taro',
  'Cassava',
  'Enset',
  'Yam',
  'Coffee',
  'Cotton',
  'Kenaf',
  'Vernonia',
  'Castor',
  'Camelina',
  'Sugarcane',
  'Tobacco',
  'Cacao',
  'Sweet Annie',
  'Pyrethrum',
  'African Marigold',
  'Chamomile',
  'Stevia',
  'Hibiscus',
  'Citronella Grass',
  'Lemongrass',
  'Peppermint',
  'Spearmint',
  'Japanese Mint',
  'Spanish Mint',
  'Geranium',
  'Lemon Verbena',
  'Lavender',
  'Marjoram Oregano',
  'Sage',
  'Rosemary',
  'Lemon Scented Eucalyptus',
  'Palmarosa',
  'Black Pepper',
  'Ginger',
  'Turmeric',
  'Cardamom',
  'Vanilla',
  'Coriander',
  'Black Cumin',
  'White Cumin',
  'Fenugreek',
  'Basil',
  'Korarima',
  'Rose',
  'Other',
  'Oat',
  'Pigeon Pea',
  'Alfalfa',
  'Brachiaria',
];

/// Body for `POST /farmers/{id}/crops` when Planning Save & Next is tapped.
Map<String, Object?> cropPlanningPayload({
  required String farmerId,
  required String faydaId,
  required String cropYear,
  required String regionId,
  required String regionName,
  required String zoneId,
  required String zoneName,
  required String woredaId,
  required String woredaName,
  required String kebeleId,
  required String kebeleName,
  required Map<String, String> text,
  required Map<String, String> picked,
}) {
  final String season = cropSeasonApi(picked['season'] ?? '');
  final List<Map<String, Object?>> hierarchy = <Map<String, Object?>>[
    if (regionId.isNotEmpty) _level('l1', 'region', regionName, regionId),
    if (zoneId.isNotEmpty) _level('l2', 'zone', zoneName, zoneId),
    if (woredaId.isNotEmpty) _level('l3', 'woreda', woredaName, woredaId),
    if (kebeleId.isNotEmpty) _level('l4', 'kebele', kebeleName, kebeleId),
  ];
  final String lowest = kebeleId.isNotEmpty
      ? kebeleId
      : woredaId.isNotEmpty
      ? woredaId
      : zoneId.isNotEmpty
      ? zoneId
      : regionId;
  final Map<String, Object?> plan = _planRecord(text, picked, season);
  final Map<String, Object?> cluster = _clusterRecord(text, picked, season);
  return <String, Object?>{
    'form': 'planning',
    'sections': <Object?>[
      <String, Object?>{
        'section_id': 'crop_farmer_lookup',
        'records': <Object?>[
          <String, Object?>{
            'farmer_id': farmerId,
            if (faydaId.isNotEmpty) 'fayda_fan_id': faydaId,
          },
        ],
      },
      <String, Object?>{
        'section_id': 'cropsown_intake_season_section_01',
        'records': <Object?>[
          <String, Object?>{
            if (cropYear.isNotEmpty) 'crop_year': cropYear,
            if (season.isNotEmpty) 'production_season': season,
          },
        ],
      },
      if (hierarchy.isNotEmpty)
        <String, Object?>{
          'section_id': 'cropsown_cropsown_location_section_03',
          'records': <Object?>[
            <String, Object?>{
              if (regionId.isNotEmpty) 'l1': regionId,
              if (zoneId.isNotEmpty) 'l2': zoneId,
              if (woredaId.isNotEmpty) 'l3': woredaId,
              if (kebeleId.isNotEmpty) 'l4': kebeleId,
              if (lowest.isNotEmpty) 'geo_lowest_level_value_id': lowest,
              'geo_code_hierarchy_json': <String, Object?>{
                'hierarchy': hierarchy,
                if (lowest.isNotEmpty) 'lowest_level_value_id': lowest,
              },
            },
          ],
        },
      <String, Object?>{
        'section_id': cropPlanningSection,
        'records': <Object?>[plan],
      },
      <String, Object?>{
        'section_id': cropClusterSection,
        'records': <Object?>[cluster],
      },
    ],
  };
}

String cropSeasonApi(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'meher':
    case 'season_meher':
      return 'SEASON_MEHER';
    case 'belg':
    case 'season_belg':
      return 'SEASON_BELG';
    case 'irrigation':
    case 'season_irrigation':
      return 'SEASON_IRRIGATION';
    default:
      return raw.trim();
  }
}

Map<String, Object?> _level(
  String levelId,
  String level,
  String name,
  String valueId,
) {
  return <String, Object?>{
    'level_id': levelId,
    'level': level,
    if (name.isNotEmpty) 'level_mnemonic': name,
    'level_value_id': valueId,
  };
}

Map<String, Object?> _planRecord(
  Map<String, String> text,
  Map<String, String> picked,
  String season,
) {
  final Map<String, Object?> record = <String, Object?>{};
  void copy(String api, String key, {bool date = false}) {
    final String raw = text[key] ?? '';
    final String value = date ? _apiDate(raw) : raw.trim();
    if (value.isNotEmpty) {
      record[api] = value;
    }
  }

  void number(String api, String key) {
    final Object? value = _apiNumber(text[key] ?? '');
    if (value != null) {
      record[api] = value;
    }
  }

  void code(String api, String key, String Function(String raw) map) {
    final String value = map(picked[key] ?? '');
    if (value.isNotEmpty) {
      record[api] = value;
    }
  }

  final String registered = picked['plotRegistered'] ?? '';
  if (registered == 'true' || registered == 'false') {
    record['is_plot_registered'] = registered == 'true';
  }
  copy('land_id', 'landId');
  code('plot_category', 'plotCategory', (String raw) => raw);
  code('ownership_type', 'ownership', _ownershipApi);
  number('land_area', 'landArea');
  code('soil_fertility_type', 'soil', (String raw) => _prefixed(raw, 'SF_'));
  code('region', 'planRegion', (String raw) => raw);
  code('zone', 'planZone', (String raw) => raw);
  code('woreda', 'planWoreda', (String raw) => raw);
  code('kebele', 'planKebele', (String raw) => raw);
  copy('gps_coordinate', 'gps');
  if (season.isNotEmpty) {
    record['season'] = season;
  }
  copy('start_gc', 'startGc', date: true);
  copy('end_gc', 'endGc', date: true);
  number('start_month', 'startMonth');
  number('start_day', 'startDay');
  number('end_month', 'endMonth');
  number('end_day', 'endDay');
  code('commodity', 'crop', (String raw) => _prefixed(raw, 'CROP_'));
  code('crop_category', 'category', (String raw) => _prefixed(raw, 'CROPCAT_'));
  copy('local_name', 'localName');
  copy('scientific_name', 'scientific');
  code('cropping_system', 'croppingSystem', (String raw) => raw);
  copy('planned_date', 'plannedGc', date: true);
  number('growth_duration_days', 'growth');
  number('planned_area', 'plannedArea');
  number('expected_yield', 'yield');
  code('seed_class', 'seedType', (String raw) => raw);
  code('seed_source', 'seedSource', (String raw) => raw);
  code('seed_variety', 'variety', (String raw) => _prefixed(raw, 'VAR_'));
  number('planned_seed_qty', 'seedQty');
  code(
    'planned_fertilizer_type',
    'fertilizer',
    (String raw) => _prefixed(raw, 'FERT_'),
  );
  number('planned_fertilizer_qty', 'fertQty');
  number('planned_labor', 'labour');
  code('water_source', 'water', (String raw) => _prefixed(raw, 'WS_'));
  code('water_source_method', 'method', _methodApi);
  code('water_source_frequency', 'frequency', (String raw) => raw);
  copy('da_name', 'daName');
  copy('da_mobile_number', 'daPhone');
  copy('supervisor_name', 'supervisorName');
  copy('supervisor_mobile_number', 'supervisorPhone');
  return record;
}

Map<String, Object?> _clusterRecord(
  Map<String, String> text,
  Map<String, String> picked,
  String season,
) {
  final Map<String, Object?> record = <String, Object?>{};
  void copy(String api, String key, {bool date = false}) {
    final String raw = text[key] ?? '';
    final String value = date ? _apiDate(raw) : raw.trim();
    if (value.isNotEmpty) {
      record[api] = value;
    }
  }

  void number(String api, String key) {
    final Object? value = _apiNumber(text[key] ?? '');
    if (value != null) {
      record[api] = value;
    }
  }

  void code(String api, String key, String Function(String raw) map) {
    final String value = map(picked[key] ?? '');
    if (value.isNotEmpty) {
      record[api] = value;
    }
  }

  copy('land_id', 'landId');
  copy('cluster_id', 'clusterId');
  copy('cluster_name', 'fpcName');
  if (season.isNotEmpty) {
    record['season'] = season;
  }
  copy('start_gc', 'startGc', date: true);
  copy('end_gc', 'endGc', date: true);
  number('start_month', 'startMonth');
  number('start_day', 'startDay');
  number('end_month', 'endMonth');
  number('end_day', 'endDay');
  copy('establishing_date', 'establishedGc', date: true);
  code('region', 'planRegion', (String raw) => raw);
  code('zone', 'planZone', (String raw) => raw);
  code('woreda', 'planWoreda', (String raw) => raw);
  code('kebele', 'planKebele', (String raw) => raw);
  copy('sub_kebele', 'subKebele');
  code('agro_ecological_zone', 'agro', (String raw) => raw);
  copy('latitude', 'plotLat');
  copy('longitude', 'plotLng');
  copy('reference', 'reference');
  code('primary_commodity', 'primary', (String raw) => _prefixed(raw, 'CROP_'));
  code(
    'secondary_commodity',
    'secondary',
    (String raw) => _prefixed(raw, 'CROP_'),
  );
  code('fpc_type', 'fpcType', (String raw) => raw.toUpperCase());
  code('leader', 'leader', (String raw) => raw);
  code('co_leader', 'coLeader', (String raw) => raw);
  code('coordinator', 'coordinator', (String raw) => raw);
  code('secretary', 'secretary', (String raw) => raw);
  number('cluster_area_timad', 'timad');
  number('cluster_plan', 'planHa');
  number('collected_land', 'collectedLand');
  number('collected_quintal', 'collectedQuintal');
  number('collected_by_combiner', 'collectedHa');
  code('water_source', 'water', (String raw) => _prefixed(raw, 'WS_'));
  code('water_source_method', 'method', _methodApi);
  code('water_source_frequency', 'frequency', (String raw) => raw);
  number('number_of_smallholders', 'smallholders');
  copy('da_name', 'daName');
  copy('da_mobile_number', 'daPhone');
  copy('supervisor_name', 'supervisorName');
  copy('supervisor_mobile_number', 'supervisorPhone');
  return record;
}

String _prefixed(String raw, String prefix) {
  final String value = raw.trim();
  if (value.isEmpty || value.startsWith(prefix)) {
    return value;
  }
  if (RegExp(r'^[A-Z0-9_]+$').hasMatch(value)) {
    return value;
  }
  final String slug = value
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return '$prefix$slug';
}

String _ownershipApi(String raw) {
  final String value = raw.trim();
  if (value.isEmpty || value.startsWith('OWNERSHIP_TYPE_')) {
    return value;
  }
  if (value.toUpperCase() == 'OWNER') {
    return 'OWNERSHIP_TYPE_OWNER';
  }
  return _prefixed(value, 'OWNERSHIP_TYPE_');
}

String _methodApi(String raw) {
  final String value = raw.trim();
  if (value.isEmpty || value.startsWith('WATER_SOURCE_METHOD_')) {
    return value;
  }
  final String slug = value
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return 'WATER_SOURCE_METHOD_$slug';
}

String _apiDate(String raw) {
  final RegExpMatch? match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$')
      .firstMatch(raw.trim());
  if (match == null) {
    return raw.trim();
  }
  return '${match.group(3)}-${match.group(2)}-${match.group(1)}';
}

/// Body for `POST /farmers/{id}/crops` after every crop step is finished.
Map<String, Object?> cropHarvestPayload({
  required String farmerId,
  required String faydaId,
  required String cropYear,
  required String seasonId,
  required String landId,
  required String commodity,
  required String harvestDate,
  required String qtyHarvested,
  Map<String, Object?> extra = const <String, Object?>{},
}) {
  final String season = cropSeasonApi(seasonId);
  final Map<String, Object?> harvest = <String, Object?>{
    if (landId.trim().isNotEmpty) 'land_id': landId.trim(),
    if (_prefixed(commodity, 'CROP_').isNotEmpty)
      'commodity': _prefixed(commodity, 'CROP_'),
    if (_apiDate(harvestDate).isNotEmpty) 'harvest_date': _apiDate(harvestDate),
    if (_apiNumber(qtyHarvested) != null)
      'qty_harvested': _apiNumber(qtyHarvested),
    ...extra,
  };
  return <String, Object?>{
    'form': 'harvesting',
    'sections': <Object?>[
      <String, Object?>{
        'section_id': 'crop_farmer_lookup',
        'records': <Object?>[
          <String, Object?>{
            'farmer_id': farmerId,
            if (faydaId.isNotEmpty) 'fayda_fan_id': faydaId,
          },
        ],
      },
      <String, Object?>{
        'section_id': 'cropsown_common_intake_season_section_01',
        'records': <Object?>[
          <String, Object?>{
            if (cropYear.isNotEmpty) 'crop_year': cropYear,
            if (season.isNotEmpty) 'production_season': season,
          },
        ],
      },
      <String, Object?>{
        'section_id': 'cropsown_harvest_details_section_01',
        'records': <Object?>[harvest],
      },
    ],
  };
}

Object? _apiNumber(String raw) {
  final String value = raw.trim();
  if (value.isEmpty) {
    return null;
  }
  final int? whole = int.tryParse(value);
  if (whole != null) {
    return whole;
  }
  return double.tryParse(value);
}
