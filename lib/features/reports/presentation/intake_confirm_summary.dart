part of 'crop_registry_intake_page.dart';

typedef _SentRow = ({
  RegistryIntakeSection section,
  int index,
  Map<String, Object?> row,
  Map<String, Object?> payload,
});

const List<String> _animalKindKeys = <String>[
  'species',
  'breed',
  'gender',
  'sex',
];

/// Summary of what a survey will send, shown before it is submitted.
extension _IntakeConfirmSummary on _CropRegistryIntakePageState {
  List<_SentRow> _sentRows(RegistryIntakeForm schema) {
    final List<_SentRow> sent = <_SentRow>[];
    for (final RegistryIntakeSection section in schema.sections) {
      final List<Map<String, Object?>> rows =
          _records[section.id] ?? const <Map<String, Object?>>[];
      for (int index = 0; index < rows.length; index++) {
        final Map<String, Object?> payload = _payloadRow(section, rows[index]);
        if (payload.isNotEmpty) {
          sent.add((
            section: section,
            index: index,
            row: rows[index],
            payload: payload,
          ));
        }
      }
    }
    return sent;
  }

  List<_SentRow> _animalRows(List<_SentRow> sent) {
    final List<_SentRow> animals = sent
        .where((_SentRow each) => _isAnimalSection(each.section))
        .toList();
    return animals.isEmpty ? sent : animals;
  }

  String _animalKind(_SentRow each) => <String>[
    for (final String key in _animalKindKeys)
      if (_sentValue(each, key) case final String value when value.isNotEmpty)
        value,
  ].join(' · ');

  /// Animals of a sent livestock survey, such as
  /// `Cattle · Boran · Female, ear tag ET1`.
  String _sentAnimals(RegistryIntakeForm schema) {
    final List<String> animals = <String>{
      for (final _SentRow each in _animalRows(_sentRows(schema)))
        if (<String>[
              if (_animalKind(each) case final String kind when kind.isNotEmpty)
                kind,
              if (_sentValue(each, 'ear_tag_id') case final String tag
                  when tag.isNotEmpty)
                'ear tag $tag',
            ].join(', ')
            case final String animal when animal.isNotEmpty)
          animal,
    }.toList();
    const int max = 3;
    return animals.length <= max
        ? animals.join('; ')
        : '${animals.take(max).join('; ')} and ${animals.length - max} more';
  }

  List<IntakeSummaryRow> _confirmSummary(
    RegistryIntakeForm schema,
    AppLocalizations l10n,
  ) {
    final List<_SentRow> sent = _sentRows(schema);

    final Set<String> shown = <String>{};
    List<String> values(List<String> keys, [List<_SentRow>? from]) {
      shown.addAll(keys);
      return <String>{
        for (final _SentRow each in from ?? sent)
          for (final String key in keys)
            if (_sentValue(each, key) case final String value
                when value.isNotEmpty)
              value,
      }.toList();
    }

    final List<IntakeSummaryRow> summary = <IntakeSummaryRow>[];
    void add(String label, String value) {
      if (value.isNotEmpty) {
        summary.add((label: label, value: value));
      }
    }

    String list(List<String> items, {String separator = ', ', int max = 4}) {
      if (items.length <= max) {
        return items.join(separator);
      }
      return l10n.intakeConfirmMore(
        items.take(max).join(separator),
        items.length - max,
      );
    }

    add(
      l10n.cropSubmitFarmer,
      <String>[
        _farmer.name,
        _farmerIdText,
      ].where((String part) => part.isNotEmpty).join(' — '),
    );

    if (_isLivestock) {
      final List<_SentRow> from = _animalRows(sent);
      shown.addAll(_animalKindKeys);
      add(
        l10n.farmerDetailLsSpecies,
        list(
          <String>{
            for (final _SentRow each in from)
              if (_animalKind(each) case final String animal
                  when animal.isNotEmpty)
                animal,
          }.toList(),
          separator: '\n',
        ),
      );
      add(
        l10n.farmerDetailLsEarTag,
        list(values(<String>['ear_tag_id'], from)),
      );
      add(
        l10n.farmerDetailLsSecondaryIdentifier,
        list(values(<String>['secondary_identifier'], from)),
      );
    } else {
      add(
        l10n.intakeConfirmForm,
        _first(<String>[schema.description, widget.form.label]),
      );
      const List<String> rowSeasons = <String>['season', 'cluster_season'];
      final List<String> season = values(<String>['production_season']);
      add(
        l10n.cropSubmitYearSeason,
        <String>[
          list(values(<String>['crop_year'])),
          list(season.isEmpty ? values(rowSeasons) : season),
        ].where((String part) => part.isNotEmpty).join(' / '),
      );
      shown.addAll(rowSeasons);
      add(
        l10n.cropSubmitCrop,
        list(
          values(<String>[
            'commodity',
            'primary_commodity',
            'secondary_commodity',
          ]),
        ),
      );
      add(
        l10n.cropLandId,
        list(
          <String>{
            for (final String id in values(<String>[
              'land_id',
              'cluster_land_id',
            ]))
              _landOption(id)?.id ?? id,
          }.toList(),
        ),
      );
      add(l10n.intakeConfirmCluster, list(values(<String>['cluster_name'])));
    }

    final Set<String> known = <String>{};
    final Set<String> entered = <String>{};
    final Map<String, int> records = <String, int>{};
    for (final _SentRow each in sent) {
      final RegistryIntakeSection section = each.section;
      if (section.isList) {
        records[section.id] = (records[section.id] ?? 0) + 1;
      }
      if (each.payload.containsKey('geo_code_hierarchy_json')) {
        final bool fixed = _livestockGeo.any(
          (String level) => _isAutofilled(section, each.index, level),
        );
        (fixed ? known : entered).add(l10n.farmerProfileLocation);
      }
      for (final RegistryIntakeField field in section.fields) {
        if (!each.payload.containsKey(field.key) ||
            field.label.trim().isEmpty ||
            _hiddenHelper(field) ||
            field.widget == 'oan-next-due-date' ||
            field.fill == 'point') {
          continue;
        }
        if (_fromRegistry(each, field)) {
          known.add(field.label.trim());
        } else if (!section.isList && !shown.contains(field.key)) {
          entered.add(field.label.trim());
        }
      }
    }

    add(l10n.cropSubmitRegistry, list(known.toList(), max: 5));
    final List<String> details = <String>[
      for (final RegistryIntakeSection section in schema.sections)
        if (records[section.id] case final int count)
          '${section.title} (${l10n.cropRecordCount(count)})',
      ...entered,
    ];
    add(
      l10n.intakeConfirmEntered,
      details.isEmpty && known.isEmpty
          ? l10n.livestockNothingToSend
          : list(details, max: 8),
    );
    add(
      l10n.cropSubmitDate,
      registrySchedule(DateTime.now().toIso8601String()).date,
    );
    return summary;
  }

  /// Whether the form filled this value from registry records.
  bool _fromRegistry(_SentRow each, RegistryIntakeField field) {
    final RegistryIntakeSection section = each.section;
    final bool filled = _isAutofilled(section, each.index, field.key);
    if (!section.isList) {
      return filled ||
          field.readOnly ||
          field.fill == 'registered' ||
          (!_isLivestock && field.key == 'farmer_id');
    }
    if (_isLivestock) {
      // Values copied from an animal of this same form are not registry data.
      return false;
    }
    if (field.fill == 'land' || field.fill == 'registered') {
      return true;
    }
    return _earlierRecordKeys(section, each.row).contains(field.key) ||
        (!_webCrop && filled);
  }

  String _sentValue(_SentRow each, String key) {
    if (!each.payload.containsKey(key)) {
      return '';
    }
    final RegistryIntakeField? field = _fieldByKey(each.section, key);
    if (field == null) {
      return '';
    }
    if (field.picksAnimal || !field.chooses) {
      return _text(each.row[key]);
    }
    final List<RegistryIntakeOption> options = field.options.isNotEmpty
        ? field.options
        : _loadedOptions(field, each.row);
    String label(String value) => _matchOption(options, value)?.label ?? value;
    return field.picksMany
        ? _strings(each.row[key]).map(label).join(', ')
        : label(_text(each.row[key]));
  }
}
