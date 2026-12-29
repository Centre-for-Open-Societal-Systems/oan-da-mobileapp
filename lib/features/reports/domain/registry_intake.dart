/// Schema-driven registry intake form used by crop sown surveys.
class RegistryIntakeForm {
  const RegistryIntakeForm({
    required this.formId,
    required this.formName,
    required this.description,
    required this.registerId,
    required this.sections,
  });

  final String formId;
  final String formName;
  final String description;
  final String registerId;
  final List<RegistryIntakeSection> sections;
}

class RegistryIntakeSection {
  const RegistryIntakeSection({
    required this.id,
    required this.title,
    required this.registerId,
    required this.isList,
    required this.requiredForSubmit,
    required this.tableRequired,
    required this.fields,
    required this.addLabel,
    this.sowingRegister = '',
  });

  final String id;
  final String title;
  final String registerId;
  final bool isList;
  final bool requiredForSubmit;
  final bool tableRequired;
  final List<RegistryIntakeField> fields;
  final String addLabel;

  /// Register of the sowing rows an infestation table picks its land from.
  final String sowingRegister;

  /// List sections that the schema does not require can stay empty.
  bool get needsRecord => !isList || requiredForSubmit || tableRequired;
}

class RegistryIntakeOption {
  const RegistryIntakeOption({
    required this.id,
    required this.label,
    this.raw,
    this.attributes = const <String, Object?>{},
  });

  final String id;
  final String label;
  final Object? raw;
  final Map<String, Object?> attributes;
}

class RegistryIntakeCondition {
  const RegistryIntakeCondition({
    required this.field,
    required this.operator,
    required this.value,
    required this.action,
  });

  final String field;
  final String operator;
  final Object? value;
  final String action;
}

class RegistryIntakeSource {
  const RegistryIntakeSource({
    required this.dataType,
    required this.fieldName,
    required this.parent,
    required this.dependsOnParent,
  });

  final String dataType;
  final String fieldName;
  final String parent;
  final bool dependsOnParent;
}

class RegistryIntakeField {
  const RegistryIntakeField({
    required this.key,
    required this.label,
    required this.widget,
    required this.required,
    required this.readOnly,
    required this.placeholder,
    required this.options,
    required this.source,
    required this.condition,
    this.requireWhen,
    this.rules = const <RegistryIntakeCondition>[],
    required this.parentKey,
    required this.pattern,
    required this.patternMessage,
    required this.maxLength,
    required this.equalsPath,
    required this.equalsMessage,
    this.hideValues = const <String>[],
    this.filterField = '',
    this.filterAttribute = '',
    this.filterFallback = '',
    this.copyColumn = '',
    this.copyAttributes = const <String>[],
    this.optionsField = '',
    this.optionsAttribute = '',
    this.optionsDefault = const <String>[],
    this.optionsByValue = const <String, List<String>>{},
    this.defaultValue = '',
    this.ageFrom = '',
    this.dueBaseField = '',
    this.dueDaysKey = '',
    this.dueListCode = '',
    this.dueOptionsField = '',
    this.pickerSectionId = '',
    this.pickerMatchField = '',
    this.pickerAutofill = const <String, String>{},
    this.optionFilters = const <RegistryIntakeOptionFilter>[],
    this.dateConstraint = '',
    this.notBeforeField = '',
    this.notBeforeMessage = '',
    this.integer = false,
    this.minDate = '',
    this.hidden = false,
    this.hideWhenEmpty = false,
    this.fill = '',
    this.filterAlternatives = const <String>[],
    this.filterLenient = false,
    this.landPicker = false,
    this.clusterPlan = false,
    this.planFill = const <String>[],
    this.earlierStages = const <String>[],
    this.seasonStart = '',
    this.seasonEnd = '',
    this.cropFill = const <String, String>{},
    this.cropFillIfDefined = const <String, String>{},
    this.maxColumn = '',
    this.maxMessage = '',
    this.sowing = '',
    this.latitudeKey = '',
    this.longitudeKey = '',
  });

  final String key;
  final String label;
  final String widget;
  final bool required;
  final bool readOnly;
  final String placeholder;
  final List<RegistryIntakeOption> options;
  final RegistryIntakeSource? source;
  final RegistryIntakeCondition? condition;
  final RegistryIntakeCondition? requireWhen;
  final List<RegistryIntakeCondition> rules;
  final String parentKey;
  final String pattern;
  final String patternMessage;
  final int maxLength;
  final String equalsPath;
  final String equalsMessage;
  final List<String> hideValues;
  final String filterField;
  final String filterAttribute;
  final String filterFallback;
  final String copyColumn;
  final List<String> copyAttributes;
  final String optionsField;
  final String optionsAttribute;
  final List<String> optionsDefault;
  final Map<String, List<String>> optionsByValue;
  final String defaultValue;
  final String ageFrom;
  final String dueBaseField;
  final String dueDaysKey;
  final String dueListCode;
  final String dueOptionsField;
  final String pickerSectionId;
  final String pickerMatchField;
  final Map<String, String> pickerAutofill;
  final List<RegistryIntakeOptionFilter> optionFilters;
  final String dateConstraint;
  final String notBeforeField;
  final String notBeforeMessage;
  final bool integer;
  final String minDate;

  /// Columns the web keeps out of the form.
  final bool hidden;
  final bool hideWhenEmpty;

  /// Where the form fills the value from: `land`, `registered`, `season`,
  /// `earlier` or `point`.
  final String fill;
  final List<String> filterAlternatives;

  /// A lenient filter keeps the whole list when no option has the attribute.
  final bool filterLenient;
  final bool landPicker;
  final bool clusterPlan;
  final List<String> planFill;
  final List<String> earlierStages;
  final String seasonStart;
  final String seasonEnd;
  final Map<String, String> cropFill;
  final Map<String, String> cropFillIfDefined;
  final String maxColumn;
  final String maxMessage;
  final String sowing;
  final String latitudeKey;
  final String longitudeKey;

  /// Button that writes the device location to two other columns.
  bool get picksLocation => widget == 'oan-geo-point';

  bool get chooses =>
      widget == 'select' ||
      widget == 'radio' ||
      widget == 'multi-select' ||
      widget == 'oan-animal-picker' ||
      options.isNotEmpty;

  bool get picksDate => widget == 'date' || widget == 'oan-next-due-date';

  bool get picksMany => widget == 'multi-select';

  bool get numeric => widget == 'number';

  bool get picksAnimal => widget == 'oan-animal-picker';

  bool get computesAge => widget == 'oan-age' || ageFrom.isNotEmpty;

  List<RegistryIntakeCondition> get visibilityRules {
    if (rules.isNotEmpty) {
      return rules;
    }
    return <RegistryIntakeCondition>[
      if (condition != null) condition!,
      if (requireWhen != null) requireWhen!,
    ];
  }

  /// Web visibility: every `show` rule has to match and a blank parent hides.
  bool shownIn(
    Map<String, Object?> values, {
    RegistryIntakeSpellings? spellings,
  }) {
    if (hidden || (hideWhenEmpty && _blank(values[key]))) {
      return false;
    }
    for (final RegistryIntakeCondition rule in rules) {
      if (rule.action != 'show' && rule.action != 'hide') {
        continue;
      }
      final bool? met = registryRuleMatches(values, rule, spellings: spellings);
      if (met != null && met == (rule.action == 'hide')) {
        return false;
      }
    }
    return true;
  }

  /// Web required state of a field that is shown and can be edited.
  bool neededIn(
    Map<String, Object?> values, {
    RegistryIntakeSpellings? spellings,
  }) {
    if (readOnly || !shownIn(values, spellings: spellings)) {
      return false;
    }
    return required ||
        rules.any(
          (RegistryIntakeCondition rule) =>
              rule.action == 'require' &&
              registryRuleMatches(values, rule, spellings: spellings) == true,
        );
  }

  bool visibleIn(Map<String, Object?> values, {bool hideUntilShown = false}) {
    final List<RegistryIntakeCondition> showRules = <RegistryIntakeCondition>[];
    for (final RegistryIntakeCondition rule in visibilityRules) {
      if (rule.action == 'hide' && conditionMet(values, rule)) {
        return false;
      }
      if (rule.action == 'show') {
        showRules.add(rule);
      }
    }
    if (showRules.isEmpty) {
      return true;
    }
    for (final RegistryIntakeCondition rule in showRules) {
      if (_blank(values[rule.field])) {
        // A blank parent stays visible on crop forms. Livestock waits for the
        // parent value, so a `notEquals` show rule does not match an empty
        // event type.
        if (rule.operator == 'empty' || !hideUntilShown) {
          return true;
        }
        continue;
      }
      if (conditionMet(values, rule)) {
        return true;
      }
    }
    return false;
  }

  bool requiredIn(Map<String, Object?> values, {bool hideUntilShown = false}) {
    if (!visibleIn(values, hideUntilShown: hideUntilShown)) {
      return false;
    }
    if (required) {
      return true;
    }
    for (final RegistryIntakeCondition rule in visibilityRules) {
      if (rule.action != 'require') {
        continue;
      }
      if (rule.operator == 'empty') {
        if (_blank(values[rule.field])) {
          return true;
        }
        continue;
      }
      if (rule.operator == 'notEmpty') {
        if (!_blank(values[rule.field])) {
          return true;
        }
        continue;
      }
      if (!hideUntilShown &&
          _blank(values[rule.field]) &&
          rule.operator != 'notEquals') {
        return true;
      }
      if (conditionMet(values, rule)) {
        return true;
      }
    }
    return false;
  }
}

/// Other texts that stand for a stored value, such as its option label.
typedef RegistryIntakeSpellings =
    List<String> Function(String field, String value);

/// Whether [rule] matches the way the web reads it. Null for an unknown
/// operator, which the web ignores.
bool? registryRuleMatches(
  Map<String, Object?> values,
  RegistryIntakeCondition rule, {
  RegistryIntakeSpellings? spellings,
}) {
  final Object? raw = values[rule.field];
  final List<String> actual = raw is List
      ? <String>[
          for (final Object? item in raw)
            if (!_blank(item)) item.toString(),
        ]
      : <String>[if (!_blank(raw)) raw.toString()];
  final Set<String> known = <String>{
    for (final String value in actual) ...<String>[
      value,
      _alias(value),
      ...?spellings?.call(rule.field, value),
    ],
  };
  bool same(Object? expected) {
    final String wanted = expected?.toString().trim().toLowerCase() ?? '';
    final String alias = _alias(expected?.toString() ?? '').toLowerCase();
    if (known.isEmpty) {
      return wanted.isEmpty;
    }
    return known.any((String value) {
      final String text = value.trim().toLowerCase();
      return text == wanted || text == alias;
    });
  }

  final Object? expected = rule.value;
  final List<Object?> list = expected is List ? expected : <Object?>[expected];
  return switch (rule.operator) {
    'empty' => actual.isEmpty,
    'notEmpty' => actual.isNotEmpty,
    'equals' => same(expected),
    'notEquals' => !same(expected),
    'contains' => known.any(
      (String value) =>
          value.contains(expected?.toString() ?? '') ||
          value.contains(_alias(expected?.toString() ?? '')),
    ),
    'in' => list.any(same),
    'notIn' => !list.any(same),
    _ => null,
  };
}

/// Filter applied to an animal picker option.
class RegistryIntakeOptionFilter {
  const RegistryIntakeOptionFilter({
    required this.field,
    required this.operator,
    required this.value,
    this.whenField = '',
    this.whenOperator = '',
    this.whenValue,
  });

  final String field;
  final String operator;
  final Object? value;
  final String whenField;
  final String whenOperator;
  final Object? whenValue;
}

RegistryIntakeForm? registryIntakeFromResponse(
  Map<String, Object?>? json, {
  String clientFormName = '',
}) {
  final Map<String, Object?>? data = _map(json?['data']);
  final Map<String, Object?> intake =
      _map(data?['intake_form']) ?? data ?? const <String, Object?>{};
  final String formId = _text(data?['form_id']).isNotEmpty
      ? _text(data?['form_id'])
      : _text(intake['form_id']);
  if (formId.isEmpty) {
    return null;
  }
  final List<({int order, RegistryIntakeSection section})> ordered =
      <({int order, RegistryIntakeSection section})>[];
  int fallback = 0;
  for (final Object? tab in _list(intake['tabs'])) {
    final Map<String, Object?>? tabMap = _map(tab);
    if (tabMap == null) {
      continue;
    }
    for (final Object? section in _list(tabMap['sections'])) {
      final Map<String, Object?>? sectionMap = _map(section);
      final RegistryIntakeSection? parsed = _section(sectionMap);
      if (parsed == null) {
        continue;
      }
      fallback += 1;
      ordered.add((
        order: _int(sectionMap?['section_order'], fallback),
        section: parsed,
      ));
    }
  }
  ordered.sort(
    (
      ({int order, RegistryIntakeSection section}) a,
      ({int order, RegistryIntakeSection section}) b,
    ) => a.order.compareTo(b.order),
  );
  final String formName = _text(data?['form_name']).isEmpty
      ? 'cropsown'
      : _text(data?['form_name']);
  final List<RegistryIntakeSection> sections = <RegistryIntakeSection>[
    for (final ({int order, RegistryIntakeSection section}) row in ordered)
      row.section,
  ];
  return RegistryIntakeForm(
    formId: formId,
    formName: formName,
    description: _text(intake['form_description']),
    registerId: _text(data?['register_id']).isNotEmpty
        ? _text(data?['register_id'])
        : _text(intake['register_id']),
    sections: registryIntakeSectionsWithoutHidden(
      sections,
      intake,
      formName: clientFormName.isNotEmpty ? clientFormName : formName,
    ),
  );
}

const Set<String> _defaultHiddenCropSectionTitles = <String>{'Crop location'};

/// Section titles the intake metadata asks the client to skip.
Set<String> registryIntakeHiddenSectionTitles(
  Map<String, Object?> intake, {
  String formName = '',
}) {
  final Set<String> hidden = <String>{};
  for (final String key in <String>['hiddenSections', 'withoutSections']) {
    for (final Object? item in _list(intake[key])) {
      final String title = _text(item);
      if (title.isNotEmpty) {
        hidden.add(title);
      }
    }
  }
  if (formName == 'cropsown') {
    hidden.addAll(_defaultHiddenCropSectionTitles);
  }
  return hidden;
}

/// Drops hidden sections but keeps at least one step visible.
List<RegistryIntakeSection> registryIntakeSectionsWithoutHidden(
  List<RegistryIntakeSection> sections,
  Map<String, Object?> intake, {
  String formName = '',
}) {
  final Set<String> hidden = registryIntakeHiddenSectionTitles(
    intake,
    formName: formName,
  );
  if (hidden.isEmpty) {
    return sections;
  }
  final List<RegistryIntakeSection> kept = <RegistryIntakeSection>[
    for (final RegistryIntakeSection section in sections)
      if (!hidden.contains(section.title)) section,
  ];
  return kept.isEmpty ? sections : kept;
}

const Map<String, String> _knownNotBeforePairs = <String, String>{
  'end_gc': 'start_gc',
};

/// Earlier date field key for [field], using schema metadata or form defaults.
String registryEffectiveNotBeforeField(
  RegistryIntakeField field,
  Iterable<RegistryIntakeField> peers,
) {
  if (field.notBeforeField.isNotEmpty) {
    return field.notBeforeField;
  }
  final Set<String> keys = <String>{for (final RegistryIntakeField f in peers) f.key};
  final String? known = _knownNotBeforePairs[field.key];
  if (known != null && keys.contains(known)) {
    return known;
  }
  if (field.key.endsWith('_end_date')) {
    final String start = field.key.replaceFirst(
      RegExp(r'_end_date$'),
      '_start_date',
    );
    if (keys.contains(start)) {
      return start;
    }
  }
  if (field.key.startsWith('end_')) {
    final String start = field.key.replaceFirst('end_', 'start_');
    if (keys.contains(start)) {
      return start;
    }
  }
  if (field.key.contains('_end')) {
    final String start = field.key.replaceAll('_end', '_start');
    if (keys.contains(start)) {
      return start;
    }
  }
  return '';
}

/// Validation message when a numeric value is below zero.
String? registryNegativeNumberMessage(RegistryIntakeField field, String value) {
  if (!field.numeric) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final num? number = num.tryParse(trimmed.replaceAll(',', ''));
  if (number == null || !number.isFinite) {
    return null;
  }
  if (number < 0) {
    return '${field.label} cannot be negative.';
  }
  return null;
}

class RegistryIntakeSave {
  const RegistryIntakeSave({
    required this.submissionId,
    required this.internalRecordId,
  });

  final String submissionId;
  final String internalRecordId;
}

RegistryIntakeSave registryIntakeSaveFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?> data =
      _map(json?['data']) ?? const <String, Object?>{};
  String parent = '';
  String linked = '';
  String fallback = '';
  for (final Object? section in _list(data['section_payloads'])) {
    final Map<String, Object?>? sectionMap = _map(section);
    final bool list = sectionMap?['is_list'] == true;
    for (final Object? record in _list(sectionMap?['records'])) {
      final Map<String, Object?>? row = _map(record);
      if (row == null) {
        continue;
      }
      final String id = _text(row['internal_record_id']);
      final String link = _text(row['link_internal_record_id']);
      if (!list && _text(row['farmer_id']).isNotEmpty && id.isNotEmpty) {
        parent = id;
      }
      if (link.isNotEmpty && linked.isEmpty) {
        linked = link;
      }
      if (!list && id.isNotEmpty && fallback.isEmpty) {
        fallback = id;
      }
    }
  }
  return RegistryIntakeSave(
    submissionId: _text(data['submission_id']),
    internalRecordId: parent.isNotEmpty
        ? parent
        : (linked.isNotEmpty ? linked : fallback),
  );
}

RegistryIntakeSection? _section(Map<String, Object?>? section) {
  if (section == null) {
    return null;
  }
  final Map<String, Object?> schema =
      _map(section['section_ui_schema']) ?? const <String, Object?>{};
  final String id = _text(section['section_id']).isNotEmpty
      ? _text(section['section_id'])
      : _text(schema['section-id']);
  if (id.isEmpty) {
    return null;
  }
  final List<RegistryIntakeField> fields = <RegistryIntakeField>[];
  String addLabel = '';
  bool tableRequired = false;
  String sowingRegister = '';
  _collectFields(
    schema['panels'],
    fields,
    onSowingRegister: (String id) => sowingRegister = id,
    onAddLabel: (String label) {
      if (addLabel.isEmpty) {
        addLabel = label;
      }
    },
    onTableRequired: (bool required) {
      tableRequired = tableRequired || required;
    },
  );
  final String title = _text(schema['section-title']).isNotEmpty
      ? _text(schema['section-title'])
      : _text(section['section_description']);
  return RegistryIntakeSection(
    id: id,
    title: title.isEmpty ? id : title,
    registerId: _text(section['section_register_id']).isNotEmpty
        ? _text(section['section_register_id'])
        : _text(section['register_id']),
    isList: section['is_list'] == true,
    requiredForSubmit: schema['section-required-for-submit'] == true,
    tableRequired: tableRequired,
    fields: fields,
    addLabel: addLabel,
    sowingRegister: sowingRegister,
  );
}

void _collectFields(
  Object? panels,
  List<RegistryIntakeField> fields, {
  required void Function(String label) onAddLabel,
  required void Function(bool required) onTableRequired,
  required void Function(String id) onSowingRegister,
}) {
  for (final Object? panel in _list(panels)) {
    final Map<String, Object?>? panelMap = _map(panel);
    if (panelMap == null) {
      continue;
    }
    _collectFields(
      panelMap['panels'],
      fields,
      onAddLabel: onAddLabel,
      onTableRequired: onTableRequired,
      onSowingRegister: onSowingRegister,
    );
    for (final Object? widget in _list(panelMap['widgets'])) {
      final Map<String, Object?>? widgetMap = _map(widget);
      if (widgetMap == null) {
        continue;
      }
      if (_text(widgetMap['widget']) == 'dialog-table' ||
          _text(widgetMap['widget-type']) == 'dialog-table') {
        onTableRequired(widgetMap['widget-required'] == true);
        final String add = _firstText(<Object?>[
          widgetMap['widget-data-dialog-title-add'],
          widgetMap['widget-data-add-label'],
        ]);
        if (add.isNotEmpty) {
          onAddLabel(add);
        }
        final String sowing = _text(widgetMap['oan-sowing-register']);
        if (sowing.isNotEmpty) {
          onSowingRegister(sowing);
        }
        final List<Object?> columns = _list(widgetMap['widget-data-columns']);
        final Set<String> pointKeys = <String>{
          for (final Object? column in columns)
            if (_text(_map(column)?['widget']) == 'oan-geo-point')
              for (final Object? path
                  in _map(_map(column)?['oan-row-paths'])?.values ??
                      const <Object?>[])
                _leaf(path),
        };
        for (final Object? column in columns) {
          final RegistryIntakeField? field = _field(
            _map(column),
            fromColumn: true,
            pointKeys: pointKeys,
          );
          if (field != null) {
            fields.add(field);
          }
        }
        continue;
      }
      if (_text(widgetMap['widget']) == 'geo-hierarchy') {
        fields.addAll(_geoHierarchyFields(widgetMap));
        continue;
      }
      if (_text(widgetMap['widget']) == 'oan-geo-point') {
        fields.addAll(_geoPointFields(widgetMap, fields));
        continue;
      }
      final RegistryIntakeField? field = _field(widgetMap, fromColumn: false);
      if (field != null) {
        fields.add(field);
      }
    }
  }
}

List<RegistryIntakeField> _geoHierarchyFields(Map<String, Object?> raw) {
  final bool required = raw['widget-required'] == true;
  final bool readOnly = raw['widget-readonly'] == true;
  return <RegistryIntakeField>[
    _plainField(
      key: 'region',
      label: 'Region',
      widget: 'select',
      required: required,
      readOnly: readOnly,
      source: const RegistryIntakeSource(
        dataType: 'geo',
        fieldName: 'region',
        parent: 'ET',
        dependsOnParent: false,
      ),
    ),
    _plainField(
      key: 'zone',
      label: 'Zone',
      widget: 'select',
      required: required,
      readOnly: readOnly,
      parentKey: 'region',
      source: const RegistryIntakeSource(
        dataType: 'geo',
        fieldName: 'zone',
        parent: 'region',
        dependsOnParent: true,
      ),
    ),
    _plainField(
      key: 'woreda',
      label: 'Woreda',
      widget: 'select',
      required: required,
      readOnly: readOnly,
      parentKey: 'zone',
      source: const RegistryIntakeSource(
        dataType: 'geo',
        fieldName: 'woreda',
        parent: 'zone',
        dependsOnParent: true,
      ),
    ),
    _plainField(
      key: 'kebele',
      label: 'Kebele',
      widget: 'select',
      required: required,
      readOnly: readOnly,
      parentKey: 'woreda',
      source: const RegistryIntakeSource(
        dataType: 'geo',
        fieldName: 'kebele',
        parent: 'woreda',
        dependsOnParent: true,
      ),
    ),
  ];
}

List<RegistryIntakeField> _geoPointFields(
  Map<String, Object?> raw,
  List<RegistryIntakeField> existing,
) {
  final Map<String, Object?> paths =
      _map(raw['widget-data-path']) ?? const <String, Object?>{};
  final String latitude = _leaf(paths['latitude']).isEmpty
      ? 'latitude'
      : _leaf(paths['latitude']);
  final String longitude = _leaf(paths['longitude']).isEmpty
      ? 'longitude'
      : _leaf(paths['longitude']);
  final Set<String> keys = <String>{
    for (final RegistryIntakeField field in existing) field.key,
  };
  return <RegistryIntakeField>[
    if (!keys.contains(latitude))
      _plainField(
        key: latitude,
        label: 'Latitude',
        widget: 'text',
        required: false,
        readOnly: raw['widget-readonly'] == true,
      ),
    if (!keys.contains(longitude))
      _plainField(
        key: longitude,
        label: 'Longitude',
        widget: 'text',
        required: false,
        readOnly: raw['widget-readonly'] == true,
      ),
  ];
}

RegistryIntakeField _plainField({
  required String key,
  required String label,
  required String widget,
  required bool required,
  required bool readOnly,
  String parentKey = '',
  RegistryIntakeSource? source,
}) {
  return RegistryIntakeField(
    key: key,
    label: label,
    widget: widget,
    required: required,
    readOnly: readOnly,
    placeholder: '',
    options: const <RegistryIntakeOption>[],
    source: source,
    condition: null,
    parentKey: parentKey,
    pattern: '',
    patternMessage: '',
    maxLength: 0,
    equalsPath: '',
    equalsMessage: '',
  );
}

RegistryIntakeField? _field(
  Map<String, Object?>? raw, {
  required bool fromColumn,
  Set<String> pointKeys = const <String>{},
}) {
  if (raw == null) {
    return null;
  }
  final String widget = _text(raw['widget']);
  final Map<String, Object?> rowPaths =
      _map(raw['oan-row-paths']) ?? const <String, Object?>{};
  final String latitudeKey = _leaf(rowPaths['latitude']);
  final String longitudeKey = _leaf(rowPaths['longitude']);
  final bool point = widget == 'oan-geo-point';
  if ((point &&
          (!fromColumn || latitudeKey.isEmpty || longitudeKey.isEmpty)) ||
      widget == 'dialog-table' ||
      widget == 'geo-hierarchy' ||
      widget == 'oan-ethiopian-twin') {
    return null;
  }
  final String key = fromColumn
      ? (_text(raw['column-key']).isNotEmpty
            ? _text(raw['column-key'])
            : _leaf(raw['widget-data-path']))
      : (_text(raw['widget-id']).isNotEmpty
            ? _text(raw['widget-id'])
            : _leaf(raw['widget-data-path']));
  if (key.isEmpty) {
    return null;
  }
  final Map<String, Object?> sourceMap =
      _map(raw['widget-data-source']) ?? const <String, Object?>{};
  final List<RegistryIntakeOption> options = <RegistryIntakeOption>[];
  for (final Object? option in _list(sourceMap['options'])) {
    final Map<String, Object?>? optionMap = _map(option);
    if (optionMap == null) {
      continue;
    }
    final Object? value = optionMap['value'];
    final String label = _text(optionMap['label']);
    if (label.isEmpty || value == null) {
      continue;
    }
    options.add(
      RegistryIntakeOption(id: value.toString(), label: label, raw: value),
    );
  }
  RegistryIntakeSource? source;
  if (_text(sourceMap['type']) == 'api') {
    final Map<String, Object?> params =
        _map(sourceMap['params']) ?? const <String, Object?>{};
    final String dataType = _text(params['data_type']);
    final String fieldName = _text(params['attribute_id']).isNotEmpty
        ? _text(params['attribute_id'])
        : _text(params['field_name']);
    if (dataType.isNotEmpty && fieldName.isNotEmpty) {
      source = RegistryIntakeSource(
        dataType: dataType,
        fieldName: fieldName,
        parent: _text(params['parent']),
        dependsOnParent:
            _text(sourceMap['dependsOn']).isNotEmpty ||
            (_text(params['parent']).isNotEmpty &&
                _text(params['parent']) != 'ET'),
      );
    }
  }
  final Map<String, Object?>? optionsMap = _map(raw['widget-data-options']);
  final List<RegistryIntakeCondition> rules = _conditions(optionsMap);
  RegistryIntakeCondition? condition;
  RegistryIntakeCondition? requireWhen;
  for (final RegistryIntakeCondition rule in rules) {
    if (rule.action == 'show' && condition == null) {
      condition = rule;
    }
    if (rule.action == 'require' && requireWhen == null) {
      requireWhen = rule;
    }
  }
  condition ??= rules.isEmpty ? null : rules.first;
  final Map<String, Object?> rowValidation =
      _map(raw['oan-row-validation']) ?? const <String, Object?>{};
  final Map<String, Object?> validation = <String, Object?>{
    ...?_map(raw['widget-data-validation']),
    ...rowValidation,
  };
  final Map<String, Object?> cropFilter =
      _map(raw['oan-crop-filter']) ?? const <String, Object?>{};
  final String cropCategory = _text(cropFilter['category']);
  final String varietyOf = _text(raw['oan-variety-of']);
  final String webFilter = varietyOf.isNotEmpty ? varietyOf : cropCategory;
  final Map<String, Object?> planPick =
      _map(raw['oan-plan-pick']) ?? const <String, Object?>{};
  final Map<String, Object?> seasonDates =
      _map(raw['oan-season-dates']) ?? const <String, Object?>{};
  final Map<String, Object?> equals =
      _map(validation['equals']) ?? const <String, Object?>{};
  final Map<String, Object?> equalsValue =
      _map(equals['value']) ?? const <String, Object?>{};
  final Map<String, Object?> filterBy =
      _map(raw['widget-filter-by']) ?? const <String, Object?>{};
  final Map<String, Object?> copy =
      _map(raw['widget-copy-attributes']) ?? const <String, Object?>{};
  final Map<String, Object?> optionsBy =
      _map(raw['widget-options-by']) ?? const <String, Object?>{};
  final Map<String, Object?> ageFrom =
      _map(raw['widget-age-from-date']) ?? const <String, Object?>{};
  final Map<String, Object?> due =
      _map(raw['widget-date-offset']) ?? const <String, Object?>{};
  final Map<String, Object?> autofill =
      _map(raw['widget-autofill']) ?? const <String, Object?>{};
  final Map<String, Object?> format =
      _map(raw['widget-data-format']) ?? const <String, Object?>{};
  final String parentFromSchema = _text(raw['oan-parent-column']);
  final String parentFromFilter = _text(filterBy['field']);
  final String parentFromSource = source?.parent ?? '';
  final String parentKey = parentFromSchema.isNotEmpty
      ? parentFromSchema
      : parentFromFilter.isNotEmpty
      ? parentFromFilter
      : (parentFromSource.isEmpty || parentFromSource == 'ET'
            ? ''
            : parentFromSource);
  final Map<String, List<String>> optionsByValue = <String, List<String>>{};
  final Map<String, Object?> optionValues =
      _map(optionsBy['values']) ?? const <String, Object?>{};
  for (final MapEntry<String, Object?> entry in optionValues.entries) {
    optionsByValue[entry.key] = <String>[
      for (final Object? item in _list(entry.value))
        if (_text(item).isNotEmpty) _text(item),
    ];
  }
  final Map<String, String> pickerAutofill = <String, String>{};
  final Map<String, Object?> autofillFields =
      _map(autofill['fields']) ?? const <String, Object?>{};
  for (final MapEntry<String, Object?> entry in autofillFields.entries) {
    final String target = _text(entry.value);
    if (entry.key.isNotEmpty && target.isNotEmpty) {
      pickerAutofill[entry.key] = target;
    }
  }
  return RegistryIntakeField(
    key: key,
    label: _text(raw['widget-label']).isEmpty
        ? key
        : _text(raw['widget-label']),
    widget: widget.isEmpty ? 'text' : widget,
    required:
        raw['widget-required'] == true ||
        raw['oan-required'] == true ||
        rowValidation['required'] == true,
    readOnly: raw['widget-readonly'] == true,
    placeholder: _firstText(<Object?>[
      raw['widget-data-placeholder'],
      raw['widget-placeholder'],
    ]),
    options: options,
    source: source,
    condition: condition,
    requireWhen: requireWhen,
    rules: rules,
    parentKey: parentKey,
    pattern: _text(validation['pattern']),
    patternMessage: _text(validation['patternMessage']),
    maxLength: _int(validation['maxLength'], 0),
    equalsPath: _text(equalsValue['path']),
    equalsMessage: _text(equals['message']),
    hideValues: <String>[
      for (final Object? item in _list(raw['widget-hide-values']))
        if (_text(item).isNotEmpty) _text(item),
    ],
    filterField: webFilter.isNotEmpty ? webFilter : parentFromFilter,
    filterAttribute: webFilter.isNotEmpty
        ? webFilter
        : _text(filterBy['attribute']),
    filterFallback: varietyOf.isNotEmpty
        ? ''
        : cropCategory.isNotEmpty
        ? 'all'
        : _text(filterBy['fallback']),
    filterAlternatives: <String>[
      if (varietyOf.isNotEmpty) ...<String>[
        '${varietyOf}_id',
        'crop',
        'crop_commodity',
      ] else if (cropCategory.isNotEmpty) ...<String>[
        'category',
        '${cropCategory}_id',
      ],
    ],
    filterLenient: webFilter.isNotEmpty,
    copyColumn: _text(copy['column']),
    copyAttributes: <String>[
      for (final Object? item in _list(copy['attributes']))
        if (_text(item).isNotEmpty) _text(item),
    ],
    optionsField: _text(optionsBy['field']),
    optionsAttribute: _text(optionsBy['attribute']),
    optionsDefault: <String>[
      for (final Object? item in _list(optionsBy['default']))
        if (_text(item).isNotEmpty) _text(item),
    ],
    optionsByValue: optionsByValue,
    defaultValue: raw['widget-data-default'] == null
        ? ''
        : raw['widget-data-default'].toString(),
    ageFrom: _text(ageFrom['baseField']),
    dueBaseField: _text(due['baseField']),
    dueDaysKey: _text(due['daysKey']),
    dueListCode: _text(due['listCode']),
    dueOptionsField: _text(due['optionsField']),
    pickerSectionId: _text(autofill['sourceSectionId']),
    pickerMatchField: _text(autofill['matchField']),
    pickerAutofill: pickerAutofill,
    optionFilters: _optionFilters(raw['widget-option-filter']),
    dateConstraint: _text(format['dateConstraint']),
    notBeforeField: _text(validation['notBeforeField']),
    notBeforeMessage: _text(validation['notBeforeFieldMessage']),
    integer: _text(format['numericType']) == 'integer',
    minDate: _text(optionsMap?['minDate']),
    // The web shows the location button even when its column is hidden.
    hidden: !point && raw['column-visible-in-table'] == false,
    hideWhenEmpty: raw['oan-hide-when-empty'] == true,
    fill: _text(raw['oan-fill']).isEmpty && pointKeys.contains(key)
        ? 'point'
        : _text(raw['oan-fill']),
    landPicker: raw['oan-land-picker'] == true,
    clusterPlan: raw['oan-cluster-plan'] == true,
    planFill: <String>[
      for (final Object? item in _list(planPick['fill']))
        if (_leaf(item).isNotEmpty) _leaf(item),
    ],
    earlierStages: <String>[
      for (final Object? item in _list(raw['oan-earlier-stages']))
        if (_text(item).isNotEmpty) _text(item),
    ],
    seasonStart: _leaf(seasonDates['start']),
    seasonEnd: _leaf(seasonDates['end']),
    cropFill: _textMap(cropFilter['fill']),
    cropFillIfDefined: _textMap(cropFilter['fill_if_defined']),
    maxColumn: _text(raw['oan-max-column']),
    maxMessage: _text(raw['oan-max-message']),
    sowing: _text(raw['oan-sowing']),
    latitudeKey: latitudeKey,
    longitudeKey: longitudeKey,
  );
}

Map<String, String> _textMap(Object? raw) => <String, String>{
  for (final MapEntry<String, Object?> entry
      in (_map(raw) ?? const <String, Object?>{}).entries)
    if (_text(entry.value).isNotEmpty) entry.key: _text(entry.value),
};

List<RegistryIntakeOptionFilter> _optionFilters(Object? raw) {
  final List<RegistryIntakeOptionFilter> filters =
      <RegistryIntakeOptionFilter>[];
  for (final Object? item in _list(raw)) {
    final Map<String, Object?>? map = _map(item);
    if (map == null) {
      continue;
    }
    final Map<String, Object?> when =
        _map(map['when']) ?? const <String, Object?>{};
    filters.add(
      RegistryIntakeOptionFilter(
        field: _text(map['field']),
        operator: _text(map['operator']),
        value: map['value'],
        whenField: _text(when['field']),
        whenOperator: _text(when['operator']),
        whenValue: when['value'],
      ),
    );
  }
  return filters;
}

List<RegistryIntakeCondition> _conditions(Map<String, Object?>? optionsMap) {
  if (optionsMap == null) {
    return const <RegistryIntakeCondition>[];
  }
  final List<RegistryIntakeCondition> rules = <RegistryIntakeCondition>[];
  for (final Object? item in _list(optionsMap['actions'])) {
    final Map<String, Object?>? actionMap = _map(item);
    final RegistryIntakeCondition? rule = _condition(
      _map(actionMap?['condition']),
      _text(actionMap?['action']),
    );
    if (rule != null) {
      rules.add(rule);
    }
  }
  final RegistryIntakeCondition? single = _condition(
    _map(optionsMap['condition']),
    _text(optionsMap['action']),
  );
  if (single != null) {
    rules.add(single);
  }
  return rules;
}

RegistryIntakeCondition? _condition(
  Map<String, Object?>? conditionMap,
  String action,
) {
  if (conditionMap == null) {
    return null;
  }
  final String field = _leaf(conditionMap['field']);
  if (field.isEmpty) {
    return null;
  }
  return RegistryIntakeCondition(
    field: field,
    operator: _text(conditionMap['operator']),
    value: conditionMap['value'],
    action: action,
  );
}

/// True when [rule] matches the current row.
bool conditionMet(Map<String, Object?> values, RegistryIntakeCondition rule) {
  final Object? actual = values[rule.field];
  if (rule.operator == 'empty') {
    return _blank(actual);
  }
  if (rule.operator == 'notEmpty') {
    return !_blank(actual);
  }
  if (rule.operator == 'notEquals') {
    return !_same(actual, rule.value);
  }
  if (rule.operator == 'in' || rule.operator == 'notIn') {
    final bool found = _inList(actual, rule.value);
    return rule.operator == 'in' ? found : !found;
  }
  if (rule.operator == 'contains') {
    return _contains(actual, rule.value);
  }
  if (rule.operator != 'equals' && rule.operator.isNotEmpty) {
    return false;
  }
  return _same(actual, rule.value);
}

/// Age text used by livestock rows, such as `0 years, 0 months`.
String registryAgeFromDate(String isoDate, [DateTime? now]) {
  final DateTime? born = DateTime.tryParse(isoDate);
  if (born == null) {
    return '';
  }
  final DateTime today = now ?? DateTime.now();
  int months = (today.year - born.year) * 12 + today.month - born.month;
  if (today.day < born.day) {
    months -= 1;
  }
  if (months < 0) {
    months = 0;
  }
  final int years = months ~/ 12;
  final int rest = months % 12;
  return '$years years, $rest months';
}

/// Age shown on the livestock form, such as `27 days` or `1 year 2 months`.
String registryAgeLabel(String isoDate, [DateTime? now]) {
  final DateTime? born = DateTime.tryParse(isoDate);
  if (born == null) {
    return '';
  }
  final DateTime today = now ?? DateTime.now();
  int months = (today.year - born.year) * 12 + today.month - born.month;
  if (today.day < born.day) {
    months -= 1;
  }
  if (months < 0) {
    return '';
  }
  String count(int value, String unit) =>
      '$value $unit${value == 1 ? '' : 's'}';
  if (months == 0) {
    final int days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(born.year, born.month, born.day)).inDays;
    return days < 0 ? '' : count(days, 'day');
  }
  final int years = months ~/ 12;
  final int rest = months % 12;
  return <String>[
    if (years > 0) count(years, 'year'),
    if (rest > 0) count(rest, 'month'),
  ].join(' ');
}

/// ISO date [days] after [isoDate].
String registryDateAfter(String isoDate, int days) {
  final DateTime? start = DateTime.tryParse(isoDate);
  if (start == null) {
    return '';
  }
  final DateTime next = start.add(Duration(days: days));
  final String month = next.month.toString().padLeft(2, '0');
  final String day = next.day.toString().padLeft(2, '0');
  return '${next.year.toString().padLeft(4, '0')}-$month-$day';
}

/// Species rule text copied from master-data attributes.
String registryCopiedAttributes(
  Map<String, Object?> attributes,
  List<String> keys,
) {
  return <String>[
    for (final String key in keys)
      if (attributes.containsKey(key)) '$key=${attributes[key]}',
  ].join(',');
}

bool _inList(Object? actual, Object? expected) {
  final List<Object?> wanted = expected is List
      ? expected
      : <Object?>[expected];
  if (actual is List) {
    for (final Object? item in actual) {
      for (final Object? value in wanted) {
        if (_same(item, value)) {
          return true;
        }
      }
    }
    return false;
  }
  for (final Object? value in wanted) {
    if (_same(actual, value)) {
      return true;
    }
  }
  return false;
}

bool _contains(Object? actual, Object? expected) {
  if (actual is List) {
    for (final Object? item in actual) {
      if (_same(item, expected)) {
        return true;
      }
    }
    return false;
  }
  final String text = actual?.toString() ?? '';
  final String needle = expected?.toString() ?? '';
  if (needle.contains('=') && text.contains(needle)) {
    return true;
  }
  if (text.contains(',')) {
    for (final String part in text.split(',')) {
      if (_same(part.trim(), expected)) {
        return true;
      }
    }
  }
  return _same(actual, expected);
}

bool _same(Object? actual, Object? expected) {
  if (expected is bool) {
    if (actual is bool) {
      return actual == expected;
    }
    final String text = actual?.toString().toLowerCase() ?? '';
    return expected ? text == 'true' : text == 'false';
  }
  if (actual is bool) {
    return _same(expected, actual);
  }
  return _alias(actual?.toString() ?? '') == _alias(expected?.toString() ?? '');
}

String _alias(String value) {
  switch (value) {
    case 'INFT_NUTRIENT_DEFICIENCY':
    case 'INFESTATION_TYPE_NUTRIENT':
      return 'INFESTATION_TYPE_NUTRIENT';
    case 'INFT_CLIMATIC_SHOCK':
    case 'INFESTATION_TYPE_CLIMATE':
      return 'INFESTATION_TYPE_CLIMATE';
    default:
      return value;
  }
}

bool _blank(Object? value) {
  if (value == null) {
    return true;
  }
  if (value is List) {
    return value.isEmpty;
  }
  return value.toString().trim().isEmpty;
}

String _leaf(Object? path) {
  final String text = _text(path);
  if (text.isEmpty) {
    return '';
  }
  final int dot = text.lastIndexOf('.');
  return dot < 0 ? text : text.substring(dot + 1);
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

List<Object?> _list(Object? value) {
  if (value is List) {
    return value;
  }
  return const <Object?>[];
}

String _text(Object? value) {
  if (value == null) {
    return '';
  }
  if (value is Map || value is List) {
    return '';
  }
  return value.toString().trim();
}

String _firstText(List<Object?> values) {
  for (final Object? value in values) {
    final String text = _text(value);
    if (text.isNotEmpty) {
      return text;
    }
  }
  return '';
}

int _int(Object? value, int fallback) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
