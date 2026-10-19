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
  'submitted',
  'inProgress',
  'moreInfo',
  'resolved',
];

const List<String> grievanceCategories = <String>[
  'inputs',
  'schemes',
  'payments',
  'credit',
  'markets',
];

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
      statusId: 'awaitingYou',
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
    'resolved' => statusId == 'closed',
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
  return categoryId == 'inputs'
      ? Icons.description_outlined
      : Icons.announcement_outlined;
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
    _ => l10n.grievanceCatCredit,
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
    _ => l10n.grievanceTypeOther,
  };
}

String grievanceRegionName(AppLocalizations l10n, String id) {
  return switch (id) {
    'oromia' => l10n.grievanceRegionOromia,
    'amhara' => l10n.grievanceRegionAmhara,
    'tigray' => l10n.grievanceRegionTigray,
    'sidama' => l10n.grievanceRegionSidama,
    _ => l10n.grievanceRegionAddis,
  };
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
    _ => l10n.grievanceWoredaAkaki,
  };
}
