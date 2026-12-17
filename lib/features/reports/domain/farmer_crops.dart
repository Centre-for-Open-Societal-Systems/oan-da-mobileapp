import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../../da/data/da_services.dart';

/// Crop list returned by `GET /farmers/{id}/crops`.
class FarmerCropList {
  const FarmerCropList({required this.farmerId, required this.crops});

  final String farmerId;
  final List<FarmerCrop> crops;
}

/// One crop submission, or the register row, from a farmer's crop list.
class FarmerCrop {
  const FarmerCrop({
    required this.submissionId,
    required this.reference,
    required this.draftStatus,
    required this.approvalStatus,
    required this.faydaId,
    required this.year,
    required this.status,
    required this.place,
    required this.shown,
  });

  final String submissionId;
  final String reference;
  final String draftStatus;
  final String approvalStatus;
  final String faydaId;
  final String year;
  final String status;
  final String place;

  /// Non-empty `display_fields`, in the order the registry sends.
  final List<String> shown;

  bool get opens => submissionId.isNotEmpty;
}

/// Scalar values from one crop submission, keyed by section and by field.
class CropFieldValues {
  const CropFieldValues({
    this.bySectionField = const <String, String>{},
    this.byField = const <String, String>{},
  });

  final Map<String, String> bySectionField;
  final Map<String, String> byField;

  String value(String sectionId, String fieldName) {
    final String specific = bySectionField['$sectionId.$fieldName'] ?? '';
    if (specific.isNotEmpty) {
      return specific;
    }
    return byField[fieldName] ?? '';
  }
}

/// `GET /farmers/{id}/crops`. Null when the payload has no crop rows.
FarmerCropList? farmerCropListFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  final Object? raw = data?['crops'];
  if (raw is! List) {
    return null;
  }
  final List<FarmerCrop> crops = <FarmerCrop>[
    for (final Object? item in raw)
      if (_map(item) case final Map<String, Object?> row)
        if (_crop(row) case final FarmerCrop crop) crop,
  ];
  if (crops.isEmpty) {
    return null;
  }
  return FarmerCropList(farmerId: _text(data?['farmer_id']), crops: crops);
}

/// `GET /farmers/{id}/crops`. An empty list means the payload had no crops.
List<FarmerCrop> farmerCropsFromResponse(Map<String, Object?>? json) {
  return farmerCropListFromResponse(json)?.crops ?? const <FarmerCrop>[];
}

/// Place line for the farmer card, taken from the first crop that has one.
String farmerCropPlace(List<FarmerCrop> crops) {
  for (final FarmerCrop crop in crops) {
    if (crop.place.isNotEmpty) {
      return crop.place;
    }
  }
  return '';
}

/// `GET /farmers/{id}/crops?submission_id=`. Tabs win because they name sections.
CropFieldValues cropValuesFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return const CropFieldValues();
  }
  final Map<String, String> bySection = <String, String>{};
  final Map<String, String> byField = <String, String>{};
  final Object? tabs = data['tabs'];
  if (tabs is List) {
    for (final Object? tab in tabs) {
      final Object? records = _map(tab)?['records'];
      if (records is List) {
        for (final Object? section in records) {
          _readSection(_map(section), bySection, byField);
        }
      }
    }
  }
  if (byField.isEmpty) {
    final Object? sections = data['sections'];
    if (sections is List) {
      for (final Object? section in sections) {
        _readSection(_map(section), bySection, byField);
      }
    }
  }
  return CropFieldValues(bySectionField: bySection, byField: byField);
}

final cropSubmissionProvider = FutureProvider.family<CropFieldValues, String>((
  Ref ref,
  String key,
) async {
  final int split = key.indexOf('|');
  if (split <= 0 || split >= key.length - 1) {
    return const CropFieldValues();
  }
  if (!await ref.watch(connectivityPortProvider).isOnline) {
    return const CropFieldValues();
  }
  try {
    final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
        .farmerCrops(
          key.substring(0, split),
          submissionId: key.substring(split + 1),
        );
    if (!result.ok) {
      return const CropFieldValues();
    }
    return cropValuesFromResponse(result.json);
  } on Object {
    return const CropFieldValues();
  }
});

FarmerCrop? _crop(Map<String, Object?> row) {
  final String submissionId = _text(row['submission_id']);
  final String reference = _firstText(row, const <String>[
    'application_reference',
    'functional_record_id',
    'record_name',
  ]);
  if (submissionId.isEmpty && reference.isEmpty) {
    return null;
  }
  final List<({int order, String name, String value})> display = _display(
    row['display_fields'],
  );
  final Map<String, String> fields = <String, String>{
    for (final ({int order, String name, String value}) field in display)
      field.name: field.value,
  };
  return FarmerCrop(
    submissionId: submissionId,
    reference: reference,
    draftStatus: _text(row['draft_status']),
    approvalStatus: _text(row['approval_status']),
    faydaId: fields['fayda_fan_id'] ?? '',
    year: fields['crop_year'] ?? '',
    status: fields['status'] ?? '',
    place: _place(fields),
    shown: <String>[
      for (final ({int order, String name, String value}) field in display)
        if (field.name != 'farmer_id') field.value,
    ],
  );
}

List<({int order, String name, String value})> _display(Object? raw) {
  if (raw is! List) {
    return const <({int order, String name, String value})>[];
  }
  final List<({int order, String name, String value})> fields =
      <({int order, String name, String value})>[];
  for (final Object? item in raw) {
    final Map<String, Object?>? field = _map(item);
    if (field == null) {
      continue;
    }
    final String name = _text(field['field_name']);
    final String value = _scalar(field['value']);
    if (name.isEmpty || value.isEmpty) {
      continue;
    }
    final Object? order = field['order'];
    fields.add((
      order: order is num ? order.toInt() : fields.length,
      name: name,
      value: value,
    ));
  }
  fields.sort(
    (
      ({int order, String name, String value}) a,
      ({int order, String name, String value}) b,
    ) => a.order.compareTo(b.order),
  );
  return fields;
}

String _place(Map<String, String> fields) {
  return <String>[
    fields['region_name'] ?? '',
    fields['zone_name'] ?? '',
    fields['woreda_name'] ?? '',
    fields['kebele_name'] ?? '',
  ].where((String part) => part.isNotEmpty).join(' · ');
}

void _readSection(
  Map<String, Object?>? section,
  Map<String, String> bySection,
  Map<String, String> byField,
) {
  if (section == null) {
    return;
  }
  final String sectionId = _text(section['section_id']);
  final Object? records = section['records'];
  if (records is! List) {
    return;
  }
  for (final Object? item in records) {
    final Map<String, Object?>? record = _map(item);
    if (record == null) {
      continue;
    }
    for (final MapEntry<String, Object?> entry in record.entries) {
      final String value = _scalar(entry.value);
      if (value.isEmpty) {
        continue;
      }
      byField.putIfAbsent(entry.key, () => value);
      if (sectionId.isNotEmpty) {
        bySection.putIfAbsent('$sectionId.${entry.key}', () => value);
      }
    }
  }
}

Map<String, Object?>? _map(Object? value) {
  if (value is Map<String, Object?>) {
    return value;
  }
  if (value is Map) {
    return Map<String, Object?>.from(value);
  }
  return null;
}

String _text(Object? value) {
  if (value is! String) {
    return '';
  }
  return value.trim();
}

String _firstText(Map<String, Object?> row, List<String> keys) {
  for (final String key in keys) {
    final String value = _text(row[key]);
    if (value.isNotEmpty) {
      return value;
    }
  }
  return '';
}

String _scalar(Object? value) {
  if (value == null || value is Map || value is List) {
    return '';
  }
  if (value is bool) {
    return value ? 'true' : 'false';
  }
  return value.toString().trim();
}
