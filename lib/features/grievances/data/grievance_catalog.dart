import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';

class GrievanceRecord {
  const GrievanceRecord({
    required this.id,
    required this.reference,
    required this.categoryId,
    required this.typeId,
    required this.regionId,
    required this.woredaId,
    required this.kebele,
    required this.statusId,
    required this.filed,
    required this.updated,
    this.title = '',
    this.description = '',
    this.place = '',
    this.notes = const <GrievanceNote>[],
  });

  final String id;
  final String reference;
  final String categoryId;
  final String typeId;
  final String regionId;
  final String woredaId;
  final String kebele;
  final String statusId;
  final String filed;
  final String updated;
  final String title;
  final String description;
  final String place;
  final List<GrievanceNote> notes;

  GrievanceRecord copyWith({List<GrievanceNote>? notes}) {
    return GrievanceRecord(
      id: id,
      reference: reference,
      categoryId: categoryId,
      typeId: typeId,
      regionId: regionId,
      woredaId: woredaId,
      kebele: kebele,
      statusId: statusId,
      filed: filed,
      updated: updated,
      title: title,
      description: description,
      place: place,
      notes: notes ?? this.notes,
    );
  }
}

class GrievanceNote {
  const GrievanceNote({required this.text, required this.date});

  final String text;
  final String date;
}

const List<String> grievanceFilters = <String>[
  'all',
  'inProgress',
  'resolved',
  'moreInfo',
  'submitted',
];

const List<String> grievanceSubmitterTypes = <String>[
  'cooperative',
  'agent',
  'fpo',
  'farmer',
  'ngo',
  'woreda',
];

const List<String> grievanceChannels = <String>['mobile', 'web'];

const List<String> grievanceKebeles = <String>[
  'kebele01',
  'kebele02',
  'kebele03',
  'kebele04',
  'kebele05',
];

const Map<String, List<String>> grievanceZones = <String, List<String>>{
  'addis': <String>['addis', 'akaki'],
  'oromia': <String>['adama', 'jimma'],
  'amhara': <String>['bahirdar', 'gondar'],
  'tigray': <String>['mekelle', 'adwa'],
  'sidama': <String>['hawassa', 'yirgalem'],
};

const List<String> grievanceCategories = <String>[
  'inputs',
  'schemes',
  'payments',
  'credit',
  'markets',
];

/// Registry service categories for a DA grievance. Labels are the values posted
/// as `service_category`.
const List<String> grievanceServiceCategories = <String>[
  'Agricultural inputs',
  'Inputs',
  'Schemes',
  'Extension, advisory and climate services',
  'Payments',
  'Credit',
  'Programmes, cluster schemes and beneficiaries',
  'Land and tenure',
  'Markets',
  'Compensation',
  'Extension Services',
  'Irrigation and water',
  'Irrigation and Water',
  'Livestock and veterinary',
  'Land and Tenure',
  'Markets and buyer–seller disputes',
  'Credit, payments and subsidies',
  'Livestock and Veterinary',
  'Crop Insurance',
  'Natural resources, environment and climate',
  'Conflict between farmers or communities',
  'Staff conduct and integrity',
  'Cooperatives and unions',
  'Protection, health and safety',
  'Data, privacy and consent',
  'Pest and disease outbreak response',
  'Rural infrastructure',
  'OAN digital services',
  'Other',
  'Not a grievance',
  'Out of scope',
];

/// Grievance types for each service category. Labels are posted as
/// `grievance_type`.
const List<String> _inputGrievanceTypes = <String>[
  'Fertilizer Price Overcharging',
  'Fertilizer Shortage',
  'Input Voucher Not Honoured',
  'Pesticide Availability',
  'Seed Quality Issue',
  'Poor or fake fertilizer / agro-chemical',
];

const Map<String, List<String>> grievanceServiceTypes = <String, List<String>>{
  'Agricultural inputs': _inputGrievanceTypes,
  'Inputs': _inputGrievanceTypes,
  'Fertilizer': _inputGrievanceTypes,
  'Credit': <String>[
    'Collateral Release Delay',
    'Interest Rate Discrepancy',
    'Loan Application Rejected Without Reason',
    'Loan Disbursement Delay',
  ],
};

const List<String> grievanceRegions = <String>[
  'addis',
  'oromia',
  'amhara',
  'tigray',
  'sidama',
];

const Map<String, List<String>> grievanceTypes = <String, List<String>>{
  'credit': <String>['rejected', 'delay', 'terms', 'misuse', 'other'],
  'inputs': <String>['quality', 'germination', 'expired', 'other'],
  'schemes': <String>['benefit', 'eligibility', 'other'],
  'payments': <String>['missing', 'amount', 'other'],
  'markets': <String>['service', 'price', 'other'],
};

const Map<String, List<String>> grievanceWoredas = <String, List<String>>{
  'addis': <String>['akaki', 'bole', 'yeka', 'kolfe'],
  'oromia': <String>['adama', 'bishoftu', 'jimma', 'ambo'],
  'amhara': <String>['bahirdar', 'gondar', 'debre', 'dessie'],
  'tigray': <String>['mekelle', 'adwa', 'axum', 'shire'],
  'sidama': <String>['hawassa', 'yirgalem', 'aleta', 'bensa'],
};

List<GrievanceRecord> seedGrievances() {
  return const <GrievanceRecord>[
    GrievanceRecord(
      id: 'unauthorized',
      reference: 'ADDI-AKAK-CRED-12345',
      categoryId: 'credit',
      typeId: 'misuse',
      regionId: 'addis',
      woredaId: 'akaki',
      kebele: 'Kebele 01',
      statusId: 'inProgress',
      filed: '12apr',
      updated: '14apr',
    ),
    GrievanceRecord(
      id: 'seed-batch',
      reference: 'ADDI-BOLE-INPT-12318',
      categoryId: 'inputs',
      typeId: 'quality',
      regionId: 'addis',
      woredaId: 'bole',
      kebele: 'Kebele 03',
      statusId: 'assigned',
      filed: '12apr',
      updated: '14apr',
    ),
    GrievanceRecord(
      id: 'weather-alert',
      reference: 'OROM-ADAM-MRKT-12290',
      categoryId: 'markets',
      typeId: 'service',
      regionId: 'oromia',
      woredaId: 'adama',
      kebele: 'Kebele 02',
      statusId: 'submitted',
      filed: '12apr',
      updated: '12apr',
    ),
    GrievanceRecord(
      id: 'scheme-payout',
      reference: 'AMHA-BAHI-PAYM-12271',
      categoryId: 'payments',
      typeId: 'missing',
      regionId: 'amhara',
      woredaId: 'bahirdar',
      kebele: 'Kebele 04',
      statusId: 'moreInfo',
      filed: '12apr',
      updated: '14apr',
    ),
    GrievanceRecord(
      id: 'fertilizer',
      reference: 'ADDI-YEKA-SCHM-12240',
      categoryId: 'schemes',
      typeId: 'benefit',
      regionId: 'addis',
      woredaId: 'yeka',
      kebele: 'Kebele 05',
      statusId: 'resolved',
      filed: '12apr',
      updated: '14apr',
    ),
    GrievanceRecord(
      id: 'incorrect-price',
      reference: 'ADDI-KOLF-MRKT-12102',
      categoryId: 'markets',
      typeId: 'price',
      regionId: 'addis',
      woredaId: 'kolfe',
      kebele: 'Kebele 06',
      statusId: 'closed',
      filed: '12apr',
      updated: '14apr',
    ),
  ];
}

bool grievanceMatches(String statusId, String filter) {
  return switch (filter) {
    'all' => true,
    'resolved' => statusId == 'resolved',
    _ => statusId == filter,
  };
}

String grievanceReference({
  required String regionId,
  required String woredaId,
  required String categoryId,
  required int serial,
}) {
  final String region = switch (regionId) {
    'oromia' => 'OROM',
    'amhara' => 'AMHA',
    'tigray' => 'TIGR',
    'sidama' => 'SIDA',
    _ => 'ADDI',
  };
  final String woreda = switch (woredaId) {
    'bole' => 'BOLE',
    'yeka' => 'YEKA',
    'kolfe' => 'KOLF',
    'adama' => 'ADAM',
    'bishoftu' => 'BISH',
    'jimma' => 'JIMM',
    'ambo' => 'AMBO',
    'bahirdar' => 'BAHI',
    'gondar' => 'GOND',
    'debre' => 'DEBR',
    'dessie' => 'DESS',
    'mekelle' => 'MEKE',
    'adwa' => 'ADWA',
    'axum' => 'AXUM',
    'shire' => 'SHIR',
    'hawassa' => 'HAWA',
    'yirgalem' => 'YIRG',
    'aleta' => 'ALET',
    'bensa' => 'BENS',
    _ => 'AKAK',
  };
  final String category = switch (categoryId) {
    'inputs' => 'INPT',
    'schemes' => 'SCHM',
    'payments' => 'PAYM',
    'markets' => 'MRKT',
    _ => 'CRED',
  };
  return '$region-$woreda-$category-$serial';
}

IconData grievanceIcon(String categoryId) {
  return Icons.feedback_outlined;
}

String grievanceDate(AppLocalizations l10n, String value) {
  return switch (value) {
    '12apr' => l10n.grievanceDate12Apr,
    '14apr' => l10n.grievanceDate14Apr,
    _ => value,
  };
}

String grievanceTitle(AppLocalizations l10n, GrievanceRecord item) {
  if (item.title.isNotEmpty) {
    return item.title;
  }
  return switch (item.id) {
    'seed-batch' => l10n.grievanceSeedBatch,
    'weather-alert' => l10n.grievanceWeatherAlert,
    'scheme-payout' => l10n.grievanceSchemePayout,
    'fertilizer' => l10n.grievanceFertilizer,
    'incorrect-price' => l10n.grievanceIncorrectPrice,
    _ => l10n.grievanceUnauthorized,
  };
}

String grievanceDescription(AppLocalizations l10n, GrievanceRecord item) {
  if (item.description.isNotEmpty) {
    return item.description;
  }
  return switch (item.id) {
    'seed-batch' => l10n.grievanceSeedBody,
    'weather-alert' => l10n.grievanceWeatherBody,
    'scheme-payout' => l10n.grievanceSchemeBody,
    'fertilizer' => l10n.grievanceFertilizerBody,
    'incorrect-price' => l10n.grievancePriceBody,
    _ => l10n.grievanceUnauthorizedBody,
  };
}

String grievanceFilterLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'submitted' => l10n.grievanceFilterSubmitted,
    'inProgress' => l10n.grievanceStatusInProgress,
    'moreInfo' => l10n.grievanceStatusMoreInfo,
    'resolved' => l10n.grievanceFilterResolved,
    _ => l10n.grievanceFilterAll,
  };
}

String grievanceStatusLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'assigned' => l10n.grievanceStatusAssigned,
    'submitted' => l10n.grievanceStatusSubmitted,
    'moreInfo' => l10n.grievanceStatusMoreInfo,
    'awaitingYou' => l10n.grievanceStatusAwaiting,
    'resolved' => l10n.grievanceFilterResolved,
    'closed' => l10n.grievanceStatusClosed,
    _ => l10n.grievanceStatusInProgress,
  };
}

String grievanceCategoryName(AppLocalizations l10n, String id) {
  return switch (id) {
    'inputs' => l10n.grievanceCatInputs,
    'schemes' => l10n.grievanceCatSchemes,
    'payments' => l10n.grievanceCatPayments,
    'markets' => l10n.grievanceCatMarkets,
    'credit' => l10n.grievanceCatCredit,
    _ => id.trim().isEmpty ? l10n.grievanceCatCredit : id,
  };
}

String grievanceCategoryHint(AppLocalizations l10n, String id) {
  return switch (id) {
    'inputs' => l10n.grievanceCatInputsHint,
    'schemes' => l10n.grievanceCatSchemesHint,
    'payments' => l10n.grievanceCatPaymentsHint,
    'markets' => l10n.grievanceCatMarketsHint,
    _ => l10n.grievanceCatCreditHint,
  };
}

String grievanceTypeName(AppLocalizations l10n, String id) {
  return switch (id) {
    'rejected' => l10n.grievanceTypeRejected,
    'delay' => l10n.grievanceTypeDelay,
    'terms' => l10n.grievanceTypeTerms,
    'misuse' => l10n.grievanceTypeMisuse,
    'quality' => l10n.grievanceTypeQuality,
    'germination' => l10n.grievanceTypeGermination,
    'expired' => l10n.grievanceTypeExpired,
    'benefit' => l10n.grievanceTypeBenefit,
    'eligibility' => l10n.grievanceTypeEligibility,
    'missing' => l10n.grievanceTypeMissing,
    'amount' => l10n.grievanceTypeAmount,
    'service' => l10n.grievanceTypeService,
    'price' => l10n.grievanceTypePrice,
    'other' => l10n.grievanceTypeOther,
    _ => id.trim().isEmpty ? l10n.grievanceTypeOther : id,
  };
}

String grievanceRegionName(AppLocalizations l10n, String id) {
  return switch (id) {
    'oromia' => l10n.grievanceRegionOromia,
    'amhara' => l10n.grievanceRegionAmhara,
    'tigray' => l10n.grievanceRegionTigray,
    'sidama' => l10n.grievanceRegionSidama,
    'addis' => l10n.grievanceRegionAddis,
    _ => id.trim().isEmpty ? l10n.grievanceRegionAddis : id,
  };
}

String grievanceSubmitterName(AppLocalizations l10n, String id) {
  return switch (id) {
    'cooperative' => l10n.grievanceSubmitterCooperative,
    'agent' => l10n.grievanceSubmitterAgent,
    'fpo' => l10n.grievanceSubmitterFpo,
    'ngo' => l10n.grievanceSubmitterNgo,
    'woreda' => l10n.grievanceSubmitterWoreda,
    _ => l10n.grievanceSubmitterFarmer,
  };
}

String grievanceChannelName(AppLocalizations l10n, String id) {
  return switch (id) {
    'web' => l10n.grievanceChannelWeb,
    _ => l10n.grievanceChannelMobile,
  };
}

String grievanceZoneName(AppLocalizations l10n, String id) {
  if (id == 'addis') {
    return l10n.grievanceRegionAddis;
  }
  return grievanceWoredaName(l10n, id);
}

String grievanceKebeleName(AppLocalizations l10n, String id) {
  final String number = id.replaceFirst('kebele', '');
  return l10n.grievanceKebeleNamed(number.isEmpty ? '01' : number);
}

String grievanceWoredaName(AppLocalizations l10n, String id) {
  return switch (id) {
    'bole' => l10n.grievanceWoredaBole,
    'yeka' => l10n.grievanceWoredaYeka,
    'kolfe' => l10n.grievanceWoredaKolfe,
    'adama' => l10n.grievanceWoredaAdama,
    'bishoftu' => l10n.grievanceWoredaBishoftu,
    'jimma' => l10n.grievanceWoredaJimma,
    'ambo' => l10n.grievanceWoredaAmbo,
    'bahirdar' => l10n.grievanceWoredaBahirdar,
    'gondar' => l10n.grievanceWoredaGondar,
    'debre' => l10n.grievanceWoredaDebre,
    'dessie' => l10n.grievanceWoredaDessie,
    'mekelle' => l10n.grievanceWoredaMekelle,
    'adwa' => l10n.grievanceWoredaAdwa,
    'axum' => l10n.grievanceWoredaAxum,
    'shire' => l10n.grievanceWoredaShire,
    'hawassa' => l10n.grievanceWoredaHawassa,
    'yirgalem' => l10n.grievanceWoredaYirgalem,
    'aleta' => l10n.grievanceWoredaAleta,
    'bensa' => l10n.grievanceWoredaBensa,
    'akaki' => l10n.grievanceWoredaAkaki,
    _ => id.trim().isEmpty ? l10n.grievanceWoredaAkaki : id,
  };
}
