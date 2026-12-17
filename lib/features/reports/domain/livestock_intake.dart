/// One choice on a livestock select or radio field.
class LivestockIntakeChoice {
  const LivestockIntakeChoice({required this.id, required this.label});

  final String id;
  final String label;
}

/// One field from a livestock intake section.
class LivestockIntakeField {
  const LivestockIntakeField({
    required this.name,
    required this.label,
    required this.placeholder,
    required this.widget,
    required this.required,
    required this.readOnly,
    required this.choices,
  });

  final String name;
  final String label;
  final String placeholder;
  final String widget;
  final bool required;
  final bool readOnly;
  final List<LivestockIntakeChoice> choices;

  bool get isSelect => widget == 'select' || widget == 'radio';
  bool get isDate => widget == 'date' || widget == 'oan-next-due-date';
  bool get isAge => widget == 'oan-age';
  bool get isGeo => widget == 'geo-hierarchy';
  bool get isPoint => widget == 'oan-geo-point';
  bool get isNumber => widget == 'number';
}

/// A collapsible block of fields, or a repeating animal / event list.
class LivestockIntakeSection {
  const LivestockIntakeSection({
    required this.id,
    required this.title,
    required this.isList,
    required this.addLabel,
    required this.fields,
  });

  final String id;
  final String title;
  final bool isList;
  final String addLabel;
  final List<LivestockIntakeField> fields;
}

/// One top tab of the livestock intake screen.
class LivestockIntakeTab {
  const LivestockIntakeTab({
    required this.key,
    required this.label,
    required this.sections,
  });

  final String key;
  final String label;
  final List<LivestockIntakeSection> sections;

  int get fieldCount => sections.fold<int>(
    0,
    (int count, LivestockIntakeSection section) =>
        count + section.fields.length,
  );

  LivestockIntakeTab withSections(List<LivestockIntakeSection> next) {
    return LivestockIntakeTab(key: key, label: label, sections: next);
  }
}

/// Livestock intake form parsed from `data.screen_tabs`.
class LivestockIntakeForm {
  const LivestockIntakeForm({required this.formId, required this.tabs});

  final String formId;
  final List<LivestockIntakeTab> tabs;
}

/// Reads `data.screen_tabs`. The lookup tab is folded into Farmer.
LivestockIntakeForm? livestockIntakeFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? tabs = data is Map ? data['screen_tabs'] : null;
  if (tabs is! List) {
    return null;
  }
  final List<LivestockIntakeTab> parsed = <LivestockIntakeTab>[];
  for (final Object? tab in tabs) {
    if (tab is! Map) {
      continue;
    }
    final List<LivestockIntakeSection> sections = _sections(tab['sections']);
    if (sections.isEmpty) {
      continue;
    }
    parsed.add(
      LivestockIntakeTab(
        key: _text(tab['key']),
        label: _text(tab['label']),
        sections: sections,
      ),
    );
  }
  final List<LivestockIntakeTab> merged = _mergeLookup(parsed);
  if (merged.isEmpty) {
    return null;
  }
  return LivestockIntakeForm(
    formId: data is Map ? _text(data['form_id']) : '',
    tabs: merged,
  );
}

List<LivestockIntakeTab> _mergeLookup(List<LivestockIntakeTab> tabs) {
  LivestockIntakeTab? lookup;
  final List<LivestockIntakeTab> rest = <LivestockIntakeTab>[];
  for (final LivestockIntakeTab tab in tabs) {
    if (lookup == null && tab.label == 'livestock_intake_tab') {
      lookup = tab;
    } else {
      rest.add(tab);
    }
  }
  if (lookup == null) {
    return rest;
  }
  final int farmer = rest.indexWhere(
    (LivestockIntakeTab tab) => tab.label.toLowerCase() == 'farmer',
  );
  if (farmer < 0) {
    return <LivestockIntakeTab>[
      LivestockIntakeTab(
        key: lookup.key,
        label: 'Farmer',
        sections: lookup.sections,
      ),
      ...rest,
    ];
  }
  final LivestockIntakeTab current = rest[farmer];
  rest[farmer] = current.withSections(<LivestockIntakeSection>[
    ...lookup.sections,
    ...current.sections,
  ]);
  return rest;
}

List<LivestockIntakeSection> _sections(Object? raw) {
  if (raw is! List) {
    return const <LivestockIntakeSection>[];
  }
  final List<LivestockIntakeSection> sections = <LivestockIntakeSection>[];
  for (final Object? item in raw) {
    if (item is! Map) {
      continue;
    }
    final List<LivestockIntakeField> fields = _fields(item['fields']);
    if (fields.isEmpty) {
      continue;
    }
    final Object? table = item['table'];
    final String addLabel = table is Map
        ? _text(table['dialog_title_add'])
        : '';
    sections.add(
      LivestockIntakeSection(
        id: _text(item['section_id']),
        title: _text(item['title']),
        isList: item['is_list'] == true,
        addLabel: addLabel.isEmpty ? 'Add' : addLabel,
        fields: fields,
      ),
    );
  }
  return sections;
}

List<LivestockIntakeField> _fields(Object? raw) {
  if (raw is! List) {
    return const <LivestockIntakeField>[];
  }
  final List<LivestockIntakeField> fields = <LivestockIntakeField>[];
  for (final Object? item in raw) {
    if (item is! Map || _hidden(item)) {
      continue;
    }
    final String label = _text(item['label']);
    if (label.isEmpty || _text(item['data_type']) == 'json') {
      continue;
    }
    fields.add(
      LivestockIntakeField(
        name: _text(item['field_name']),
        label: label,
        placeholder: _text(item['placeholder']),
        widget: _text(item['widget']).isEmpty ? 'text' : _text(item['widget']),
        required: item['required'] == true,
        readOnly: item['readonly'] == true,
        choices: _choices(item),
      ),
    );
  }
  return fields;
}

bool _hidden(Map<dynamic, dynamic> field) {
  final Object? rules = field['rules'];
  if (rules is! List) {
    return false;
  }
  for (final Object? rule in rules) {
    if (rule is! Map || rule['action'] != 'hide') {
      continue;
    }
    final Object? condition = rule['condition'];
    if (condition is Map && condition['value'] == '__shown_never__') {
      return true;
    }
  }
  return false;
}

List<LivestockIntakeChoice> _choices(Map<dynamic, dynamic> field) {
  final String key = _text(field['value_key']).isEmpty
      ? 'value_id'
      : _text(field['value_key']);
  final List<LivestockIntakeChoice> choices = <LivestockIntakeChoice>[];
  final Object? raw = field['choices'] ?? field['options'];
  if (raw is! List) {
    return choices;
  }
  for (final Object? item in raw) {
    if (item is! Map) {
      continue;
    }
    final String label = _text(
      item['value_display'] ?? item['label'],
    );
    final String id = _text(
      item[key] ?? item['value'] ?? item['value_id'] ?? item['value_code'],
    );
    if (label.isEmpty || id.isEmpty) {
      continue;
    }
    choices.add(LivestockIntakeChoice(id: id, label: label));
  }
  return choices;
}

String _text(Object? value) {
  if (value is bool) {
    return value ? 'true' : 'false';
  }
  if (value is num) {
    return value.toString();
  }
  if (value is! String) {
    return '';
  }
  return value.trim();
}
