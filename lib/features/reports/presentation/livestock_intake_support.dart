part of 'crop_registry_intake_page.dart';

const List<String> _livestockGeo = <String>[
  'region',
  'zone',
  'woreda',
  'kebele',
];

/// Drafts from this version on are kept locally and sent on Submit.
const int _draftVersion = 2;

/// Serializes draft writes so a reopen reads the latest saved form.
final Expando<Future<void>> _draftWrites = Expando<Future<void>>();

class _IntakeState {
  String owner = '';
  Map<String, Object?> agent = const <String, Object?>{};
  AppDatabase? database;
  String draftKey = '';
  bool ready = false;
  bool touched = false;
  bool restored = false;
  String restoredAt = '';
  final Map<String, int> counts = <String, int>{};
  final Set<String> locked = <String>{};
  final Map<String, String> errors = <String, String>{};

  void reset() {
    draftKey = '';
    ready = false;
    touched = false;
    restored = false;
    restoredAt = '';
    counts.clear();
    locked.clear();
    errors.clear();
  }
}

extension _LivestockIntake on _CropRegistryIntakePageState {
  // Drafts.

  String get _farmerIdText =>
      _farmer.regId.isNotEmpty ? _farmer.regId : _farmer.farmerId;

  Future<void> _openDraft(RegistryIntakeForm schema) async {
    _intake.draftKey = <String>[
      '${widget.formName}_draft',
      ApiEndpoints.daRegistryBaseUrl,
      _intake.owner,
      schema.formId,
      _farmerIdText,
    ].join(':');
    try {
      _intake.database ??= ref.read(appDatabaseProvider);
      await _draftWrites[_intake.database!];
      final String? raw = await _intake.database!.readSetting(_intake.draftKey);
      if (!mounted) {
        return;
      }
      if (raw != null && raw.isNotEmpty) {
        _restoreDraft(schema, _asMap(jsonDecode(raw)));
      }
    } on Object {
      // A missing or unreadable draft starts a new form.
    }
    if (!mounted) {
      return;
    }
    for (final RegistryIntakeSection section in schema.sections) {
      if (_isLivestock && !section.isList && !_sectionSaved(section)) {
        _applyLivestockKnown(section, _records[section.id]!.first);
      }
      if ((_isCropPlanning || _isLaterCropStage) && !_sectionSaved(section)) {
        final List<Map<String, Object?>> rows =
            _records[section.id] ?? const <Map<String, Object?>>[];
        for (int index = 0; index < rows.length; index++) {
          if (_isCropPlanning) {
            await _fillPlanningKnown(section, index, rows[index]);
          } else {
            await _fillLaterFromPlanning(section, index, rows[index]);
          }
          if (!mounted) {
            return;
          }
        }
      }
    }
    _intake.ready = true;
    if (_intake.restored) {
      for (int index = 0; index < _step; index++) {
        await _loadSectionOptions(schema.sections[index]);
        if (!mounted) {
          return;
        }
      }
    }
  }

  void _restoreDraft(RegistryIntakeForm schema, Map<String, Object?> draft) {
    final Map<String, Object?> records = _asMap(draft['records']);
    if (records.isEmpty) {
      return;
    }
    final bool legacy = draft['version'] != _draftVersion;
    final Map<String, Object?> saved = _asMap(draft['saved']);
    for (final RegistryIntakeSection section in schema.sections) {
      if (!saved.containsKey(section.id)) {
        continue;
      }
      // Older drafts saved each step on its own; resend the shared record.
      if (legacy &&
          !section.isList &&
          section.registerId == _mainRegister(schema)) {
        continue;
      }
      _savedSteps[section.id] = _text(saved[section.id]);
    }
    final Map<String, Object?> autofilled = _asMap(draft['autofilled']);
    final Map<String, Object?> manual = _asMap(draft['edited']);
    _autofilled.clear();
    _expanded.clear();
    for (final RegistryIntakeSection section in schema.sections) {
      final Object? stored = records[section.id];
      if (stored is! List) {
        continue;
      }
      final Set<String> derived = <String>{
        for (final RegistryIntakeField field in section.fields) ...<String>[
          if (field.copyColumn.isNotEmpty) field.copyColumn,
          ...field.pickerAutofill.keys,
          if (field.computesAge || field.dueBaseField.isNotEmpty) field.key,
        ],
      };
      final List<Map<String, Object?>> rows = <Map<String, Object?>>[];
      int position = 0;
      for (final Object? item in stored) {
        if (item is! Map) {
          continue;
        }
        final Map<String, Object?> values = _asMap(item);
        final Map<String, Object?> row = _blank(section);
        for (final RegistryIntakeField field in section.fields) {
          if (!values.containsKey(field.key)) {
            continue;
          }
          row[field.key] = field.picksMany
              ? _strings(values[field.key])
              : _text(values[field.key]);
        }
        final Set<String> auto = _strings(
          autofilled['${section.id}:${position++}'],
        ).toSet();
        if (legacy && !_sectionSaved(section)) {
          for (final RegistryIntakeField field in section.fields) {
            if (auto.contains(field.key) && !derived.contains(field.key)) {
              row[field.key] = field.picksMany
                  ? <String>[]
                  : _defaultValue(field);
              auto.remove(field.key);
            }
          }
          if (section.isList && !_livestockRowUsed(section, row)) {
            continue;
          }
        }
        _autofilled['${section.id}:${rows.length}'] = auto;
        final Set<String> edited = _strings(
          manual['${section.id}:${position - 1}'],
        ).toSet();
        if (edited.isNotEmpty) {
          _manualPlanningEdits[row] = edited;
        }
        rows.add(row);
      }
      if (rows.isEmpty &&
          section.needsRecord &&
          (_isLivestock || !section.isList)) {
        if (section.isList) {
          _expanded.add('${section.id}:0');
        }
        continue;
      }
      _records[section.id] = rows;
      if (section.isList && rows.isNotEmpty) {
        _expanded.add('${section.id}:0');
      }
    }
    _submissionId = _text(draft['submission_id']);
    _internalRecordId = _text(draft['internal_record_id']);
    final int step = int.tryParse(_text(draft['step'])) ?? 0;
    _step = step.clamp(0, schema.sections.length - 1);
    _applicationReference = _text(draft['application_reference']);
    _intake.restoredAt = _text(draft['saved_at']);
    _intake.restored = true;
    _intake.touched = true;
  }

  void _persistDraft() {
    final AppDatabase? database = _intake.database;
    final String key = _intake.draftKey;
    if (!_intake.ready || !_intake.touched || database == null || key.isEmpty) {
      return;
    }
    final DateTime now = DateTime.now();
    final String value = jsonEncode(<String, Object?>{
      'version': _draftVersion,
      'saved_at':
          '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}',
      'step': _step,
      'submission_id': _submissionId,
      'internal_record_id': _internalRecordId,
      'application_reference': _applicationReference,
      'records': _records,
      'autofilled': <String, Object?>{
        for (final MapEntry<String, Set<String>> entry in _autofilled.entries)
          entry.key: entry.value.toList(),
      },
      'saved': _savedSteps,
      if (!_isLivestock)
        'edited': <String, Object?>{
          for (final MapEntry<String, List<Map<String, Object?>>> entry
              in _records.entries)
            for (int index = 0; index < entry.value.length; index++)
              if (_manualPlanningEdits[entry.value[index]]
                  case final Set<String> keys)
                '${entry.key}:$index': keys.toList(),
        },
    });
    _writeDraft(database, key, value);
    if (_isCropPlanning && _schema != null) {
      unawaited(
        database.writeSetting(
          'cropsown_planning_form:${_intake.owner}:$_farmerIdText',
          _schema!.formId,
        ),
      );
    }
  }

  void _clearDraft() {
    final AppDatabase? database = _intake.database;
    final String key = _intake.draftKey;
    _intake.ready = false;
    if (database != null && key.isNotEmpty) {
      _writeDraft(database, key, '');
    }
  }

  Future<void> _saveDraft(AppLocalizations l10n) async {
    if (!_intake.ready || _busy) {
      return;
    }
    _intake.touched = true;
    _persistDraft();
    final AppDatabase? database = _intake.database;
    if (database != null) {
      await _draftWrites[database];
    }
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.draftSavedTitle)));
  }

  // Saving and submitting.

  String _mainRegister(RegistryIntakeForm schema) =>
      schema.registerId.isNotEmpty
      ? schema.registerId
      : schema.sections.first.registerId;

  bool _sectionSaved(RegistryIntakeSection section) =>
      _savedSteps.containsKey(section.id);

  Future<void> _nextStep(RegistryIntakeForm schema) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RegistryIntakeSection section = schema.sections[_step];
    final bool last = _step == schema.sections.length - 1;
    _update(() {
      _busy = true;
      _error = null;
      _openMenu = null;
      _intake.errors.clear();
    });
    try {
      if (last) {
        final Map<String, String> problems = <String, String>{};
        int first = -1;
        for (int index = 0; index < schema.sections.length; index++) {
          final RegistryIntakeSection each = schema.sections[index];
          if (_isLivestock &&
              (_records[each.id] ?? const <Map<String, Object?>>[])
                  .isNotEmpty) {
            await _loadSectionOptions(each);
            if (!mounted) {
              return;
            }
          }
          final Map<String, String> found = _sectionProblems(each);
          if (found.isNotEmpty && first < 0) {
            first = index;
          }
          problems.addAll(found);
        }
        _update(() => _busy = false);
        if (first >= 0) {
          _showProblems(schema.sections[first], first, problems);
          return;
        }
        _intake.touched = true;
        _persistDraft();
        await _confirm(schema);
        return;
      }
      if (_isLivestock) {
        _deriveLivestock(section);
      }
      final Map<String, String> problems = _sectionProblems(section);
      if (problems.isNotEmpty) {
        _showProblems(section, _step, problems);
        return;
      }
      _intake.touched = true;
      _persistDraft();
      final RegistryIntakeSection next = schema.sections[_step + 1];
      await _loadSectionOptions(next);
      if (!mounted) {
        return;
      }
      _update(() {
        _step += 1;
        _busy = false;
      });
      _persistDraft();
    } on Object {
      _update(() {
        _busy = false;
        _error = l10n.cropFormsUnavailable;
      });
    } finally {
      if (mounted && _busy) {
        _update(() => _busy = false);
      }
    }
  }

  /// Sends every step not saved yet. Returns false when a step fails.
  Future<bool> _sendSections(RegistryIntakeForm schema) async {
    final String main = _mainRegister(schema);
    final List<RegistryIntakeSection> order = <RegistryIntakeSection>[
      ...schema.sections.where(
        (RegistryIntakeSection section) => section.registerId == main,
      ),
      ...schema.sections.where(
        (RegistryIntakeSection section) => section.registerId != main,
      ),
    ];
    final Map<String, Object?> shared = <String, Object?>{};
    for (final RegistryIntakeSection section in schema.sections) {
      if (section.isList || section.registerId != main) {
        continue;
      }
      final List<Map<String, Object?>> rows = _sectionPayload(section);
      if (rows.isNotEmpty) {
        shared.addAll(rows.first);
      }
    }
    RegistryIntakeSection sending = order.first;
    try {
      for (final RegistryIntakeSection section in order) {
        if (_savedSteps.containsKey(section.id)) {
          continue;
        }
        sending = section;
        final bool linked = section.registerId != main;
        final List<Map<String, Object?>> payload = linked || section.isList
            ? <Map<String, Object?>>[
                for (final Map<String, Object?> row in _sectionPayload(section))
                  <String, Object?>{
                    ...row,
                    if (linked && _internalRecordId.isNotEmpty)
                      'link_internal_record_id': _internalRecordId,
                  },
              ]
            : <Map<String, Object?>>[
                if (shared.isNotEmpty)
                  <String, Object?>{
                    ...shared,
                    if (_internalRecordId.isNotEmpty)
                      'internal_record_id': _internalRecordId,
                  },
              ];
        if (payload.isEmpty) {
          continue;
        }
        if (!await _post(section, payload)) {
          return false;
        }
      }
    } on Object {
      if (mounted) {
        _showSubmitError(
          IntakeSubmitError(
            const ApiResult.offline(),
            step: sending.title,
            saved: _savedSteps.length,
          ),
          step: schema.sections.indexOf(sending),
        );
      }
      return false;
    }
    if (_submissionId.isEmpty) {
      _update(() {
        _busy = false;
        _error = 'There is nothing to submit yet.';
        _submitError = _error;
      });
      return false;
    }
    return true;
  }

  List<Map<String, Object?>> _sectionPayload(RegistryIntakeSection section) {
    return <Map<String, Object?>>[
      for (final Map<String, Object?> row
          in _records[section.id] ?? const <Map<String, Object?>>[])
        if (_payloadRow(section, row) case final Map<String, Object?> payload
            when payload.isNotEmpty)
          payload,
    ];
  }

  /// Whether a field goes to the registry. Age and vaccination status stay
  /// on the form, as on the web.
  bool _livestockSends(
    RegistryIntakeSection section,
    RegistryIntakeField field,
  ) {
    if (field.widget == 'oan-age' ||
        field.key == 'age' ||
        field.key == 'vaccination_status') {
      return false;
    }
    if (!field.readOnly) {
      return true;
    }
    for (final RegistryIntakeField picker in section.fields) {
      final String? source = picker.pickerAutofill[field.key];
      if (source == null) {
        continue;
      }
      final RegistryIntakeSection? animals = _animalSection(picker);
      final RegistryIntakeField? origin = animals == null
          ? null
          : _fieldByKey(animals, source);
      if (origin?.widget != 'oan-age') {
        return true;
      }
    }
    return false;
  }

  void _livestockGeoPayload(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    Map<String, Object?> payload,
  ) {
    for (final String level in _livestockGeo) {
      payload.remove(level);
    }
    final String kebele = _text(row['kebele']);
    if (kebele.isEmpty) {
      return;
    }
    final Map<String, ({String code, String name})> area = _livestockArea();
    final List<Map<String, Object?>> hierarchy = <Map<String, Object?>>[];
    for (int index = 0; index < _livestockGeo.length; index++) {
      final String level = _livestockGeo[index];
      final String code = _text(row[level]);
      if (code.isEmpty) {
        continue;
      }
      final ({String code, String name})? own = area[level];
      final RegistryIntakeField? field = _fieldByKey(section, level);
      final String name = own != null && own.code == code
          ? (own.name == own.code ? '' : own.name)
          : (field == null
                ? ''
                : _matchOption(_optionsFor(field, row), code)?.label ?? '');
      hierarchy.add(<String, Object?>{
        'level': level,
        'level_id': 'l${index + 1}',
        'level_mnemonic': level,
        'level_value_id': code,
        if (name.isNotEmpty) 'level_value_mnemonic': name,
      });
    }
    payload['geo_lowest_level_value_id'] = kebele;
    payload['geo_code_hierarchy_json'] = <String, Object?>{
      'hierarchy': hierarchy,
      'lowest_level_value_id': kebele,
    };
  }

  // Known values.

  /// The signed-in agent's own area, which the location step keeps fixed.
  Map<String, ({String code, String name})> _livestockArea() {
    final Map<String, ({String code, String name})> area =
        <String, ({String code, String name})>{};
    for (final String level in _livestockGeo) {
      final Object? raw = _intake.agent[level];
      if (raw is! Map) {
        continue;
      }
      final Map<String, Object?> place = _asMap(raw);
      final String code = _text(place['id']);
      if (code.isEmpty) {
        continue;
      }
      final String name = _text(place['name']);
      area[level] = (code: code, name: name.isEmpty ? code : name);
    }
    return area;
  }

  bool _matchesPattern(RegistryIntakeField field, String value) {
    if (field.pattern.isEmpty) {
      return true;
    }
    return _pattern(field.pattern)?.hasMatch(value) ?? true;
  }

  void _applyLivestockKnown(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    final Set<String> filled = _autofilled.putIfAbsent(
      '${section.id}:0',
      () => <String>{},
    );
    void put(String key, String value) {
      row[key] = value;
      filled.add(key);
      _controllers['${section.id}:0:$key']?.text = value;
    }

    final String fayda = _farmer.foundationalId.trim();
    for (final RegistryIntakeField field in section.fields) {
      switch (field.key) {
        case 'farmer_id':
          final String id = _farmerIdText;
          if (id.isNotEmpty) {
            put(field.key, _matchesPattern(field, id) ? id : id.toUpperCase());
            _intake.locked.add(field.key);
          }
        case 'fayda_id' || 'fayda_fan_id':
          if (fayda.isNotEmpty) {
            put(field.key, fayda);
            if (_matchesPattern(field, fayda)) {
              _intake.locked.add(field.key);
            }
          }
        case 'surveyor_name':
          if (_daName.isNotEmpty && _text(row[field.key]).isEmpty) {
            put(field.key, _daName);
          }
        case 'surveyor_mobile_number':
          if (_daMobile.isNotEmpty && _text(row[field.key]).isEmpty) {
            put(field.key, _daMobile);
          }
      }
    }
    if (!_geoLocationSection(section)) {
      return;
    }
    final Map<String, ({String code, String name})> area = _livestockArea();
    final bool moved = area.entries.any(
      (MapEntry<String, ({String code, String name})> entry) =>
          _text(row[entry.key]) != entry.value.code,
    );
    if (!moved) {
      return;
    }
    for (final String level in _livestockGeo) {
      final ({String code, String name})? own = area[level];
      if (own != null) {
        put(level, own.code);
      } else {
        row[level] = '';
        filled.remove(level);
      }
    }
  }

  // Validation and counts.

  bool _filterAllows(
    RegistryIntakeField field,
    Map<String, Object?> row,
    RegistryIntakeOption option,
  ) {
    String fold(Object? value) =>
        _text(value).toLowerCase().replaceFirst(RegExp(r's$'), '');
    List<Object?> valuesOf(RegistryIntakeOption each) {
      for (final String name in <String>[
        field.filterAttribute,
        ...field.filterAlternatives,
      ]) {
        final Object? attribute = each.attributes[name];
        final List<Object?> found = <Object?>[
          for (final Object? item
              in attribute is List ? attribute : <Object?>[attribute])
            if (_text(item).isNotEmpty) item,
        ];
        if (found.isNotEmpty) {
          return found;
        }
      }
      return const <Object?>[];
    }

    final List<Object?> actual = valuesOf(option);
    if (field.filterLenient &&
        actual.isEmpty &&
        !_loadedOptions(
          field,
          row,
        ).any((RegistryIntakeOption each) => valuesOf(each).isNotEmpty)) {
      return true;
    }
    final String wanted = _text(row[field.filterField]);
    if (wanted.isEmpty) {
      return switch (field.filterFallback) {
        'all' => true,
        'unattributed' => actual.isEmpty,
        _ => false,
      };
    }
    final RegistryIntakeField? parent = _filterParent(field);
    final RegistryIntakeOption? chosen = parent == null
        ? null
        : _matchOption(_loadedOptions(parent, row), wanted);
    final Set<String> accepted = <String>{
      fold(wanted),
      if (chosen != null) fold(chosen.id),
      if (chosen != null) fold(chosen.label),
    };
    return actual.any((Object? item) => accepted.contains(fold(item)));
  }

  RegistryIntakeField? _filterParent(RegistryIntakeField field) {
    for (final RegistryIntakeSection section
        in _schema?.sections ?? const <RegistryIntakeSection>[]) {
      if (section.fields.any(
        (RegistryIntakeField item) => identical(item, field),
      )) {
        return _fieldByKey(section, field.filterField);
      }
    }
    return null;
  }

  String? _formatProblem(RegistryIntakeField field, String value) {
    if (field.numeric) {
      final num? number = num.tryParse(value.replaceAll(',', ''));
      if (number == null || !number.isFinite) {
        return '${field.label} must be a number.';
      }
      if (field.integer && number != number.truncate()) {
        return '${field.label} must be a whole number.';
      }
      if (number < 0) {
        return '${field.label} cannot be negative.';
      }
    }
    if (field.picksDate) {
      final DateTime now = DateTime.now();
      final String today =
          '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';
      if (field.dateConstraint == 'past-only' && value.compareTo(today) > 0) {
        return '${field.label} cannot be in the future.';
      }
      if (field.minDate.isNotEmpty && value.compareTo(field.minDate) < 0) {
        return '${field.label} cannot be before '
            '${_dateLabel(field.minDate)}.';
      }
    }
    return null;
  }

  String? _valueProblem(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.readOnly || field.computesAge) {
      return null;
    }
    final String value = _text(row[field.key]);
    if (field.pattern.isNotEmpty) {
      final RegExp? pattern = _pattern(field.pattern);
      if (pattern != null && !pattern.hasMatch(value)) {
        if (RegExp(r'\s').hasMatch(field.patternMessage)) {
          return field.patternMessage;
        }
        final String hint = field.placeholder.isEmpty
            ? ''
            : ' ${field.placeholder}.';
        return '${field.label} is not valid.$hint';
      }
    }
    final String? format = _formatProblem(field, value);
    if (format != null) {
      return format;
    }
    if (field.filterField.isEmpty || field.source == null) {
      return null;
    }
    final List<RegistryIntakeOption> loaded = _loadedOptions(field, row);
    if (loaded.isEmpty) {
      return null;
    }
    final List<RegistryIntakeOption> allowed = _optionsFor(field, row);
    for (final String id
        in field.picksMany ? _strings(row[field.key]) : <String>[value]) {
      if (_matchOption(allowed, id) != null) {
        continue;
      }
      final String parent =
          _fieldByKey(section, field.filterField)?.label ?? field.filterField;
      final String shown = _matchOption(loaded, id)?.label ?? id;
      final String reason = _text(row[field.filterField]).isEmpty
          ? 'cannot be kept while no $parent is chosen'
          : 'does not go with the $parent chosen';
      return '${field.label}: "$shown" $reason. Choose another from the list.';
    }
    return null;
  }

  void _dropIncompatible(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (field.filterField.isEmpty ||
          field.readOnly ||
          _text(row[field.key]).isEmpty ||
          _loadedOptions(field, row).isEmpty) {
        continue;
      }
      final List<RegistryIntakeOption> allowed = _optionsFor(field, row);
      if (field.picksMany) {
        final List<String> ids = _strings(row[field.key]);
        final List<String> kept = <String>[
          for (final String id in ids)
            if (_matchOption(allowed, id) != null) id,
        ];
        if (kept.length != ids.length) {
          _setPlanningValue(section, index, row, field.key, kept);
        }
      } else if (_matchOption(allowed, _text(row[field.key])) == null) {
        _setPlanningValue(section, index, row, field.key, '');
      }
    }
  }

  /// Recomputes the values the form fills from other fields.
  void _deriveLivestock(RegistryIntakeSection section) {
    if (_sectionSaved(section)) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      void put(RegistryIntakeField field, String value) {
        if (_text(row[field.key]) == value) {
          return;
        }
        row[field.key] = value;
        final TextEditingController? controller =
            _controllers['${section.id}:$index:${field.key}'];
        if (controller != null) {
          controller.text = value;
        }
      }

      for (final RegistryIntakeField field in section.fields) {
        if (field.copyColumn.isNotEmpty && field.copyAttributes.isNotEmpty) {
          final RegistryIntakeOption? option = _matchOption(
            _loadedOptions(field, row),
            _text(row[field.key]),
          );
          if (option != null) {
            row[field.copyColumn] = registryCopiedAttributes(
              option.attributes,
              field.copyAttributes,
            );
          }
        }
        if (field.ageFrom.isNotEmpty) {
          put(field, registryAgeFromDate(_text(row[field.ageFrom])));
        }
        if (field.picksAnimal && _text(row[field.key]).isNotEmpty) {
          final RegistryIntakeOption? animal = _matchOption(
            _animalOptions(field, row),
            _text(row[field.key]),
          );
          if (animal != null) {
            for (final MapEntry<String, String> entry
                in field.pickerAutofill.entries) {
              final RegistryIntakeField? target = _fieldByKey(
                section,
                entry.key,
              );
              if (target != null) {
                put(target, _text(animal.attributes[entry.value]));
              }
            }
          }
        }
      }
      for (final RegistryIntakeField field in section.fields) {
        if (field.dueBaseField.isNotEmpty && _text(row[field.key]).isEmpty) {
          _fillDueDate(section, index, field, row);
        }
      }
    }
  }

  String _livestockShownValue(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.ageFrom.isNotEmpty) {
      return registryAgeLabel(_text(row[field.ageFrom]));
    }
    for (final RegistryIntakeField picker in section.fields) {
      final String? source = picker.pickerAutofill[field.key];
      if (!picker.picksAnimal || source == null) {
        continue;
      }
      final RegistryIntakeSection? animals = _animalSection(picker);
      final RegistryIntakeField? origin = animals == null
          ? null
          : _fieldByKey(animals, source);
      if (animals == null || origin == null || origin.ageFrom.isEmpty) {
        continue;
      }
      final RegistryIntakeOption? animal = _matchOption(
        _animalOptions(picker, row),
        _text(row[picker.key]),
      );
      if (animal != null) {
        return registryAgeLabel(_text(animal.attributes[origin.ageFrom]));
      }
    }
    if (field.picksDate) {
      return _dateLabel(_text(row[field.key]));
    }
    return field.chooses ? _labelFor(field, row) : _text(row[field.key]);
  }

  String? _livestockAnimalHint(RegistryIntakeField picker) {
    final RegistryIntakeSection? source = _animalSection(picker);
    if (source == null) {
      return null;
    }
    final String match =
        _fieldByKey(source, picker.pickerMatchField)?.label ?? '';
    return 'Nothing to choose yet. Add an entry under "${source.title}"'
        '${match.isEmpty ? '' : ' and fill its $match'}: it then shows here.';
  }

  Widget _emptyList() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'Nothing added yet',
            style: AppText.listTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Use the button below to add the first entry.',
            textAlign: TextAlign.center,
            style: AppText.listSubtitle,
          ),
        ],
      ),
    );
  }

  Future<void> _showSubmitted() {
    final String reference = _applicationReference.isEmpty
        ? ''
        : ' Reference: $_applicationReference.';
    final RegistryIntakeForm? schema = _schema;
    final String animals = _isLivestock && schema != null
        ? _sentAnimals(schema)
        : '';
    final String about = animals.isEmpty ? ' ' : ' — $animals — ';
    final IntakeSuccessPage page = IntakeSuccessPage(
      title: _isLivestock
          ? 'Livestock Survey submitted'
          : 'Crop Sown Survey submitted',
      message:
          'The form for ${_farmer.name} (${_farmer.regId})${about}has been '
          'sent for approval.$reference',
      status: 'Pending approval',
      doneLabel: 'Done',
    );
    return Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => page));
  }

  // Field errors.

  String _errorKey(RegistryIntakeSection section, int index, String key) =>
      '${section.id}:$index:$key';

  Map<String, String> _sectionProblems(RegistryIntakeSection section) {
    final Map<String, String> problems = <String, String>{};
    if (_sectionSaved(section)) {
      return problems;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    if (section.isList && section.needsRecord && rows.isEmpty) {
      final String add = section.addLabel.isEmpty
          ? 'Add ${section.title.toLowerCase()}'
          : section.addLabel;
      problems[section.id] = '$add: at least one is needed.';
    }
    final bool geo = _isLivestock && _geoLocationSection(section);
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      for (final RegistryIntakeField field in section.fields) {
        if (field.readOnly ||
            field.computesAge ||
            !_fieldVisible(section, field, row)) {
          continue;
        }
        final String key = _errorKey(section, index, field.key);
        if (geo && _livestockGeo.contains(field.key)) {
          if (field.key == 'kebele' &&
              field.required &&
              _text(row['kebele']).isEmpty) {
            problems[key] = 'Choose the region, zone, woreda and kebele.';
          }
          continue;
        }
        final String? issue = _fieldProblem(section, field, row);
        if (issue != null) {
          problems[key] = issue;
        }
      }
    }
    if (!_isLivestock) {
      _sowingProblems(section).forEach(
        (String key, String issue) => problems.putIfAbsent(key, () => issue),
      );
    }
    return problems;
  }

  String? _fieldProblem(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final String value = field.picksMany
        ? _strings(row[field.key]).join(',')
        : _text(row[field.key]);
    if (value.isEmpty) {
      return _fieldRequired(section, field, row)
          ? '${field.label} is required.'
          : null;
    }
    final String? issue = _valueProblem(section, field, row);
    if (issue != null) {
      return issue;
    }
    final String? cropIssue = _isLivestock
        ? null
        : _cropValueProblem(field, row, value);
    if (cropIssue != null) {
      return cropIssue;
    }
    final String earlierKey = registryEffectiveNotBeforeField(
      field,
      section.fields,
    );
    if (earlierKey.isNotEmpty) {
      final String earlier = _text(row[earlierKey]);
      if (earlier.isNotEmpty && value.compareTo(earlier) < 0) {
        return _tooEarly(section, field, earlierKey);
      }
    }
    if (field.picksAnimal &&
        _matchOption(_animalOptions(field, row), value) == null) {
      return '${field.label}: "$value" cannot be used here any more. '
          'Choose another from the list.';
    }
    return null;
  }

  void _showProblems(
    RegistryIntakeSection section,
    int step,
    Map<String, String> problems,
  ) {
    final int count = problems.length;
    _update(() {
      _busy = false;
      _step = step;
      _openMenu = null;
      _intake.errors
        ..clear()
        ..addAll(problems);
      _error = '$count field${count == 1 ? '' : 's'} need attention';
      final int rows = _records[section.id]?.length ?? 0;
      for (int index = 0; index < rows; index++) {
        if (section.isList &&
            problems.keys.any(
              (String key) => key.startsWith('${section.id}:$index:'),
            )) {
          _expanded.add('${section.id}:$index');
        }
      }
    });
  }

  void _refreshDateOrder(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (!field.picksDate) {
        continue;
      }
      final String value = _text(row[field.key]);
      if (value.isEmpty) {
        _clearFieldError(section, index, field.key);
        continue;
      }
      final String earlierKey = registryEffectiveNotBeforeField(
        field,
        section.fields,
      );
      if (earlierKey.isEmpty) {
        continue;
      }
      final String earlier = _text(row[earlierKey]);
      if (earlier.isEmpty || value.compareTo(earlier) >= 0) {
        _clearFieldError(section, index, field.key);
        continue;
      }
      _intake.errors[_errorKey(section, index, field.key)] = _tooEarly(
        section,
        field,
        earlierKey,
      );
    }
  }

  void _clearFieldError(RegistryIntakeSection section, int index, String key) {
    _intake.errors.remove(section.id);
    _intake.errors.remove(_errorKey(section, index, key));
    if (_geoLocationSection(section) && _livestockGeo.contains(key)) {
      _intake.errors.remove(_errorKey(section, index, 'kebele'));
    }
  }

  Widget _errorText(String id, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message,
        key: Key('livestock-field-error-$id'),
        style: AppText.listSubtitle.copyWith(
          color: AppColors.priceDown,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _draftNotice() {
    final String at = _intake.restoredAt;
    return DecoratedBox(
      key: const Key('livestock-draft-restored'),
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Draft restored',
                    style: AppText.listTitle.copyWith(fontSize: 14),
                  ),
                  if (at.isNotEmpty)
                    Text('Saved at $at.', style: AppText.listSubtitle),
                ],
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: () => _update(() => _intake.restored = false),
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  // Fields.

  List<Widget> _livestockFields(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
    List<RegistryIntakeField> visible,
  ) {
    final List<Widget> children = <Widget>[];
    final bool geo = _geoLocationSection(section);
    final Map<String, ({String code, String name})> area = geo
        ? _livestockArea()
        : const <String, ({String code, String name})>{};
    bool areaShown = false;
    for (final RegistryIntakeField field in visible) {
      final bool level = geo && _livestockGeo.contains(field.key);
      if (level && !areaShown && area.isNotEmpty) {
        areaShown = true;
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Your area: ${<String>[for (final String each in _livestockGeo)
                if (area[each] != null) area[each]!.name].join(' › ')}',
              key: const Key('livestock-own-area'),
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
        );
      }
      if (level && area.containsKey(field.key)) {
        continue;
      }
      final String id = _errorKey(section, index, field.key);
      final String? error = level ? null : _intake.errors[id];
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _field(section, index, field, row),
              if (error != null) _errorText(id, error),
            ],
          ),
        ),
      );
      if (level && field.key == 'kebele' && _intake.errors[id] != null) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _errorText(id, _intake.errors[id]!),
          ),
        );
      }
    }
    return children;
  }

  void _changeLivestockSelection(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    final int index = (_records[section.id] ?? const <Map<String, Object?>>[])
        .indexWhere((Map<String, Object?> item) => identical(item, row));
    if (index < 0) {
      return;
    }
    _dropIncompatible(section, index, row);
    _deriveLivestock(section);
  }

  bool _livestockHelper(RegistryIntakeField field) {
    return _hiddenHelper(field) &&
        field.visibilityRules.any(
          (RegistryIntakeCondition rule) => rule.action == 'hide',
        );
  }

  bool _livestockRowUsed(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (field.readOnly || _livestockHelper(field) || field.computesAge) {
        continue;
      }
      final String value = _text(row[field.key]);
      if (value.isNotEmpty && value != _defaultValue(field)) {
        return true;
      }
    }
    return false;
  }

  int _livestockCount(RegistryIntakeSection section) {
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    final int count = rows
        .where((Map<String, Object?> row) => _livestockRowUsed(section, row))
        .length;
    _intake.counts[section.id] = count;
    return count;
  }

  void _refreshLivestockCount(RegistryIntakeSection section) {
    final int? before = _intake.counts[section.id];
    if (_livestockCount(section) != before) {
      _update(() {});
    }
  }

  void _dropRecord(RegistryIntakeSection section, int index) {
    final List<Map<String, Object?>> rows = _records[section.id]!;
    _intake.touched = true;
    _update(() {
      final int length = rows.length;
      rows.removeAt(index);
      _intake.errors.removeWhere(
        (String key, String _) => key.startsWith('${section.id}:'),
      );
      final List<String> stale = <String>[
        for (final String id in _controllers.keys)
          if (id.startsWith('${section.id}:')) id,
      ];
      for (final String id in stale) {
        final TextEditingController controller = _controllers.remove(id)!;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => controller.dispose(),
        );
      }
      for (int i = index; i < length; i++) {
        final String id = '${section.id}:$i';
        final String next = '${section.id}:${i + 1}';
        final Set<String>? auto = _autofilled.remove(next);
        if (auto == null) {
          _autofilled.remove(id);
        } else {
          _autofilled[id] = auto;
        }
        if (_expanded.remove(next)) {
          _expanded.add(id);
        } else {
          _expanded.remove(id);
        }
      }
      _openMenu = null;
      if (section.needsRecord && rows.isNotEmpty) {
        _expanded.add('${section.id}:0');
      }
    });
  }

  // Animal picker.

  RegistryIntakeSection? _animalSection(RegistryIntakeField field) {
    final List<RegistryIntakeSection> sections =
        _schema?.sections ?? const <RegistryIntakeSection>[];
    for (final RegistryIntakeSection section in sections) {
      if (section.id == field.pickerSectionId) {
        return section;
      }
    }
    if (!_isLivestock) {
      return null;
    }
    for (final RegistryIntakeSection section in sections) {
      if (_isAnimalSection(section)) {
        return section;
      }
    }
    return null;
  }

  bool _isAnimalSection(RegistryIntakeSection section) {
    if (!section.isList) {
      return false;
    }
    final RegistryIntakeField? tag = _fieldByKey(section, 'ear_tag_id');
    return section.id.contains('animal_details') ||
        (tag != null &&
            !tag.picksAnimal &&
            _fieldByKey(section, 'species') != null);
  }

  String _visibleAnimalId(
    RegistryIntakeSection section,
    Map<String, Object?> animal,
    String matchField,
  ) {
    final String match = matchField.isEmpty ? 'ear_tag_id' : matchField;
    for (final String key in <String>{
      match,
      'secondary_identifier',
      for (final RegistryIntakeField field in section.fields)
        if (field.key.contains('identifier')) field.key,
    }) {
      final String value = _text(animal[key]);
      if (value.isEmpty) {
        continue;
      }
      final RegistryIntakeField? field = _fieldByKey(section, key);
      if (field == null || _fieldVisible(section, field, animal)) {
        return value;
      }
    }
    return '';
  }

  String _animalLabel(
    RegistryIntakeSection section,
    RegistryIntakeField picker,
    Map<String, Object?> animal,
    String id,
  ) {
    final List<String> parts = <String>[id];
    for (final String key in <String>[
      'species',
      ...picker.pickerAutofill.values.where((String key) => key != 'species'),
    ]) {
      final RegistryIntakeField? field = _fieldByKey(section, key);
      if (field == null || !picker.pickerAutofill.containsValue(key)) {
        continue;
      }
      final String value = _livestockShownValue(section, field, animal);
      if (value.isNotEmpty) {
        parts.add(value);
      }
    }
    return parts.join(' · ');
  }
}

void _writeDraft(AppDatabase database, String key, String value) {
  final Future<void> previous = _draftWrites[database] ?? Future<void>.value();
  _draftWrites[database] = previous.then((_) async {
    try {
      await database.writeSetting(key, value);
    } on Object {
      // Draft storage is best effort.
    }
  });
}

/// Shows an ISO date as `DD/MM/YYYY`.
String _dateLabel(String iso) {
  final RegExpMatch? match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})')
      .firstMatch(iso);
  if (match == null) {
    return iso;
  }
  return '${match[3]}/${match[2]}/${match[1]}';
}
