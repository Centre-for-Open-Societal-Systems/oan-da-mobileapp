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
    required this.fields,
    required this.addLabel,
  });

  final String id;
  final String title;
  final String registerId;
  final bool isList;
  final bool requiredForSubmit;
  final List<RegistryIntakeField> fields;
  final String addLabel;
}

class RegistryIntakeOption {
  const RegistryIntakeOption({required this.id, required this.label, this.raw});

  final String id;
  final String label;
  final Object? raw;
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
    required this.parentKey,
    required this.pattern,
    required this.patternMessage,
    required this.maxLength,
    required this.equalsPath,
    required this.equalsMessage,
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
  final String parentKey;
  final String pattern;
  final String patternMessage;
  final int maxLength;
  final String equalsPath;
  final String equalsMessage;

  bool get chooses =>
      widget == 'select' || widget == 'multi-select' || options.isNotEmpty;

  bool get picksDate => widget == 'date';

  bool get picksMany => widget == 'multi-select';

  bool get numeric => widget == 'number';

  bool visibleIn(Map<String, Object?> values) {
    final RegistryIntakeCondition? rule = condition;
    if (rule == null || rule.action != 'show') {
      return true;
    }
    final Object? actual = values[rule.field];
    if (actual == null || actual.toString().trim().isEmpty) {
      return true;
    }
    return _matches(actual, rule);
  }

  bool requiredIn(Map<String, Object?> values) {
    if (!visibleIn(values)) {
      return false;
    }
    if (required) {
      return true;
    }
    final RegistryIntakeCondition? rule = condition;
    if (rule == null || rule.action != 'require') {
      return false;
    }
    final Object? actual = values[rule.field];
    if (actual == null || actual.toString().trim().isEmpty) {
      return true;
    }
    return _matches(actual, rule);
  }
}

RegistryIntakeForm? registryIntakeFromResponse(Map<String, Object?>? json) {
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
  return RegistryIntakeForm(
    formId: formId,
    formName: _text(data?['form_name']).isEmpty
        ? 'cropsown'
        : _text(data?['form_name']),
    description: _text(intake['form_description']),
    registerId: _text(data?['register_id']).isNotEmpty
        ? _text(data?['register_id'])
        : _text(intake['register_id']),
    sections: <RegistryIntakeSection>[
      for (final ({int order, RegistryIntakeSection section}) row in ordered)
        row.section,
    ],
  );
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
  _collectFields(schema['panels'], fields, (String label) {
    if (addLabel.isEmpty) {
      addLabel = label;
    }
  });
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
    fields: fields,
    addLabel: addLabel,
  );
}

void _collectFields(
  Object? panels,
  List<RegistryIntakeField> fields,
  void Function(String label) onAddLabel,
) {
  for (final Object? panel in _list(panels)) {
    final Map<String, Object?>? panelMap = _map(panel);
    if (panelMap == null) {
      continue;
    }
    _collectFields(panelMap['panels'], fields, onAddLabel);
    for (final Object? widget in _list(panelMap['widgets'])) {
      final Map<String, Object?>? widgetMap = _map(widget);
      if (widgetMap == null) {
        continue;
      }
      if (_text(widgetMap['widget']) == 'dialog-table' ||
          _text(widgetMap['widget-type']) == 'dialog-table') {
        final String add = _text(widgetMap['widget-data-add-label']);
        if (add.isNotEmpty) {
          onAddLabel(add);
        }
        for (final Object? column in _list(widgetMap['widget-data-columns'])) {
          final RegistryIntakeField? field = _field(
            _map(column),
            fromColumn: true,
          );
          if (field != null) {
            fields.add(field);
          }
        }
        continue;
      }
      final RegistryIntakeField? field = _field(widgetMap, fromColumn: false);
      if (field != null) {
        fields.add(field);
      }
    }
  }
}

RegistryIntakeField? _field(
  Map<String, Object?>? raw, {
  required bool fromColumn,
}) {
  if (raw == null) {
    return null;
  }
  final String widget = _text(raw['widget']);
  if (widget == 'oan-geo-point' || widget == 'dialog-table') {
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
  final Map<String, Object?>? conditionMap = _map(optionsMap?['condition']);
  RegistryIntakeCondition? condition;
  if (conditionMap != null) {
    condition = RegistryIntakeCondition(
      field: _text(conditionMap['field']),
      operator: _text(conditionMap['operator']),
      value: conditionMap['value'],
      action: _text(optionsMap?['action']),
    );
  }
  final Map<String, Object?> validation =
      _map(raw['widget-data-validation']) ?? const <String, Object?>{};
  final Map<String, Object?> equals =
      _map(validation['equals']) ?? const <String, Object?>{};
  final Map<String, Object?> equalsValue =
      _map(equals['value']) ?? const <String, Object?>{};
  return RegistryIntakeField(
    key: key,
    label: _text(raw['widget-label']).isEmpty
        ? key
        : _text(raw['widget-label']),
    widget: widget.isEmpty ? 'text' : widget,
    required: raw['widget-required'] == true,
    readOnly: raw['widget-readonly'] == true,
    placeholder: _text(raw['widget-data-placeholder']),
    options: options,
    source: source,
    condition: condition,
    parentKey: _text(raw['oan-parent-column']),
    pattern: _text(validation['pattern']),
    patternMessage: _text(validation['patternMessage']),
    maxLength: _int(validation['maxLength'], 0),
    equalsPath: _text(equalsValue['path']),
    equalsMessage: _text(equals['message']),
  );
}

bool _matches(Object? actual, RegistryIntakeCondition rule) {
  if (rule.operator != 'equals') {
    return false;
  }
  final Object? expected = rule.value;
  if (expected is bool) {
    if (actual is bool) {
      return actual == expected;
    }
    final String text = actual?.toString().toLowerCase() ?? '';
    return expected ? text == 'true' : text == 'false';
  }
  return (actual?.toString() ?? '') == (expected?.toString() ?? '');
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
  return value.toString().trim();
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
