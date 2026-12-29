import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../auth/presentation/session_expired_dialog.dart';
import '../../da/data/da_services.dart';
import '../data/device_location.dart';
import '../domain/crop_intake.dart';
import '../domain/registry_intake.dart';
import '../domain/registry_intake_error.dart';
import 'crop_farmer_pick_page.dart';
import 'report_fields.dart';
import 'report_widgets.dart';

part 'crop_web_rules.dart';
part 'livestock_intake_support.dart';

/// Crop sown intake form rendered from `registry_intake_form`.
class CropRegistryIntakePage extends ConsumerStatefulWidget {
  const CropRegistryIntakePage({
    super.key,
    required this.form,
    required this.farmer,
    this.formName = 'cropsown',
  });

  final CropSownForm form;
  final RegistryFarmer farmer;
  final String formName;

  @override
  ConsumerState<CropRegistryIntakePage> createState() =>
      _CropRegistryIntakePageState();
}

class _CropRegistryIntakePageState
    extends ConsumerState<CropRegistryIntakePage> {
  RegistryIntakeForm? _schema;
  late RegistryFarmer _farmer;
  final Map<String, List<Map<String, Object?>>> _records =
      <String, List<Map<String, Object?>>>{};
  final Map<String, Set<String>> _autofilled = <String, Set<String>>{};
  final Map<String, List<RegistryIntakeOption>> _options =
      <String, List<RegistryIntakeOption>>{};
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Set<String> _expanded = <String>{};
  int _step = 0;
  String? _shownMenu;

  /// Dropdown that opens once its options have loaded.
  String? _pendingMenu;

  String? get _openMenu => _shownMenu;

  /// Also drops a waiting dropdown, so a late load cannot open it again after
  /// a choice was made.
  set _openMenu(String? menuId) {
    _shownMenu = menuId;
    _pendingMenu = null;
  }

  String? _error;
  String? _submitError;
  final Map<String, String> _savedSteps = <String, String>{};
  String _applicationReference = '';
  bool _loading = true;
  bool _busy = false;
  String _submissionId = '';
  String _internalRecordId = '';
  String _daName = '';
  String _daMobile = '';
  List<RegistryIntakeOption> _landOptions = const <RegistryIntakeOption>[];
  String _fayda = '';
  int _farmerDataGeneration = 0;
  final Expando<Set<String>> _manualPlanningEdits = Expando<Set<String>>();

  final _IntakeState _intake = _IntakeState();
  final Map<String, _PlanState> _plans = <String, _PlanState>{};
  final Map<String, Future<void>> _planReads = <String, Future<void>>{};
  final Expando<String> _locationStatus = Expando<String>();
  String _landError = '';

  bool get _isLivestock => widget.formName == 'livestock';

  void _update(VoidCallback change) {
    if (mounted) {
      setState(change);
    }
  }

  void _markManualPlanningEdit(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    String key,
  ) {
    _intake.touched = true;
    final Set<String> edits = _manualPlanningEdits[row] ?? <String>{};
    edits.add(key);
    _manualPlanningEdits[row] = edits;
  }

  bool _wasManuallyEdited(Map<String, Object?> row, String key) {
    return _manualPlanningEdits[row]?.contains(key) ?? false;
  }

  bool get _isCropPlanning =>
      widget.formName == 'cropsown' &&
      (widget.form.stage == 'planning' ||
          (widget.form.stage.isEmpty &&
              (_schema?.description.toLowerCase().contains('planning') ??
                  false)));

  bool _isPlanningLand(
    RegistryIntakeSection section,
    RegistryIntakeField field,
  ) {
    if (!_isCropPlanning || field.key != 'land_id') {
      return false;
    }
    return section.id == 'cropsown_planning_details_section_01' ||
        section.title.toLowerCase().contains('planning');
  }

  @override
  void initState() {
    super.initState();
    _farmer = widget.farmer;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _load();
      }
    });
  }

  @override
  void dispose() {
    _persistDraft();
    for (final TextEditingController controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  DaServicesApi get _api => DaServicesApi(ref.read(apiClientProvider));

  Future<void> _load() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = l10n.cropFormsUnavailable;
        });
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    final String token = account?.token ?? '';
    if (token.isEmpty || accessTokenExpired(token)) {
      setState(() => _loading = false);
      SessionPrompt.show();
      return;
    }
    _intake.owner = account?.email ?? '';
    _daName = account?.fullName ?? '';
    _daMobile = account?.phone ?? '';
    try {
      final ApiResult signedIn = await _api.me();
      if (signedIn.ok) {
        final Map<String, Object?> data = _asMap(signedIn.json?['data']);
        _intake.agent = data;
        final Map<String, Object?> user = _asMap(data['user']);
        final String name = _first(<String>[
          _text(user['full_name']),
          _text(user['name']),
          _text(data['full_name']),
          _text(data['name']),
          _daName,
        ]);
        final String mobile = _first(<String>[
          _text(user['mobile_number']),
          _text(user['mobile']),
          _text(user['mobile_no']),
          _text(data['mobile_number']),
          _text(data['mobile']),
          _daMobile,
        ]);
        if (name.isNotEmpty) {
          _daName = name;
        }
        if (mobile.isNotEmpty) {
          _daMobile = mobile;
        }
      }
      final ApiResult result = await _api.registryIntakeForm(
        formId: widget.form.formId,
        formName: widget.formName,
      );
      if (!mounted) {
        return;
      }
      if (!result.ok && result.status == ApiStatus.unauthorized) {
        setState(() => _loading = false);
        SessionPrompt.show();
        return;
      }
      final RegistryIntakeForm? schema = result.ok
          ? registryIntakeFromResponse(
              result.json,
              clientFormName: widget.formName,
            )
          : null;
      if (schema == null || schema.sections.isEmpty) {
        setState(() {
          _loading = false;
          _error = result.ok
              ? l10n.cropFormsUnavailable
              : describeRegistryIntakeError(result);
        });
        return;
      }
      _schema = schema;
      if (_isCropPlanning || _usesLandPicker) {
        await _loadPlanningFarmerData();
        if (!mounted) {
          return;
        }
      }
      _seedRecords();
      await _openDraft(schema);
      if (!mounted) {
        return;
      }
      await _loadSectionOptions(schema.sections[_step]);
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    } on Object {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = l10n.cropFormsUnavailable;
        });
      }
    }
  }

  Future<void> _loadPlanningFarmerData() async {
    final int generation = ++_farmerDataGeneration;
    final RegistryFarmer farmer = _farmer;
    final String detailsId = farmer.farmerId.isNotEmpty
        ? farmer.farmerId
        : farmer.regId;
    _landOptions = const <RegistryIntakeOption>[];
    _fayda = farmer.foundationalId.trim();
    if (detailsId.isEmpty) {
      return;
    }
    final DaServicesApi api = _api;
    Future<ApiResult?> fetch(Future<ApiResult> Function() call) async {
      try {
        final ApiResult result = await call();
        return result.ok ? result : null;
      } on Object {
        return null;
      }
    }

    String landProblem = '';
    final List<ApiResult?> results = await Future.wait(<Future<ApiResult?>>[
      fetch(() => api.farmerDetails(detailsId)),
      fetch(() async {
        try {
          final ApiResult result = await api.farmerLandDetails(detailsId);
          landProblem = result.ok ? '' : describeRegistryIntakeError(result);
          return result;
        } on Object {
          landProblem = describeRegistryIntakeError(const ApiResult.offline());
          rethrow;
        }
      }),
    ]);
    if (!mounted || generation != _farmerDataGeneration) {
      return;
    }
    _landError = landProblem;
    final Map<String, Object?> details = _asMap(results[0]?.json?['data']);
    final List<Map<String, Object?>> plots = farmerLandRecordsFromResponse(
      results[1]?.json,
    );

    final List<RegistryIntakeOption> options = <RegistryIntakeOption>[];
    final Set<String> seen = <String>{};
    for (final Map<String, Object?> plot in plots) {
      final String landId = _first(<String>[
        for (final String key in _landIdKeys) _scalarText(plot[key]),
      ]);
      if (landId.isEmpty || !seen.add(landId)) {
        continue;
      }
      options.add(
        RegistryIntakeOption(id: landId, label: landId, attributes: plot),
      );
    }
    _landOptions = options;

    if (_fayda.isEmpty) {
      _fayda = _scalarText(details['foundational_id']);
    }
  }

  void _seedRecords() {
    final RegistryIntakeForm schema = _schema!;
    _records.clear();
    _autofilled.clear();
    for (final RegistryIntakeSection section in schema.sections) {
      final Map<String, Object?> row = _blank(section);
      _applyAutofill(section, row, 0);
      if (section.isList && (!_isLivestock || !section.needsRecord)) {
        _records[section.id] = <Map<String, Object?>>[];
        continue;
      }
      _records[section.id] = <Map<String, Object?>>[row];
      _applySeedEffects(section, 0, row);
      if (section.isList) {
        _expanded.add('${section.id}:0');
      }
    }
  }

  void _applySeedEffects(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (_text(row[field.key]).isEmpty) {
        continue;
      }
      _applyFieldEffects(section, index, field, row);
    }
  }

  Map<String, Object?> _blank(RegistryIntakeSection section) {
    return <String, Object?>{
      for (final RegistryIntakeField field in section.fields)
        field.key: field.picksMany ? <String>[] : _defaultValue(field),
    };
  }

  String _defaultValue(RegistryIntakeField field) {
    if (field.defaultValue == 'today') {
      final DateTime now = DateTime.now();
      final String month = now.month.toString().padLeft(2, '0');
      final String day = now.day.toString().padLeft(2, '0');
      return '${now.year.toString().padLeft(4, '0')}-$month-$day';
    }
    return '';
  }

  String _chosenSeason() {
    final RegistryIntakeForm? schema = _schema;
    if (schema == null) {
      return '';
    }
    for (final RegistryIntakeSection section in schema.sections) {
      final List<Map<String, Object?>> rows =
          _records[section.id] ?? const <Map<String, Object?>>[];
      for (final Map<String, Object?> row in rows) {
        final String season = _text(row['production_season']);
        if (season.isNotEmpty) {
          return season;
        }
      }
    }
    return '';
  }

  String _priorLandId({String equalsPath = ''}) {
    final RegistryIntakeForm? schema = _schema;
    if (schema == null) {
      return '';
    }
    if (equalsPath.isNotEmpty) {
      final List<String> parts = equalsPath.split('.');
      final String registerId = parts.isEmpty ? '' : parts.first;
      final String fieldKey = parts.isEmpty ? 'land_id' : parts.last;
      for (final RegistryIntakeSection section in schema.sections) {
        if (section.registerId != registerId) {
          continue;
        }
        for (final Map<String, Object?> row
            in _records[section.id] ?? const <Map<String, Object?>>[]) {
          final String value = _text(row[fieldKey]);
          if (value.isNotEmpty) {
            return value;
          }
        }
      }
    }
    for (final RegistryIntakeSection section in schema.sections) {
      for (final Map<String, Object?> row
          in _records[section.id] ?? const <Map<String, Object?>>[]) {
        for (final String key in <String>['land_id', 'cluster_land_id']) {
          final String value = _text(row[key]);
          if (value.isNotEmpty) {
            return value;
          }
        }
      }
    }
    return '';
  }

  void _applyAutofill(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    int index,
  ) {
    if (_isLivestock) {
      _autofilled['${section.id}:$index'] = <String>{};
      if (!section.isList) {
        _applyLivestockKnown(section, row);
      }
      return;
    }
    if (section.isList) {
      _autofilled['${section.id}:$index'] = <String>{};
      return;
    }
    final Map<String, String> values = <String, String>{
      'farmer_id': _farmer.regId.isNotEmpty ? _farmer.regId : _farmer.farmerId,
      'fayda_id': _fayda,
      'fayda_fan_id': _fayda,
      'surveyor_name': _daName,
      'surveyor_mobile_number': _daMobile,
    };
    final Set<String> filled = <String>{};
    for (final RegistryIntakeField field in section.fields) {
      final String? value = values[field.key];
      if (value == null || value.isEmpty || _formFilled(section, field.key)) {
        continue;
      }
      row[field.key] = value;
      filled.add(field.key);
    }
    _autofilled['${section.id}:$index'] = filled;
  }

  Future<void> _loadSectionOptions(RegistryIntakeSection section) async {
    await Future.wait(<Future<void>>[
      for (final RegistryIntakeField field in section.fields)
        if (field.source != null && !field.source!.dependsOnParent)
          _loadOptions(field, parent: field.source!.parent == 'ET' ? 'ET' : ''),
      if (section.fields.any(
        (RegistryIntakeField field) =>
            field.optionsAttribute.isNotEmpty ||
            field.dueListCode == 'LIVESTOCK_SPECIES',
      ))
        _loadNamedOptions('LIVESTOCK_SPECIES'),
      if (!_isLivestock) _loadLandKebeles(),
    ]);
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      if (!_isLivestock && !_sectionSaved(section)) {
        _fillSeason(section, index, rows[index]);
        _patchLand(section, index, rows[index]);
        await _fillLandArea(section, rows[index]);
      }
      await _resolveAutofill(section, rows[index]);
    }
    if (mounted && _isLivestock) {
      _deriveLivestock(section);
    }
  }

  Future<void> _loadNamedOptions(String fieldName) async {
    final String key = 'attribute|$fieldName|';
    if (_options.containsKey(key)) {
      return;
    }
    final ApiResult result = await _api.cropMasterData(
      dataType: 'attribute',
      fieldName: fieldName,
    );
    if (!result.ok) {
      _options[key] = const <RegistryIntakeOption>[];
      return;
    }
    _options[key] = <RegistryIntakeOption>[
      for (final MasterValue row in masterDataFromResponse(result.json))
        RegistryIntakeOption(
          id: row.code.isNotEmpty ? row.code : row.id,
          label: row.name,
          attributes: row.attributes,
        ),
    ];
  }

  Future<void> _loadOptions(
    RegistryIntakeField field, {
    required String parent,
  }) async {
    final RegistryIntakeSource? source = field.source;
    if (source == null) {
      return;
    }
    if (source.dependsOnParent && parent.isEmpty) {
      _options[_optionKey(field, parent)] = const <RegistryIntakeOption>[];
      return;
    }
    final String key = _optionKey(field, parent);
    if (_options.containsKey(key)) {
      return;
    }
    final ApiResult result = await _api.cropMasterData(
      dataType: source.dataType,
      fieldName: source.fieldName,
      parent: source.dataType == 'geo' ? parent : '',
    );
    if (!result.ok) {
      _options[key] = const <RegistryIntakeOption>[];
      return;
    }
    _options[key] = <RegistryIntakeOption>[
      for (final MasterValue row in masterDataFromResponse(result.json))
        RegistryIntakeOption(
          id: row.code.isNotEmpty ? row.code : row.id,
          label: row.name,
          attributes: row.attributes,
        ),
    ];
  }

  Future<void> _resolveAutofill(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) async {
    for (final RegistryIntakeField field in section.fields) {
      if (!field.chooses || field.source == null) {
        continue;
      }
      await _resolveChoice(section, field, row);
    }
  }

  Future<void> _resolveChoice(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    final RegistryIntakeSource? source = field.source;
    if (source == null) {
      return;
    }
    final String current = _text(row[field.key]);
    if (current.isEmpty) {
      return;
    }
    if (source.dependsOnParent) {
      final RegistryIntakeField? parent = _fieldByKey(section, field.parentKey);
      if (parent != null) {
        await _resolveChoice(section, parent, row);
      }
      final String parentId = _text(row[field.parentKey]);
      if (parentId.isEmpty) {
        return;
      }
      await _loadOptions(field, parent: parentId);
    }
    final RegistryIntakeOption? match = _matchOption(
      _optionsFor(field, row),
      current,
    );
    if (match != null && match.id != current) {
      row[field.key] = match.id;
    }
  }

  bool _fieldVisible(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (!_isLivestock) {
      return field.shownIn(row, spellings: _spellings(section, row));
    }
    if (!field.visibleIn(row, hideUntilShown: true)) {
      return false;
    }
    for (final RegistryIntakeCondition rule in field.visibilityRules) {
      if (rule.action != 'show') {
        continue;
      }
      final RegistryIntakeField? controller = _fieldByKey(section, rule.field);
      if (controller == null || identical(controller, field)) {
        continue;
      }
      if (_hiddenHelper(controller)) {
        continue;
      }
      if (!_fieldVisible(section, controller, row)) {
        return false;
      }
    }
    return true;
  }

  bool _hiddenHelper(RegistryIntakeField field) {
    if (field.visibilityRules.isEmpty) {
      return false;
    }
    for (final RegistryIntakeCondition rule in field.visibilityRules) {
      if (rule.field != field.key) {
        return false;
      }
    }
    return true;
  }

  RegistryIntakeField? _fieldByKey(RegistryIntakeSection section, String key) {
    for (final RegistryIntakeField field in section.fields) {
      if (field.key == key) {
        return field;
      }
    }
    return null;
  }

  String _optionKey(RegistryIntakeField field, String parent) {
    final RegistryIntakeSource source = field.source!;
    return '${source.dataType}|${source.fieldName}|$parent';
  }

  List<RegistryIntakeOption> _optionsFor(
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.picksAnimal) {
      return _animalOptions(field, row);
    }
    final List<RegistryIntakeOption> loaded = field.options.isNotEmpty
        ? field.options
        : _loadedOptions(field, row);
    return <RegistryIntakeOption>[
      for (final RegistryIntakeOption option in loaded)
        if (_optionAllowed(field, row, option)) option,
    ];
  }

  List<RegistryIntakeOption> _loadedOptions(
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final RegistryIntakeSource? source = field.source;
    if (source == null) {
      return const <RegistryIntakeOption>[];
    }
    final String parent = source.dependsOnParent
        ? _text(row[field.parentKey])
        : (source.parent == 'ET' ? 'ET' : '');
    return _options[_optionKey(field, parent)] ??
        const <RegistryIntakeOption>[];
  }

  bool _optionAllowed(
    RegistryIntakeField field,
    Map<String, Object?> row,
    RegistryIntakeOption option,
  ) {
    if (field.hideValues.contains(option.id)) {
      return false;
    }
    if ((_isLivestock || field.filterLenient) && field.filterField.isNotEmpty) {
      if (!_filterAllows(field, row, option)) {
        return false;
      }
    } else if (field.filterField.isNotEmpty) {
      final String wanted = _text(row[field.filterField]);
      if (wanted.isEmpty) {
        return false;
      }
      final Object? attribute = option.attributes[field.filterAttribute];
      final String actual = attribute?.toString() ?? '';
      if (actual.isEmpty) {
        return field.filterFallback == 'unattributed';
      }
      if (actual != wanted) {
        return false;
      }
    }
    final List<String> allowed = _allowedOptionIds(field, row);
    if (allowed.isNotEmpty && !allowed.contains(option.id)) {
      return false;
    }
    return true;
  }

  List<String> _allowedOptionIds(
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.optionsByValue.isEmpty && field.optionsDefault.isEmpty) {
      return const <String>[];
    }
    if (field.optionsField.isEmpty || field.optionsAttribute.isEmpty) {
      return field.optionsDefault;
    }
    final String selected = _text(row[field.optionsField]);
    final RegistryIntakeOption? source = _matchOption(
      _speciesOptions(),
      selected,
    );
    final Object? flag = source?.attributes[field.optionsAttribute];
    if (flag == null) {
      return field.optionsDefault;
    }
    return field.optionsByValue[flag.toString()] ?? field.optionsDefault;
  }

  List<RegistryIntakeOption> _speciesOptions() {
    return _options['attribute|LIVESTOCK_SPECIES|'] ??
        const <RegistryIntakeOption>[];
  }

  List<RegistryIntakeOption> _animalOptions(
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final RegistryIntakeSection? source = _animalSection(field);
    final List<Map<String, Object?>> animals =
        _records[source?.id ?? field.pickerSectionId] ??
        const <Map<String, Object?>>[];
    final List<RegistryIntakeOption> options = <RegistryIntakeOption>[];
    final Set<String> seen = <String>{};
    for (final Map<String, Object?> animal in animals) {
      if (!_animalAllowed(field, row, animal)) {
        continue;
      }
      final String id = _isLivestock && source != null
          ? _visibleAnimalId(source, animal, field.pickerMatchField)
          : _animalId(animal, field.pickerMatchField);
      if (id.isEmpty || !seen.add(id)) {
        continue;
      }
      options.add(
        RegistryIntakeOption(
          id: id,
          label: _isLivestock && source != null
              ? _animalLabel(source, field, animal, id)
              : id,
          attributes: <String, Object?>{
            for (final MapEntry<String, Object?> entry in animal.entries)
              entry.key: entry.value,
          },
        ),
      );
    }
    return options;
  }

  String _animalId(Map<String, Object?> animal, String matchField) {
    final String matched = _text(animal[matchField]);
    if (matched.isNotEmpty) {
      return matched;
    }
    return _text(animal['secondary_identifier']);
  }

  bool _animalAllowed(
    RegistryIntakeField field,
    Map<String, Object?> row,
    Map<String, Object?> animal,
  ) {
    for (final RegistryIntakeOptionFilter filter in field.optionFilters) {
      if (filter.whenField.isNotEmpty) {
        final bool when = conditionMet(
          row,
          RegistryIntakeCondition(
            field: filter.whenField,
            operator: filter.whenOperator,
            value: filter.whenValue,
            action: 'show',
          ),
        );
        if (!when) {
          continue;
        }
      }
      final bool matches = conditionMet(
        animal,
        RegistryIntakeCondition(
          field: filter.field,
          operator: filter.operator,
          value: filter.value,
          action: 'show',
        ),
      );
      if (!matches) {
        return false;
      }
    }
    return true;
  }

  RegistryIntakeOption? _matchOption(
    List<RegistryIntakeOption> options,
    String value,
  ) {
    final String key = value.trim().toLowerCase();
    for (final RegistryIntakeOption option in options) {
      if (option.id.toLowerCase() == key || option.label.toLowerCase() == key) {
        return option;
      }
    }
    return null;
  }

  String _planningLandOptionLabel(RegistryIntakeOption option) {
    return <String>[
      '${AppLocalizations.of(context).cropLandId} ${option.id}',
      _landTenure(option),
      _landKebele(option),
    ].where((String part) => part.isNotEmpty).join(' · ');
  }

  String _planningLandLabel(
    Map<String, Object?> row,
    RegistryIntakeField field,
  ) {
    final String value = _text(row[field.key]);
    final RegistryIntakeOption? option = _landOption(value);
    return option == null ? value : _planningLandOptionLabel(option);
  }

  String _labelFor(RegistryIntakeField field, Map<String, Object?> row) {
    if (field.picksMany) {
      final List<String> ids = _strings(row[field.key]);
      final List<RegistryIntakeOption> options = _optionsFor(field, row);
      return ids
          .map((String id) => _matchOption(options, id)?.label ?? id)
          .join(', ');
    }
    final String value = _text(row[field.key]);
    if (value.isEmpty) {
      return '';
    }
    return _matchOption(_optionsFor(field, row), value)?.label ?? value;
  }

  bool _isAutofilled(RegistryIntakeSection section, int index, String key) {
    return _autofilled['${section.id}:$index']?.contains(key) ?? false;
  }

  TextEditingController _controller(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final String id = '${section.id}:$index:${field.key}';
    final String value = _text(row[field.key]);
    final TextEditingController? existing = _controllers[id];
    if (existing != null) {
      if (existing.text != value && !existing.selection.isValid) {
        existing.text = value;
      }
      return existing;
    }
    final TextEditingController created = TextEditingController(text: value);
    _controllers[id] = created;
    return created;
  }

  Future<void> _changeFarmer() async {
    if (_busy) {
      return;
    }
    final RegistryFarmer? chosen = await Navigator.of(context)
        .push<RegistryFarmer>(
          MaterialPageRoute<RegistryFarmer>(
            builder: (_) => const CropFarmerPickPage(),
          ),
        );
    if (chosen == null || !mounted) {
      return;
    }
    _persistDraft();
    _intake.reset();
    setState(() {
      _farmer = chosen;
      _landOptions = const <RegistryIntakeOption>[];
      _fayda = '';
      _plans.clear();
      _planReads.clear();
      _openMenu = null;
      _loading = true;
    });
    if (_isCropPlanning || _usesLandPicker) {
      await _loadPlanningFarmerData();
      if (!mounted) {
        return;
      }
    }
    final RegistryIntakeForm? schema = _schema;
    setState(() {
      _submissionId = '';
      _internalRecordId = '';
      _savedSteps.clear();
      _applicationReference = '';
      _step = 0;
      _error = null;
      for (final TextEditingController controller in _controllers.values) {
        controller.dispose();
      }
      _controllers.clear();
      _expanded.clear();
      if (schema == null) {
        _loading = false;
      } else {
        _seedRecords();
      }
    });
    if (schema == null) {
      return;
    }
    await _openDraft(schema);
    if (!mounted) {
      return;
    }
    await _loadSectionOptions(schema.sections[_step]);
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  void _startOver() {
    if (_busy) {
      return;
    }
    _clearDraft();
    Navigator.of(context).pop('startOver');
  }

  Future<void> _previous() async {
    if (_step == 0 || _busy) {
      return;
    }
    setState(() {
      _step -= 1;
      _openMenu = null;
      _error = null;
    });
  }

  Future<void> _saveNext() async {
    final RegistryIntakeForm? schema = _schema;
    if (schema == null || _busy) {
      return;
    }
    await _nextStep(schema);
  }

  Future<bool> _post(
    RegistryIntakeSection section,
    List<Map<String, Object?>> payload,
  ) async {
    final RegistryIntakeForm schema = _schema!;
    final ApiResult result = await _api.saveRegistryIntakeSection(
      <String, Object?>{
        'form_name': schema.formName,
        'form_id': schema.formId,
        'submission_id': _submissionId.isEmpty ? null : _submissionId,
        'section_id': section.id,
        'section_register_id': section.registerId,
        'section_payload': payload,
      },
    );
    if (!mounted) {
      return false;
    }
    if (!result.ok && result.status == ApiStatus.unauthorized) {
      setState(() => _busy = false);
      SessionPrompt.show();
      return false;
    }
    if (!result.ok) {
      final int index = schema.sections.indexWhere(
        (RegistryIntakeSection item) => item.id == section.id,
      );
      _showSubmitError(
        IntakeSubmitError(
          result,
          step: section.title,
          saved: _savedSteps.length,
        ),
        step: index >= 0 ? index : null,
      );
      return false;
    }
    _savedSteps[section.id] = jsonEncode(payload);
    _rememberReference(result);
    final RegistryIntakeSave saved = registryIntakeSaveFromResponse(
      result.json,
    );
    if (saved.submissionId.isNotEmpty) {
      _submissionId = saved.submissionId;
    }
    final Object? payloads = _asMap(result.json?['data'])['section_payloads'];
    final String main = _mainRegister(schema);
    for (final Object? item in payloads is List ? payloads : <Object?>[]) {
      final Map<String, Object?> entry = _asMap(item);
      final Object? records = entry['records'];
      if (_text(entry['section_register_id']) != main || records is! List) {
        continue;
      }
      for (final Object? record in records) {
        final String id = _text(_asMap(record)['internal_record_id']);
        if (id.isNotEmpty) {
          _internalRecordId = id;
          break;
        }
      }
    }
    if (saved.internalRecordId.isNotEmpty && _internalRecordId.isEmpty) {
      _internalRecordId = saved.internalRecordId;
    }
    _persistDraft();
    return true;
  }

  void _showSubmitError(IntakeSubmitError error, {int? step}) {
    final String text = describeIntakeSubmitError(error);
    setState(() {
      _busy = false;
      _openMenu = null;
      _error = text;
      _submitError = text;
      if (step != null) {
        _step = step;
      }
    });
  }

  void _rememberReference(ApiResult result) {
    final String reference = _text(
      _asMap(result.json?['data'])['application_reference'],
    );
    if (reference.isNotEmpty) {
      _applicationReference = reference;
    }
  }

  Map<String, Object?> _payloadRow(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    final Map<String, Object?> payload = <String, Object?>{};
    for (final RegistryIntakeField field in section.fields) {
      if (_isLivestock && !_livestockSends(section, field)) {
        continue;
      }
      if (field.picksLocation ||
          (_webCrop && field.readOnly && field.fill.isEmpty)) {
        continue;
      }
      if (!_fieldVisible(section, field, row) ||
          (field.readOnly && _text(row[field.key]).isEmpty)) {
        continue;
      }
      final Object? encoded = _encode(field, row[field.key]);
      if (encoded == null) {
        continue;
      }
      payload[field.key] = encoded;
    }
    if (_isLivestock && _geoLocationSection(section)) {
      _livestockGeoPayload(section, row, payload);
    } else if (_geoLocationSection(section)) {
      final Map<String, Object?>? hierarchy = _geoHierarchy(section, row);
      payload.remove('region');
      payload.remove('zone');
      payload.remove('woreda');
      payload.remove('kebele');
      if (hierarchy != null) {
        payload['geo_lowest_level_value_id'] =
            hierarchy['lowest_level_value_id'];
        payload['geo_code_hierarchy_json'] = hierarchy;
      }
    }
    // Rows of a list keep the text the web sends.
    for (final String key in <String>[
      if (!_webCrop || !section.isList) ...<String>['latitude', 'longitude'],
    ]) {
      final Object? value = payload[key];
      if (value is String) {
        payload[key] = num.tryParse(value) ?? value;
      }
    }
    return payload;
  }

  bool _geoLocationSection(RegistryIntakeSection section) {
    if (section.isList) {
      return false;
    }
    return section.fields.any(
      (RegistryIntakeField field) =>
          field.key == 'region' && field.source?.dataType == 'geo',
    );
  }

  Map<String, Object?>? _geoHierarchy(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    const List<(String, String, String)> levels = <(String, String, String)>[
      ('region', 'l1', 'region'),
      ('zone', 'l2', 'zone'),
      ('woreda', 'l3', 'woreda'),
      ('kebele', 'l4', 'kebele'),
    ];
    final List<Map<String, Object?>> hierarchy = <Map<String, Object?>>[];
    String lowest = '';
    for (final (String key, String levelId, String mnemonic) in levels) {
      final String id = _text(row[key]);
      if (id.isEmpty) {
        continue;
      }
      final RegistryIntakeField? field = _fieldByKey(section, key);
      final String label = field == null
          ? id
          : (_matchOption(_optionsFor(field, row), id)?.label ?? id);
      hierarchy.add(<String, Object?>{
        'level': mnemonic,
        'level_id': levelId,
        'level_mnemonic': mnemonic,
        'level_value_id': id,
        'level_value_mnemonic': label,
      });
      lowest = id;
    }
    if (lowest.isEmpty) {
      return null;
    }
    return <String, Object?>{
      'hierarchy': hierarchy,
      'lowest_level_value_id': lowest,
    };
  }

  Object? _encode(RegistryIntakeField field, Object? value) {
    if (field.picksMany) {
      final List<String> ids = _strings(value);
      return ids.isEmpty ? null : ids;
    }
    if (field.options.isNotEmpty) {
      final String text = _text(value);
      if (text.isEmpty) {
        return null;
      }
      for (final RegistryIntakeOption option in field.options) {
        if (option.id == text) {
          return option.raw ?? text;
        }
      }
      return text;
    }
    if (field.numeric) {
      final String text = _text(value);
      if (text.isEmpty) {
        return null;
      }
      return num.tryParse(text.replaceAll(',', '')) ?? text;
    }
    final String text = _text(value);
    return text.isEmpty ? null : text;
  }

  RegExp? _pattern(String source) {
    try {
      return RegExp(source);
    } on FormatException {
      return null;
    }
  }

  Future<void> _confirm(RegistryIntakeForm schema) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? submit = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            _isLivestock
                ? l10n.livestockSubmitTitle(_farmer.name)
                : l10n.cropSurveySubmitTitle(_farmer.name),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(l10n.cropSubmitBody),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Column(
                      children: <Widget>[
                        _confirmRow(
                          l10n.cropFarmerLabel,
                          '${_farmer.name} — ${_farmer.regId}',
                        ),
                        for (final RegistryIntakeSection section
                            in schema.sections)
                          _confirmRow(
                            section.title,
                            _sectionCountLabel(section, l10n),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onFilled,
              ),
              child: Text('${l10n.cropConfirmSubmit} →'),
            ),
          ],
        );
      },
    );
    if (submit != true || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    if (!await _sendSections(schema)) {
      return;
    }
    final Future<ApiResult> finalizing = _api.finalizeRegistryIntake(
      <String, Object?>{
        'form_name': _schema?.formName ?? widget.formName,
        'form_id': widget.form.formId,
        'submission_id': _submissionId,
      },
    );
    final ApiResult result = await finalizing.catchError(
      (Object _) => const ApiResult.offline(),
    );
    if (!mounted) {
      return;
    }
    if (!result.ok && result.status == ApiStatus.unauthorized) {
      setState(() => _busy = false);
      SessionPrompt.show();
      return;
    }
    if (!result.ok) {
      _showSubmitError(
        IntakeSubmitError(result, step: null, saved: _savedSteps.length),
      );
      return;
    }
    _clearDraft();
    _rememberReference(result);
    setState(() => _busy = false);
    await _showSubmitted();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Widget _confirmRow(String label, String value) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.buttonBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: AppText.listSubtitle.copyWith(color: AppColors.body),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppText.listTitle.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _sectionCountLabel(
    RegistryIntakeSection section,
    AppLocalizations l10n,
  ) {
    final int count = _sectionPayload(section).length;
    if (count == 0) {
      return l10n.livestockNothingToSend;
    }
    return l10n.cropRecordCount(count);
  }

  Future<void> _pickDate(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime last = field.dateConstraint == 'past-only'
        ? now
        : DateTime(now.year + 5);
    DateTime? minimum = DateTime.tryParse(field.minDate);
    final String earlierKey = registryEffectiveNotBeforeField(
      field,
      section.fields,
    );
    if (earlierKey.isNotEmpty) {
      final String earlier = _text(row[earlierKey]);
      final DateTime? parsed = DateTime.tryParse(earlier);
      if (parsed != null) {
        minimum = minimum == null || parsed.isAfter(minimum) ? parsed : minimum;
      }
    }
    final DateTime first = minimum != null && !minimum.isAfter(last)
        ? minimum
        : DateTime(1900);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now.isAfter(last)
          ? last
          : (now.isBefore(first) ? first : now),
      firstDate: first,
      lastDate: last,
    );
    if (picked == null || !mounted) {
      return;
    }
    final String value =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      row[field.key] = value;
      _markManualPlanningEdit(section, row, field.key);
      _clearFieldError(section, index, field.key);
      _refreshDateOrder(section, index, row);
      _autofilled['${section.id}:$index']?.remove(field.key);
      _controller(section, index, field, row).text = value;
      _applyFieldEffects(section, index, field, row);
    });
  }

  void _clearDate(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    setState(() {
      row[field.key] = _defaultValue(field);
      _markManualPlanningEdit(section, row, field.key);
      _autofilled['${section.id}:$index']?.remove(field.key);
      _clearFieldError(section, index, field.key);
      _refreshDateOrder(section, index, row);
      _controller(section, index, field, row).text = _text(row[field.key]);
    });
  }

  void _applyFieldEffects(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (field.copyColumn.isNotEmpty && field.copyAttributes.isNotEmpty) {
      final RegistryIntakeOption? option = _matchOption(
        _optionsFor(field, row),
        _text(row[field.key]),
      );
      row[field.copyColumn] = registryCopiedAttributes(
        option?.attributes ?? const <String, Object?>{},
        field.copyAttributes,
      );
    }
    if (field.picksAnimal) {
      final RegistryIntakeOption? animal = _matchOption(
        _animalOptions(field, row),
        _text(row[field.key]),
      );
      for (final MapEntry<String, String> entry
          in field.pickerAutofill.entries) {
        final String value = _text(animal?.attributes[entry.value]);
        row[entry.key] = value;
        final RegistryIntakeField? target = _fieldByKey(section, entry.key);
        if (target != null) {
          _controller(section, index, target, row).text = value;
        }
        if (value.isNotEmpty) {
          _autofilled
              .putIfAbsent('${section.id}:$index', () => <String>{})
              .add(entry.key);
        }
        if (_isLivestock && target != null) {
          _dropIncompatible(section, index, row);
          for (final RegistryIntakeField other in section.fields) {
            if (other.dueOptionsField == target.key &&
                _text(row[other.key]).isEmpty) {
              _fillDueDate(section, index, other, row);
            }
          }
        }
      }
    }
    for (final RegistryIntakeField other in section.fields) {
      if (other.computesAge && other.ageFrom == field.key) {
        final String age = registryAgeFromDate(_text(row[other.ageFrom]));
        row[other.key] = age;
        _controller(section, index, other, row).text = age;
      }
      if (other.dueBaseField == field.key ||
          other.dueOptionsField == field.key) {
        if (_isLivestock && _text(row[other.key]).isNotEmpty) {
          continue;
        }
        _fillDueDate(section, index, other, row);
      }
    }
  }

  void _fillDueDate(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final String base = _text(row[field.dueBaseField]);
    final String selected = _text(row[field.dueOptionsField]);
    if (base.isEmpty || selected.isEmpty || field.dueDaysKey.isEmpty) {
      return;
    }
    final RegistryIntakeField? source = _fieldByKey(
      section,
      field.dueOptionsField,
    );
    final List<RegistryIntakeOption> options = source == null
        ? _options['attribute|${field.dueListCode}|'] ??
              const <RegistryIntakeOption>[]
        : _loadedOptions(source, row);
    final RegistryIntakeOption? match = _matchOption(options, selected);
    final int? days = int.tryParse(
      match?.attributes[field.dueDaysKey]?.toString() ?? '',
    );
    if (days == null || (_isLivestock && days <= 0)) {
      return;
    }
    final String due = registryDateAfter(base, days);
    if (due.isEmpty) {
      return;
    }
    row[field.key] = due;
    _controller(section, index, field, row).text = due;
    _autofilled
        .putIfAbsent('${section.id}:$index', () => <String>{})
        .add(field.key);
  }

  Future<void> _toggleMenu(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    final String menuId = '${section.id}:$index:${field.key}';
    if (_openMenu == menuId) {
      setState(() => _openMenu = null);
      return;
    }
    if (_pendingMenu == menuId) {
      return;
    }
    _pendingMenu = menuId;
    try {
      if (_picksLand(section, field) && _landOptions.isEmpty) {
        await _loadPlanningFarmerData();
        await _loadLandKebeles();
      }
      if (field.source?.dependsOnParent == true) {
        final String parent = _text(row[field.parentKey]);
        await _loadOptions(field, parent: parent);
      }
    } on Object {
      if (_pendingMenu == menuId) {
        _pendingMenu = null;
      }
      rethrow;
    }
    if (!mounted || _pendingMenu != menuId) {
      return;
    }
    setState(() => _openMenu = menuId);
  }

  Future<void> _select(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
    String id,
  ) async {
    if (_picksLand(section, field)) {
      await _selectLand(section, index, field, row, id);
      return;
    }
    if (!_isLivestock && !field.picksMany && _text(row[field.key]) == id) {
      setState(() => _openMenu = null);
      return;
    }
    setState(() {
      if (field.picksMany) {
        final List<String> current = _strings(row[field.key]);
        final List<RegistryIntakeOption> options = _optionsFor(field, row);
        final int before = current.length;
        current.removeWhere(
          (String each) => (_matchOption(options, each)?.id ?? each) == id,
        );
        if (current.length == before) {
          current.add(id);
        }
        row[field.key] = current;
      } else {
        row[field.key] = id;
      }
      // Crop Sown closes after every choice, also where several can be made;
      // web keeps those lists open.
      if (!_isLivestock || !field.picksMany) {
        _openMenu = null;
      }
      _markManualPlanningEdit(section, row, field.key);
      _clearFieldError(section, index, field.key);
      _autofilled['${section.id}:$index']?.remove(field.key);
      _clearDependents(section, index, field, row);
      _applyFieldEffects(section, index, field, row);
      if (!_isLivestock) {
        if (field.earlierStages.isNotEmpty) {
          _resetEarlierRecord(section, index, field, row);
        }
        _dropIncompatible(section, index, row);
      }
    });
    for (final RegistryIntakeField child in section.fields) {
      if (child.parentKey == field.key) {
        await _loadOptions(child, parent: id);
      }
    }
    if (_isLivestock && mounted) {
      _changeLivestockSelection(section, row);
    }
    if (mounted) {
      setState(() {
        if (!_isLivestock && _text(row[field.key]) == id) {
          _applyCropFill(section, index, field, row);
          _applySeasonDates(section, index, field, row, replace: true);
        }
      });
    }
  }

  void _setPlanningValue(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
    String key,
    Object? value,
  ) {
    if (_formFilled(section, key)) {
      return;
    }
    row[key] = value;
    final Set<String> filled = _autofilled.putIfAbsent(
      '${section.id}:$index',
      () => <String>{},
    );
    if (_text(value).isNotEmpty) {
      filled.add(key);
    } else {
      filled.remove(key);
    }
    final TextEditingController? controller =
        _controllers['${section.id}:$index:$key'];
    if (controller != null) {
      controller.text = _text(value);
    }
  }

  void _clearDependents(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField child in section.fields) {
      if (child.parentKey != field.key) {
        continue;
      }
      row[child.key] = child.picksMany ? <String>[] : '';
      _autofilled['${section.id}:$index']?.remove(child.key);
      _clearDependents(section, index, child, row);
    }
  }

  Future<void> _addRecord(RegistryIntakeSection section) async {
    final List<Map<String, Object?>> rows = _records[section.id]!;
    final Map<String, Object?> row = _blank(section);
    _applyAutofill(section, row, rows.length);
    if (!_isLivestock) {
      _carryEarlier(section, rows.length, row);
      _fillSeason(section, rows.length, row);
      _patchLand(section, rows.length, row);
    }
    _applySeedEffects(section, rows.length, row);
    await _resolveAutofill(section, row);
    if (!mounted) {
      return;
    }
    setState(() {
      rows.add(row);
      _intake.touched = true;
      _intake.errors.remove(section.id);
      _expanded
        ..clear()
        ..add('${section.id}:${rows.length - 1}');
    });
    if (_isLivestock) {
      _deriveLivestock(section);
    }
  }

  void _removeRecord(RegistryIntakeSection section, int index) {
    final List<Map<String, Object?>> rows = _records[section.id]!;
    if (_isLivestock && rows.length <= 1 && section.needsRecord) {
      return;
    }
    if (!_sectionSaved(section)) {
      _dropRecord(section, index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RegistryIntakeForm? schema = _schema;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: widget.formName == 'livestock'
                ? l10n.livestockReportTitle
                : l10n.cropFarmerLabel,
            spoken: schema?.description ?? widget.form.label,
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : schema == null
                ? Center(child: Text(_error ?? l10n.cropFormsUnavailable))
                : Column(
                    children: <Widget>[
                      if (schema.description.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              schema.description,
                              style: AppText.listSubtitle,
                            ),
                          ),
                        ),
                      Expanded(child: _body(schema, l10n)),
                      if (_error != null && _error == _submitError)
                        _submitErrorBanner()
                      else if (_error != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _error!,
                              key: const Key('livestock-intake-error'),
                              style: AppText.listSubtitle.copyWith(
                                color: AppColors.priceDown,
                              ),
                            ),
                          ),
                        ),
                      _footer(l10n),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _submitErrorBanner() {
    final String survey = _isLivestock
        ? 'Livestock Survey'
        : 'Crop Sown Survey';
    return Padding(
      key: const Key('registry-intake-submit-error'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: AppColors.priceDown),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.3,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '$survey not submitted',
                          style: AppText.listTitle.copyWith(
                            fontSize: 14,
                            color: AppColors.priceDown,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _error!,
                          key: const Key('livestock-intake-error'),
                          style: AppText.listSubtitle.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _error = null),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(RegistryIntakeForm schema, AppLocalizations l10n) {
    final RegistryIntakeSection section = schema.sections[_step];
    return ListView(
      key: ValueKey<String>('intake-section-${section.id}-$_step'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: <Widget>[
        _farmerCard(l10n),
        const SizedBox(height: 12),
        if (_intake.restored) ...<Widget>[
          _draftNotice(),
          const SizedBox(height: 12),
        ],
        _tabs(schema),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: reportCardDecoration(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${_step + 1}. ${section.title}',
                  style: AppText.listTitle.copyWith(fontSize: 16),
                ),
                if (_sectionSaved(section)) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    'Already saved on the draft: it cannot change now. '
                    'Use Start over to begin again.',
                    key: const Key('livestock-saved-step'),
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  ),
                ],
                const SizedBox(height: 12),
                if (section.isList)
                  ..._listSection(section, l10n)
                else
                  ..._fields(section, 0, sectionFields: section.fields),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _farmerCard(AppLocalizations l10n) {
    final String name = _farmer.name.isEmpty ? _farmer.regId : _farmer.name;
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: Text(
                        _farmer.initials,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.onFilled,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        style: AppText.listTitle.copyWith(fontSize: 16),
                      ),
                      Text(
                        _farmer.regId,
                        style: AppText.listSubtitle.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: _HeaderButton(
                    label: l10n.changeAction,
                    onPressed: _changeFarmer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HeaderButton(
                    label: l10n.cropStartOver,
                    onPressed: _startOver,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs(RegistryIntakeForm schema) {
    return _IntakeTabs(
      selected: _step,
      children: <Widget>[
        for (int index = 0; index < schema.sections.length; index++)
          _tab(schema.sections[index], index),
      ],
    );
  }

  Widget _tab(RegistryIntakeSection section, int index) {
    final bool active = index == _step;
    final int count = _isLivestock
        ? _livestockCount(section)
        : (_records[section.id] ?? const <Map<String, Object?>>[]).length;
    return GestureDetector(
      onTap: index < _step && !_busy
          ? () => setState(() {
              _step = index;
              _openMenu = null;
            })
          : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: active ? AppColors.greenBackground : AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.buttonBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: <Widget>[
              Text(
                section.title,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  color: active ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              if (section.isList) ...<Widget>[
                const SizedBox(width: 6),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : AppColors.greenBackground,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      '$count',
                      style: AppText.listSubtitle.copyWith(
                        color: active ? AppColors.onFilled : AppColors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _listSection(
    RegistryIntakeSection section,
    AppLocalizations l10n,
  ) {
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? <Map<String, Object?>>[];
    return <Widget>[
      if (rows.isEmpty) _emptyList(),
      for (int index = 0; index < rows.length; index++) ...<Widget>[
        _recordCard(section, index, rows[index], l10n),
        const SizedBox(height: 12),
      ],
      if (_intake.errors[section.id] != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _errorText(section.id, _intake.errors[section.id]!),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _sectionSaved(section) ? null : () => _addRecord(section),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.primary),
          ),
          icon: const Icon(Icons.add),
          label: Text(
            section.addLabel.isEmpty
                ? (section.title.toLowerCase().contains('cluster')
                      ? l10n.cropAddCluster
                      : l10n.cropAddCultivation)
                : section.addLabel,
          ),
        ),
      ),
    ];
  }

  Widget _recordCard(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
    AppLocalizations l10n,
  ) {
    final bool open = _expanded.contains('${section.id}:$index');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  '#${index + 1}',
                  style: AppText.listTitle.copyWith(color: AppColors.primary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${section.title} ${index + 1}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                ),
                if (!_sectionSaved(section))
                  GestureDetector(
                    onTap: () => _removeRecord(section, index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Text(
                        l10n.cropRemove,
                        style: AppText.listTitle.copyWith(
                          color: AppColors.priceDown,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      final String id = '${section.id}:$index';
                      if (open) {
                        _expanded.remove(id);
                      } else {
                        _expanded.add(id);
                      }
                    });
                  },
                  icon: Icon(
                    open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  ),
                ),
              ],
            ),
            if (open) ..._fields(section, index, sectionFields: section.fields),
          ],
        ),
      ),
    );
  }

  List<Widget> _fields(
    RegistryIntakeSection section,
    int index, {
    required List<RegistryIntakeField> sectionFields,
  }) {
    final Map<String, Object?> row = _records[section.id]![index];
    final List<RegistryIntakeField> visible = <RegistryIntakeField>[
      for (final RegistryIntakeField field in sectionFields)
        if (_fieldVisible(section, field, row)) field,
    ];
    if (_isLivestock) {
      return _livestockFields(section, index, row, visible);
    }
    final List<Widget> children = <Widget>[];
    for (final RegistryIntakeField field in visible) {
      final String errorKey = _errorKey(section, index, field.key);
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _field(section, index, field, row),
              if (_intake.errors[errorKey] != null)
                _errorText(errorKey, _intake.errors[errorKey]!),
            ],
          ),
        ),
      );
    }
    return children;
  }

  Widget _field(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    final bool auto = _isAutofilled(section, index, field.key);
    if (!_isLivestock) {
      final Widget? own = _cropField(section, index, field, row);
      if (own != null) {
        return own;
      }
    }
    final bool required = _fieldRequired(section, field, row);
    if (_isLivestock &&
        (field.readOnly ||
            field.computesAge ||
            _sectionSaved(section) ||
            (!section.isList &&
                field.key != 'farmer_id' &&
                _intake.locked.contains(field.key)))) {
      final String shown = _livestockShownValue(section, field, row);
      return ReportFieldLabel(
        label: field.label,
        required: !field.readOnly && !field.computesAge && required,
        child: ReportFieldBox(
          text: shown,
          hint: AppLocalizations.of(context).cropFilledByForm,
          autofilled: shown.isNotEmpty,
          readOnly: true,
        ),
      );
    }
    if (field.chooses || field.options.isNotEmpty) {
      final String menuId = '${section.id}:$index:${field.key}';
      final List<RegistryIntakeOption> options = _optionsFor(field, row);
      final bool ticks = !_isLivestock && field.picksMany;
      return ReportFieldLabel(
        label: field.label,
        required: required,
        child: AppSelectMenu(
          label: '',
          hint: !_isLivestock
              ? _cropHint(field)
              : field.placeholder.isEmpty
              ? AppLocalizations.of(context).cropSelectNamed(field.label)
              : field.placeholder,
          value: _labelFor(field, row),
          open: _openMenu == menuId,
          options: <AppSelectOption>[
            if (!_isLivestock && !field.picksMany && field.widget != 'radio')
              AppSelectOption(id: '', label: _cropHint(field)),
            for (final RegistryIntakeOption option in options)
              AppSelectOption(id: option.id, label: option.label),
          ],
          selectedId: field.picksMany ? '' : _text(row[field.key]),
          checkedIds: ticks
              ? <String>{
                  for (final String each in _strings(row[field.key]))
                    _matchOption(options, each)?.id ?? each,
                }
              : null,
          onTapOutside: ticks
              ? () {
                  if (_openMenu == menuId) {
                    setState(() => _openMenu = null);
                  }
                }
              : null,
          panelHint: _isLivestock && field.picksAnimal && options.isEmpty
              ? _livestockAnimalHint(field)
              : null,
          onOpen: () => _toggleMenu(section, index, field, row),
          onSelect: (String id) => _select(section, index, field, row, id),
        ),
      );
    }
    if (field.picksDate) {
      final String value = _text(row[field.key]);
      return ReportFieldLabel(
        label: field.label,
        required: required,
        child: ReportFieldBox(
          text: _dateLabel(value),
          hint: !_isLivestock
              ? _cropHint(field)
              : field.placeholder.isEmpty
              ? AppLocalizations.of(context).cropSelectNamed(field.label)
              : field.placeholder,
          autofilled: auto,
          icon: Icons.calendar_today_outlined,
          menu: true,
          onClear: _isLivestock
              ? null
              : () => _clearDate(section, index, field, row),
          onTap: () => _pickDate(section, index, field, row),
        ),
      );
    }
    final TextEditingController controller = _controller(
      section,
      index,
      field,
      row,
    );
    return ReportFieldLabel(
      label: field.label,
      required: required,
      child: ReportFieldBox(
        controller: controller,
        hint: !_isLivestock
            ? _cropHint(field)
            : (field.placeholder.isEmpty
                  ? AppLocalizations.of(context).cropEnterNamed(field.label)
                  : field.placeholder),
        autofilled: auto,
        readOnly:
            (_isLivestock &&
            field.key == 'farmer_id' &&
            _text(row[field.key]).isNotEmpty),
        keyboardType: field.numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        onChanged: (String value) {
          String next = value;
          if (field.numeric && next.contains('-')) {
            next = next.replaceAll('-', '');
            if (controller.text != next) {
              controller.value = TextEditingValue(
                text: next,
                selection: TextSelection.collapsed(offset: next.length),
              );
            }
          }
          row[field.key] = next;
          _markManualPlanningEdit(section, row, field.key);
          _autofilled['${section.id}:$index']?.remove(field.key);
          if (_intake.errors.containsKey(
            _errorKey(section, index, field.key),
          )) {
            setState(() => _clearFieldError(section, index, field.key));
          }
          if (field.numeric) {
            final String? negative = registryNegativeNumberMessage(field, next);
            if (negative != null) {
              _intake.errors[_errorKey(section, index, field.key)] = negative;
            }
          }
          if (section.isList) {
            _refreshLivestockCount(section);
          }
        },
      ),
    );
  }

  Widget _footer(AppLocalizations l10n) {
    final int sections = _schema?.sections.length ?? 0;
    return ReportStepFooter(
      onPrevious: _step == 0 || _busy ? null : _previous,
      onNext: _busy ? null : _saveNext,
      onSaveDraft: () => _saveDraft(l10n),
      nextLabel: _step != sections - 1
          ? null
          : _isLivestock
          ? l10n.cropSubmitAction
          : l10n.cropSurveySubmit,
      stacked: _step == sections - 1 && !_isLivestock,
    );
  }
}

/// Horizontal section tabs that keep the selected section in view.
class _IntakeTabs extends StatefulWidget {
  const _IntakeTabs({required this.selected, required this.children});

  final int selected;
  final List<Widget> children;

  @override
  State<_IntakeTabs> createState() => _IntakeTabsState();
}

class _IntakeTabsState extends State<_IntakeTabs> {
  final ScrollController _controller = ScrollController(
    keepScrollOffset: false,
  );
  final GlobalKey _viewportKey = GlobalKey();
  final GlobalKey _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(covariant _IntakeTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.children.length != widget.children.length) {
      _revealSelected();
    }
  }

  void _revealSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) {
        return;
      }
      final RenderObject? viewport = _viewportKey.currentContext
          ?.findRenderObject();
      final RenderObject? tab = _selectedKey.currentContext?.findRenderObject();
      if (viewport is! RenderBox ||
          tab is! RenderBox ||
          !viewport.hasSize ||
          !tab.hasSize) {
        return;
      }
      final double left = tab.localToGlobal(Offset.zero, ancestor: viewport).dx;
      final double right = left + tab.size.width;
      final double width = viewport.size.width;
      double delta = 0;
      if (tab.size.width > width || left < 0) {
        delta = left;
      } else if (right > width) {
        delta = right - width;
      }
      if (delta.abs() < 0.5) {
        return;
      }
      final ScrollPosition position = _controller.position;
      final bool rtl = Directionality.of(context) == TextDirection.rtl;
      final double target = (_controller.offset + (rtl ? -delta : delta))
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      _controller.jumpTo(target);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: _viewportKey,
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (int index = 0; index < widget.children.length; index++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: index == widget.selected
                  ? KeyedSubtree(
                      key: _selectedKey,
                      child: widget.children[index],
                    )
                  : widget.children[index],
            ),
        ],
      ),
    );
  }
}

Map<String, Object?> _asMap(Object? value) {
  if (value is Map<String, Object?>) {
    return value;
  }
  if (value is Map) {
    return Map<String, Object?>.from(value);
  }
  return <String, Object?>{};
}

String _text(Object? value) {
  if (value == null) {
    return '';
  }
  if (value is List) {
    return value.map((Object? item) => item.toString()).join(',');
  }
  return value.toString().trim();
}

String _scalarText(Object? value) {
  if (value is String || value is num) {
    return value.toString().trim();
  }
  return '';
}

Object? _planningDecode(Object? value) {
  if (value is String) {
    final String text = value.trim();
    if ((text.startsWith('{') && text.endsWith('}')) ||
        (text.startsWith('[') && text.endsWith(']'))) {
      try {
        return jsonDecode(text);
      } on FormatException {
        return value;
      }
    }
  }
  return value;
}

Map<String, Object?> _planningMap(Object? value) {
  return _asMap(_planningDecode(value));
}

String _planningValue(Object? value) {
  final Object? decoded = _planningDecode(value);
  if (decoded is String || decoded is num || decoded is bool) {
    return decoded.toString().trim();
  }
  if (decoded is Map) {
    final Map<String, Object?> map = _asMap(decoded);
    return _first(<String>[
      _scalarText(map['id']),
      _scalarText(map['code']),
      _scalarText(map['value']),
      _scalarText(map['value_id']),
      _scalarText(map['name']),
    ]);
  }
  if (decoded is List) {
    for (final Object? item in decoded) {
      if (item is List) {
        continue;
      }
      final String text = item is Map
          ? _planningValue(item)
          : _scalarText(item);
      if (text.isNotEmpty) {
        return text;
      }
    }
  }
  return '';
}

Map<String, Object?> _planningRecord(Map<String, Object?> record) {
  final Map<String, Object?> flat = Map<String, Object?>.from(record);
  void merge(Map<String, Object?> source) {
    for (final MapEntry<String, Object?> entry in source.entries) {
      final Object? current = flat[entry.key];
      if (current == null || (current is String && current.trim().isEmpty)) {
        flat[entry.key] = entry.value;
      }
    }
  }

  for (final String key in <String>['fields', 'display_fields']) {
    final Object? fields = _planningDecode(record[key]);
    if (fields is List) {
      final Map<String, Object?> parsed = <String, Object?>{};
      for (final Object? item in fields) {
        final Map<String, Object?> field = _asMap(item);
        final String name = _first(<String>[
          _scalarText(field['field_name']),
          _scalarText(field['mnemonic']),
          _scalarText(field['name']),
        ]);
        if (name.isNotEmpty) {
          parsed[name] =
              field['value'] ?? field['field_value'] ?? field['code'];
        }
      }
      merge(parsed);
    }
  }
  for (final String key in <String>[
    'crop_details',
    'crop_planning',
    'planning_details',
    'attributes',
  ]) {
    merge(_planningMap(record[key]));
  }
  return flat;
}

(String, String)? _planningPair(Object? latitude, Object? longitude) {
  final String lat = _scalarText(latitude);
  final String lon = _scalarText(longitude);
  final double? a = double.tryParse(lat);
  final double? b = double.tryParse(lon);
  if (a == null ||
      b == null ||
      !a.isFinite ||
      !b.isFinite ||
      a < -90 ||
      a > 90 ||
      b < -180 ||
      b > 180) {
    return null;
  }
  return (lat, lon);
}

(String, String)? _planningShape(Object? raw, [int depth = 0]) {
  if (depth > 6) {
    return null;
  }
  final Map<String, Object?> map = _planningMap(raw);
  if (map.isEmpty) {
    return null;
  }
  final (String, String)? pair = _planningPair(
    map['latitude'] ?? map['lat'],
    map['longitude'] ?? map['lng'] ?? map['lon'],
  );
  if (pair != null) {
    return pair;
  }
  if (map['geometry'] != null) {
    return _planningShape(map['geometry'], depth + 1);
  }
  final Object? features = map['features'];
  if (features is List && features.isNotEmpty) {
    return _planningShape(features.first, depth + 1);
  }
  Object? coordinates = _planningDecode(map['coordinates']);
  final String type = _text(map['type']);
  if (type == 'Point' && coordinates is List && coordinates.length >= 2) {
    return _planningPair(coordinates[1], coordinates[0]);
  }
  if (!const <String>{
    'Polygon',
    'MultiPolygon',
    'LineString',
    'MultiLineString',
    'MultiPoint',
  }.contains(type)) {
    return null;
  }
  if (type == 'MultiPolygon' && coordinates is List && coordinates.isNotEmpty) {
    coordinates = coordinates.first;
  }
  if ((type == 'Polygon' || type == 'MultiPolygon') &&
      coordinates is List &&
      coordinates.isNotEmpty) {
    coordinates = coordinates.first;
  }
  final List<(double, double)> points = <(double, double)>[];
  void collect(Object? node, int level) {
    if (node is! List || level > 6) {
      return;
    }
    if (node.length >= 2 && node[0] is num && node[1] is num) {
      final (String, String)? point = _planningPair(node[1], node[0]);
      if (point != null) {
        points.add((double.parse(point.$1), double.parse(point.$2)));
      }
      return;
    }
    for (final Object? child in node) {
      collect(child, level + 1);
    }
  }

  collect(coordinates, 0);
  if (points.length > 1 && points.first == points.last) {
    points.removeLast();
  }
  if (points.isEmpty) {
    return null;
  }
  double lat = 0;
  double lon = 0;
  for (final (double, double) point in points) {
    lat += point.$1;
    lon += point.$2;
  }
  return (
    (lat / points.length).toStringAsFixed(7),
    (lon / points.length).toStringAsFixed(7),
  );
}

(String, String)? _planningCoordinates(
  Map<String, Object?> record, {
  int depth = 0,
}) {
  final (String, String)? direct =
      _planningPair(record['latitude'], record['longitude']) ??
      _planningPair(record['lat'], record['lng']) ??
      _planningPair(record['lat'], record['lon']) ??
      _planningPair(record['lat'], record['long']) ??
      _planningPair(record['land_latitude'], record['land_longitude']) ??
      _planningPair(record['crop_latitude'], record['crop_longitude']);
  if (direct != null) {
    return direct;
  }
  if (depth > 3) {
    return null;
  }
  for (final String key in <String>[
    'gps_coordinate',
    'gps_coordinates',
    'gps',
    'location',
    'coordinates',
    'center',
    'centroid',
    'geo',
  ]) {
    final Object? value = _planningDecode(record[key]);
    if (value is Map) {
      final (String, String)? nested = _planningCoordinates(
        _asMap(value),
        depth: depth + 1,
      );
      if (nested != null) {
        return nested;
      }
    } else if (value is String) {
      final List<String> parts = value.split(',');
      if (parts.length == 2) {
        final (String, String)? pair = _planningPair(parts[0], parts[1]);
        if (pair != null) {
          return pair;
        }
      }
    }
  }
  for (final String key in <String>[
    'shape_coordinates_json',
    'geometry',
    'geojson',
    'location',
  ]) {
    final (String, String)? result = _planningShape(record[key]);
    if (result != null) {
      return result;
    }
  }
  return null;
}

String _first(List<String> values) {
  for (final String value in values) {
    if (value.isNotEmpty) {
      return value;
    }
  }
  return '';
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(label, style: AppText.listTitle.copyWith(fontSize: 15)),
          ),
        ),
      ),
    );
  }
}

List<String> _strings(Object? value) {
  if (value is List) {
    return <String>[
      for (final Object? item in value)
        if (item != null && item.toString().trim().isNotEmpty)
          item.toString().trim(),
    ];
  }
  final String text = _text(value);
  if (text.isEmpty) {
    return <String>[];
  }
  return <String>[text];
}
