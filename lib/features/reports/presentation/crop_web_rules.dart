part of 'crop_registry_intake_page.dart';

/// Registers that hold the approved rows of each earlier crop stage.
const Map<String, ({String rows, String cluster})> _cropStageRegisters =
    <String, ({String rows, String cluster})>{
      'planning': (
        rows: '0c0343ca-bac1-5c41-ae5d-72476fa21033',
        cluster: '62098187-a3f7-517a-be6d-b25da981153e',
      ),
      'cultivation': (
        rows: 'c9ee1d48-93b5-52d5-a8fc-280266a39c10',
        cluster: '3392fa94-39fa-5eb7-891d-e593ab973e21',
      ),
      'sowing': (rows: 'ee41a5f0-a5b6-5a9c-a853-f5c728e4d4b2', cluster: ''),
    };

/// Identifiers of a land, in the order the web picks the one it submits.
const List<String> _landIdKeys = <String>[
  'land_id',
  'functional_record_id',
  'land_code',
  'internal_record_id',
];

/// Values of one stage only, which an earlier record does not carry over.
final RegExp _stageOnlyField = RegExp(
  r'(^|_)(date|area_sown|crop_area|planned_area|area_harvested|'
  r'growth_duration_days|yield|seed_qty|seed_class|seed_source|'
  r'fertilizer_type|fertilizer_qty|qty_harvested)$',
);

/// Required in every Crop Sown form that shows them; optional on the web.
final RegExp _alwaysNeeded = RegExp(
  r'^actual (crop area|cultivation date)\b',
  caseSensitive: false,
);

/// How a land field takes its values from an approved earlier record.
class _PlanPick {
  const _PlanPick({
    required this.field,
    required this.prefix,
    required this.stages,
    required this.fill,
    required this.land,
    required this.earlier,
    this.question,
    this.crop = '',
    this.registered,
  });

  final RegistryIntakeField field;
  final String prefix;
  final List<String> stages;
  final Set<String> fill;
  final List<String> land;
  final List<String> earlier;
  final RegistryIntakeField? question;
  final String crop;
  final RegistryIntakeField? registered;

  bool get clusterPlan => field.clusterPlan;
}

class _EarlierPlan {
  const _EarlierPlan({
    required this.key,
    required this.land,
    required this.crop,
    required this.row,
  });

  final String key;
  final String land;
  final String crop;
  final Map<String, Object?> row;
}

class _PlanRequest {
  const _PlanRequest({
    required this.farmerField,
    required this.farmer,
    required this.year,
    required this.season,
    required this.registers,
  });

  final String farmerField;
  final String farmer;
  final String year;
  final String season;
  final List<(String, String)> registers;

  String get key => <String>[
    farmerField,
    farmer.toUpperCase(),
    year,
    season,
    for (final (String stage, String register) in registers) '$stage:$register',
  ].join('|');
}

class _PlanState {
  const _PlanState.loading()
    : loading = true,
      message = '',
      rows = const <(String, Map<String, Object?>)>[];
  const _PlanState.failed(this.message)
    : loading = false,
      rows = const <(String, Map<String, Object?>)>[];
  const _PlanState.ready(this.rows) : loading = false, message = '';

  final bool loading;
  final String message;
  final List<(String, Map<String, Object?>)> rows;

  bool get ready => !loading && message.isEmpty;
}

/// One land and crop entered in the Sowing details.
class _SowingLand {
  _SowingLand({
    required this.land,
    required this.status,
    required this.clustered,
    required this.clusterName,
    required this.commodity,
    required this.pest,
  });

  final String land;
  final String status;
  final bool clustered;
  final String clusterName;
  final String commodity;
  bool pest;

  String get key => <String>[
    land.toUpperCase(),
    clustered ? 'CLUSTERED' : 'INDEPENDENT',
    _plainText(clusterName),
    _cropCode(commodity),
  ].join('|');
}

/// Crop Sown rules the web app reads from the `oan-*` schema keys.
extension _CropWebRules on _CropRegistryIntakePageState {
  /// Whether the form carries the web's fill rules.
  bool get _webCrop =>
      !_isLivestock &&
      (_schema?.sections.any(
            (RegistryIntakeSection section) => section.fields.any(
              (RegistryIntakeField field) =>
                  field.fill.isNotEmpty || field.landPicker,
            ),
          ) ??
          false);

  bool get _usesLandPicker =>
      !_isLivestock &&
      (_schema?.sections.any(
            (RegistryIntakeSection section) =>
                section.fields.any((RegistryIntakeField f) => f.landPicker),
          ) ??
          false);

  // Visibility and locks.

  RegistryIntakeSpellings _spellings(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) => (String key, String value) {
    final RegistryIntakeField? field = _fieldByKey(section, key);
    if (field == null) {
      return const <String>[];
    }
    final RegistryIntakeOption? option = _matchOption(
      field.options.isNotEmpty ? field.options : _loadedOptions(field, row),
      value,
    );
    return option == null
        ? const <String>[]
        : <String>[option.id, option.label];
  };

  bool _fieldRequired(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) => _isLivestock
      ? field.requiredIn(row, hideUntilShown: true)
      : field.neededIn(row, spellings: _spellings(section, row)) ||
            (!field.readOnly &&
                _alwaysNeeded.hasMatch(field.label.trim()) &&
                _fieldVisible(section, field, row));

  /// Whether only the land, the location button or the sowing picker may
  /// write this value.
  bool _formFilled(RegistryIntakeSection section, String key) {
    if (_isLivestock) {
      return false;
    }
    final RegistryIntakeField? field = _fieldByKey(section, key);
    return field != null &&
        (field.sowing.isNotEmpty ||
            const <String>{'land', 'registered', 'point'}.contains(field.fill));
  }

  bool _cropLocked(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.readOnly || field.computesAge || _sectionSaved(section)) {
      return true;
    }
    final String value = _text(row[field.key]);
    if (!section.isList) {
      return switch (field.key) {
        'farmer_id' => value.isNotEmpty,
        'fayda_id' || 'fayda_fan_id' =>
          value.isNotEmpty &&
              _isAutofilled(section, index, field.key) &&
              _matchesPattern(field, value),
        _ => false,
      };
    }
    return _planningSeasonLocked(field, value) ||
        _earlierRecordKeys(section, row).contains(field.key);
  }

  /// The planning rows show the season of the Production season step. An empty
  /// one stays open so a required field can always be filled.
  bool _planningSeasonLocked(RegistryIntakeField field, String value) =>
      _isCropPlanning &&
      field.fill == 'season' &&
      value.isNotEmpty &&
      _sameText(value, _chosenSeason());

  /// Values that came from the chosen earlier record.
  Set<String> _earlierRecordKeys(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    final Set<String> locked = <String>{};
    for (final RegistryIntakeField field in section.fields) {
      final _PlanPick? pick = _planPick(section, field);
      if (pick == null ||
          pick.question == null ||
          _earlierAnswer(pick, row) != true ||
          _text(row[field.key]).isEmpty) {
        continue;
      }
      final RegistryIntakeField? crop = _fieldByKey(section, pick.crop);
      final Set<String> keys = <String>{
        ...pick.fill,
        ...pick.land,
        ?pick.registered?.key,
        ...?crop?.cropFill.keys,
        if (crop != null && _text(row[crop.key]).isNotEmpty) crop.filterField,
      };
      for (final String key in keys.toList()) {
        final RegistryIntakeField? season = _fieldByKey(section, key);
        if (season != null && season.seasonStart.isNotEmpty) {
          keys.addAll(<String>[season.seasonStart, season.seasonEnd]);
        }
      }
      locked.addAll(
        keys.where(
          (String key) =>
              key != field.key &&
              key != pick.crop &&
              _text(row[key]).isNotEmpty,
        ),
      );
    }
    return locked;
  }

  /// Writes values the form works out, replacing what is there.
  void _patchRow(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
    Map<String, String> patch,
  ) {
    final Set<String> filled = _autofilled.putIfAbsent(
      '${section.id}:$index',
      () => <String>{},
    );
    for (final MapEntry<String, String> entry in patch.entries) {
      final RegistryIntakeField? field = _fieldByKey(section, entry.key);
      if (field == null) {
        continue;
      }
      row[field.key] = field.picksMany ? _strings(entry.value) : entry.value;
      _manualPlanningEdits[row]?.remove(field.key);
      if (entry.value.isEmpty) {
        filled.remove(field.key);
      } else {
        filled.add(field.key);
      }
      _controllers['${section.id}:$index:${field.key}']?.text = entry.value;
      _clearFieldError(section, index, field.key);
    }
  }

  // Land.

  bool _picksLand(RegistryIntakeSection section, RegistryIntakeField field) =>
      (!_isLivestock && field.landPicker) || _isPlanningLand(section, field);

  String _fieldPrefix(RegistryIntakeField field) =>
      RegExp(r'(^|_)cluster_(?!status$)').hasMatch(field.key) ||
          field.rules.any(
            (RegistryIntakeCondition rule) => rule.value == 'CLUSTERED',
          )
      ? 'cluster_'
      : '';

  String _pickerPrefix(RegistryIntakeField picker) =>
      picker.key.startsWith('cluster_') ? 'cluster_' : '';

  bool _belongsTo(
    RegistryIntakeSection section,
    RegistryIntakeField picker,
    RegistryIntakeField field,
  ) {
    for (final RegistryIntakeField other in section.fields) {
      if (other.landPicker &&
          (other.clusterPlan || _pickerPrefix(other) == _fieldPrefix(field))) {
        return other.key == picker.key;
      }
    }
    return true;
  }

  RegistryIntakeOption? _landOption(String id) {
    if (id.isEmpty) {
      return null;
    }
    for (final RegistryIntakeOption option in _landOptions) {
      if (_sameText(option.id, id)) {
        return option;
      }
    }
    for (final RegistryIntakeOption option in _landOptions) {
      if (_landIds(option).any((String each) => _sameText(each, id))) {
        return option;
      }
    }
    return null;
  }

  /// Every identifier an earlier record may use for this land.
  Set<String> _landIds(RegistryIntakeOption option) => <String>{
    option.id,
    ..._plotIds(option.attributes, <Map<String, Object?>>[
      for (final RegistryIntakeOption each in _landOptions) each.attributes,
    ]),
  };

  /// Records saved by earlier app versions name the land by its record name,
  /// which only identifies it when no other plot has the same one.
  Set<String> _plotIds(
    Map<String, Object?> plot,
    List<Map<String, Object?>> plots,
  ) {
    final String name = _scalarText(plot['record_name']);
    return <String>{
      for (final String key in const <String>[..._landIdKeys, 'plot_id'])
        if (_scalarText(plot[key]).isNotEmpty) _scalarText(plot[key]),
      if (name.isNotEmpty &&
          plots
                  .where(
                    (Map<String, Object?> each) =>
                        _sameText(each['record_name'], name),
                  )
                  .length ==
              1)
        name,
    };
  }

  /// Ownership as the web words it in a land's name: the registry's own codes
  /// in title case, any other value in lower case after its first letter.
  String _landTenure(RegistryIntakeOption land) {
    final String code = _planningValue(land.attributes['land_ownership_type']);
    if (code.isEmpty) {
      return '';
    }
    const String prefix = 'OWNERSHIP_TYPE_';
    for (final String known in const <String>[
      'CROP_SHARING',
      'FAMILY_GIFT',
      'OWNER',
      'TENANT',
    ]) {
      if (code == '$prefix$known' || '$prefix$known'.endsWith('_$code')) {
        return <String>[
          for (final String word in known.split('_'))
            word[0] + word.substring(1).toLowerCase(),
        ].join(' ');
      }
    }
    return code[0] + code.substring(1).toLowerCase().replaceAll('_', ' ');
  }

  /// Name of the land's kebele, or nothing for a code outside the agent's
  /// woreda.
  String _landKebele(RegistryIntakeOption land) {
    final String code = _planningValue(land.attributes['land_kebele']);
    final String woreda = _livestockArea()['woreda']?.code ?? '';
    for (final RegistryIntakeField field in _landKebeleFields) {
      final RegistryIntakeOption? option = _areaByCode(field, woreda, code);
      if (option != null) {
        return option.label;
      }
    }
    return RegExp(r'\d').hasMatch(code) ? '' : code;
  }

  /// The area with this code. The web never looks an area up by its name, so a
  /// land that only stores the name keeps its parent areas empty.
  RegistryIntakeOption? _areaByCode(
    RegistryIntakeField field,
    String parent,
    String code,
  ) {
    final String wanted = code.trim().replaceFirst(
      RegExp(r'^(?:region|zone|woreda|kebele)-(?=\S*\d)', caseSensitive: false),
      '',
    );
    for (final RegistryIntakeOption option
        in _options[_optionKey(field, parent)] ??
            const <RegistryIntakeOption>[]) {
      if (option.id == wanted) {
        return option;
      }
    }
    return null;
  }

  Iterable<RegistryIntakeField> get _landKebeleFields => <RegistryIntakeField>[
    for (final RegistryIntakeSection section
        in _schema?.sections ?? const <RegistryIntakeSection>[])
      for (final RegistryIntakeField field in section.fields)
        if (field.fill == 'land' &&
            field.source != null &&
            (field.key == 'kebele' || field.key == 'cluster_kebele'))
          field,
  ];

  Future<void> _loadLandKebeles() async {
    final String woreda = _livestockArea()['woreda']?.code ?? '';
    if (woreda.isEmpty || _landOptions.isEmpty) {
      return;
    }
    for (final RegistryIntakeField field in _landKebeleFields) {
      await _loadOptions(field, parent: woreda);
    }
  }

  Map<String, String> _landValues(RegistryIntakeOption option) {
    final Map<String, Object?> plot = option.attributes;
    String from(List<String> keys) => _first(<String>[
      for (final String key in keys) _planningValue(plot[key]),
    ]);

    final Object? hierarchy = _planningMap(
      plot['geo_code_hierarchy_json'],
    )['hierarchy'];
    String level(String name) {
      if (hierarchy is List) {
        for (final Object? item in hierarchy) {
          final Map<String, Object?> entry = _asMap(item);
          if (_text(entry['level_mnemonic'] ?? entry['level']) == name) {
            final String code = _scalarText(entry['level_value_id']);
            if (code.isNotEmpty) {
              return code;
            }
          }
        }
      }
      return from(<String>['${name}_code', '${name}_id', 'land_$name', name]);
    }

    final num? area = num.tryParse(_planningValue(plot['area_in_hectare']));
    final (String, String)? point = _planningCoordinates(plot);
    return <String, String>{
      'land_area': area == null
          ? ''
          : (area == area.truncate() ? area.toInt() : area).toString(),
      'ownership_type': _planningValue(plot['land_ownership_type']),
      'soil_fertility_type': _planningValue(plot['soil_fertility']),
      for (final String name in _livestockGeo) name: level(name),
      'other_kebele': _planningValue(plot['land_other_kebele']),
      'latitude': point?.$1 ?? '',
      'longitude': point?.$2 ?? '',
    };
  }

  Map<String, String> _landPatch(
    RegistryIntakeSection section,
    RegistryIntakeField picker,
    RegistryIntakeOption? option,
  ) {
    final Map<String, String> values = option == null
        ? const <String, String>{}
        : _landValues(option);
    final String prefix = _pickerPrefix(picker);
    final Map<String, String> patch = <String, String>{};
    for (final RegistryIntakeField field in section.fields) {
      if (field.key == picker.key || !_belongsTo(section, picker, field)) {
        continue;
      }
      if (field.fill == 'land') {
        final String name = prefix.isNotEmpty && field.key.startsWith(prefix)
            ? field.key.substring(prefix.length)
            : field.key;
        patch[field.key] = values[name] ?? values[field.key] ?? '';
      } else if (field.fill == 'registered') {
        patch[field.key] = option == null ? '' : _rawOption(field, false);
      }
    }
    return patch;
  }

  String _rawOption(RegistryIntakeField? field, bool raw) {
    for (final RegistryIntakeOption option
        in field?.options ?? const <RegistryIntakeOption>[]) {
      if (option.raw == raw) {
        return option.id;
      }
    }
    return field == null || field.options.isEmpty ? '$raw' : '';
  }

  /// Refills the land values of a row from the farmer's registered lands.
  void _patchLand(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField picker in section.fields) {
      if (!picker.landPicker) {
        continue;
      }
      final _PlanPick? pick = _planPick(section, picker);
      if (pick != null && _earlierAnswer(pick, row) == true) {
        continue;
      }
      final RegistryIntakeOption? option = _landOption(_text(row[picker.key]));
      if (option != null) {
        row[picker.key] = option.id;
        _patchRow(section, index, row, _landPatch(section, picker, option));
      }
    }
  }

  /// Fills the parent areas when a land only names its kebele, which is
  /// normally in the agent's own woreda.
  Future<void> _fillLandArea(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) async {
    final Map<String, ({String code, String name})> area = _livestockArea();
    final String woreda = area['woreda']?.code ?? '';
    if (woreda.isEmpty) {
      return;
    }
    for (final String prefix in const <String>['', 'cluster_']) {
      final RegistryIntakeField? kebele = _fieldByKey(
        section,
        '${prefix}kebele',
      );
      final String code = _text(row['${prefix}kebele']);
      if (kebele?.fill != 'land' ||
          kebele?.source == null ||
          code.isEmpty ||
          _text(row['${prefix}woreda']).isNotEmpty) {
        continue;
      }
      await _loadOptions(kebele!, parent: woreda);
      final int index = _rowIndex(section, row);
      if (!mounted ||
          index < 0 ||
          _text(row[kebele.key]) != code ||
          _areaByCode(kebele, woreda, code) == null) {
        continue;
      }
      _patchRow(section, index, row, <String, String>{
        for (final String level in const <String>['region', 'zone', 'woreda'])
          if (_fieldByKey(section, '$prefix$level')?.fill == 'land')
            '$prefix$level': area[level]?.code ?? '',
      });
    }
  }

  int _rowIndex(RegistryIntakeSection section, Map<String, Object?> row) =>
      (_records[section.id] ?? const <Map<String, Object?>>[]).indexWhere(
        (Map<String, Object?> item) => identical(item, row),
      );

  Future<void> _selectLand(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
    String id,
  ) async {
    if (id.isEmpty) {
      _clearLand(section, index, field, row);
      return;
    }
    _update(() {
      row[field.key] = id;
      _openMenu = null;
      _markManualPlanningEdit(section, row, field.key);
      _autofilled['${section.id}:$index']?.remove(field.key);
      _patchLand(section, index, row);
      _clearFieldError(section, index, field.key);
    });
    await _fillLandArea(section, row);
    if (field.clusterPlan) {
      await _useOnlyClusterPlan(section, field, row);
    }
    if (_isLaterCropStage) {
      await _fillLaterFromPlanning(section, index, row);
    }
    if (mounted) {
      await _resolveAutofill(section, row);
      _update(() {});
    }
  }

  void _clearLand(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    _update(() {
      _openMenu = null;
      if (_text(row[field.key]).isEmpty) {
        return;
      }
      _intake.touched = true;
      row[field.key] = '';
      _markManualPlanningEdit(section, row, field.key);
      _autofilled['${section.id}:$index']?.remove(field.key);
      _patchRow(section, index, row, _landPatch(section, field, null));
      _clearFieldError(section, index, field.key);
    });
  }

  // Season, crop and carried values.

  (String, String) _seasonDates(RegistryIntakeOption season, String cropYear) {
    final Match? match = RegExp(r'\d{4}').firstMatch(cropYear);
    if (match == null) {
      return ('', '');
    }
    final int year = int.parse(match.group(0)!);
    int? part(String key) => int.tryParse(_text(season.attributes[key]));
    final int? startMonth = part('start_month');
    final int? startDay = part('start_day');
    final int? endMonth = part('end_month');
    final int? endDay = part('end_day');
    String date(int y, int? month, int? day) {
      if (month == null || day == null) {
        return '';
      }
      final DateTime parsed = DateTime(y, month, day);
      if (parsed.month != month || parsed.day != day) {
        return '';
      }
      return '${y.toString().padLeft(4, '0')}-'
          '${month.toString().padLeft(2, '0')}-'
          '${day.toString().padLeft(2, '0')}';
    }

    final bool nextYear =
        startMonth != null &&
        endMonth != null &&
        endMonth * 100 + (endDay ?? 0) < startMonth * 100 + (startDay ?? 0);
    return (
      date(year, startMonth, startDay),
      date(nextYear ? year + 1 : year, endMonth, endDay),
    );
  }

  void _applySeasonDates(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row, {
    required bool replace,
  }) {
    if (field.seasonStart.isEmpty || field.seasonEnd.isEmpty) {
      return;
    }
    final RegistryIntakeOption? season = _matchOption(
      _loadedOptions(field, row),
      _text(row[field.key]),
    );
    if (season == null) {
      return;
    }
    final (String start, String end) = _seasonDates(
      season,
      _mainValue('crop_year'),
    );
    if (start.isEmpty || end.isEmpty) {
      return;
    }
    _patchRow(section, index, row, <String, String>{
      for (final (String key, String value) in <(String, String)>[
        (field.seasonStart, start),
        (field.seasonEnd, end),
      ])
        if (replace ||
            (!_wasManuallyEdited(row, key) &&
                (_text(row[key]).isEmpty ||
                    (_isCropPlanning && _otherYear(_text(row[key]), value)))))
          key: value,
    });
  }

  /// Whether [held] is the same season date in another crop year.
  bool _otherYear(String held, String value) =>
      held.length == 10 &&
      value.length == 10 &&
      held != value &&
      held.substring(4) == value.substring(4);

  void _fillSeason(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (field.fill != 'season') {
        continue;
      }
      final String season = _chosenSeason();
      final String held = _text(row[field.key]);
      if (season.isNotEmpty &&
          season != held &&
          (field.readOnly ||
              _isCropPlanning ||
              (held.isEmpty && !_wasManuallyEdited(row, field.key)))) {
        _patchRow(section, index, row, <String, String>{
          field.key: season,
          // The dates of a season chosen before do not fit this one.
          if (_isCropPlanning && held.isNotEmpty && !_sameText(held, season))
            for (final String key in <String>[
              field.seasonStart,
              field.seasonEnd,
            ])
              key: '',
        });
      }
      _applySeasonDates(section, index, field, row, replace: false);
    }
  }

  void _applyCropFill(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.cropFill.isEmpty && field.cropFillIfDefined.isEmpty) {
      return;
    }
    final List<RegistryIntakeOption> options = _loadedOptions(field, row);
    if (options.isEmpty) {
      return;
    }
    final Map<String, Object?> attributes =
        _matchOption(options, _text(row[field.key]))?.attributes ??
        const <String, Object?>{};
    _patchRow(section, index, row, <String, String>{
      for (final MapEntry<String, String> entry in field.cropFill.entries)
        entry.key: _planningValue(attributes[entry.value]),
      for (final MapEntry<String, String> entry
          in field.cropFillIfDefined.entries)
        if (_planningValue(attributes[entry.value]).isNotEmpty)
          entry.key: _planningValue(attributes[entry.value]),
    });
  }

  /// Copies the values a new row shares with the row before it.
  void _carryEarlier(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    final Map<String, String> patch = <String, String>{};
    for (final RegistryIntakeField field in section.fields) {
      if (field.fill != 'earlier' || _text(row[field.key]).isNotEmpty) {
        continue;
      }
      Map<String, Object?>? source = rows.isEmpty ? null : rows.last;
      if (source == null) {
        for (final RegistryIntakeSection earlier in _schema!.sections) {
          if (earlier.id == section.id) {
            break;
          }
          final List<Map<String, Object?>> found =
              _records[earlier.id] ?? const <Map<String, Object?>>[];
          if (earlier.isList &&
              found.isNotEmpty &&
              _fieldByKey(earlier, field.key) != null) {
            source = found.first;
            break;
          }
        }
      }
      final String value = _text(source?[field.key]);
      if (value.isNotEmpty) {
        patch[field.key] = value;
      }
    }
    _patchRow(section, index, row, patch);
  }

  /// Values already on the farmer, the signed-in DA, or the loaded APIs.
  Map<String, String> _planningKnownValues() {
    final Map<String, Object?> details = _farmerDetails;
    final Map<String, Object?> land = _landFarmer;
    String from(List<String> keys) => _first(<String>[
      for (final String key in keys) ...<String>[
        _scalarText(details[key]),
        _scalarText(land[key]),
      ],
    ]);
    final String farmerId = _farmer.regId.isNotEmpty
        ? _farmer.regId
        : _farmer.farmerId;
    final String name = _first(<String>[
      _farmer.name,
      from(<String>['record_name', 'farmer_name', 'full_name', 'name']),
    ]);
    final String phone = _first(<String>[
      _farmer.phone,
      from(<String>[
        'primary_phone_number',
        'phone',
        'mobile_number',
        'mobile',
        'farmer_phone',
      ]),
    ]);
    return <String, String>{
      'farmer_id': farmerId,
      'fayda_id': _fayda,
      'fayda_fan_id': _fayda,
      'farmer_name': name,
      'farmer_full_name': name,
      'full_name': name,
      'record_name': name,
      'farmer_phone': phone,
      'farmer_mobile': phone,
      'phone': phone,
      'primary_phone_number': phone,
      'mobile_number': phone,
      'surveyor_name': _daName,
      'surveyor_mobile_number': _daMobile,
      'region': _planningGeoCode('region'),
      'zone': _planningGeoCode('zone'),
      'woreda': _planningGeoCode('woreda'),
      'kebele': _planningGeoCode('kebele'),
      'latitude': _planningKnownPoint()?.$1 ?? '',
      'longitude': _planningKnownPoint()?.$2 ?? '',
    };
  }

  String _planningGeoCode(String level) {
    for (final Map<String, Object?> payload in <Map<String, Object?>>[
      _farmerDetails,
      _landFarmer,
    ]) {
      final String fromHierarchy = _hierarchyCode(payload, level);
      if (fromHierarchy.isNotEmpty) {
        return fromHierarchy;
      }
      final String code = _first(<String>[
        _scalarText(payload['${level}_code']),
        _scalarText(payload['${level}_id']),
        _looksLikeGeoCode(_scalarText(payload[level]))
            ? _scalarText(payload[level])
            : '',
      ]);
      if (code.isNotEmpty) {
        return code;
      }
    }
    return '';
  }

  String _planningGeoName(String level) {
    final String farmerName = switch (level) {
      'region' => _farmer.region,
      'zone' => _farmer.zone,
      'woreda' => _farmer.woreda,
      'kebele' => _farmer.kebele,
      _ => '',
    };
    return _first(<String>[
      farmerName,
      _scalarText(_farmerDetails['${level}_name']),
      _scalarText(_landFarmer['${level}_name']),
      _looksLikeGeoCode(_scalarText(_farmerDetails[level]))
          ? ''
          : _scalarText(_farmerDetails[level]),
      _looksLikeGeoCode(_scalarText(_landFarmer[level]))
          ? ''
          : _scalarText(_landFarmer[level]),
      _livestockArea()[level]?.name ?? '',
    ]);
  }

  bool _looksLikeGeoCode(String value) =>
      value.isNotEmpty && RegExp(r'\d').hasMatch(value);

  String _hierarchyCode(Map<String, Object?> payload, String level) {
    final Object? hierarchy = _planningMap(
      payload['geo_code_hierarchy_json'],
    )['hierarchy'];
    if (hierarchy is! List) {
      return '';
    }
    for (final Object? item in hierarchy) {
      final Map<String, Object?> entry = _asMap(item);
      if (_text(entry['level_mnemonic'] ?? entry['level']) == level) {
        final String code = _scalarText(entry['level_value_id']);
        if (code.isNotEmpty) {
          return code;
        }
      }
    }
    return '';
  }

  (String, String)? _planningKnownPoint() {
    return _planningCoordinates(_farmerDetails) ??
        _planningCoordinates(_landFarmer) ??
        (_landOptions.length == 1
            ? _planningCoordinates(_landOptions.first.attributes)
            : null);
  }

  /// Crop-line values belong to one planning row, not the next empty row.
  bool _planningCropLineKey(String key) {
    return const <String>{
      'commodity',
      'crop_category',
      'plot_category',
      'seed_variety',
      'local_name',
      'scientific_name',
      'cropping_system',
      'planned_date',
      'growth_duration_days',
      'planned_area',
      'expected_yield',
      'crop_latitude',
      'crop_longitude',
      'planned_labor',
      'seed_class',
      'seed_source',
      'planned_seed_qty',
      'planned_fertilizer_type',
      'planned_fertilizer_qty',
    }.contains(key);
  }

  List<String> _planningKeyAliases(String key) {
    return switch (key) {
      'primary_commodity' => const <String>['primary_commodity', 'commodity'],
      'commodity' => const <String>['commodity', 'primary_commodity'],
      'land_id' => const <String>['land_id', 'cluster_land_id'],
      'cluster_land_id' => const <String>['cluster_land_id', 'land_id'],
      _ => <String>[key],
    };
  }

  /// First non-empty value of [key] already saved on this planning form.
  String _priorPlanningValue(
    String key, {
    required RegistryIntakeSection skipSection,
    required Map<String, Object?> skipRow,
  }) {
    final List<String> keys = _planningKeyAliases(key);
    for (final RegistryIntakeSection section
        in _schema?.sections ?? const <RegistryIntakeSection>[]) {
      final List<Map<String, Object?>> rows =
          _records[section.id] ?? const <Map<String, Object?>>[];
      for (final Map<String, Object?> row in rows) {
        if (identical(row, skipRow)) {
          continue;
        }
        if (section.id == skipSection.id &&
            skipSection.id == 'cropsown_planning_details_section_01' &&
            _planningCropLineKey(key)) {
          continue;
        }
        for (final String alias in keys) {
          final String value = _text(row[alias]);
          if (value.isNotEmpty) {
            return value;
          }
        }
      }
    }
    return '';
  }

  /// Copies values the farmer or an earlier planning step already holds.
  void _carryPlanningValues(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    if (!_isCropPlanning) {
      return;
    }
    final Map<String, String> known = _planningKnownValues();
    final Map<String, String> patch = <String, String>{};
    for (final RegistryIntakeField field in section.fields) {
      if (_text(row[field.key]).isNotEmpty ||
          _wasManuallyEdited(row, field.key) ||
          field.readOnly && field.fill == 'land') {
        continue;
      }
      if (_formFilled(section, field.key) && field.key != 'land_id') {
        continue;
      }
      if (section.id == 'cropsown_planning_details_section_01' &&
          (_records[section.id] ?? const <Map<String, Object?>>[]).any(
            (Map<String, Object?> each) => !identical(each, row),
          ) &&
          _planningCropLineKey(field.key)) {
        continue;
      }
      final String value = _first(<String>[
        _priorPlanningValue(field.key, skipSection: section, skipRow: row),
        if (!_formFilled(section, field.key) ||
            _geoLocationSection(section) ||
            field.fill != 'land')
          known[field.key] ?? '',
      ]);
      if (value.isNotEmpty) {
        patch[field.key] = value;
      }
    }
    _patchRow(section, index, row, patch);
  }

  Future<void> _fillPlanningKnown(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) async {
    if (!_isCropPlanning || _sectionSaved(section)) {
      return;
    }
    _carryPlanningValues(section, index, row);
    if (_geoLocationSection(section)) {
      await _fillPlanningLocation(section, index, row);
    }
    await _selectOnlyPlanningLand(section, index, row);
    _patchLand(section, index, row);
    await _fillLandArea(section, row);
  }

  Future<void> _fillPlanningLocation(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) async {
    final Map<String, String> known = _planningKnownValues();
    for (final String level in _livestockGeo) {
      final RegistryIntakeField? field = _fieldByKey(section, level);
      if (field == null ||
          _text(row[level]).isNotEmpty ||
          _wasManuallyEdited(row, level)) {
        continue;
      }
      String code = known[level] ?? '';
      final String parent = switch (level) {
        'region' => 'ET',
        'zone' => _text(row['region']),
        'woreda' => _text(row['zone']),
        'kebele' => _text(row['woreda']),
        _ => '',
      };
      if (code.isEmpty) {
        final String name = _planningGeoName(level);
        if (name.isNotEmpty && parent.isNotEmpty) {
          await _loadOptions(field, parent: parent);
          code =
              _matchOption(_optionsFor(field, row), name)?.id ??
              (_looksLikeGeoCode(name) ? name : '');
        }
      }
      if (code.isEmpty) {
        code = _livestockArea()[level]?.code ?? '';
      }
      if (code.isEmpty) {
        continue;
      }
      _patchRow(section, index, row, <String, String>{level: code});
    }
    for (final String key in const <String>['latitude', 'longitude']) {
      if (_fieldByKey(section, key) == null ||
          _text(row[key]).isNotEmpty ||
          _wasManuallyEdited(row, key)) {
        continue;
      }
      final String value = known[key] ?? '';
      if (value.isNotEmpty) {
        _patchRow(section, index, row, <String, String>{key: value});
      }
    }
  }

  Future<void> _selectOnlyPlanningLand(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) async {
    if (_landOptions.length != 1) {
      return;
    }
    final RegistryIntakeOption only = _landOptions.first;
    for (final RegistryIntakeField field in section.fields) {
      if (!_picksLand(section, field) ||
          _text(row[field.key]).isNotEmpty ||
          _wasManuallyEdited(row, field.key)) {
        continue;
      }
      _patchRow(section, index, row, <String, String>{field.key: only.id});
    }
  }

  bool _laterStageOnlyKey(String key) {
    if (const <String>{
      'actual_seed_class',
      'actual_seed_source',
      'actual_seed_qty',
      'actual_fertilizer_type',
      'actual_fertilizer_qty',
      'actual_growth_duration_days',
    }.contains(key)) {
      return false;
    }
    return key.startsWith('actual_') ||
        key.startsWith('is_') ||
        const <String>{
          'cluster_status',
          'sowing_date',
          'harvest_date',
          'area_sown',
          'area_harvested',
          'qty_harvested',
          'qty_stored',
          'qty_sold',
          'land_prep_method',
          'cultivation_type',
          'has_pest_disease',
          'crop_maturity_status',
          'post_harvest_loss_pct',
        }.contains(key);
  }

  bool _laterRecordChosen(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      final _PlanPick? pick = _planPick(section, field);
      if (pick != null &&
          pick.question != null &&
          _earlierAnswer(pick, row) == true) {
        return true;
      }
    }
    return false;
  }

  String _planningDraftPointer() =>
      'cropsown_planning_form:${_intake.owner}:$_farmerIdText';

  Future<void> _ensureSavedPlanning() async {
    if (!_isLaterCropStage) {
      return;
    }
    final String year = _mainValue('crop_year');
    final String season = _mainValue('production_season');
    if (year.isEmpty || season.isEmpty) {
      return;
    }
    final String key = '$year|$season';
    if (_savedPlanningKey == key) {
      return;
    }
    final List<Map<String, Object?>> details = <Map<String, Object?>>[];
    final List<Map<String, Object?>> clusters = <Map<String, Object?>>[];
    await _readPlanningDraft(year, season, details, clusters);
    try {
      final String farmer = _mainValue('farmer_id');
      final String fayda = _mainValue('fayda_fan_id');
      if (farmer.isNotEmpty || fayda.isNotEmpty) {
        final ({String rows, String cluster}) registers =
            _cropStageRegisters['planning']!;
        final List<(String, Map<String, Object?>)> found = await _approvedRows(
          _PlanRequest(
            farmerField: farmer.isNotEmpty ? 'farmer_id' : 'fayda_fan_id',
            farmer: farmer.isNotEmpty ? farmer : fayda,
            year: year,
            season: season,
            registers: <(String, String)>[
              ('planning', registers.rows),
              if (registers.cluster.isNotEmpty) ('cluster', registers.cluster),
            ],
          ),
        );
        for (final (String stage, Map<String, Object?> row) in found) {
          (stage == 'cluster' ? clusters : details).add(row);
        }
      }
    } on Object {
      // A missing registry read still leaves the planning draft.
    }
    _savedPlanningRows = _uniquePlanningRows(details);
    _savedPlanningClusters = _uniquePlanningRows(clusters);
    _savedPlanningKey = key;
  }

  Future<void> _readPlanningDraft(
    String year,
    String season,
    List<Map<String, Object?>> details,
    List<Map<String, Object?>> clusters,
  ) async {
    final AppDatabase? database = _intake.database;
    if (database == null) {
      return;
    }
    String formId = await database.readSetting(_planningDraftPointer()) ?? '';
    if (formId.isEmpty) {
      try {
        final ApiResult forms = await _api.cropSownForms();
        if (forms.ok) {
          for (final CropSownForm form in cropSownFormsFromResponse(
            forms.json,
          )) {
            if (form.stage == 'planning') {
              formId = form.formId;
              break;
            }
          }
        }
      } on Object {
        formId = '';
      }
    }
    if (formId.isEmpty) {
      return;
    }
    final String? raw = await database.readSetting(
      <String>[
        'cropsown_draft',
        ApiEndpoints.daRegistryBaseUrl,
        _intake.owner,
        formId,
        _farmerIdText,
      ].join(':'),
    );
    if (raw == null || raw.isEmpty) {
      return;
    }
    final Map<String, Object?> draft = _asMap(jsonDecode(raw));
    final Map<String, Object?> records = _asMap(draft['records']);
    bool matches(Map<String, Object?> row) {
      final String heldYear = _plainValue(row['crop_year']);
      final String heldSeason = _first(<String>[
        _plainValue(row['production_season']),
        _plainValue(row['season']),
      ]);
      return (heldYear.isEmpty || _sameText(heldYear, year)) &&
          (heldSeason.isEmpty || _sameText(heldSeason, season));
    }

    void take(String sectionId, List<Map<String, Object?>> into) {
      final Object? stored = records[sectionId];
      if (stored is! List) {
        return;
      }
      for (final Object? item in stored) {
        final Map<String, Object?> row = _planningRecord(_asMap(item));
        if (matches(row) &&
            (_plainValue(row['land_id']).isNotEmpty ||
                _plainValue(row['commodity']).isNotEmpty)) {
          into.add(row);
        }
      }
    }

    for (final Map<String, Object?> section in <Map<String, Object?>>[
      for (final Object? item
          in records.values.whereType<List<Object?>>().expand(
            (List<Object?> rows) => rows,
          ))
        if (item is Map) _asMap(item),
    ]) {
      final String heldYear = _plainValue(section['crop_year']);
      final String heldSeason = _plainValue(section['production_season']);
      if ((heldYear.isNotEmpty && !_sameText(heldYear, year)) ||
          (heldSeason.isNotEmpty && !_sameText(heldSeason, season))) {
        return;
      }
    }
    take('cropsown_planning_details_section_01', details);
    take('cropsown_cluster_details_section_01', clusters);
  }

  List<Map<String, Object?>> _uniquePlanningRows(
    List<Map<String, Object?>> rows,
  ) {
    final Map<String, Map<String, Object?>> unique =
        <String, Map<String, Object?>>{};
    for (final Map<String, Object?> row in rows) {
      final String id =
          '${_plainValue(row['land_id']).toUpperCase()}|${_cropCode(_first(<String>[_plainValue(row['commodity']), _plainValue(row['primary_commodity'])]))}';
      unique[id] = row;
    }
    return unique.values.toList();
  }

  Map<String, Object?>? _planningSourceFor(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    final bool clustered =
        section.title.toLowerCase().contains('cluster') ||
        _text(row['cluster_status']).toUpperCase().contains('CLUSTERED');
    final List<Map<String, Object?>> pool = clustered
        ? _savedPlanningClusters
        : _savedPlanningRows;
    if (pool.isEmpty) {
      return null;
    }
    final String land = _first(<String>[
      _text(row['land_id']),
      _text(row['cluster_land_id']),
    ]);
    final String crop = _cropCode(
      _first(<String>[
        _text(row['commodity']),
        _text(row['primary_commodity']),
      ]),
    );
    bool sameLand(Map<String, Object?> plan) {
      final String held = _plainValue(plan['land_id']);
      if (land.isEmpty || held.isEmpty) {
        return false;
      }
      if (_sameText(held, land)) {
        return true;
      }
      final RegistryIntakeOption? option = _landOption(land);
      return option != null &&
          _landIds(option).any((String id) => _sameText(id, held));
    }

    final List<Map<String, Object?>> matched = <Map<String, Object?>>[
      for (final Map<String, Object?> plan in pool)
        if ((land.isEmpty || sameLand(plan)) &&
            (crop.isEmpty ||
                _cropCode(_plainValue(plan['commodity'])) == crop ||
                _cropCode(_plainValue(plan['primary_commodity'])) == crop))
          plan,
    ];
    if (matched.length == 1) {
      return matched.single;
    }
    if (land.isEmpty && crop.isEmpty && pool.length == 1) {
      return pool.single;
    }
    return null;
  }

  String _laterPlanningValue(Map<String, Object?> plan, String key) {
    final List<String> aliases = switch (key) {
      'commodity' => const <String>['primary_commodity'],
      'primary_commodity' => const <String>['commodity'],
      'cluster_land_id' => const <String>['land_id'],
      'land_id' => const <String>['cluster_land_id'],
      'actual_seed_class' => const <String>['seed_class'],
      'actual_seed_source' => const <String>['seed_source'],
      'actual_seed_qty' => const <String>['planned_seed_qty', 'seed_qty'],
      'actual_fertilizer_type' || 'fertilizer_type' => const <String>[
        'planned_fertilizer_type',
        'fertilizer_type',
      ],
      'actual_fertilizer_qty' || 'fertilizer_qty' => const <String>[
        'planned_fertilizer_qty',
        'fertilizer_qty',
      ],
      'actual_growth_duration_days' => const <String>['growth_duration_days'],
      _ => const <String>[],
    };
    return _first(<String>[
      _planningValue(plan[key]),
      for (final String alias in aliases) _planningValue(plan[alias]),
    ]);
  }

  Future<void> _fillLaterFromPlanning(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) async {
    if (!_isLaterCropStage ||
        _sectionSaved(section) ||
        section.id.toLowerCase().contains('infestation') ||
        _laterRecordChosen(section, row)) {
      return;
    }
    await _ensureSavedPlanning();
    if (!mounted) {
      return;
    }
    if (_geoLocationSection(section)) {
      await _fillPlanningLocation(section, index, row);
    }
    final Map<String, String> known = _planningKnownValues();
    final Map<String, Object?>? plan = _planningSourceFor(section, row);
    final Map<String, String> patch = <String, String>{};
    for (final RegistryIntakeField field in section.fields) {
      if (_text(row[field.key]).isNotEmpty ||
          _wasManuallyEdited(row, field.key) ||
          _laterStageOnlyKey(field.key) ||
          field.earlierStages.isNotEmpty) {
        continue;
      }
      if (field.fill == 'land' || field.fill == 'registered') {
        continue;
      }
      final String value = _first(<String>[
        if (plan != null) _laterPlanningValue(plan, field.key),
        if (!_formFilled(section, field.key)) known[field.key] ?? '',
      ]);
      if (value.isNotEmpty) {
        patch[field.key] = value;
      }
    }
    if (plan != null) {
      for (final String key in const <String>['land_id', 'cluster_land_id']) {
        if (_fieldByKey(section, key) == null ||
            _text(row[key]).isNotEmpty ||
            _wasManuallyEdited(row, key)) {
          continue;
        }
        final String land = _laterPlanningValue(plan, key);
        if (land.isNotEmpty) {
          patch[key] = land;
        }
      }
    }
    _patchRow(section, index, row, patch);
    await _selectOnlyPlanningLand(section, index, row);
    _patchLand(section, index, row);
    await _fillLandArea(section, row);
    final RegistryIntakeField? crop =
        _fieldByKey(section, 'commodity') ??
        _fieldByKey(section, 'primary_commodity');
    if (crop != null && _text(row[crop.key]).isNotEmpty) {
      final Map<String, String> kept = <String, String>{
        for (final String key in <String>[
          ...crop.cropFill.keys,
          ...crop.cropFillIfDefined.keys,
        ])
          if (_text(row[key]).isNotEmpty) key: _text(row[key]),
      };
      _applyCropFill(section, index, crop, row);
      if (kept.isNotEmpty) {
        _patchRow(section, index, row, kept);
      }
    }
  }

  String _mainValue(String key) {
    for (final RegistryIntakeSection section
        in _schema?.sections ?? const <RegistryIntakeSection>[]) {
      if (section.isList || _fieldByKey(section, key) == null) {
        continue;
      }
      final List<Map<String, Object?>> rows =
          _records[section.id] ?? const <Map<String, Object?>>[];
      final String value = rows.isEmpty ? '' : _text(rows.first[key]);
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  // Earlier records.

  _PlanPick? _planPick(
    RegistryIntakeSection section,
    RegistryIntakeField picker,
  ) {
    if (_isLivestock || !picker.landPicker) {
      return null;
    }
    final String prefix = _pickerPrefix(picker);
    final List<RegistryIntakeField> own = <RegistryIntakeField>[
      for (final RegistryIntakeField field in section.fields)
        if (picker.clusterPlan || _fieldPrefix(field) == prefix) field,
    ];
    RegistryIntakeField? find(bool Function(RegistryIntakeField f) test) {
      for (final RegistryIntakeField field in own) {
        if (test(field)) {
          return field;
        }
      }
      return null;
    }

    final RegistryIntakeField? question = picker.clusterPlan
        ? null
        : find((RegistryIntakeField f) => f.earlierStages.isNotEmpty);
    final List<String> stages = picker.clusterPlan
        ? const <String>['planning']
        : question?.earlierStages ?? const <String>[];
    if (stages.isEmpty) {
      return null;
    }
    final String crop =
        prefix.isEmpty && _fieldByKey(section, 'commodity') != null
        ? 'commodity'
        : '';
    List<String> filled(String fill) => <String>[
      for (final RegistryIntakeField field in own)
        if (field.fill == fill &&
            field.key != picker.key &&
            field.key != 'expected_yield' &&
            !_stageOnlyField.hasMatch(field.key))
          field.key,
    ];
    final List<String> land = filled('land');
    final List<String> earlier = filled('earlier')..remove(crop);
    final RegistryIntakeField? registered = picker.clusterPlan
        ? null
        : find((RegistryIntakeField f) => f.fill == 'registered');
    return _PlanPick(
      field: picker,
      prefix: prefix,
      stages: stages,
      question: question,
      crop: crop,
      land: land,
      earlier: earlier,
      registered: registered,
      fill: <String>{
        picker.key,
        if (picker.planFill.isNotEmpty)
          ...picker.planFill
        else ...<String>[...land, if (crop.isNotEmpty) crop, ...earlier],
        ?registered?.key,
      },
    );
  }

  /// Yes, No, or null while the earlier-record question is open.
  bool? _earlierAnswer(_PlanPick pick, Map<String, Object?> row) {
    final RegistryIntakeField? question = pick.question;
    final String value = question == null ? '' : _text(row[question.key]);
    if (value.isEmpty) {
      return null;
    }
    if (value == _rawOption(question, true)) {
      return true;
    }
    return value == _rawOption(question, false) ? false : null;
  }

  /// Clears what the earlier record gave when the answer changes. The season
  /// and its dates stay.
  void _resetEarlierRecord(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField question,
    Map<String, Object?> row,
  ) {
    final Set<String> kept = <String>{
      for (final RegistryIntakeField field in section.fields)
        if (field.fill == 'season') ...<String>[
          field.key,
          field.seasonStart,
          field.seasonEnd,
        ],
    };
    for (final RegistryIntakeField field in section.fields) {
      final _PlanPick? pick = _planPick(section, field);
      if (pick?.question?.key != question.key) {
        continue;
      }
      _patchRow(section, index, row, <String, String>{
        for (final String key in <String>{
          ...pick!.fill,
          ...pick.land,
          ?pick.registered?.key,
        })
          if (key != question.key && !kept.contains(key)) key: '',
      });
    }
  }

  _PlanRequest? _planRequest(_PlanPick pick) {
    final String farmer = _mainValue('farmer_id');
    final String fayda = _mainValue('fayda_fan_id');
    final String year = _mainValue('crop_year');
    final String season = _mainValue('production_season');
    final bool clustered = pick.clusterPlan || pick.prefix.isNotEmpty;
    final List<(String, String)> registers = <(String, String)>[
      for (final String stage in pick.stages)
        if (_cropStageRegisters[stage]
            case final ({String rows, String cluster}) known)
          (
            stage,
            clustered && known.cluster.isNotEmpty ? known.cluster : known.rows,
          ),
    ];
    if ((farmer.isEmpty && fayda.isEmpty) ||
        year.isEmpty ||
        season.isEmpty ||
        registers.isEmpty) {
      return null;
    }
    return _PlanRequest(
      farmerField: farmer.isNotEmpty ? 'farmer_id' : 'fayda_fan_id',
      farmer: farmer.isNotEmpty ? farmer : fayda,
      year: year,
      season: season,
      registers: registers,
    );
  }

  /// Approved records for [pick], read from the registry the first time.
  _PlanState _planState(_PlanPick pick) {
    final _PlanRequest? request = _planRequest(pick);
    if (request == null) {
      return const _PlanState.failed(
        'Enter the farmer, the crop year and the production season first.',
      );
    }
    final _PlanState? known = _plans[request.key];
    if (known != null) {
      return known;
    }
    _plans[request.key] = const _PlanState.loading();
    _planReads[request.key] = Future<void>.microtask(() => _readPlans(request));
    return _plans[request.key]!;
  }

  void _retryPlans(_PlanPick pick) {
    final _PlanRequest? request = _planRequest(pick);
    _update(() => _plans.remove(request?.key));
  }

  Future<void> _readPlans(_PlanRequest request) async {
    _PlanState state;
    try {
      state = _PlanState.ready(await _approvedRows(request));
    } on _PlanReadException catch (error) {
      state = _PlanState.failed(error.message);
    } on Object {
      state = _PlanState.failed(
        describeRegistryIntakeError(const ApiResult.offline()),
      );
    }
    _update(() => _plans[request.key] = state);
  }

  Future<List<(String, Map<String, Object?>)>> _approvedRows(
    _PlanRequest request,
  ) async {
    List<Map<String, Object?>> rows(ApiResult result) {
      if (!result.ok) {
        throw _PlanReadException(describeRegistryIntakeError(result));
      }
      final Object? data = result.json?['data'];
      return <Map<String, Object?>>[
        for (final Object? item in data is List ? data : const <Object?>[])
          if (item is Map) _planningRecord(_asMap(item)),
      ];
    }

    Future<List<Map<String, Object?>>> read(String record, String register) =>
        _api
            .registryIntakeSectionRecords(
              formName: widget.formName,
              recordId: record,
              registerId: register,
            )
            .then(rows);

    bool active(Map<String, Object?> row) => const <String>{
      '',
      'ACTIVE',
    }.contains(_plainValue(row['record_status']).toUpperCase());

    final String main = _mainRegister(_schema!);
    final List<Map<String, Object?>> hits = rows(
      await _api.searchRegistryIntake(
        formName: widget.formName,
        text: request.farmer,
      ),
    );
    final List<String> records = <String>[];
    await Future.wait(<Future<void>>[
      for (final Map<String, Object?> hit in hits)
        if (_plainValue(hit['internal_record_id']) case final String id
            when id.isNotEmpty &&
                (_plainValue(hit[request.farmerField]).isEmpty ||
                    _sameText(hit[request.farmerField], request.farmer)))
          () async {
            final List<Map<String, Object?>> found = await read(id, main);
            if (found.isNotEmpty &&
                _sameText(found.first[request.farmerField], request.farmer) &&
                _sameText(found.first['crop_year'], request.year) &&
                _sameText(found.first['production_season'], request.season) &&
                active(found.first)) {
              records.add(id);
            }
          }(),
    ]);
    final List<(String, Map<String, Object?>)> result =
        <(String, Map<String, Object?>)>[];
    for (final (String stage, String register) in request.registers) {
      final List<List<Map<String, Object?>>> found = await Future.wait(
        <Future<List<Map<String, Object?>>>>[
          for (final String id in records) read(id, register),
        ],
      );
      for (final Map<String, Object?> row in found.expand(
        (List<Map<String, Object?>> each) => each,
      )) {
        if (active(row)) {
          result.add((stage, row));
        }
      }
    }
    return result;
  }

  List<_EarlierPlan> _plansFor(_PlanPick pick, _PlanState state) {
    if (!state.ready) {
      return const <_EarlierPlan>[];
    }
    final List<_EarlierPlan> plans = <_EarlierPlan>[];
    for (final String stage in pick.stages) {
      final Set<String> known = <String>{
        for (final _EarlierPlan plan in plans)
          '${plan.land.toUpperCase()} ${plan.crop}',
      };
      int position = 0;
      for (final (String from, Map<String, Object?> raw) in state.rows) {
        if (from != stage) {
          continue;
        }
        position++;
        final String status = _plainValue(raw['cluster_status']).toUpperCase();
        if (status.isNotEmpty &&
            !status.contains(
              pick.prefix.isEmpty ? 'INDEPENDENT' : 'CLUSTERED',
            )) {
          continue;
        }
        final Map<String, Object?> row = <String, Object?>{
          ...raw,
          if (pick.prefix.isNotEmpty)
            for (final MapEntry<String, Object?> entry in raw.entries)
              if (entry.key.startsWith(pick.prefix) &&
                  _plainValue(entry.value).isNotEmpty)
                entry.key.substring(pick.prefix.length): entry.value,
        };
        final String land = _plainValue(row['land_id']);
        final String crop = pick.crop.isEmpty
            ? ''
            : _cropCode(_plainValue(row['commodity']));
        if (land.isEmpty ||
            (pick.crop.isNotEmpty && crop.isEmpty) ||
            known.contains('${land.toUpperCase()} $crop')) {
          continue;
        }
        final String id = _plainValue(row['internal_record_id']);
        plans.add(
          _EarlierPlan(
            key: '$stage:${id.isEmpty ? position : id}',
            land: land,
            crop: crop,
            row: row,
          ),
        );
      }
    }
    String at(_EarlierPlan plan) => _first(<String>[
      _plainValue(plan.row['last_approved_at']),
      _plainValue(plan.row['created_at']),
    ]);
    return plans
      ..sort((_EarlierPlan a, _EarlierPlan b) => at(b).compareTo(at(a)));
  }

  String _planValue(_PlanPick pick, _EarlierPlan plan, String key) =>
      _first(<String>[
        _plainValue(plan.row[key]),
        if (pick.prefix.isNotEmpty && key.startsWith(pick.prefix))
          _plainValue(plan.row[key.substring(pick.prefix.length)]),
      ]);

  Map<String, String> _planPatch(_PlanPick pick, _EarlierPlan plan) {
    final Map<String, String> patch = <String, String>{
      for (final String key in pick.fill) key: _planValue(pick, plan, key),
    };
    final RegistryIntakeField? registered = pick.registered;
    if (registered != null && (patch[registered.key] ?? '').isEmpty) {
      patch[registered.key] = _rawOption(registered, false);
    }
    patch[pick.field.key] = plan.land;
    return patch;
  }

  bool _planOnLand(_EarlierPlan plan, String land) =>
      _sameText(plan.land, land) ||
      (_landOption(land) != null &&
          _landIds(_landOption(land)!)
              .any((String id) => _sameText(id, plan.land)));

  _EarlierPlan? _planOf(
    _PlanPick pick,
    List<_EarlierPlan> plans,
    Map<String, Object?> row,
  ) {
    final String land = _text(row[pick.field.key]);
    if (land.isEmpty) {
      return null;
    }
    final String crop = pick.crop.isEmpty
        ? ''
        : _cropCode(_text(row[pick.crop]));
    int score(_EarlierPlan plan) => pick.fill
        .where(
          (String key) =>
              _planValue(pick, plan, key).isNotEmpty &&
              _planValue(pick, plan, key) == _text(row[key]),
        )
        .length;
    _EarlierPlan? best;
    for (final _EarlierPlan plan in plans) {
      if (_planOnLand(plan, land) &&
          (crop.isEmpty || plan.crop == crop) &&
          (best == null || score(plan) > score(best))) {
        best = plan;
      }
    }
    return best;
  }

  Future<void> _clearPlan(
    RegistryIntakeSection section,
    _PlanPick pick,
    Map<String, Object?> row,
  ) async {
    final int index = _rowIndex(section, row);
    if (index < 0) {
      return;
    }
    _update(() {
      _openMenu = null;
      _intake.touched = true;
      _patchRow(section, index, row, <String, String>{
        for (final String key in pick.fill) key: '',
      });
      final Set<String> edits = _manualPlanningEdits[row] ?? <String>{};
      edits.addAll(pick.fill);
      _manualPlanningEdits[row] = edits;
    });
    await _resolveAutofill(section, row);
    _update(() {});
  }

  Future<void> _choosePlan(
    RegistryIntakeSection section,
    _PlanPick pick,
    Map<String, Object?> row,
    _EarlierPlan plan, {
    bool answerYes = false,
  }) async {
    final int index = _rowIndex(section, row);
    if (index < 0) {
      return;
    }
    _update(() {
      _openMenu = null;
      _intake.touched = true;
      final RegistryIntakeField? question = pick.question;
      if (answerYes && question != null) {
        _resetEarlierRecord(section, index, question, row);
        row[question.key] = _rawOption(question, true);
        _markManualPlanningEdit(section, row, question.key);
      }
      _patchRow(section, index, row, _planPatch(pick, plan));
    });
    await _resolveAutofill(section, row);
    _update(() {});
  }

  // Cluster plans.

  List<_EarlierPlan> _clusterPlans(_PlanPick pick, Map<String, Object?> row) {
    final String land = _text(row[pick.field.key]);
    return land.isEmpty
        ? const <_EarlierPlan>[]
        : <_EarlierPlan>[
            for (final _EarlierPlan plan in _plansFor(pick, _planState(pick)))
              if (_planOnLand(plan, land)) plan,
          ];
  }

  _EarlierPlan? _heldClusterPlan(
    List<_EarlierPlan> plans,
    Map<String, Object?> row,
  ) {
    final String id = _text(row['cluster_id']);
    for (final _EarlierPlan plan in plans) {
      if (id.isNotEmpty && _sameText(plan.row['cluster_id'], id)) {
        return plan;
      }
    }
    return null;
  }

  Future<void> _useOnlyClusterPlan(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    final _PlanPick? pick = _planPick(section, field);
    final _PlanRequest? request = pick == null ? null : _planRequest(pick);
    if (pick == null || request == null) {
      return;
    }
    final String land = _text(row[field.key]);
    _planState(pick);
    await _planReads[request.key];
    if (!mounted || _text(row[field.key]) != land) {
      return;
    }
    final List<_EarlierPlan> plans = _clusterPlans(pick, row);
    if (plans.length == 1) {
      _useClusterPlan(section, pick, row, plans.single, plans);
    }
  }

  void _useClusterPlan(
    RegistryIntakeSection section,
    _PlanPick pick,
    Map<String, Object?> row,
    _EarlierPlan plan,
    List<_EarlierPlan> plans,
  ) {
    final int index = _rowIndex(section, row);
    if (index < 0) {
      return;
    }
    final _EarlierPlan? held = _heldClusterPlan(plans, row);
    _update(() {
      _openMenu = null;
      _intake.touched = true;
      _patchRow(section, index, row, <String, String>{
        for (final String key in pick.earlier)
          if (_planValue(pick, plan, key) case final String value
              when value.isNotEmpty &&
                  (const <String>{
                        'cluster_id',
                        'start_gc',
                        'end_gc',
                      }.contains(key) ||
                      _text(row[key]).isEmpty ||
                      (held != null &&
                          _planValue(pick, held, key) == _text(row[key]))))
            key: value,
      });
    });
  }

  // Infestation land.

  ({bool independent, bool clustered}) _clusterStatus(String value) {
    final String text = value
        .toUpperCase()
        .replaceAll('CLUSTER_STATUS_', '')
        .replaceAll(RegExp(r'NON[_ -]?CLUSTER(ED)?'), 'INDEPENDENT');
    return (
      independent: text.contains('INDEPENDENT'),
      clustered: text.contains('CLUSTER'),
    );
  }

  bool _saysYes(Object? value) {
    final String text = _text(value).toLowerCase();
    return const <String>{'true', 'yes', 'y', '1'}.contains(text) ||
        text.endsWith('_yes');
  }

  List<_SowingLand> _sowingLands(RegistryIntakeSection section) {
    RegistryIntakeSection? source;
    for (final RegistryIntakeSection each
        in _schema?.sections ?? const <RegistryIntakeSection>[]) {
      if (each.id != section.id && each.registerId == section.sowingRegister) {
        source = each;
        break;
      }
    }
    final Map<String, _SowingLand> lands = <String, _SowingLand>{};
    void add(_SowingLand land) {
      if (land.land.isEmpty) {
        return;
      }
      final _SowingLand known = lands.putIfAbsent(land.key, () => land);
      known.pest = known.pest || land.pest;
    }

    for (final Map<String, Object?> row
        in _records[source?.id] ?? const <Map<String, Object?>>[]) {
      final List<String> statuses = _strings(row['cluster_status']);
      final String land = _text(row['land_id']);
      final String clusterLand = _text(row['cluster_land_id']);
      String statusOf(bool clustered) {
        for (final String status in statuses) {
          final ({bool independent, bool clustered}) kind = _clusterStatus(
            status,
          );
          if (clustered ? kind.clustered : kind.independent) {
            return status;
          }
        }
        return '';
      }

      final bool independent = statuses.isEmpty
          ? land.isNotEmpty
          : statusOf(false).isNotEmpty;
      final bool clustered = statuses.isEmpty
          ? clusterLand.isNotEmpty
          : statusOf(true).isNotEmpty;
      if (independent) {
        add(
          _SowingLand(
            land: land,
            status: _first(<String>[statusOf(false), 'INDEPENDENT']),
            clustered: false,
            clusterName: '',
            commodity: _text(row['commodity']),
            pest: _saysYes(row['has_pest_disease']),
          ),
        );
      }
      if (clustered) {
        add(
          _SowingLand(
            land: clusterLand.isEmpty && !independent ? land : clusterLand,
            status: _first(<String>[statusOf(true), 'CLUSTERED']),
            clustered: true,
            clusterName: _text(row['cluster_name']),
            commodity: independent ? '' : _text(row['commodity']),
            pest: _saysYes(row['cluster_has_pest_disease']),
          ),
        );
      }
    }
    return lands.values.toList();
  }

  RegistryIntakeField? _sowingField(
    RegistryIntakeSection section,
    String name,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (field.sowing == name) {
        return field;
      }
    }
    return null;
  }

  Map<String, String> _sowingPatch(
    RegistryIntakeSection section,
    _SowingLand land,
  ) => <String, String>{
    for (final (String name, String value) in <(String, String)>[
      ('land', land.land),
      ('cluster_status', land.status),
      ('cluster_name', land.clusterName),
      ('commodity', land.commodity),
    ])
      if (_sowingField(section, name) case final RegistryIntakeField field)
        field.key: value,
  };

  bool _sowingLandMatches(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    _SowingLand land,
  ) {
    String value(String name) =>
        _text(row[_sowingField(section, name)?.key ?? '']);
    final String status = value('cluster_status');
    final String crop = value('commodity');
    final String cluster = value('cluster_name');
    final ({bool independent, bool clustered}) kind = _clusterStatus(status);
    return _sameText(value('land'), land.land) &&
        (status.isEmpty ||
            (land.clustered ? kind.clustered : kind.independent)) &&
        (crop.isEmpty ||
            (land.clustered && land.commodity.isEmpty) ||
            _cropCode(crop) == _cropCode(land.commodity)) &&
        (!land.clustered ||
            cluster.isEmpty ||
            _plainText(cluster) == _plainText(land.clusterName));
  }

  Map<String, String> _sowingProblems(RegistryIntakeSection section) {
    final RegistryIntakeField? field = _sowingField(section, 'land');
    if (section.sowingRegister.isEmpty || field == null) {
      return const <String, String>{};
    }
    final Map<String, String> problems = <String, String>{};
    final List<_SowingLand> lands = _sowingLands(section);
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      if (_text(rows[index][field.key]).isNotEmpty &&
          !lands.any(
            (_SowingLand land) =>
                _sowingLandMatches(section, rows[index], land),
          )) {
        problems[_errorKey(section, index, field.key)] = _sowingLandGone;
      }
    }
    final Set<String> missing = <String>{
      for (final _SowingLand land in lands)
        if (land.pest &&
            !rows.any(
              (Map<String, Object?> row) =>
                  _sameText(row[field.key], land.land),
            ))
          land.land,
    };
    if (missing.isNotEmpty) {
      problems[section.id] =
          'Pest / Disease Occurrence is Yes in the Sowing details; add at '
          'least one infestation incident for Land ID: '
          '${missing.join(', ')}';
    }
    return problems;
  }

  // Validation.

  String _tooEarly(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    String earlierKey,
  ) {
    if (field.notBeforeMessage.isNotEmpty) {
      return field.notBeforeMessage;
    }
    final String start = _fieldByKey(section, earlierKey)?.label ?? '';
    return _isLivestock || start.isEmpty
        ? '${field.label} is too early.'
        : '${field.label} cannot be before $start.';
  }

  String? _cropValueProblem(
    RegistryIntakeField field,
    Map<String, Object?> row,
    String value,
  ) {
    if (field.maxColumn.isNotEmpty && field.numeric) {
      final num? number = num.tryParse(value.replaceAll(',', ''));
      final num? most = num.tryParse(_text(row[field.maxColumn]));
      if (number != null && most != null && number > most) {
        return field.maxMessage.isEmpty
            ? '${field.label} cannot be more than $most.'
            : field.maxMessage
                  .replaceAll('{value}', '$number')
                  .replaceAll('{max}', '$most');
      }
    }
    if (field.key == 'crop_year') {
      final int now = DateTime.now().year;
      final int? year = int.tryParse(
        RegExp(r'^\d{4}').stringMatch(value) ?? '',
      );
      if (year == null || year < now) {
        return '${field.label} must be the current year ($now) or a later '
            'year.';
      }
    }
    if (field.equalsPath.isNotEmpty) {
      final String expected = _priorLandId(equalsPath: field.equalsPath);
      if (expected.isNotEmpty && value != expected) {
        return field.equalsMessage.isEmpty ? field.label : field.equalsMessage;
      }
    }
    return null;
  }

  // Fields.

  /// Widget for a field with its own crop control, or null for a plain one.
  Widget? _cropField(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.picksLocation) {
      return _locationField(section, index, field, row);
    }
    final bool required = field.required || _fieldRequired(section, field, row);
    if (_cropLocked(section, index, field, row)) {
      final String shown = field.picksDate
          ? _dateLabel(_text(row[field.key]))
          : _picksLand(section, field)
          ? _planningLandLabel(row, field)
          : field.chooses
          ? _labelFor(field, row)
          : _text(row[field.key]);
      return ReportFieldLabel(
        label: field.label,
        required: required,
        child: ReportFieldBox(
          key: ValueKey<String>('locked-${section.id}:$index:${field.key}'),
          text: shown,
          hint: AppLocalizations.of(context).cropFilledByForm,
          readOnly: true,
          disabled: true,
        ),
      );
    }
    if (field.sowing == 'land') {
      return _sowingLandField(section, index, field, row, required);
    }
    final _PlanPick? pick = _planPick(section, field);
    if (pick != null && _earlierAnswer(pick, row) == true) {
      return _planField(section, index, pick, row, required);
    }
    if (_picksLand(section, field)) {
      return _landField(section, index, field, row, pick, required);
    }
    return null;
  }

  Widget _landField(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
    _PlanPick? pick,
    bool required,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Widget> extra = <Widget>[];
    if (_landError.isNotEmpty) {
      extra.addAll(<Widget>[
        _fieldNote(_landError, problem: true),
        _fieldAction('Try again', () async {
          await _loadPlanningFarmerData();
          await _loadLandKebeles();
          _update(() {});
        }),
      ]);
    } else if (_landOptions.isEmpty) {
      extra.add(_fieldNote('The farmer has no lands in the Farmer Registry.'));
    }
    if (pick != null && pick.clusterPlan) {
      extra.addAll(_clusterPlanChooser(section, index, pick, row));
    } else if (pick != null && _earlierAnswer(pick, row) == false) {
      final _EarlierPlan? plan =
          pick.crop.isNotEmpty && _text(row[pick.crop]).isEmpty
          ? null
          : _planOf(pick, _plansFor(pick, _planState(pick)), row);
      if (plan != null) {
        extra.addAll(<Widget>[
          _fieldNote(
            'An approved record exists for this land and crop; change the '
            'answer to use it.',
            problem: true,
          ),
          _fieldAction(
            'Use the earlier record',
            () => _choosePlan(section, pick, row, plan, answerYes: true),
          ),
        ]);
      }
    }
    final String menuId = '${section.id}:$index:${field.key}';
    return ReportFieldLabel(
      label: field.label,
      required: required,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppSelectMenu(
            label: '',
            hint: l10n.cropChooseLand,
            value: _planningLandLabel(row, field),
            open: _openMenu == menuId,
            options: <AppSelectOption>[
              AppSelectOption(id: '', label: l10n.cropChooseLand),
              for (final RegistryIntakeOption option in _landOptions)
                AppSelectOption(
                  id: option.id,
                  label: _planningLandOptionLabel(option),
                ),
            ],
            selectedId: _landOption(_text(row[field.key]))?.id ?? '',
            onOpen: () => _toggleMenu(section, index, field, row),
            onSelect: (String id) => _select(section, index, field, row, id),
          ),
          ...extra,
        ],
      ),
    );
  }

  String _planLabel(
    RegistryIntakeSection section,
    _PlanPick pick,
    _EarlierPlan plan,
  ) {
    String shown(String key) {
      final String value = _plainValue(plan.row[key]);
      final RegistryIntakeField? field =
          _fieldByKey(section, '${pick.prefix}$key') ??
          _fieldByKey(section, key);
      return field == null || value.isEmpty
          ? value
          : _matchOption(
                  field.options.isNotEmpty
                      ? field.options
                      : _loadedOptions(field, plan.row),
                  value,
                )?.label ??
                value;
    }

    final num? area = num.tryParse(
      _first(<String>[
        for (final String key in const <String>[
          'planned_area',
          'actual_crop_area',
          'area_sown',
          'land_area',
          'cluster_area_hectare',
        ])
          _plainValue(plan.row[key]),
      ]),
    );
    return <String>[
      'Land ID ${plan.land}',
      _plainValue(plan.row['cluster_name']),
      shown('season'),
      shown('commodity'),
      if (area != null) '$area hectares',
    ].where((String part) => part.isNotEmpty).join(' · ');
  }

  Widget _planField(
    RegistryIntakeSection section,
    int index,
    _PlanPick pick,
    Map<String, Object?> row,
    bool required,
  ) {
    final _PlanState state = _planState(pick);
    final List<_EarlierPlan> plans = _plansFor(pick, state);
    final _EarlierPlan? chosen = _planOf(pick, plans, row);
    final String hint = state.loading
        ? 'Looking for earlier records…'
        : pick.stages.every((String stage) => stage == 'planning')
        ? 'Choose a plan (land, season and crop)'
        : 'Choose an earlier record (land, season and crop)';
    final String problem = state.loading
        ? ''
        : !state.ready
        ? state.message
        : plans.isEmpty
        ? 'There is no approved record for this crop year and season; change '
              'the answer to go on.'
        : '';
    return ReportFieldLabel(
      label: pick.field.label,
      required: required,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (plans.isEmpty)
            ReportFieldBox(hint: hint, disabled: true)
          else
            _planMenu(
              '${section.id}:$index:${pick.field.key}',
              hint,
              plans,
              chosen,
              (_EarlierPlan plan) => _planLabel(section, pick, plan),
              (_EarlierPlan plan) => _choosePlan(section, pick, row, plan),
              onClear: () => _clearPlan(section, pick, row),
            ),
          if (problem.isNotEmpty) ...<Widget>[
            _fieldNote(problem, problem: true),
            if (_planRequest(pick) != null)
              _fieldAction('Try again', () => _retryPlans(pick)),
          ],
        ],
      ),
    );
  }

  Widget _planMenu(
    String menuId,
    String hint,
    List<_EarlierPlan> plans,
    _EarlierPlan? chosen,
    String Function(_EarlierPlan plan) label,
    void Function(_EarlierPlan plan) onSelect, {
    VoidCallback? onClear,
  }) {
    return AppSelectMenu(
      label: '',
      hint: hint,
      value: chosen == null ? '' : label(chosen),
      open: _openMenu == menuId,
      options: <AppSelectOption>[
        if (onClear != null) AppSelectOption(id: '', label: hint),
        for (final _EarlierPlan plan in plans)
          AppSelectOption(id: plan.key, label: label(plan)),
      ],
      selectedId: chosen?.key ?? '',
      onOpen: () =>
          _update(() => _openMenu = _openMenu == menuId ? null : menuId),
      onSelect: (String id) => id.isEmpty
          ? onClear?.call()
          : onSelect(plans.firstWhere((_EarlierPlan plan) => plan.key == id)),
    );
  }

  List<Widget> _clusterPlanChooser(
    RegistryIntakeSection section,
    int index,
    _PlanPick pick,
    Map<String, Object?> row,
  ) {
    if (_text(row[pick.field.key]).isEmpty || _planRequest(pick) == null) {
      return const <Widget>[];
    }
    final _PlanState state = _planState(pick);
    if (state.loading) {
      return <Widget>[_fieldNote('Looking for the approved cluster plans…')];
    }
    if (!state.ready) {
      return <Widget>[
        _fieldNote(
          'The approved cluster plans could not be read.',
          problem: true,
        ),
        _fieldAction('Try again', () => _retryPlans(pick)),
      ];
    }
    final List<_EarlierPlan> plans = _clusterPlans(pick, row);
    final _EarlierPlan? held = _heldClusterPlan(plans, row);
    if (plans.isEmpty || (plans.length == 1 && held != null)) {
      return const <Widget>[];
    }
    return <Widget>[
      const SizedBox(height: 12),
      ReportFieldLabel(
        label: 'Choose an approved cluster plan',
        child: _planMenu(
          '${section.id}:$index:${pick.field.key}:cluster-plan',
          'Choose a cluster plan',
          plans,
          held,
          (_EarlierPlan plan) {
            final String shown = <String>[
              _first(<String>[
                _plainValue(plan.row['cluster_name']),
                _plainValue(plan.row['reference']),
              ]),
              _plainValue(plan.row['cluster_id']),
            ].where((String part) => part.isNotEmpty).join(' · ');
            return shown.isEmpty ? plan.land : shown;
          },
          (_EarlierPlan plan) =>
              _useClusterPlan(section, pick, row, plan, plans),
        ),
      ),
    ];
  }

  Widget _sowingLandField(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
    bool required,
  ) {
    final List<_SowingLand> lands = _sowingLands(section);
    final String held = _text(row[field.key]);
    _SowingLand? chosen;
    for (final _SowingLand land in lands) {
      if (held.isNotEmpty && _sowingLandMatches(section, row, land)) {
        chosen = land;
        break;
      }
    }
    String option(String name, String value) {
      final RegistryIntakeField? target = _sowingField(section, name);
      return target == null || value.isEmpty
          ? value
          : _matchOption(_optionsFor(target, row), value)?.label ?? value;
    }

    String label(_SowingLand land) => <String>[
      'Land ID ${land.land}',
      option('commodity', land.commodity),
      option('cluster_status', land.status),
      land.clusterName,
    ].where((String part) => part.isNotEmpty).join(' · ');

    final String menuId = '${section.id}:$index:${field.key}';
    final String shown = chosen != null
        ? label(chosen)
        : held.isEmpty
        ? ''
        : 'Land ID $held';
    final bool failed = _intake.errors.containsKey(menuId);
    return ReportFieldLabel(
      label: field.label,
      required: required,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppSelectMenu(
            label: '',
            hint: _chooseSowingLand,
            value: shown,
            open: _openMenu == menuId,
            options: <AppSelectOption>[
              const AppSelectOption(id: '', label: _chooseSowingLand),
              for (final _SowingLand land in lands)
                AppSelectOption(id: land.key, label: label(land)),
            ],
            selectedId: chosen?.key ?? '',
            onOpen: () =>
                _update(() => _openMenu = _openMenu == menuId ? null : menuId),
            onSelect: (String id) => _update(() {
              _openMenu = null;
              _intake.touched = true;
              _patchRow(
                section,
                index,
                row,
                id.isEmpty
                    ? <String, String>{
                        for (final RegistryIntakeField each in section.fields)
                          if (each.sowing.isNotEmpty) each.key: '',
                      }
                    : _sowingPatch(
                        section,
                        lands.firstWhere((_SowingLand land) => land.key == id),
                      ),
              );
            }),
          ),
          if (lands.isEmpty)
            _fieldNote(
              'Enter the land in the Sowing details first; it can then be '
              'chosen here.',
              problem: true,
            )
          else if (held.isNotEmpty && chosen == null && !failed)
            _fieldNote(_sowingLandGone, problem: true),
        ],
      ),
    );
  }

  Widget _locationField(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String latitude = _text(row[field.latitudeKey]);
    final String longitude = _text(row[field.longitudeKey]);
    final bool set = latitude.isNotEmpty && longitude.isNotEmpty;
    final bool locked = field.readOnly || _sectionSaved(section);
    final String? status = _locationStatus[row];
    return ReportFieldLabel(
      label: field.label,
      required: field.required,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: locked
                    ? null
                    : () => _readLocation(section, field, row),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.primary),
                ),
                icon: const Icon(Icons.my_location, size: 18),
                label: Text(
                  set ? l10n.cropUpdateLocation : l10n.cropUseLocation,
                ),
              ),
              if (set && !locked)
                TextButton(
                  onPressed: () => _update(() {
                    _intake.touched = true;
                    _locationStatus[row] = null;
                    _patchRow(section, index, row, <String, String>{
                      field.latitudeKey: '',
                      field.longitudeKey: '',
                    });
                  }),
                  child: Text(l10n.cropClearLocation),
                ),
            ],
          ),
          _fieldNote(
            status ?? (set ? '$latitude, $longitude' : l10n.cropLocationHint),
          ),
        ],
      ),
    );
  }

  Future<void> _readLocation(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    _update(() => _locationStatus[row] = 'Finding the location…');
    try {
      final ({double latitude, double longitude}) place = await ref.read(
        deviceLocationProvider,
      )();
      final int index = _rowIndex(section, row);
      if (!mounted || index < 0) {
        return;
      }
      _update(() {
        _locationStatus[row] = null;
        _intake.touched = true;
        _patchRow(section, index, row, <String, String>{
          field.latitudeKey: place.latitude.toStringAsFixed(6),
          field.longitudeKey: place.longitude.toStringAsFixed(6),
        });
      });
    } on DeviceLocationException catch (error) {
      _update(() => _locationStatus[row] = error.message);
    } on Object {
      _update(() => _locationStatus[row] = 'The location could not be read.');
    }
  }

  Widget _fieldNote(String text, {bool problem = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: AppText.listSubtitle.copyWith(
          color: problem ? AppColors.priceDown : null,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _fieldAction(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label),
    );
  }

  /// Placeholder the web shows for an empty editable field.
  String _cropHint(RegistryIntakeField field) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = field.label.toLowerCase();
    if (field.chooses || field.picksDate) {
      return l10n.cropSelectNamed(label);
    }
    if (field.numeric) {
      return '0';
    }
    return field.placeholder.isEmpty
        ? l10n.cropEnterNamed(label)
        : field.placeholder;
  }
}

const String _chooseSowingLand = 'Choose a land and crop';

const String _sowingLandGone =
    'The Sowing details no longer have this land with this crop and cluster; '
    'choose the land again.';

class _PlanReadException implements Exception {
  const _PlanReadException(this.message);

  final String message;
}

String _plainValue(Object? value) =>
    value == null || value is Map || value is List
    ? ''
    : value.toString().trim();

String _plainText(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

bool _sameText(Object? a, Object? b) {
  String fold(Object? value) =>
      _plainValue(value).replaceAll(RegExp(r'\s+'), '').toUpperCase();
  return fold(a) == fold(b);
}

String _cropCode(String value) => value
    .trim()
    .toUpperCase()
    .replaceAll(RegExp(r'[\s_]+'), '_')
    .replaceFirst(RegExp(r'^CROP_'), '')
    .replaceFirst(RegExp(r'^COMMODITY_'), '');
