import '../../../core/network/api_result.dart';
import '../../da/data/da_services.dart';
import '../../reports/domain/crop_intake.dart';
import '../../reports/domain/registry_intake.dart';

typedef DetailRow = ({String label, String value});

/// Holdings summary and plots from `GET /farmers/{id}/land_details`.
class FarmerHoldings {
  const FarmerHoldings({
    this.totalPlots,
    this.totalArea,
    this.ownedArea,
    this.rentedArea,
    this.sharedArea,
    this.farmingType = '',
    this.ownership = '',
    this.plots = const <HoldingPlot>[],
  });

  final int? totalPlots;
  final double? totalArea;
  final double? ownedArea;
  final double? rentedArea;
  final double? sharedArea;
  final String farmingType;
  final String ownership;
  final List<HoldingPlot> plots;

  bool get isEmpty =>
      plots.isEmpty && (totalPlots ?? 0) <= 0 && (totalArea ?? 0) <= 0;
}

class HoldingPlot {
  const HoldingPlot({
    required this.base,
    this.landId = '',
    this.farmingType = '',
    this.otherKebele = '',
    this.acquisition = '',
    this.acquiredOn = '',
    this.certificate,
    this.gps = '',
    this.plusCode = '',
    this.nrlaisStatus = '',
    this.nrlaisCheckedAt = '',
    this.status = '',
    this.remark = '',
  });

  final FarmerPlot base;
  final String landId;
  final String farmingType;
  final String otherKebele;
  final String acquisition;
  final String acquiredOn;
  final bool? certificate;
  final String gps;
  final String plusCode;
  final String nrlaisStatus;
  final String nrlaisCheckedAt;
  final String status;
  final String remark;
}

FarmerHoldings farmerHoldingsFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?> farmer = farmerLandSummaryFromResponse(json);
  final List<Map<String, Object?>> raw = farmerLandRecordsFromResponse(json);
  final List<FarmerPlot> plots = farmerPlotsFromLandDetails(json);
  return FarmerHoldings(
    totalPlots: _number(farmer['total_plots'])?.toInt(),
    totalArea: _number(farmer['total_land_area']),
    ownedArea: _number(farmer['total_land_owned_area']),
    rentedArea: _number(farmer['total_land_rent_area']),
    sharedArea: _number(farmer['total_land_crop_sharing_area']),
    farmingType: detailText(farmer['farming_type']),
    ownership: detailText(farmer['land_ownership']),
    plots: <HoldingPlot>[
      for (int i = 0; i < plots.length; i++)
        _plot(plots[i], i < raw.length ? raw[i] : const <String, Object?>{}),
    ],
  );
}

HoldingPlot _plot(FarmerPlot base, Map<String, Object?> row) {
  return HoldingPlot(
    base: base,
    landId: detailText(row['land_id']),
    farmingType: detailText(row['farming_type']),
    otherKebele: detailText(row['other_land_kebele']),
    acquisition: detailText(row['means_of_acquisition']),
    acquiredOn: detailText(row['year_of_acquisition']),
    certificate: switch (row['certificate_provided']) {
      final bool value => value,
      final num value => value != 0,
      'true' || 'True' || 'Yes' || 'yes' || '1' => true,
      'false' || 'False' || 'No' || 'no' || '0' => false,
      _ => null,
    },
    gps: _gps(row),
    plusCode: detailText(row['plus_code']),
    nrlaisStatus: detailText(row['nrlais_status']),
    nrlaisCheckedAt: detailText(row['nrlais_checked_at']),
    status: detailText(row['record_status']),
    remark: detailText(row['remark']),
  );
}

String _gps(Map<String, Object?> row) {
  double? first(List<String> keys) {
    for (final String key in keys) {
      final double? value = _number(row[key]);
      if (value != null) {
        return value;
      }
    }
    return null;
  }

  double? lat = first(const <String>[
    'latitude',
    'lat',
    'geo_latitude',
    'gps_latitude',
  ]);
  double? lng = first(const <String>[
    'longitude',
    'lng',
    'lon',
    'geo_longitude',
    'gps_longitude',
  ]);
  if (lat == null || lng == null) {
    for (final String key in const <String>[
      'gps_coordinates',
      'gps_coordinate',
      'gps',
      'geo_location',
      'coordinates',
    ]) {
      final Object? value = row[key];
      if (value is Map) {
        final String nested = _gps(_map(value));
        if (nested.isNotEmpty) {
          return nested;
        }
      } else if (value is String) {
        final List<String> parts = value
            .split(RegExp(r'[\s,]+'))
            .where((String part) => part.isNotEmpty)
            .toList();
        if (parts.length >= 2) {
          lat = double.tryParse(parts[0]);
          lng = double.tryParse(parts[1]);
          if (lat != null && lng != null) {
            break;
          }
        }
      }
    }
  }
  if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) {
    return '';
  }
  return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
}

/// One submission or register record from `GET /farmers/{id}/crops`.
class CropDetailEntry {
  const CropDetailEntry({
    this.submissionId = '',
    this.recordId = '',
    this.formId = '',
    this.reference = '',
    this.name = '',
    this.approvalStatus = '',
    this.createdBy = '',
    this.createdAt = '',
    this.approvedBy = '',
    this.updatedAt = '',
    this.fields = const <String, String>{},
  });

  final String submissionId;
  final String recordId;
  final String formId;
  final String reference;
  final String name;
  final String approvalStatus;
  final String createdBy;
  final String createdAt;
  final String approvedBy;
  final String updatedAt;
  final Map<String, String> fields;

  bool get isRegister => submissionId.isEmpty && recordId.isNotEmpty;

  String get status {
    final String shown = field('status');
    return shown.isNotEmpty ? shown : approvalStatus;
  }

  String get recency => updatedAt.isNotEmpty ? updatedAt : createdAt;

  String field(String name) => fields[name] ?? '';
}

List<CropDetailEntry> cropDetailEntriesFromResponse(
  Map<String, Object?>? json,
) {
  return <CropDetailEntry>[
    for (final Map<String, Object?> row in _maps(_map(json?['data'])['crops']))
      if (_entry(row) case final CropDetailEntry entry
          when entry.submissionId.isNotEmpty ||
              entry.recordId.isNotEmpty ||
              entry.reference.isNotEmpty)
        entry,
  ];
}

CropDetailEntry _entry(Map<String, Object?> row) {
  final Map<String, String> fields = <String, String>{};
  for (final Map<String, Object?> field in _maps(row['display_fields'])) {
    final String name = detailText(field['field_name']);
    final String value = detailText(field['value']);
    if (name.isNotEmpty && value.isNotEmpty) {
      fields[name] = value;
    }
  }
  return CropDetailEntry(
    submissionId: detailText(row['submission_id']),
    recordId: detailText(row['internal_record_id']),
    formId: detailText(row['form_id']),
    reference: _first(row, const <String>[
      'application_reference',
      'functional_record_id',
      'record_name',
    ]),
    name: detailText(row['record_name']),
    approvalStatus: detailText(row['approval_status']),
    createdBy: detailText(row['created_by']),
    createdAt: _first(row, const <String>['created_at', 'first_created_at']),
    approvedBy: detailText(row['approved_by']),
    updatedAt: detailText(row['last_updated_at']),
    fields: fields,
  );
}

/// Submissions, newest first.
List<CropDetailEntry> cropSubmissions(List<CropDetailEntry> entries) {
  final List<(int, CropDetailEntry)> rows = <(int, CropDetailEntry)>[
    for (int i = 0; i < entries.length; i++)
      if (entries[i].submissionId.isNotEmpty) (i, entries[i]),
  ];
  rows.sort(((int, CropDetailEntry) a, (int, CropDetailEntry) b) {
    final int byDate = b.$2.recency.compareTo(a.$2.recency);
    return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
  });
  return <CropDetailEntry>[for (final (int _, CropDetailEntry e) in rows) e];
}

enum CropStage {
  planning('planning', 'cropsown_planning_tab'),
  cultivation('cultivation', 'cropsown_cultivation_tab'),
  sowing('sowing', 'cropsown_sowing_tab'),
  harvesting('harvesting', 'cropsown_harvest_tab'),
  production('', 'cropsown_production_tab');

  const CropStage(this.form, this.tabId);

  final String form;
  final String tabId;
}

class CropStageSection {
  const CropStageSection({
    required this.id,
    required this.title,
    required this.rows,
    this.summaries = const <List<DetailRow>>[],
  });

  final String id;
  final String title;
  final List<List<DetailRow>> rows;

  /// The first two filled fields of each row, as the web titles records.
  final List<List<DetailRow>> summaries;

  List<DetailRow> summary(int index) =>
      index < summaries.length ? summaries[index] : _summary(rows[index]);
}

List<DetailRow> _summary(Iterable<DetailRow> fields) => fields
    .where((DetailRow f) => f.value.isNotEmpty && f.value != '—')
    .take(2)
    .toList();

DetailRow _summaryField(String key, String label, String value) {
  final bool calendar = !key.endsWith('_ec');
  if (calendar && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    return (label: label, value: registrySchedule(value).date);
  }
  if (calendar && RegExp(r'^\d{4}-\d{2}-\d{2}[ T]\d').hasMatch(value)) {
    return (label: label, value: registryDateTime(value));
  }
  return (label: label, value: value);
}

class CropStageData {
  const CropStageData({
    this.sections = const <CropStageSection>[],
    this.identity = const <String, String>{},
  });

  final List<CropStageSection> sections;

  /// Season, identity and location values found with this stage.
  final Map<String, String> identity;
}

class CropStageFailure implements Exception {
  const CropStageFailure();
}

class _SchemaField {
  const _SchemaField(this.key, this.label, this.options);

  final String key;
  final String label;
  final Map<String, String> options;

  String show(Object? value) {
    if (value is List) {
      return value.map(show).where((String v) => v.isNotEmpty).join(', ');
    }
    final String text = detailText(value);
    return options[text.toLowerCase()] ?? text;
  }
}

class _SchemaSection {
  const _SchemaSection(
    this.id,
    this.registerId,
    this.title,
    this.fields, [
    this.titled,
  ]);

  /// Every schema field in order, including unlabeled ones the web shows.
  final List<_SchemaField>? titled;
  final String id;
  final String registerId;
  final String title;
  final List<_SchemaField> fields;
}

class _Schema {
  const _Schema(this.formId, this.sections);

  final String formId;
  final List<_SchemaSection> sections;
}

typedef _RawSection = ({
  String id,
  String registerId,
  List<Map<String, Object?>> rows,
});

/// Loads crop stages the way the web farmer profile does: the register tab
/// first, then the newest submission of that stage.
class CropStageLoader {
  CropStageLoader(this.api, this.farmerId, this.entries);

  final DaServicesApi api;
  final String farmerId;
  final List<CropDetailEntry> entries;
  final Map<CropStage, _Schema> _schemas = <CropStage, _Schema>{};
  List<CropSownForm>? _forms;

  Future<CropStageData> load(CropStage stage, String recordId) async {
    if (stage == CropStage.production) {
      if (recordId.isEmpty) {
        return const CropStageData();
      }
      final ApiResult result = await api.farmerCrops(
        farmerId,
        recordId: recordId,
        tabId: stage.tabId,
      );
      _check(result);
      return CropStageData(
        sections: _display(
          stage,
          result.ok ? _sections(result.json) : const <_RawSection>[],
          null,
        ),
      );
    }

    final _Schema? schema = await _schema(stage);
    List<_RawSection> raw = const <_RawSection>[];
    bool failed = false;
    if (recordId.isNotEmpty) {
      final ApiResult result = await api.farmerCrops(
        farmerId,
        recordId: recordId,
        tabId: stage.tabId,
      );
      if (result.ok) {
        raw = _sections(result.json);
      } else {
        failed = result.status != ApiStatus.notFound;
      }
    }
    final int registers = entries
        .where((CropDetailEntry entry) => entry.isRegister)
        .length;
    if (!raw.any((_RawSection s) => s.rows.any(_filled)) &&
        !(recordId.isNotEmpty && registers > 1)) {
      final List<CropDetailEntry> submissions = cropSubmissions(entries);
      String formId = schema?.formId ?? '';
      if (formId.isEmpty && submissions.isNotEmpty) {
        formId = await _formId(stage);
      }
      for (final CropDetailEntry entry in submissions) {
        if (formId.isEmpty || entry.formId != formId) {
          continue;
        }
        final ApiResult result = await api.farmerCrops(
          farmerId,
          submissionId: entry.submissionId,
        );
        _check(result);
        failed = false;
        raw = result.ok ? _sections(result.json) : const <_RawSection>[];
        break;
      }
    }
    if (failed) {
      throw const CropStageFailure();
    }
    return CropStageData(
      sections: _display(stage, raw, schema),
      identity: _identity(raw, schema),
    );
  }

  void _check(ApiResult result) {
    if (!result.ok && result.status != ApiStatus.notFound) {
      throw const CropStageFailure();
    }
  }

  Future<String> _formId(CropStage stage) async {
    if (_forms == null) {
      final ApiResult result = await api.cropSownForms();
      if (!result.ok) {
        return '';
      }
      _forms = cropSownFormsFromResponse(result.json);
    }
    for (final CropSownForm form in _forms!) {
      if (form.stage == stage.form) {
        return form.formId;
      }
    }
    return '';
  }

  Future<_Schema?> _schema(CropStage stage) async {
    final _Schema? known = _schemas[stage];
    if (known != null) {
      return known;
    }
    _Schema? schema;
    try {
      final ApiResult result = await api.cropIntakeForm(form: stage.form);
      final Map<String, Object?>? json = result.json;
      if (result.ok && json != null) {
        schema = _intakeSchema(json);
      }
      if (schema == null) {
        final String formId = await _formId(stage);
        if (formId.isNotEmpty) {
          final ApiResult fallback = await api.registryIntakeForm(
            formId: formId,
          );
          if (fallback.ok) {
            schema = _registrySchema(fallback.json);
          }
        }
      }
    } on Object {
      schema = null;
    }
    if (schema != null) {
      _schemas[stage] = schema;
    }
    return schema;
  }
}

_Schema? _intakeSchema(Map<String, Object?> json) {
  final CropIntakeForm form = cropIntakeFromResponse(json);
  if (form.sections.isEmpty) {
    return null;
  }
  final Map<String, Object?> body = json['data'] is Map
      ? _map(json['data'])
      : json;
  final Map<String, String> registers = <String, String>{
    for (final Map<String, Object?> s in _maps(body['sections']))
      _first(s, const <String>['section_id', 'section_mnemonic']): detailText(
        s['section_register_id'],
      ),
  };
  final Map<String, List<Map<String, Object?>>> columns =
      <String, List<Map<String, Object?>>>{
        for (final Map<String, Object?> s in _maps(body['sections']))
          _first(s, const <String>['section_id', 'section_mnemonic']): _maps(
            s['fields'],
          ),
      };
  final List<_SchemaSection> sections = <_SchemaSection>[];
  for (final IntakeSection s in form.sections) {
    final List<_SchemaField> fields = <_SchemaField>[
      for (final IntakeField f in s.fields)
        _SchemaField(f.name, f.label, <String, String>{
          for (final IntakeChoice c in f.choices) c.id.toLowerCase(): c.label,
        }),
    ];
    final Map<String, _SchemaField> known = <String, _SchemaField>{
      for (final _SchemaField f in fields) f.key: f,
    };
    sections.add(
      _SchemaSection(
        s.id,
        registers[s.id] ?? '',
        s.title,
        fields,
        <_SchemaField>[
          for (final Map<String, Object?> c
              in columns[s.id] ?? const <Map<String, Object?>>[])
            if (detailText(c['field_name']) case final String key
                when key.isNotEmpty)
              known[key] ??
                  _SchemaField(
                    key,
                    detailText(c['label']).isEmpty
                        ? detailLabel(key)
                        : detailText(c['label']),
                    const <String, String>{},
                  ),
        ],
      ),
    );
  }
  return _Schema(form.formId, sections);
}

_Schema? _registrySchema(Map<String, Object?>? json) {
  final RegistryIntakeForm? form = registryIntakeFromResponse(json);
  if (form == null || form.sections.isEmpty) {
    return null;
  }
  return _Schema(form.formId, <_SchemaSection>[
    for (final RegistryIntakeSection s in form.sections)
      _SchemaSection(s.id, s.registerId, s.title, <_SchemaField>[
        for (final RegistryIntakeField f in s.fields)
          if (!f.hidden && f.key.isNotEmpty && f.label.isNotEmpty)
            _SchemaField(f.key, f.label, <String, String>{
              for (final RegistryIntakeOption o in f.options)
                o.id.toLowerCase(): o.label,
            }),
      ]),
  ]);
}

List<_RawSection> _sections(Map<String, Object?>? json) {
  final Map<String, Object?> data = _map(json?['data']);
  final List<_RawSection> found = <_RawSection>[];
  void walk(Object? node) {
    if (node is List) {
      node.forEach(walk);
      return;
    }
    if (node is! Map) {
      return;
    }
    final Map<String, Object?> map = _map(node);
    final String id = detailText(map['section_id']);
    final String registerId = detailText(map['section_register_id']);
    final Object? rows =
        map['records'] ?? map['section_payload'] ?? map['rows'];
    if ((id.isNotEmpty || registerId.isNotEmpty) && rows is List) {
      found.add((id: id, registerId: registerId, rows: _maps(rows)));
      return;
    }
    map.values.forEach(walk);
  }

  walk(data['tabs']);
  if (!found.any((_RawSection s) => s.rows.isNotEmpty)) {
    found.clear();
    walk(<Object?>[data['sections'], data['section_payloads']]);
  }
  return found;
}

bool _isIdentity(String id) =>
    id == 'crop_farmer_lookup' ||
    id == 'cropsown_cropsown_location_section_03' ||
    id.contains('intake_season');

String _sectionId(_RawSection raw, _Schema? schema) {
  if (raw.id.isNotEmpty) {
    return raw.id;
  }
  for (final _SchemaSection s in schema?.sections ?? const <_SchemaSection>[]) {
    if (raw.registerId.isNotEmpty && s.registerId == raw.registerId) {
      return s.id;
    }
  }
  return '';
}

Map<String, String> _identity(List<_RawSection> raw, _Schema? schema) {
  final Map<String, String> values = <String, String>{};
  for (final _RawSection section in raw) {
    final String id = _sectionId(section, schema);
    if (!_isIdentity(id) || section.rows.isEmpty) {
      continue;
    }
    final Map<String, Object?> row = section.rows.first;
    final List<_SchemaField> fields = <_SchemaField>[
      for (final _SchemaSection s
          in schema?.sections ?? const <_SchemaSection>[])
        if (s.id == id) ...s.fields,
    ];
    for (final String key in const <String>[
      'fayda_fan_id',
      'crop_year',
      'production_season',
      'latitude',
      'longitude',
    ]) {
      final _SchemaField field = fields.firstWhere(
        (_SchemaField f) => f.key == key,
        orElse: () => _SchemaField(key, key, const <String, String>{}),
      );
      final String value = field.show(row[key]);
      if (value.isNotEmpty) {
        values.putIfAbsent(key, () => value);
      }
    }
    final String place = _hierarchy(row['geo_code_hierarchy_json']);
    if (place.isNotEmpty) {
      values.putIfAbsent('place', () => place);
    }
  }
  return values;
}

String _hierarchy(Object? value) {
  return <String>[
    for (final Map<String, Object?> level in _maps(_map(value)['hierarchy']))
      _first(level, const <String>['level_value_mnemonic', 'name']),
  ].where((String part) => part.isNotEmpty).join(' · ');
}

List<CropStageSection> _display(
  CropStage stage,
  List<_RawSection> raw,
  _Schema? schema,
) {
  final List<CropStageSection> shown = <CropStageSection>[];
  final Set<String> covered = <String>{};
  for (final _SchemaSection section
      in schema?.sections ?? const <_SchemaSection>[]) {
    covered.add(section.id);
    if (_isIdentity(section.id)) {
      continue;
    }
    final List<List<DetailRow>> rows = <List<DetailRow>>[];
    final List<List<DetailRow>> summaries = <List<DetailRow>>[];
    for (final _RawSection source in raw) {
      if (_sectionId(source, schema) != section.id) {
        continue;
      }
      for (final Map<String, Object?> row in source.rows) {
        final List<DetailRow> values = <DetailRow>[
          for (final _SchemaField f in section.fields)
            (label: f.label, value: f.show(row[f.key])),
        ];
        if (values.any((DetailRow v) => v.value.isNotEmpty)) {
          rows.add(values);
          summaries.add(
            _summary(<DetailRow>[
              for (final _SchemaField f in section.titled ?? section.fields)
                _summaryField(f.key, f.label, f.show(row[f.key])),
            ]),
          );
        }
      }
    }
    if (rows.isNotEmpty) {
      shown.add(
        CropStageSection(
          id: section.id,
          summaries: summaries,
          title: section.title.isEmpty
              ? detailLabel(section.id)
              : section.title,
          rows: rows,
        ),
      );
    }
  }
  for (final _RawSection source in raw) {
    final String id = _sectionId(source, schema);
    if (covered.contains(id) || _isIdentity(id)) {
      continue;
    }
    final List<List<DetailRow>> rows = <List<DetailRow>>[];
    final List<List<DetailRow>> summaries = <List<DetailRow>>[];
    for (final Map<String, Object?> row in source.rows) {
      final List<MapEntry<String, Object?>> filled = row.entries
          .where(
            (MapEntry<String, Object?> e) =>
                !_hiddenFields.contains(e.key) &&
                detailText(e.value).isNotEmpty,
          )
          .toList();
      if (filled.isEmpty) {
        continue;
      }
      rows.add(<DetailRow>[
        for (final MapEntry<String, Object?> e in filled)
          (label: detailLabel(e.key), value: detailText(e.value)),
      ]);
      summaries.add(
        _summary(<DetailRow>[
          for (final MapEntry<String, Object?> e in filled)
            _summaryField(e.key, detailLabel(e.key), detailText(e.value)),
        ]),
      );
    }
    if (rows.isNotEmpty) {
      shown.add(
        CropStageSection(
          id: id.isEmpty ? stage.name : id,
          title: id.isEmpty ? '' : detailLabel(id),
          rows: rows,
          summaries: summaries,
        ),
      );
    }
  }
  return shown;
}

const Set<String> _hiddenFields = <String>{
  'internal_record_id',
  'link_internal_record_id',
  'link_foundational_id',
  'search_text',
  'record_image_document_id',
  'register_id',
  'section_register_id',
  'submission_id',
};

bool _filled(Map<String, Object?> row) =>
    row.values.any((Object? v) => detailText(v).isNotEmpty);

/// `cropsown_planning_details_section_01` reads `Planning details`.
String detailLabel(String key) {
  final String text = key
      .replaceFirst(RegExp(r'^(cs_|cropsown_)+'), '')
      .replaceFirst(RegExp(r'_section_\d+$'), '')
      .replaceAll('_', ' ')
      .trim();
  return text.isEmpty ? key : '${text[0].toUpperCase()}${text.substring(1)}';
}

String detailText(Object? value) {
  if (value == null) {
    return '';
  }
  if (value is bool) {
    return value ? 'Yes' : 'No';
  }
  if (value is List) {
    return value.map(detailText).where((String v) => v.isNotEmpty).join(', ');
  }
  if (value is Map) {
    final Map<String, Object?> map = _map(value);
    final String named = _first(map, const <String>[
      'value_display',
      'label',
      'name',
    ]);
    if (named.isNotEmpty) {
      return named;
    }
    final String place = _hierarchy(map);
    if (place.isNotEmpty) {
      return place;
    }
    return map.values
        .where((Object? v) => v is! Map && v is! List)
        .map(detailText)
        .where((String v) => v.isNotEmpty)
        .join(', ');
  }
  return value.toString().trim();
}

String _first(Map<String, Object?> row, List<String> keys) {
  for (final String key in keys) {
    final String value = detailText(row[key]);
    if (value.isNotEmpty) {
      return value;
    }
  }
  return '';
}

double? _number(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return value is String ? double.tryParse(value.trim()) : null;
}

Map<String, Object?> _map(Object? value) =>
    value is Map ? Map<String, Object?>.from(value) : <String, Object?>{};

List<Map<String, Object?>> _maps(Object? value) => <Map<String, Object?>>[
  if (value is List)
    for (final Object? item in value)
      if (item is Map) _map(item),
];
