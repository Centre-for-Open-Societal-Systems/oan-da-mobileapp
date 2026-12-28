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
import '../domain/crop_intake.dart';
import '../domain/farmer_crops.dart';
import '../domain/registry_intake.dart';
import '../domain/registry_intake_error.dart';
import 'crop_farmer_pick_page.dart';
import 'report_fields.dart';
import 'report_widgets.dart';

part 'livestock_intake_support.dart';

/// Crop sown intake form rendered from `registry_intake_form`.
class CropRegistryIntakePage extends ConsumerStatefulWidget {
  const CropRegistryIntakePage({
    super.key,
    required this.form,
    required this.farmer,
    this.formName = 'cropsown',
    this.finalizeOnConfirm = false,
  });

  final CropSownForm form;
  final RegistryFarmer farmer;
  final String formName;
  final bool finalizeOnConfirm;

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
  String? _openMenu;
  String? _error;
  String? _submitError;
  final Map<String, String> _cropFieldErrors = <String, String>{};
  final Map<String, String> _savedSteps = <String, String>{};
  String _applicationReference = '';
  bool _loading = true;
  bool _busy = false;
  String _submissionId = '';
  String _internalRecordId = '';
  String _daName = '';
  String _daMobile = '';
  bool _savedLeading = false;
  List<RegistryIntakeOption> _landOptions = const <RegistryIntakeOption>[];
  String _planningFayda = '';
  int _farmerDataGeneration = 0;
  List<Map<String, Object?>> _planningFarmerRecords =
      const <Map<String, Object?>>[];
  List<Map<String, Object?>> _planningDetailPlots =
      const <Map<String, Object?>>[];
  Future<List<_PreviousCropRecord>>? _previousCrops;
  final Expando<Set<String>> _manualPlanningEdits = Expando<Set<String>>();
  final Expando<Map<String, String>> _additionalPlanningValues =
      Expando<Map<String, String>>();
  final Expando<String> _previousPlanningCrop = Expando<String>();
  final Expando<int> _additionalPlanningGeneration = Expando<int>();

  Future<_StageCropData>? _stageCropData;
  final Set<String> _stageInitializedSections = <String>{};
  final Expando<_PreviousCropRecord> _stageRowSources =
      Expando<_PreviousCropRecord>();
  final Expando<Set<String>> _stageFilled = Expando<Set<String>>();
  Future<void> _stageFillQueue = Future<void>.value();

  final _LivestockState _livestock = _LivestockState();

  bool get _isLivestock => widget.formName == 'livestock';

  void _update(VoidCallback change) {
    if (mounted) {
      setState(change);
    }
  }

  bool get _isLaterCropStage =>
      widget.formName == 'cropsown' &&
      const <String>{
        'cultivation',
        'sowing',
        'harvesting',
      }.contains(widget.form.stage);

  void _markManualPlanningEdit(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    String key,
  ) {
    if (!_isCropPlanning && !_isLaterCropStage && !_isLivestock) {
      return;
    }
    if (_isLivestock) {
      _livestock.touched = true;
    }
    _stageFilled[row]?.remove(key);
    final Set<String> edits = _manualPlanningEdits[row] ?? <String>{};
    edits.add(key);
    _manualPlanningEdits[row] = edits;
    _additionalPlanningValues[row]?.remove(key);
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
    if (_isLivestock) {
      _persistLivestockDraft();
    }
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
    _livestock.owner = account?.email ?? '';
    _daName = account?.fullName ?? '';
    _daMobile = account?.phone ?? '';
    try {
      final ApiResult signedIn = await _api.me();
      if (signedIn.ok) {
        final Map<String, Object?> data = _asMap(signedIn.json?['data']);
        if (_isLivestock) {
          _livestock.agent = data;
        }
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
      if (_isCropPlanning) {
        await _loadPlanningFarmerData();
        if (!mounted) {
          return;
        }
      }
      _seedRecords();
      if (_isLaterCropStage) {
        unawaited(_loadStageCropData());
      }
      if (_isLivestock) {
        await _openLivestockDraft(schema);
        if (!mounted) {
          return;
        }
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
    _planningFarmerRecords = const <Map<String, Object?>>[];
    _planningDetailPlots = const <Map<String, Object?>>[];
    _planningFayda = farmer.foundationalId.trim();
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

    final List<ApiResult?> results = await Future.wait(<Future<ApiResult?>>[
      fetch(() => api.farmerDetails(detailsId)),
      fetch(() => api.farmerLandDetails(detailsId)),
    ]);
    if (!mounted || generation != _farmerDataGeneration) {
      return;
    }
    final Map<String, Object?> details = _asMap(results[0]?.json?['data']);
    final Map<String, Object?>? landJson = results[1]?.json;
    List<Map<String, Object?>> plots = farmerLandRecordsFromResponse(landJson);

    // Some detail responses include the farmer's plots directly.
    final List<Map<String, Object?>> detailPlots = <Map<String, Object?>>[];
    for (final String key in <String>[
      'plots',
      'lands',
      'land_details',
      'holdings',
    ]) {
      final Object? value = details[key];
      if (value is List) {
        for (final Object? item in value) {
          if (item is Map) {
            detailPlots.add(_asMap(item));
          }
        }
      }
    }
    if (plots.isEmpty && detailPlots.isNotEmpty) {
      plots = detailPlots;
    }

    final List<RegistryIntakeOption> options = <RegistryIntakeOption>[];
    final Set<String> seen = <String>{};
    for (final Map<String, Object?> plot in plots) {
      String recordName = _scalarText(plot['record_name']);
      if (recordName.isEmpty) {
        for (final Map<String, Object?> detail in detailPlots) {
          final String internal = _scalarText(plot['internal_record_id']);
          final String plotId = _scalarText(plot['plot_id']);
          if ((internal.isNotEmpty &&
                  internal == _scalarText(detail['internal_record_id'])) ||
              (plotId.isNotEmpty && plotId == _scalarText(detail['plot_id']))) {
            recordName = _scalarText(detail['record_name']);
            break;
          }
        }
      }
      if (recordName.isEmpty || !seen.add(recordName)) {
        continue;
      }
      options.add(
        RegistryIntakeOption(
          id: recordName,
          label: recordName,
          attributes: plot,
        ),
      );
    }
    _landOptions = options;

    final List<Map<String, Object?>> landFarmers = <Map<String, Object?>>[];
    final Object? landData = landJson?['data'];
    final Object? landSections = landData is List
        ? landData
        : _asMap(landData)['sections'] ?? _asMap(landData)['records'];
    if (landSections is List) {
      for (final Object? section in landSections) {
        final Map<String, Object?> map = _asMap(section);
        if (map['is_list'] == true) {
          continue;
        }
        final Object? records = map['records'] ?? map['data'] ?? map['rows'];
        if (records is List) {
          for (final Object? record in records) {
            landFarmers.add(_asMap(record));
          }
        } else if (records is Map) {
          landFarmers.add(_asMap(records));
        } else {
          landFarmers.add(map);
        }
      }
    }

    _planningDetailPlots = detailPlots;
    _planningFarmerRecords = <Map<String, Object?>>[
      if (details.isNotEmpty) _planningRecord(details),
      for (final Map<String, Object?> record in landFarmers)
        _planningRecord(record),
    ];

    String fayda = _first(<String>[
      _faydaFrom(details),
      farmer.foundationalId.trim(),
      for (final Map<String, Object?> record in landFarmers) _faydaFrom(record),
    ]);

    if (fayda.isEmpty) {
      final String registryId = farmer.regId.isNotEmpty
          ? farmer.regId
          : detailsId;
      for (final String source in <String>['register', 'submission']) {
        final ApiResult? crops = await fetch(
          () => api.farmerCrops(registryId, source: source),
        );
        if (!mounted || generation != _farmerDataGeneration) {
          return;
        }
        for (final FarmerCrop crop in farmerCropsFromResponse(crops?.json)) {
          if (crop.faydaId.trim().isNotEmpty) {
            fayda = crop.faydaId.trim();
            break;
          }
        }
        if (fayda.isNotEmpty) {
          break;
        }
      }
    }
    if (mounted && generation == _farmerDataGeneration) {
      _planningFayda = fayda;
    }
  }

  void _seedRecords() {
    final RegistryIntakeForm schema = _schema!;
    _records.clear();
    _autofilled.clear();
    for (final RegistryIntakeSection section in schema.sections) {
      final Map<String, Object?> row = _blank(section);
      _applyAutofill(section, row, 0);
      if (section.isList && !section.needsRecord) {
        _records[section.id] = <Map<String, Object?>>[];
        continue;
      }
      _records[section.id] = <Map<String, Object?>>[row];
      if (_isCropPlanning) {
        _prefillPlanningSection(section);
      }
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
    return _isLivestock ? '' : field.defaultValue;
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

  void _carrySeason(RegistryIntakeSection section) {
    final String season = _chosenSeason();
    if (season.isEmpty) {
      return;
    }
    final bool hasSeason = section.fields.any(
      (RegistryIntakeField field) =>
          field.key == 'season' || field.key.endsWith('_season'),
    );
    if (!hasSeason) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      for (final RegistryIntakeField field in section.fields) {
        if (field.key != 'season' && !field.key.endsWith('_season')) {
          continue;
        }
        if (_text(row[field.key]).isNotEmpty) {
          continue;
        }
        row[field.key] = season;
        _autofilled
            .putIfAbsent('${section.id}:$index', () => <String>{})
            .add(field.key);
        final TextEditingController? controller =
            _controllers['${section.id}:$index:${field.key}'];
        if (controller != null) {
          controller.text = season;
        }
      }
    }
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

  void _carryLandId(RegistryIntakeSection section) {
    final List<RegistryIntakeField> landFields = <RegistryIntakeField>[
      for (final RegistryIntakeField field in section.fields)
        if (field.key == 'land_id' || field.key == 'cluster_land_id') field,
    ];
    if (landFields.isEmpty) {
      return;
    }
    final String landId = _priorLandId();
    if (landId.isEmpty) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      for (final RegistryIntakeField field in landFields) {
        if (_text(row[field.key]).isNotEmpty) {
          continue;
        }
        row[field.key] = landId;
        _autofilled
            .putIfAbsent('${section.id}:$index', () => <String>{})
            .add(field.key);
        final TextEditingController? controller =
            _controllers['${section.id}:$index:${field.key}'];
        if (controller != null) {
          controller.text = landId;
        }
      }
    }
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
    final Map<String, String> values = <String, String>{
      'farmer_id': _farmer.regId.isNotEmpty ? _farmer.regId : _farmer.farmerId,
      'fayda_id': _isCropPlanning && _planningFayda.isNotEmpty
          ? _planningFayda
          : _farmer.foundationalId,
      if (_isCropPlanning) 'fayda_fan_id': _planningFayda,
      'da_name': _daName,
      'da_mobile_number': _daMobile,
      'surveyor_name': _daName,
      'surveyor_mobile_number': _daMobile,
      'season': _chosenSeason(),
      'region': _farmer.region,
      'zone': _farmer.zone,
      'woreda': _farmer.woreda,
      'kebele': _farmer.kebele,
      'cluster_region': _farmer.region,
      'cluster_zone': _farmer.zone,
      'cluster_woreda': _farmer.woreda,
      'cluster_kebele': _farmer.kebele,
      'farmer_name': _farmer.name,
      if (_farmer.landHectares > 0)
        'land_area': _farmer.landHectares.toString(),
      if (_farmer.phone.isNotEmpty) 'phone': _farmer.phone,
      'land_id': _priorLandId(),
      'cluster_land_id': _priorLandId(),
    };
    final Set<String> filled = <String>{};
    for (final RegistryIntakeField field in section.fields) {
      final String? value = values[field.key];
      if (value == null || value.isEmpty) {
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
    ]);
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      await _resolveAutofill(section, rows[index]);
      if (_isPlanningDetails(section)) {
        await _derivePlanningValues(section, index);
      }
    }
    if (mounted && _isPlanningCluster(section)) {
      unawaited(_fillAdditionalClusterValues(section));
    }
    if (mounted && _isLaterCropStage) {
      await _fillStageSection(section)
          .timeout(const Duration(seconds: 8), onTimeout: () {});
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
    if (!field.visibleIn(row, hideUntilShown: widget.formName == 'livestock')) {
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
    if (_isLivestock && field.filterField.isNotEmpty) {
      if (!_livestockFilterAllows(field, row, option)) {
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

  String _planningLandOptionLabel(
    RegistryIntakeOption option,
    RegistryIntakeField field,
  ) {
    final Map<String, Object?> plot = _planningPlotValues(option.attributes);
    final String landId = _first(<String>[
      _planningValue(plot['land_id']),
      option.label,
    ]);
    final String prefix = field.label.trim().isNotEmpty
        ? field.label.trim()
        : AppLocalizations.of(context).cropLandId;
    if (landId.toLowerCase().startsWith('${prefix.toLowerCase()} ')) {
      return landId;
    }
    return '$prefix $landId';
  }

  String _planningLandLabel(
    Map<String, Object?> row,
    RegistryIntakeField field,
  ) {
    final String value = _text(row[field.key]);
    for (final RegistryIntakeOption option in _landOptions) {
      if (option.id == value) {
        return _planningLandOptionLabel(option, field);
      }
    }
    return value;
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
    if (_isLivestock && _busy) {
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
    if (_isCropPlanning) {
      _farmer = chosen;
      _previousCrops = null;
      setState(() {
        _landOptions = const <RegistryIntakeOption>[];
        _planningFayda = '';
        _openMenu = null;
        _loading = true;
      });
      await _loadPlanningFarmerData();
      if (!mounted) {
        return;
      }
    }
    if (_isLaterCropStage) {
      _stageCropData = null;
      _stageInitializedSections.clear();
    }
    if (_isLivestock) {
      _persistLivestockDraft();
      _livestock.reset();
    }
    setState(() {
      _farmer = chosen;
      if (_isCropPlanning) {
        _loading = false;
      }
      _submissionId = '';
      _internalRecordId = '';
      _savedLeading = false;
      _savedSteps.clear();
      _applicationReference = '';
      _step = 0;
      _error = null;
      for (final TextEditingController controller in _controllers.values) {
        controller.dispose();
      }
      _controllers.clear();
      _expanded.clear();
      _seedRecords();
    });
    final RegistryIntakeForm? schema = _schema;
    if (schema != null && _isLivestock) {
      setState(() => _loading = true);
      await _openLivestockDraft(schema);
      if (!mounted) {
        return;
      }
      await _loadSectionOptions(schema.sections[_step]);
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (schema != null) {
      await _loadSectionOptions(schema.sections.first);
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _startOver() {
    if (_isLivestock && _busy) {
      return;
    }
    if (_isLivestock) {
      _clearLivestockDraft();
    }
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RegistryIntakeSection section = schema.sections[_step];
    if (_isLivestock) {
      await _nextLivestock(schema);
      return;
    }
    final Map<String, String> cropProblems = _cropProblems(section);
    final String? problem =
        cropProblems.isEmpty ? _validate(section, l10n) : cropProblems.values.first;
    if (problem != null) {
      setState(() {
        _error = problem;
        _cropFieldErrors
          ..clear()
          ..addAll(cropProblems);
        if (section.isList) {
          for (int index = 0; index < (_records[section.id]?.length ?? 0); index++) {
            if (cropProblems.keys.any(
              (String key) => key.startsWith('${section.id}:$index:'),
            )) {
              _expanded.add('${section.id}:$index');
            }
          }
        }
      });
      return;
    }
    final bool last = _step == schema.sections.length - 1;
    final bool leading = _isLeading(schema, _step);
    final bool nextLeading = !last && _isLeading(schema, _step + 1) && leading;
    setState(() {
      _busy = true;
      _error = null;
      _openMenu = null;
      _cropFieldErrors.clear();
    });
    try {
      if (!nextLeading) {
        final bool saved = leading && !_savedLeading
            ? await _saveLeading(schema)
            : await _saveSection(section);
        if (!saved) {
          return;
        }
      }
      if (!mounted) {
        return;
      }
      if (last) {
        setState(() => _busy = false);
        await _confirm(schema);
        return;
      }
      final RegistryIntakeSection next = schema.sections[_step + 1];
      _carrySeason(next);
      _carryLandId(next);
      if (_isCropPlanning) {
        _prefillPlanningSection(next);
      }
      if (_isCropPlanning && next.title.toLowerCase().contains('cluster')) {
        _fillCarriedClusterLand(next);
      }
      await _loadSectionOptions(next);
      if (!mounted) {
        return;
      }
      setState(() {
        _step += 1;
        _busy = false;
      });
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l10n.cropFormsUnavailable;
        });
      }
    } finally {
      if (mounted && _busy) {
        setState(() => _busy = false);
      }
    }
  }

  bool _isLeading(RegistryIntakeForm schema, int index) {
    if (index < 0 || index >= schema.sections.length) {
      return false;
    }
    for (int i = 0; i <= index; i++) {
      if (schema.sections[i].isList) {
        return false;
      }
    }
    return true;
  }

  Future<bool> _saveLeading(RegistryIntakeForm schema) async {
    final List<RegistryIntakeSection> leading = <RegistryIntakeSection>[];
    for (final RegistryIntakeSection section in schema.sections) {
      if (section.isList) {
        break;
      }
      leading.add(section);
    }
    final Map<String, Object?> combined = <String, Object?>{};
    for (final RegistryIntakeSection section in leading) {
      combined.addAll(_payloadRow(section, _records[section.id]!.first));
    }
    for (int i = 0; i < leading.length; i++) {
      final RegistryIntakeSection section = leading[i];
      final Map<String, Object?> row = i == 0
          ? combined
          : <String, Object?>{
              ...combined,
              ..._payloadRow(section, _records[section.id]!.first),
              if (_internalRecordId.isNotEmpty)
                'internal_record_id': _internalRecordId,
            };
      // A retry after a later failure keeps the steps already saved.
      if (_savedSteps[section.id] == jsonEncode(<Object?>[row])) {
        continue;
      }
      final bool saved = await _post(section, <Map<String, Object?>>[row]);
      if (!saved) {
        return false;
      }
    }
    _savedLeading = true;
    return true;
  }

  Future<bool> _saveSection(RegistryIntakeSection section) {
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    if (section.isList && rows.isEmpty && !section.needsRecord) {
      return Future<bool>.value(true);
    }
    return _post(section, <Map<String, Object?>>[
      for (final Map<String, Object?> row in rows)
        <String, Object?>{
          ..._payloadRow(section, row),
          if (section.isList && _internalRecordId.isNotEmpty)
            'link_internal_record_id': _internalRecordId,
          if (!section.isList && _internalRecordId.isNotEmpty)
            'internal_record_id': _internalRecordId,
        },
    ]);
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
      final int before = _isLivestock
          ? _savedSteps.length
          : schema.sections
                .take(index < 0 ? 0 : index)
                .where(
                  (RegistryIntakeSection item) =>
                      _savedSteps.containsKey(item.id),
                )
                .length;
      _showSubmitError(
        IntakeSubmitError(result, step: section.title, saved: before),
        step: _isLivestock && index >= 0 ? index : null,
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
    if (_isLivestock) {
      final Object? payloads = _asMap(result.json?['data'])['section_payloads'];
      final String main = _livestockRegister(schema);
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
    }
    if (saved.internalRecordId.isNotEmpty && _internalRecordId.isEmpty) {
      _internalRecordId = saved.internalRecordId;
    }
    if (_isLivestock) {
      _persistLivestockDraft();
    }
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
    for (final String key in <String>['latitude', 'longitude']) {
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

  String _cropErrorKey(RegistryIntakeSection section, int index, String key) {
    return '${section.id}:$index:$key';
  }

  void _clearCropFieldError(
    RegistryIntakeSection section,
    int index,
    String key,
  ) {
    _cropFieldErrors.remove(_cropErrorKey(section, index, key));
  }

  String? _cropDateOrderProblem(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (!field.picksDate) {
      return null;
    }
    final String value = _text(row[field.key]);
    if (value.isEmpty) {
      return null;
    }
    final String earlierKey = registryEffectiveNotBeforeField(
      field,
      section.fields,
    );
    if (earlierKey.isEmpty) {
      return null;
    }
    final String earlier = _text(row[earlierKey]);
    if (earlier.isEmpty || value.compareTo(earlier) >= 0) {
      return null;
    }
    return field.notBeforeMessage.isEmpty
        ? '${field.label} cannot be before the earlier date.'
        : field.notBeforeMessage;
  }

  void _refreshCropDateOrderErrors(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (!field.picksDate) {
        continue;
      }
      final String key = _cropErrorKey(section, index, field.key);
      final String? issue = _cropDateOrderProblem(section, field, row);
      if (issue == null) {
        if (_cropFieldErrors.remove(key) != null) {
          setState(() {});
        }
        continue;
      }
      if (_cropFieldErrors[key] != issue) {
        setState(() => _cropFieldErrors[key] = issue);
      }
    }
  }

  String? _cropFieldProblem(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
    AppLocalizations l10n,
  ) {
    if (_cultivationFieldLocked(section, index, field, row)) {
      return null;
    }
    final String value = field.picksMany
        ? _strings(row[field.key]).join(',')
        : _text(row[field.key]);
    if (field.requiredIn(
          row,
          hideUntilShown: widget.formName == 'livestock',
        ) &&
        value.isEmpty) {
      return '${field.label}: ${l10n.cropFieldRequired}';
    }
    if (value.isEmpty) {
      return null;
    }
    final String? negative = registryNegativeNumberMessage(field, value);
    if (negative != null) {
      return negative;
    }
    final String? dateOrder = _cropDateOrderProblem(section, field, row);
    if (dateOrder != null) {
      return dateOrder;
    }
    if (field.equalsPath.isNotEmpty) {
      final String expected = _priorLandId(equalsPath: field.equalsPath);
      if (expected.isNotEmpty && value != expected) {
        return field.equalsMessage.isEmpty ? field.label : field.equalsMessage;
      }
    }
    if (field.pattern.isEmpty) {
      return null;
    }
    final RegExp? pattern = _pattern(field.pattern);
    if (pattern != null && !pattern.hasMatch(value)) {
      return field.patternMessage.isEmpty ? field.label : field.patternMessage;
    }
    return null;
  }

  Map<String, String> _cropProblems(RegistryIntakeSection section) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Map<String, String> problems = <String, String>{};
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    if (section.isList && section.needsRecord && rows.isEmpty) {
      problems[section.id] = l10n.cropFieldRequired;
      return problems;
    }
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      for (final RegistryIntakeField field in section.fields) {
        if (!_fieldVisible(section, field, row)) {
          continue;
        }
        final String? issue = _cropFieldProblem(section, index, field, row, l10n);
        if (issue != null) {
          problems[_cropErrorKey(section, index, field.key)] = issue;
        }
      }
    }
    return problems;
  }

  String? _validate(RegistryIntakeSection section, AppLocalizations l10n) {
    final Map<String, String> problems = _cropProblems(section);
    if (problems.isEmpty) {
      return null;
    }
    return problems.values.first;
  }

  bool _approvedCropPlanSelected(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    for (final RegistryIntakeField field in section.fields) {
      if (!field.label.toLowerCase().contains('approved plan')) {
        continue;
      }
      final String value = _text(row[field.key]).toLowerCase();
      final String shown = _labelFor(field, row).toLowerCase();
      if (value == 'yes' ||
          value == 'true' ||
          value.endsWith('_yes') ||
          shown == 'yes' ||
          shown.startsWith('yes')) {
        return true;
      }
    }
    for (final MapEntry<String, Object?> entry in row.entries) {
      final String key = entry.key.toLowerCase();
      if (!key.contains('approved') || !key.contains('plan')) {
        continue;
      }
      final String value = _text(entry.value).toLowerCase();
      if (value == 'yes' ||
          value == 'true' ||
          value.endsWith('_yes') ||
          value == 'y') {
        return true;
      }
    }
    return false;
  }

  bool _cultivationFieldLocked(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    if (widget.form.stage != 'cultivation') {
      return false;
    }
    if (!_approvedCropPlanSelected(section, row)) {
      return false;
    }
    if (_text(row['land_id']).isEmpty) {
      return false;
    }
    const Set<String> editable = <String>{
      'land_id',
      'commodity',
      'crop_local_name',
      'local_name',
      'cropping_system',
    };
    if (editable.contains(field.key)) {
      return false;
    }
    if (field.label.toLowerCase().contains('local name') &&
        !field.label.toLowerCase().contains('scientific')) {
      return false;
    }
    return (_stageFilled[row]?.contains(field.key) ?? false) ||
        _isAutofilled(section, index, field.key);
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
        if (!widget.finalizeOnConfirm) {
          return AlertDialog(
            title: Text(l10n.cropSubmitTitle(_farmer.name)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.cropSubmitBody),
                const SizedBox(height: 12),
                Text(
                  '${l10n.cropFarmerLabel}: ${_farmer.name} — ${_farmer.regId}',
                ),
                for (final RegistryIntakeSection section in schema.sections)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${section.title}: ${_sectionCountLabel(section, l10n)}',
                    ),
                  ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.cropConfirmSubmit),
              ),
            ],
          );
        }
        return AlertDialog(
          title: Text(l10n.livestockSubmitTitle(_farmer.name)),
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
    if (_isLivestock && !await _sendLivestock(schema)) {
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
    if (_isLivestock) {
      _clearLivestockDraft();
      _rememberReference(result);
      setState(() => _busy = false);
      await _showLivestockSubmitted();
      if (!mounted) {
        return;
      }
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
    final int count = _isLivestock
        ? _livestockPayload(section).length
        : (_records[section.id] ?? const <Map<String, Object?>>[]).length;
    if (count == 0 && widget.finalizeOnConfirm) {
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
    DateTime? minimum = _isLivestock
        ? DateTime.tryParse(field.minDate)
        : null;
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
      if (_isLivestock) {
        _clearLivestockError(section, index, field.key);
        _refreshLivestockDateOrder(section, index, row);
      } else {
        _clearCropFieldError(section, index, field.key);
        _refreshCropDateOrderErrors(section, index, row);
      }
      _autofilled['${section.id}:$index']?.remove(field.key);
      _controller(section, index, field, row).text = value;
      _applyFieldEffects(section, index, field, row);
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
          _dropIncompatibleLivestock(section, index, row);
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
    if (_isPlanningLand(section, field) && _landOptions.isEmpty) {
      final String fayda = _planningFayda;
      await _loadPlanningFarmerData();
      if (!mounted) {
        return;
      }
      if (fayda.isNotEmpty) {
        _planningFayda = fayda;
      }
      for (final RegistryIntakeSection current
          in _schema?.sections ?? const <RegistryIntakeSection>[]) {
        _prefillPlanningSection(current);
      }
    }
    if (field.source?.dependsOnParent == true) {
      final String parent = _text(row[field.parentKey]);
      await _loadOptions(field, parent: parent);
    }
    if (!mounted) {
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
    if (_isPlanningLand(section, field)) {
      await _selectPlanningLand(section, index, field, row, id);
      return;
    }
    setState(() {
      if (field.picksMany) {
        final List<String> current = _strings(row[field.key]);
        if (current.contains(id)) {
          current.remove(id);
        } else {
          current.add(id);
        }
        row[field.key] = current;
      } else {
        row[field.key] = id;
        _openMenu = null;
      }
      _markManualPlanningEdit(section, row, field.key);
      if (_isLivestock) {
        _clearLivestockError(section, index, field.key);
      }
      _autofilled['${section.id}:$index']?.remove(field.key);
      _clearDependents(section, index, field, row);
      _applyFieldEffects(section, index, field, row);
    });
    for (final RegistryIntakeField child in section.fields) {
      if (child.parentKey == field.key) {
        await _loadOptions(child, parent: id);
      }
    }
    if (_isPlanningDetails(section) &&
        (field.key == 'commodity' ||
            field.key == 'season' ||
            field.key == 'seed_variety')) {
      await _derivePlanningValues(section, index, changedKey: field.key);
    }
    if (_isLaterCropStage) {
      await _changeStageSelection(section, field, row);
    }
    if (_isLivestock && mounted) {
      _changeLivestockSelection(section, row);
    }
    if (mounted) {
      setState(() {});
    }
  }

  bool _isPlanningDetails(RegistryIntakeSection section) {
    return _isCropPlanning &&
        (section.id == 'cropsown_planning_details_section_01' ||
            section.title.toLowerCase().contains('planning'));
  }

  (String, String)? _initialPlanningCoordinates() {
    for (final Map<String, Object?> record in _planningFarmerRecords) {
      final (String, String)? coordinates = _planningCoordinates(record);
      if (coordinates != null) {
        return coordinates;
      }
    }
    for (final RegistryIntakeOption option in _landOptions) {
      final (String, String)? coordinates = _planningCoordinates(
        option.attributes,
      );
      if (coordinates != null) {
        return coordinates;
      }
    }
    return null;
  }

  void _setPlanningValue(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
    String key,
    Object? value,
  ) {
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

  Map<String, Object?> _planningEarlierValues(RegistryIntakeSection section) {
    final Map<String, Object?> earlier = <String, Object?>{};
    final RegistryIntakeForm? schema = _schema;
    if (schema == null) {
      return earlier;
    }
    for (final RegistryIntakeSection previous in schema.sections) {
      if (previous.id == section.id) {
        break;
      }
      if (previous.isList) {
        continue;
      }
      final List<Map<String, Object?>> rows =
          _records[previous.id] ?? const <Map<String, Object?>>[];
      if (rows.isEmpty) {
        continue;
      }
      for (final MapEntry<String, Object?> entry in rows.first.entries) {
        if (_text(entry.value).isNotEmpty) {
          earlier[entry.key] = entry.value;
        }
      }
    }
    return earlier;
  }

  Map<String, Object?> _planningPlotValues(Map<String, Object?> plot) {
    final Map<String, Object?> result = _planningRecord(plot);
    for (final Map<String, Object?> raw in _planningDetailPlots) {
      final Map<String, Object?> detail = _planningRecord(raw);
      bool matches = false;
      for (final String key in <String>[
        'internal_record_id',
        'plot_id',
        'record_name',
      ]) {
        final String value = _scalarText(result[key]);
        if (value.isNotEmpty && value == _scalarText(detail[key])) {
          matches = true;
          break;
        }
      }
      if (!matches) {
        continue;
      }
      // Keep coordinate pairs together when merging the same plot.
      final (String, String)? coordinates =
          _planningCoordinates(result) ?? _planningCoordinates(detail);
      for (final MapEntry<String, Object?> entry in detail.entries) {
        final Object? current = result[entry.key];
        if (current == null ||
            (current is String && current.trim().isEmpty) ||
            (current is List && current.isEmpty)) {
          result[entry.key] = entry.value;
        }
      }
      if (coordinates != null) {
        result['latitude'] = coordinates.$1;
        result['longitude'] = coordinates.$2;
      }
    }
    return result;
  }

  Map<String, String> _planningValues(
    RegistryIntakeSection section,
    Map<String, Object?> selectedPlot,
  ) {
    final Map<String, Object?> plot = _planningPlotValues(selectedPlot);
    final Map<String, Object?> earlier = _planningEarlierValues(section);
    final List<Map<String, Object?>> fallbacks = <Map<String, Object?>>[
      ..._planningFarmerRecords,
      <String, Object?>{
        'region': _farmer.region,
        'zone': _farmer.zone,
        'woreda': _farmer.woreda,
        'kebele': _farmer.kebele,
      },
    ];

    String from(Iterable<Map<String, Object?>> sources, List<String> keys) {
      for (final Map<String, Object?> source in sources) {
        for (final String key in keys) {
          final String value = _planningValue(source[key]);
          if (value.isNotEmpty) {
            return value;
          }
        }
      }
      return '';
    }

    String geoFrom(Map<String, Object?> source, String level) {
      final String direct = from(
        <Map<String, Object?>>[source],
        <String>[
          '${level}_code',
          '${level}_id',
          level,
          'land_$level',
          '${level}_name',
        ],
      );
      final Object? hierarchy = _planningMap(
        source['geo_code_hierarchy_json'],
      )['hierarchy'];
      String hierarchyValue = '';
      if (hierarchy is List) {
        for (final Object? item in hierarchy) {
          final Map<String, Object?> entry = _asMap(item);
          if (_text(entry['level']) == level ||
              _text(entry['level_mnemonic']) == level) {
            hierarchyValue = _scalarText(entry['level_value_id']);
            break;
          }
        }
      }
      // Prefer the hierarchy code when the direct value is only a name.
      if (hierarchyValue.isNotEmpty &&
          from(
            <Map<String, Object?>>[source],
            <String>['${level}_code', '${level}_id', level],
          ).isEmpty) {
        return hierarchyValue;
      }
      return _first(<String>[direct, hierarchyValue]);
    }

    final Map<String, String> values = <String, String>{};
    const Map<String, List<String>> aliases = <String, List<String>>{
      'land_area': <String>[
        'area_in_hectare',
        'area',
        'land_size',
        'land_area',
      ],
      'ownership_type': <String>[
        'ownership_type',
        'land_ownership_type',
        'land_ownership',
        'ownership',
      ],
      'soil_fertility_type': <String>[
        'soil_fertility_type',
        'soil_fertility',
        'soilFertility',
      ],
      'other_kebele': <String>['other_kebele', 'other_land_kebele'],
      'season': <String>['season', 'production_season', 'crop_season'],
      'commodity': <String>[
        'commodity',
        'commodity_id',
        'commodity_code',
        'crop',
        'crop_name',
        'crop_type',
        'primary_commodity',
        'commodities',
        'commodities_past_two_years',
      ],
      'crop_category': <String>[
        'crop_category',
        'cropCategory',
        'commodity_category',
      ],
      'plot_category': <String>['plot_category', 'crop_life_cycle'],
      'seed_variety': <String>[
        'seed_variety',
        'seed_variety_id',
        'variety',
        'crop_variety',
      ],
      'seed_class': <String>['seed_class', 'seed_type'],
      'planned_seed_qty': <String>[
        'planned_seed_qty',
        'seed_qty',
        'seed_quantity',
      ],
      'planned_fertilizer_type': <String>[
        'planned_fertilizer_type',
        'fertilizer_type',
      ],
      'planned_fertilizer_qty': <String>[
        'planned_fertilizer_qty',
        'fertilizer_qty',
        'fertilizer_quantity',
      ],
      'planned_labor': <String>[
        'planned_labor',
        'planned_labour',
        'labor',
        'labour',
      ],
      'water_source': <String>['water_source', 'irrigation_source'],
      'water_source_method': <String>[
        'water_source_method',
        'irrigation_method',
      ],
      'water_source_frequency': <String>[
        'water_source_frequency',
        'irrigation_frequency',
      ],
      'expected_yield': <String>['expected_yield', 'expected_yield_quintals'],
      'da_name': <String>['da_name'],
      'da_mobile_number': <String>['da_mobile_number'],
    };

    (String, String)? coordinates = _planningCoordinates(plot);
    coordinates ??= _planningCoordinates(earlier);
    for (final Map<String, Object?> source in fallbacks) {
      coordinates ??= _planningCoordinates(source);
    }

    for (final RegistryIntakeField field in section.fields) {
      final String key = field.key;
      if (key == 'land_id' || key == 'cluster_land_id') {
        continue;
      }
      final List<String> keys = <String>{...?aliases[key], key}.toList();
      if (const <String>{'region', 'zone', 'woreda', 'kebele'}.contains(key)) {
        values[key] = _first(<String>[
          geoFrom(plot, key),
          geoFrom(earlier, key),
          for (final Map<String, Object?> source in fallbacks)
            geoFrom(source, key),
        ]);
      } else if (key == 'latitude' || key == 'longitude') {
        values[key] = coordinates == null
            ? ''
            : (key == 'latitude' ? coordinates.$1 : coordinates.$2);
      } else if (key == 'crop_latitude' || key == 'crop_longitude') {
        final (String, String)? cropCoordinates =
            _planningPair(plot['crop_latitude'], plot['crop_longitude']) ??
            coordinates;
        values[key] = cropCoordinates == null
            ? ''
            : (key == 'crop_latitude'
                  ? cropCoordinates.$1
                  : cropCoordinates.$2);
      } else if (key == 'season') {
        values[key] = _first(<String>[
          _chosenSeason(),
          from(<Map<String, Object?>>[plot, ...fallbacks], keys),
        ]);
      } else if (key == 'land_area') {
        String area = from(<Map<String, Object?>>[plot], keys);
        if (area.isEmpty && _landOptions.length <= 1) {
          final String total = from(_planningFarmerRecords, <String>[
            'total_land_area',
            'total_land_hectares',
          ]);
          if ((num.tryParse(total) ?? 0) > 0) {
            area = total;
          }
        }
        values[key] = area;
      } else if (key == 'is_plot_not_registered') {
        values[key] = selectedPlot.isNotEmpty ? 'false' : '';
      } else {
        values[key] = from(<Map<String, Object?>>[
          plot,
          earlier,
          ..._planningFarmerRecords,
        ], keys);
      }
    }

    if (values.containsKey('planned_area') &&
        (values['planned_area'] ?? '').isEmpty) {
      final String area = values['land_area'] ?? '';
      if ((num.tryParse(area) ?? 0) > 0) {
        values['planned_area'] = area;
      }
    }
    if (values.containsKey('da_name')) {
      values['da_name'] = _first(<String>[values['da_name'] ?? '', _daName]);
    }
    if (values.containsKey('da_mobile_number')) {
      values['da_mobile_number'] = _first(<String>[
        values['da_mobile_number'] ?? '',
        _daMobile,
      ]);
    }
    for (final RegistryIntakeField field in section.fields) {
      String value = values[field.key] ?? '';
      if (field.picksDate && RegExp(r'^\d{4}-\d{2}-\d{2}T').hasMatch(value)) {
        value = value.substring(0, 10);
        values[field.key] = value;
      }
    }
    return values;
  }

  bool _canFillPlanningField(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) {
    return field.readOnly ||
        _text(row[field.key]).isEmpty ||
        _isAutofilled(section, index, field.key);
  }

  void _prefillPlanningSection(RegistryIntakeSection section) {
    if (!_isCropPlanning) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      if (_geoLocationSection(section)) {
        final (String, String)? coordinates = _initialPlanningCoordinates();
        if (coordinates != null) {
          final RegistryIntakeField? lat = _fieldByKey(section, 'latitude');
          final RegistryIntakeField? lon = _fieldByKey(section, 'longitude');
          if (lat != null &&
              lon != null &&
              _text(row['latitude']).isEmpty &&
              _text(row['longitude']).isEmpty) {
            _setPlanningValue(section, index, row, 'latitude', coordinates.$1);
            _setPlanningValue(section, index, row, 'longitude', coordinates.$2);
          }
        }
        for (final String level in <String>[
          'region',
          'zone',
          'woreda',
          'kebele',
        ]) {
          if (_fieldByKey(section, level) == null ||
              _text(row[level]).isNotEmpty) {
            continue;
          }
          String value = '';
          for (final Map<String, Object?> source in _planningFarmerRecords) {
            value = _planningValue(source[level]);
            final Object? hierarchy = _planningMap(
              source['geo_code_hierarchy_json'],
            )['hierarchy'];
            if (value.isEmpty && hierarchy is List) {
              for (final Object? item in hierarchy) {
                final Map<String, Object?> entry = _asMap(item);
                if (_text(entry['level']) == level ||
                    _text(entry['level_mnemonic']) == level) {
                  value = _scalarText(entry['level_value_id']);
                  break;
                }
              }
            }
            if (value.isEmpty) {
              value = _planningValue(source['${level}_name']);
            }
            if (value.isNotEmpty) {
              break;
            }
          }
          if (value.isNotEmpty) {
            _setPlanningValue(section, index, row, level, value);
          }
        }
      } else if (_isPlanningDetails(section)) {
        final (String, String)? coordinates = _initialPlanningCoordinates();
        if (coordinates != null) {
          for (final String key in <String>['latitude', 'longitude']) {
            final RegistryIntakeField? geo = _fieldByKey(section, key);
            if (geo != null && _text(row[key]).isEmpty) {
              _setPlanningValue(
                section,
                index,
                row,
                key,
                key == 'latitude' ? coordinates.$1 : coordinates.$2,
              );
            }
          }
        }
        Map<String, Object?> plot = const <String, Object?>{};
        final String landId = _text(row['land_id']);
        for (final RegistryIntakeOption option in _landOptions) {
          if (option.id == landId) {
            plot = option.attributes;
            break;
          }
        }
        final Map<String, String> values = _planningValues(section, plot);
        for (final RegistryIntakeField field in section.fields) {
          if (field.key == 'land_id' || field.picksMany) {
            continue;
          }
          final String value = values[field.key] ?? '';
          final bool refresh =
              _isAutofilled(section, index, field.key) &&
              const <String>{
                'region',
                'zone',
                'woreda',
                'kebele',
                'latitude',
                'longitude',
                'crop_latitude',
                'crop_longitude',
                'season',
              }.contains(field.key);
          if (value.isNotEmpty && (_text(row[field.key]).isEmpty || refresh)) {
            _setPlanningValue(section, index, row, field.key, value);
          }
        }
      }
    }
  }

  Future<void> _derivePlanningValues(
    RegistryIntakeSection section,
    int index, {
    String changedKey = '',
  }) async {
    if (!_isPlanningDetails(section)) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    if (index < 0 || index >= rows.length) {
      return;
    }
    final Map<String, Object?> row = rows[index];
    if (changedKey == 'commodity') {
      final String previous = _previousPlanningCrop[row] ?? '';
      final String current = _text(row['commodity']);
      if (previous.isNotEmpty &&
          !_samePlanningCrop(section, previous, current)) {
        _clearAdditionalPlanningValues(section, index, row);
        for (final String key in const <String>[
          'local_name',
          'scientific_name',
          'growth_duration_days',
        ]) {
          if (_isAutofilled(section, index, key) &&
              !_wasManuallyEdited(row, key)) {
            _setPlanningValue(section, index, row, key, '');
          }
        }
      }
      _previousPlanningCrop[row] = current;
    }
    await _deriveExistingPlanningValues(section, index, changedKey: changedKey);
    if (!mounted) {
      return;
    }
    final int currentIndex = (_records[section.id] ?? <Map<String, Object?>>[])
        .indexWhere((Map<String, Object?> item) => identical(item, row));
    if (currentIndex < 0) {
      return;
    }
    unawaited(_fillAdditionalPlanningValues(section, row));
  }

  Future<void> _deriveExistingPlanningValues(
    RegistryIntakeSection section,
    int index, {
    String changedKey = '',
  }) async {
    if (!_isPlanningDetails(section)) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    if (index < 0 || index >= rows.length) {
      return;
    }
    final Map<String, Object?> row = rows[index];
    final String landId = _text(row['land_id']);

    void put(String key, String value, {bool replace = false}) {
      final RegistryIntakeField? field = _fieldByKey(section, key);
      if (field == null ||
          (_wasManuallyEdited(row, key) && _text(row[key]).isEmpty)) {
        return;
      }
      final bool empty = _text(row[key]).isEmpty;
      final bool automatic = _isAutofilled(section, index, key);
      if ((empty && value.isNotEmpty) ||
          (replace && (empty || automatic) && value.isNotEmpty)) {
        _setPlanningValue(section, index, row, key, value);
      }
    }

    Future<RegistryIntakeOption?> optionFor(String key) async {
      final RegistryIntakeField? field = _fieldByKey(section, key);
      if (field == null) {
        return null;
      }
      final String value = _text(row[key]);
      if (value.isEmpty) {
        return null;
      }
      final RegistryIntakeSource? source = field.source;
      if (source != null && !source.dependsOnParent) {
        await _loadOptions(field, parent: source.parent == 'ET' ? 'ET' : '');
      }
      final List<RegistryIntakeOption> options = field.options.isNotEmpty
          ? field.options
          : _loadedOptions(field, row);
      final RegistryIntakeOption? exact = _matchOption(options, value);
      if (exact != null) {
        return exact;
      }
      String normalize(String text) => text
          .toLowerCase()
          .replaceFirst(RegExp(r'^(crop_|cropcat_|sf_|season_)'), '')
          .replaceAll(RegExp(r'[^a-z0-9]'), '');
      final String normalized = normalize(value);
      for (final RegistryIntakeOption option in options) {
        if (normalize(option.id) == normalized ||
            normalize(option.label) == normalized) {
          return option;
        }
      }
      return null;
    }

    try {
      final String commodity = _text(row['commodity']);
      final RegistryIntakeOption? crop = await optionFor('commodity');
      if (!mounted ||
          _text(row['land_id']) != landId ||
          _text(row['commodity']) != commodity) {
        return;
      }
      if (crop != null) {
        if (_isAutofilled(section, index, 'commodity')) {
          row['commodity'] = crop.id;
        }
        final bool replace = changedKey == 'commodity';
        put(
          'crop_category',
          _planningValue(crop.attributes['category']),
          replace: replace,
        );
        put(
          'scientific_name',
          _planningValue(crop.attributes['scientific_name']),
          replace: replace,
        );
        put(
          'local_name',
          _planningValue(crop.attributes['local_name']),
          replace: replace,
        );
        put(
          'growth_duration_days',
          _planningValue(crop.attributes['growth_duration_days']),
          replace: replace,
        );
        put(
          'cropping_system',
          _planningValue(crop.attributes['cropping_system']),
          replace: replace,
        );
        put(
          'plot_category',
          _planningValue(
            crop.attributes['plot_category'] ??
                crop.attributes['crop_life_cycle'],
          ),
          replace: replace,
        );
      }

      final String season = _text(row['season']);
      final RegistryIntakeOption? seasonOption = await optionFor('season');
      if (!mounted ||
          _text(row['land_id']) != landId ||
          _text(row['season']) != season) {
        return;
      }
      if (seasonOption != null) {
        final String cropYear = _text(
          _planningEarlierValues(section)['crop_year'],
        );
        final Match? yearMatch = RegExp(r'\d{4}').firstMatch(cropYear);
        if (yearMatch != null) {
          final int year = int.parse(yearMatch.group(0)!);
          final int? startMonth = int.tryParse(
            _text(seasonOption.attributes['start_month']),
          );
          final int? startDay = int.tryParse(
            _text(seasonOption.attributes['start_day']),
          );
          final int? endMonth = int.tryParse(
            _text(seasonOption.attributes['end_month']),
          );
          final int? endDay = int.tryParse(
            _text(seasonOption.attributes['end_day']),
          );
          String date(int y, int? month, int? day) {
            if (month == null ||
                day == null ||
                month < 1 ||
                month > 12 ||
                day < 1 ||
                day > 31) {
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

          final int endYear =
              startMonth != null &&
                  endMonth != null &&
                  (endMonth < startMonth ||
                      (endMonth == startMonth &&
                          (endDay ?? 0) < (startDay ?? 0)))
              ? year + 1
              : year;
          final bool replace = changedKey == 'season';
          put('start_gc', date(year, startMonth, startDay), replace: replace);
          put('end_gc', date(endYear, endMonth, endDay), replace: replace);
          if (startMonth != null) {
            put('start_month', '$startMonth', replace: replace);
          }
          if (startDay != null) {
            put('start_day', '$startDay', replace: replace);
          }
          if (endMonth != null) {
            put('end_month', '$endMonth', replace: replace);
          }
          if (endDay != null) {
            put('end_day', '$endDay', replace: replace);
          }
        }
      }
    } on Object {
      // Keep the values already filled if descriptive data is unavailable.
    }
  }

  String _planningCropKey(RegistryIntakeSection section, String value) {
    String normalize(String text) => text
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^crop_'), '')
        .replaceAll(RegExp(r'[\s_-]+'), '');
    final String key = normalize(value);
    if (key.isEmpty) {
      return '';
    }
    final RegistryIntakeField? field = _fieldByKey(section, 'commodity');
    if (field != null) {
      final List<RegistryIntakeOption> options = field.options.isNotEmpty
          ? field.options
          : _loadedOptions(field, const <String, Object?>{});
      for (final RegistryIntakeOption option in options) {
        if (normalize(option.id) == key || normalize(option.label) == key) {
          return normalize(option.id);
        }
      }
    }
    return key;
  }

  bool _samePlanningCrop(RegistryIntakeSection section, String a, String b) {
    final String left = _planningCropKey(section, a);
    return left.isNotEmpty && left == _planningCropKey(section, b);
  }

  String _previousCropCommodity(Map<String, Object?> record) {
    return _first(<String>[
      for (final String key in const <String>[
        'commodity',
        'commodity_id',
        'commodity_code',
        'crop',
        'crop_name',
      ])
        _planningValue(record[key]),
    ]);
  }

  Set<String> _planningLandIds(String landId) {
    if (landId.isEmpty) {
      return <String>{};
    }
    final Set<String> ids = <String>{landId};
    for (final RegistryIntakeOption option in _landOptions) {
      if (option.id != landId) {
        continue;
      }
      final Map<String, Object?> plot = _planningPlotValues(option.attributes);
      for (final String key in const <String>[
        'land_id',
        'plot_id',
        'internal_record_id',
      ]) {
        final String value = _scalarText(plot[key]);
        if (value.isNotEmpty) {
          ids.add(value);
        }
      }
    }
    return ids;
  }

  bool _previousCropMatchesLand(
    _PreviousCropRecord previous,
    Set<String> landIds,
  ) {
    final String land = _first(<String>[
      _planningValue(previous.values['land_id']),
      _planningValue(previous.values['cluster_land_id']),
    ]);
    return land.isNotEmpty && landIds.contains(land);
  }

  Future<List<_PreviousCropRecord>> _loadPreviousPlanningCrops() {
    final Future<List<_PreviousCropRecord>>? cached = _previousCrops;
    if (cached != null) {
      return cached;
    }
    final String farmerId = _farmer.regId.isNotEmpty
        ? _farmer.regId
        : _farmer.farmerId;
    if (farmerId.isEmpty) {
      return Future<List<_PreviousCropRecord>>.value(
        const <_PreviousCropRecord>[],
      );
    }
    final DaServicesApi api = _api;
    final String currentSubmission = _submissionId;

    Future<Map<String, Object?>> fetch(Map<String, String> query) async {
      try {
        final ApiResult result = await api
            .farmerCropAutofill(farmerId, query)
            .timeout(const Duration(seconds: 15));
        if (result.ok) {
          return _asMap(result.json?['data']);
        }
      } on Object {
        // Previous crop data is optional.
      }
      return <String, Object?>{};
    }

    Future<List<_PreviousCropRecord>> load() async {
      final List<Map<String, Object?>> lists = await Future.wait(
        <Future<Map<String, Object?>>>[
          fetch(<String, String>{'source': 'submission'}),
          fetch(<String, String>{'source': 'register'}),
        ],
      );
      final List<Map<String, Object?>> entries = <Map<String, Object?>>[];
      for (final Map<String, Object?> list in lists) {
        final Object? crops = list['crops'];
        if (crops is List) {
          for (final Object? crop in crops) {
            if (crop is Map) {
              entries.add(_asMap(crop));
            }
          }
        }
      }

      String updated(Map<String, Object?> entry) => _first(<String>[
        _scalarText(entry['last_updated_at']),
        _scalarText(entry['updated_at']),
        _scalarText(entry['first_created_at']),
        _scalarText(entry['created_at']),
      ]);
      final List<({int order, Map<String, Object?> entry})> submissions =
          <({int order, Map<String, Object?> entry})>[];
      final List<Map<String, Object?>> registers = <Map<String, Object?>>[];
      final Set<String> seen = <String>{};
      for (int i = 0; i < entries.length; i++) {
        final Map<String, Object?> entry = entries[i];
        final String submission = _scalarText(entry['submission_id']);
        if (submission.isNotEmpty) {
          if (submission != currentSubmission && seen.add(submission)) {
            submissions.add((order: i, entry: entry));
          }
        } else {
          registers.add(entry);
        }
      }
      submissions.sort((a, b) {
        final int byDate = updated(b.entry).compareTo(updated(a.entry));
        return byDate != 0 ? byDate : a.order.compareTo(b.order);
      });

      Future<List<_PreviousCropRecord>> details(
        Map<String, Object?> entry,
      ) async {
        final String submission = _scalarText(entry['submission_id']);
        final String internal = _scalarText(entry['internal_record_id']);
        final List<_PreviousCropRecord> result = <_PreviousCropRecord>[];
        if (submission.isNotEmpty) {
          final Map<String, Object?> data = await fetch(<String, String>{
            'submission_id': submission,
          });
          result.addAll(
            _previousCropRecords(
              data,
              submissionId: submission,
              summary: entry,
            ),
          );
        } else if (internal.isNotEmpty) {
          final Map<String, Object?> data = await fetch(<String, String>{
            'internal_record_id': internal,
            'tab_id': 'cropsown_planning_tab',
          });
          result.addAll(_previousCropRecords(data, summary: entry));
        }
        result.addAll(
          _previousCropRecords(entry, submissionId: submission, summary: entry),
        );
        return result;
      }

      final List<Map<String, Object?>> selected = <Map<String, Object?>>[
        for (final item in submissions.take(10)) item.entry,
        ...registers.take(3),
      ];
      final List<_PreviousCropRecord> result = <_PreviousCropRecord>[];
      for (int start = 0; start < selected.length; start += 5) {
        final int end = start + 5 < selected.length
            ? start + 5
            : selected.length;
        final List<List<_PreviousCropRecord>> batch = await Future.wait(
          <Future<List<_PreviousCropRecord>>>[
            for (final Map<String, Object?> entry in selected.sublist(
              start,
              end,
            ))
              details(entry),
          ],
        );
        for (final List<_PreviousCropRecord> records in batch) {
          result.addAll(records);
        }
      }
      return result;
    }

    final Future<List<_PreviousCropRecord>> future = load().catchError(
      (Object _) => <_PreviousCropRecord>[],
    );
    _previousCrops = future;
    return future;
  }

  void _clearAdditionalPlanningValues(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
  ) {
    final Map<String, String>? stored = _additionalPlanningValues[row];
    if (stored == null) {
      return;
    }
    for (final MapEntry<String, String> entry in stored.entries) {
      if (!_wasManuallyEdited(row, entry.key) &&
          _isAutofilled(section, index, entry.key) &&
          _text(row[entry.key]) == entry.value) {
        _setPlanningValue(section, index, row, entry.key, '');
      }
    }
    _additionalPlanningValues[row] = null;
  }

  String _cropAttribute(Map<String, Object?> attributes, String key) {
    const Map<String, List<String>> aliases = <String, List<String>>{
      'local_name': <String>[
        'local_name',
        'localName',
        'local_names',
        'crop_local_name',
        'vernacular_name',
        'vernacular_names',
        'name_local',
      ],
      'scientific_name': <String>[
        'scientific_name',
        'scientificName',
        'botanical_name',
      ],
      'growth_duration_days': <String>[
        'growth_duration_days',
        'growth_duration',
        'maturity_days',
        'days_to_maturity',
      ],
      'plot_category': <String>[
        'plot_category',
        'crop_life_cycle',
        'life_cycle',
      ],
      'crop_category': <String>['crop_category', 'category'],
      'seed_class': <String>['seed_class', 'seed_type'],
      'seed_variety': <String>['seed_variety', 'crop_variety'],
      'water_source': <String>['water_source', 'irrigation_source'],
      'water_source_method': <String>[
        'water_source_method',
        'irrigation_method',
      ],
      'water_source_frequency': <String>[
        'water_source_frequency',
        'irrigation_frequency',
      ],
      'planned_fertilizer_type': <String>[
        'planned_fertilizer_type',
        'fertilizer_type',
      ],
      'planned_fertilizer_qty': <String>[
        'planned_fertilizer_qty',
        'fertilizer_qty',
      ],
      'planned_seed_qty': <String>['planned_seed_qty', 'seed_qty'],
      'planned_labor': <String>['planned_labor', 'planned_labour'],
    };
    for (final String alias in aliases[key] ?? <String>[key]) {
      final Object? raw = _planningDecode(attributes[alias]);
      String value = '';
      if (key == 'local_name' && raw is Map) {
        final Map<String, Object?> names = _asMap(raw);
        value = _planningValue(names);
        if (value.isEmpty) {
          String language = '';
          for (final Map<String, Object?> farmer in _planningFarmerRecords) {
            language = _first(<String>[
              _scalarText(farmer['local_language']),
              _scalarText(farmer['language_spoken']),
              _scalarText(farmer['mother_tongue']),
            ]);
            if (language.isNotEmpty) {
              break;
            }
          }
          const Map<String, List<String>> languages = <String, List<String>>{
            'amharic': <String>['am', 'amh'],
            'tigrinya': <String>['ti', 'tir', 'tigrigna'],
            'oromo': <String>['om', 'orm', 'afaan oromo', 'oromiffa'],
            'somali': <String>['so', 'som'],
          };
          final String normalized = language.toLowerCase();
          final List<String> candidates = <String>[
            if (language.isNotEmpty) language,
            if (normalized.isNotEmpty) normalized,
          ];
          for (final MapEntry<String, List<String>> entry
              in languages.entries) {
            if (entry.key == normalized || entry.value.contains(normalized)) {
              candidates.addAll(<String>[entry.key, ...entry.value]);
            }
          }
          for (final String candidate in candidates) {
            value = _scalarText(names[candidate]);
            if (value.isNotEmpty) {
              break;
            }
          }
          if (value.isEmpty) {
            final List<String> available = <String>[
              for (final Object? name in names.values)
                if (_scalarText(name).isNotEmpty) _scalarText(name),
            ];
            if (available.length == 1) {
              value = available.single;
            }
          }
        }
      } else if (key == 'local_name' && raw is List) {
        value = _first(<String>[
          for (final Object? item in raw)
            if (item is Map)
              _first(<String>[
                _scalarText(item['name']),
                _scalarText(item['local_name']),
                _scalarText(item['value']),
              ])
            else
              _scalarText(item),
        ]);
      } else {
        value = _planningValue(raw);
      }
      if (value.isNotEmpty && value.toLowerCase() != 'null') {
        return value;
      }
    }
    return '';
  }

  Future<String> _validatedPlanningValue(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    RegistryIntakeField field,
    String raw,
  ) async {
    String value = raw.trim();
    if (value.isEmpty || value.toLowerCase() == 'null') {
      return '';
    }
    if (field.numeric) {
      final num? number = num.tryParse(value.replaceAll(',', ''));
      if (number == null || !number.isFinite || number < 0) {
        return '';
      }
      if (field.key == 'planned_area') {
        final num? land = num.tryParse(_text(row['land_area']));
        if (land != null && land > 0 && number > land) {
          return '';
        }
      }
    }
    if (field.picksDate) {
      final Match? match = RegExp(r'^\d{4}-\d{2}-\d{2}').firstMatch(value);
      if (match == null) {
        return '';
      }
      value = match.group(0)!;
      final DateTime? parsed = DateTime.tryParse(value);
      if (parsed == null ||
          parsed.toIso8601String().substring(0, 10) != value) {
        return '';
      }
    }
    if (field.chooses) {
      if (field.picksMany) {
        return '';
      }
      final RegistryIntakeSource? source = field.source;
      if (source != null) {
        final String parent = source.dependsOnParent
            ? _text(row[field.parentKey])
            : (source.parent == 'ET' ? 'ET' : '');
        await _loadOptions(field, parent: parent);
      }
      final List<RegistryIntakeOption> options = field.options.isNotEmpty
          ? field.options
          : _loadedOptions(field, row);
      if (options.isEmpty) {
        return '';
      }
      RegistryIntakeOption? match = _matchOption(options, value);
      if (match == null) {
        String normalize(String text) => text
            .toLowerCase()
            .replaceFirst(RegExp(r'^(crop_|cropcat_|sf_|season_)'), '')
            .replaceAll(RegExp(r'[^a-z0-9]'), '');
        final String normalized = normalize(value);
        final List<RegistryIntakeOption> matches = <RegistryIntakeOption>[
          for (final RegistryIntakeOption option in options)
            if (normalized.isNotEmpty &&
                (normalize(option.id) == normalized ||
                    normalize(option.label) == normalized))
              option,
        ];
        if (matches.length == 1) {
          match = matches.single;
        }
      }
      if (match == null || !_optionAllowed(field, row, match)) {
        return '';
      }
      if (field.key == 'seed_variety') {
        final String crop = _text(match.attributes['crop']);
        final String commodity = _text(row['commodity']);
        if (crop.isNotEmpty &&
            (commodity.isEmpty ||
                !_samePlanningCrop(section, crop, commodity))) {
          return '';
        }
      }
      return match.id;
    }
    if (field.maxLength > 0 && value.length > field.maxLength) {
      return '';
    }
    return value;
  }

  Future<void> _fillAdditionalPlanningValues(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) async {
    if (!mounted || !_isPlanningDetails(section)) {
      return;
    }
    final String landId = _text(row['land_id']);
    String commodity = _text(row['commodity']);
    String variety = _text(row['seed_variety']);
    final String season = _text(row['season']);
    final RegistryFarmer farmer = _farmer;
    final int generation = (_additionalPlanningGeneration[row] ?? 0) + 1;
    _additionalPlanningGeneration[row] = generation;

    int currentIndex() => (_records[section.id] ?? <Map<String, Object?>>[])
        .indexWhere((Map<String, Object?> item) => identical(item, row));

    bool active() {
      return mounted &&
          identical(farmer, _farmer) &&
          _additionalPlanningGeneration[row] == generation &&
          currentIndex() >= 0 &&
          _text(row['land_id']) == landId &&
          _text(row['commodity']) == commodity &&
          _text(row['seed_variety']) == variety &&
          _text(row['season']) == season;
    }

    Future<void> fill(String key, String raw) async {
      if (raw.trim().isEmpty || !active()) {
        return;
      }
      final RegistryIntakeField? field = _fieldByKey(section, key);
      if (field == null || field.picksMany) {
        return;
      }
      if (_text(row[key]).isNotEmpty || _wasManuallyEdited(row, key)) {
        return;
      }
      final String value = await _validatedPlanningValue(
        section,
        row,
        field,
        raw,
      );
      if (value.isEmpty || !active()) {
        return;
      }
      if (_text(row[key]).isNotEmpty || _wasManuallyEdited(row, key)) {
        return;
      }
      _setPlanningValue(section, currentIndex(), row, key, value);
      final Map<String, String> stored =
          _additionalPlanningValues[row] ?? <String, String>{};
      stored[key] = value;
      _additionalPlanningValues[row] = stored;
      if (key == 'commodity') {
        commodity = value;
      } else if (key == 'seed_variety') {
        variety = value;
      }
    }

    const List<String> cropFields = <String>[
      'crop_category',
      'plot_category',
      'local_name',
      'scientific_name',
      'growth_duration_days',
      'cropping_system',
      'seed_variety',
      'seed_class',
      'seed_source',
    ];
    const List<String> planFields = <String>[
      'planned_area',
      'expected_yield',
      'planned_labor',
      'planned_seed_qty',
      'planned_fertilizer_type',
      'planned_fertilizer_qty',
      'water_source',
      'water_source_method',
      'water_source_frequency',
    ];
    const List<String> waterFields = <String>[
      'water_source',
      'water_source_method',
      'water_source_frequency',
    ];

    Future<RegistryIntakeOption?> selectedOption(
      String key,
      String value,
    ) async {
      final RegistryIntakeField? field = _fieldByKey(section, key);
      if (field == null || value.isEmpty) {
        return null;
      }
      final RegistryIntakeSource? source = field.source;
      if (source != null && !source.dependsOnParent) {
        await _loadOptions(field, parent: source.parent == 'ET' ? 'ET' : '');
      }
      final List<RegistryIntakeOption> options = field.options.isNotEmpty
          ? field.options
          : _loadedOptions(field, row);
      final RegistryIntakeOption? exact = _matchOption(options, value);
      if (exact != null) {
        return exact;
      }
      if (key == 'commodity') {
        for (final RegistryIntakeOption option in options) {
          if (_samePlanningCrop(section, option.id, value)) {
            return option;
          }
        }
      }
      return null;
    }

    Future<void> fromMaster() async {
      final RegistryIntakeOption? crop = await selectedOption(
        'commodity',
        commodity,
      );
      if (!active()) {
        return;
      }
      final RegistryIntakeOption? selectedVariety = await selectedOption(
        'seed_variety',
        variety,
      );
      if (!active()) {
        return;
      }
      if (selectedVariety != null) {
        final String varietyCrop = _text(selectedVariety.attributes['crop']);
        if (varietyCrop.isEmpty ||
            _samePlanningCrop(section, varietyCrop, commodity)) {
          for (final String key in <String>[...cropFields, ...planFields]) {
            if (key == 'seed_variety') {
              continue;
            }
            await fill(key, _cropAttribute(selectedVariety.attributes, key));
          }
        }
      }
      if (crop != null) {
        for (final String key in <String>[...cropFields, ...planFields]) {
          await fill(key, _cropAttribute(crop.attributes, key));
        }
      }
    }

    try {
      if (commodity.isNotEmpty) {
        _previousPlanningCrop[row] = commodity;
      }
      await fromMaster();
      if (!active()) {
        return;
      }
      setState(() {});

      final Set<String> landIds = _planningLandIds(landId);
      final bool selectedLand = _landOptions.any(
        (RegistryIntakeOption option) => option.id == landId,
      );
      if (!selectedLand && commodity.isEmpty) {
        return;
      }
      final List<_PreviousCropRecord> history =
          (await _loadPreviousPlanningCrops())
              .where(
                (_PreviousCropRecord item) =>
                    item.submissionId.isEmpty ||
                    item.submissionId != _submissionId,
              )
              .toList();
      if (!active()) {
        return;
      }
      final List<_PreviousCropRecord> crops = <_PreviousCropRecord>[
        for (final _PreviousCropRecord item in history)
          if (!item.cluster) item,
      ];

      bool sameSeason(_PreviousCropRecord item) {
        final String previous = _first(<String>[
          _planningValue(item.values['season']),
          item.season,
        ]);
        String normalize(String value) =>
            value.toLowerCase().replaceFirst(RegExp(r'^season_'), '');
        return previous.isNotEmpty &&
            season.isNotEmpty &&
            normalize(previous) == normalize(season);
      }

      // Prefer records for the selected land, then the current season.
      List<_PreviousCropRecord> ordered(List<_PreviousCropRecord> items) {
        final List<({int order, int score, _PreviousCropRecord item})> scored =
            <({int order, int score, _PreviousCropRecord item})>[];
        for (int i = 0; i < items.length; i++) {
          final _PreviousCropRecord item = items[i];
          final int score =
              (_previousCropMatchesLand(item, landIds) ? 4 : 0) +
              (sameSeason(item) ? 2 : 0) +
              (item.section.contains('planning') ? 1 : 0);
          scored.add((order: i, score: score, item: item));
        }
        scored.sort((a, b) {
          final int byScore = b.score.compareTo(a.score);
          return byScore != 0 ? byScore : a.order.compareTo(b.order);
        });
        return <_PreviousCropRecord>[for (final entry in scored) entry.item];
      }

      final List<_PreviousCropRecord> ranked = ordered(crops);
      if (commodity.isEmpty &&
          selectedLand &&
          !_wasManuallyEdited(row, 'commodity')) {
        for (final _PreviousCropRecord item in ranked) {
          if (!_previousCropMatchesLand(item, landIds)) {
            continue;
          }
          final String previous = _previousCropCommodity(item.values);
          if (previous.isEmpty) {
            continue;
          }
          final String category = _text(row['crop_category']);
          if (category.isNotEmpty && _wasManuallyEdited(row, 'crop_category')) {
            final RegistryIntakeOption? option = await selectedOption(
              'commodity',
              previous,
            );
            if (!active()) {
              return;
            }
            final String optionCategory = _text(option?.attributes['category']);
            if (optionCategory.isEmpty ||
                optionCategory.toLowerCase() != category.toLowerCase()) {
              final RegistryIntakeField? categoryField = _fieldByKey(
                section,
                'crop_category',
              );
              if (categoryField == null ||
                  await _validatedPlanningValue(
                        section,
                        row,
                        categoryField,
                        optionCategory,
                      ) !=
                      category) {
                continue;
              }
            }
          }
          await fill('commodity', previous);
          if (commodity.isNotEmpty) {
            _previousPlanningCrop[row] = commodity;
            await fromMaster();
            break;
          }
        }
      }

      final String year = _text(_planningEarlierValues(section)['crop_year']);
      for (final _PreviousCropRecord item in ranked) {
        if (!active()) {
          return;
        }
        final bool sameLand =
            selectedLand && _previousCropMatchesLand(item, landIds);
        final String previousCrop = _previousCropCommodity(item.values);
        final bool sameCrop =
            commodity.isNotEmpty &&
            _samePlanningCrop(section, commodity, previousCrop);

        if (sameCrop) {
          final String previousVariety = _cropAttribute(
            item.values,
            'seed_variety',
          );
          final bool differentVariety =
              variety.isNotEmpty &&
              previousVariety.isNotEmpty &&
              previousVariety.toLowerCase() != variety.toLowerCase();
          for (final String key in cropFields) {
            // Local names can be specific to the selected variety.
            if (differentVariety &&
                _wasManuallyEdited(row, 'seed_variety') &&
                (key == 'local_name' ||
                    key == 'growth_duration_days' ||
                    key == 'seed_class' ||
                    key == 'seed_source')) {
              continue;
            }
            await fill(key, _cropAttribute(item.values, key));
          }
          if (sameLand) {
            for (final String key in planFields) {
              await fill(key, _cropAttribute(item.values, key));
            }
            if (year.isNotEmpty && item.year == year && sameSeason(item)) {
              for (final String key in const <String>[
                'start_gc',
                'end_gc',
                'planned_date',
              ]) {
                await fill(key, _planningValue(item.values[key]));
              }
            }
          }
        } else if (sameLand) {
          for (final String key in waterFields) {
            await fill(key, _cropAttribute(item.values, key));
          }
        }
      }

      if (active() && commodity.isNotEmpty && variety.isEmpty) {
        final RegistryIntakeField? field = _fieldByKey(section, 'seed_variety');
        if (field != null && field.source != null) {
          final RegistryIntakeSource source = field.source!;
          if (!source.dependsOnParent) {
            await _loadOptions(
              field,
              parent: source.parent == 'ET' ? 'ET' : '',
            );
            if (active()) {
              final List<RegistryIntakeOption> matches = <RegistryIntakeOption>[
                for (final RegistryIntakeOption option in _optionsFor(
                  field,
                  row,
                ))
                  if (_samePlanningCrop(
                    section,
                    _text(option.attributes['crop']),
                    commodity,
                  ))
                    option,
              ];
              if (matches.length == 1) {
                await fill('seed_variety', matches.single.id);
              }
            }
          }
        }
      }
      if (active()) {
        await fromMaster();
      }
    } on Object {
      // Keep existing values and allow manual entry when data is unavailable.
    }
    if (mounted && identical(farmer, _farmer)) {
      for (final RegistryIntakeSection other
          in _schema?.sections ?? const <RegistryIntakeSection>[]) {
        if (_isPlanningCluster(other) &&
            _schema!.sections.indexOf(other) <= _step) {
          unawaited(_fillAdditionalClusterValues(other));
        }
      }
      setState(() {});
    }
  }

  bool _isPlanningCluster(RegistryIntakeSection section) {
    return _isCropPlanning &&
        (section.id == 'cropsown_cluster_details_section_01' ||
            section.title.toLowerCase().contains('cluster'));
  }

  Future<void> _fillAdditionalClusterValues(
    RegistryIntakeSection section,
  ) async {
    if (!mounted || !_isPlanningCluster(section)) {
      return;
    }
    final RegistryFarmer farmer = _farmer;
    try {
      final List<Map<String, Object?>> rows = List<Map<String, Object?>>.of(
        _records[section.id] ?? const <Map<String, Object?>>[],
      );
      for (final Map<String, Object?> row in rows) {
        final String landId = _text(row['land_id']);
        if (landId.isEmpty) {
          continue;
        }
        Map<String, Object?> planning = const <String, Object?>{};
        for (final RegistryIntakeSection other
            in _schema?.sections ?? const <RegistryIntakeSection>[]) {
          if (!_isPlanningDetails(other)) {
            continue;
          }
          for (final Map<String, Object?> candidate
              in _records[other.id] ?? const <Map<String, Object?>>[]) {
            if (_text(candidate['land_id']) == landId) {
              planning = candidate;
              break;
            }
          }
        }
        final Set<String> landIds = _planningLandIds(landId);
        final List<Map<String, Object?>> sources = <Map<String, Object?>>[
          <String, Object?>{
            for (final String key in const <String>[
              'start_gc',
              'end_gc',
              'water_source',
              'water_source_method',
              'water_source_frequency',
            ])
              key: planning[key],
            'primary_commodity': planning['commodity'],
            'cluster_plan': planning['planned_area'],
          },
        ];

        Future<void> apply(List<Map<String, Object?>> data) async {
          for (final RegistryIntakeField field in section.fields) {
            final String key = field.key;
            if (field.picksMany ||
                const <String>{
                  'land_id',
                  'cluster_land_id',
                  'season',
                  'region',
                  'zone',
                  'woreda',
                  'kebele',
                  'latitude',
                  'longitude',
                  'cluster_area_hectare',
                }.contains(key) ||
                field.widget == 'oan-ethiopian-twin') {
              continue;
            }
            for (final Map<String, Object?> source in data) {
              if (_text(row[key]).isNotEmpty || _wasManuallyEdited(row, key)) {
                break;
              }
              final String raw = _planningValue(source[key]);
              if (raw.isEmpty) {
                continue;
              }
              final String value = await _validatedPlanningValue(
                section,
                row,
                field,
                raw,
              );
              if (!mounted ||
                  !identical(farmer, _farmer) ||
                  _text(row['land_id']) != landId) {
                return;
              }
              final int index =
                  (_records[section.id] ?? <Map<String, Object?>>[]).indexWhere(
                    (Map<String, Object?> item) => identical(item, row),
                  );
              if (index < 0) {
                return;
              }
              if (value.isNotEmpty &&
                  _text(row[key]).isEmpty &&
                  !_wasManuallyEdited(row, key)) {
                _setPlanningValue(section, index, row, key, value);
                final Map<String, String> stored =
                    _additionalPlanningValues[row] ?? <String, String>{};
                stored[key] = value;
                _additionalPlanningValues[row] = stored;
              }
            }
          }
        }

        final List<Map<String, Object?>> plotData = <Map<String, Object?>>[
          for (final RegistryIntakeOption option in _landOptions)
            if (option.id == landId) _planningPlotValues(option.attributes),
        ];
        await apply(<Map<String, Object?>>[...sources, ...plotData]);
        final List<_PreviousCropRecord> history =
            await _loadPreviousPlanningCrops();
        if (!mounted || !identical(farmer, _farmer)) {
          return;
        }
        await apply(<Map<String, Object?>>[
          for (final _PreviousCropRecord item in history)
            if (item.cluster &&
                (item.submissionId.isEmpty ||
                    item.submissionId != _submissionId) &&
                _previousCropMatchesLand(item, landIds))
              item.values,
        ]);
      }
    } on Object {
      // Keep cluster values already entered or filled.
    }
    if (mounted && identical(farmer, _farmer)) {
      setState(() {});
    }
  }

  Future<_StageCropData> _loadStageCropData() {
    final Future<_StageCropData>? cached = _stageCropData;
    if (cached != null) {
      return cached;
    }
    final RegistryFarmer farmer = _farmer;
    final String farmerId = farmer.regId.isNotEmpty
        ? farmer.regId
        : farmer.farmerId;
    final String detailsId = farmer.farmerId.isNotEmpty
        ? farmer.farmerId
        : farmer.regId;
    if (farmerId.isEmpty) {
      return Future<_StageCropData>.value(const _StageCropData());
    }
    final DaServicesApi api = _api;
    final String currentSubmission = _submissionId;
    final int currentStage = _cropStageOrder(widget.form.stage);

    Future<Map<String, Object?>?> fetch(Map<String, String> query) async {
      try {
        final ApiResult result = await api
            .farmerCropAutofill(farmerId, query)
            .timeout(const Duration(seconds: 15));
        return result.ok ? _asMap(result.json?['data']) : null;
      } on Object {
        return null;
      }
    }

    Future<Map<String, Object?>?> farmerData(bool land) async {
      try {
        final ApiResult result = await api
            .farmerDetailsAutofill(detailsId, land: land)
            .timeout(const Duration(seconds: 15));
        return result.ok ? result.json : null;
      } on Object {
        return null;
      }
    }

    Future<_StageCropData> load() async {
      final Future<List<Map<String, Object?>?>> farmerFuture = Future.wait(
        <Future<Map<String, Object?>?>>[farmerData(false), farmerData(true)],
      );
      final List<Map<String, Object?>?> lists = await Future.wait(
        <Future<Map<String, Object?>?>>[
          fetch(<String, String>{'source': 'submission'}),
          fetch(<String, String>{'source': 'register'}),
        ],
      );

      bool completed(Map<String, Object?> entry) {
        final String draft = _scalarText(entry['draft_status']).toUpperCase();
        final String approval = _scalarText(entry['approval_status'])
            .toUpperCase();
        return const <String>{
              'FINAL',
              'FINALIZED',
              'SUBMITTED',
              'COMPLETED',
            }.contains(draft) ||
            approval == 'APPROVED';
      }

      final List<Map<String, Object?>> submissions = <Map<String, Object?>>[];
      final List<Map<String, Object?>> registers = <Map<String, Object?>>[];
      final Set<String> seen = <String>{};
      for (final Map<String, Object?>? list in lists) {
        final Object? crops = list?['crops'];
        if (crops is! List) {
          continue;
        }
        for (final Object? raw in crops) {
          if (raw is! Map) {
            continue;
          }
          final Map<String, Object?> entry = _asMap(raw);
          final String approval = _scalarText(entry['approval_status'])
              .toUpperCase();
          if (approval == 'REJECTED' || approval == 'CANCELLED') {
            continue;
          }
          final String submission = _scalarText(entry['submission_id']);
          if (submission.isEmpty) {
            if (_scalarText(entry['internal_record_id']).isNotEmpty) {
              registers.add(entry);
            }
            continue;
          }
          if (submission == currentSubmission || !seen.add(submission)) {
            continue;
          }
          final int stage = _cropStageOrder(
            _cropFormStage(_scalarText(entry['form_id'])),
          );
          if (stage != 0 && stage >= currentStage) {
            continue;
          }
          submissions.add(entry);
        }
      }

      int stageOf(Map<String, Object?> entry) =>
          _cropStageOrder(_cropFormStage(_scalarText(entry['form_id'])));
      String updated(Map<String, Object?> entry) => _first(<String>[
        _scalarText(entry['last_updated_at']),
        _scalarText(entry['updated_at']),
        _scalarText(entry['first_created_at']),
        _scalarText(entry['created_at']),
      ]);
      final Map<Map<String, Object?>, int> order =
          Map<Map<String, Object?>, int>.identity();
      for (int i = 0; i < submissions.length; i++) {
        order[submissions[i]] = i;
      }
      submissions.sort((a, b) {
        final int byDate = updated(b).compareTo(updated(a));
        return byDate != 0 ? byDate : order[a]!.compareTo(order[b]!);
      });

      Future<List<_PreviousCropRecord>> details(
        Map<String, Object?> entry,
      ) async {
        final String submission = _scalarText(entry['submission_id']);
        final String stage = _cropFormStage(_scalarText(entry['form_id']));
        Map<String, Object?>? data = await fetch(<String, String>{
          'submission_id': submission,
        });
        if (data == null && stage.isNotEmpty && stage != 'planning') {
          data = await fetch(<String, String>{
            'submission_id': submission,
            'tab_id': 'cropsown_${stage}_tab',
          });
        }
        if (data == null) {
          return const <_PreviousCropRecord>[];
        }
        return _previousCropRecords(
          data,
          submissionId: submission,
          summary: entry,
          includeCommon: true,
          group: submission,
          completed: completed(entry) || completed(data),
        );
      }

      Future<List<_PreviousCropRecord>> registered() async {
        final List<_PreviousCropRecord> result = <_PreviousCropRecord>[];
        if (registers.isEmpty) {
          return result;
        }
        final Map<String, Object?> entry = registers.first;
        final String internal = _scalarText(entry['internal_record_id']);
        final List<String> stages = <String>[
          for (final String stage in const <String>[
            'planning',
            'cultivation',
            'sowing',
          ])
            if (_cropStageOrder(stage) < currentStage) stage,
        ];
        final List<List<_PreviousCropRecord>> tabs = await Future.wait(
          <Future<List<_PreviousCropRecord>>>[
            for (final String stage in stages)
              () async {
                final String tab = 'cropsown_${stage}_tab';
                final Map<String, Object?>? data = await fetch(<String, String>{
                  'internal_record_id': internal,
                  'tab_id': tab,
                });
                if (data == null) {
                  return const <_PreviousCropRecord>[];
                }
                return _previousCropRecords(
                  data,
                  summary: entry,
                  includeCommon: true,
                  group: 'register:$internal:$stage',
                  completed: true,
                  tab: tab,
                );
              }(),
          ],
        );
        for (final List<_PreviousCropRecord> tab in tabs) {
          result.addAll(tab);
        }
        return result;
      }

      final Future<List<_PreviousCropRecord>> registerFuture = registered();

      bool isPlanning(Map<String, Object?> entry) {
        final int stage = stageOf(entry);
        return stage == 1 || stage == 0;
      }

      bool hasCrop(List<_PreviousCropRecord> records, {bool planning = false}) {
        return records.any(
          (_PreviousCropRecord record) =>
              !record.cluster &&
              _cropStageOrder(record.section) > 0 &&
              (!planning || _cropStageOrder(record.section) == 1) &&
              (record.land.isNotEmpty || record.crop.isNotEmpty),
        );
      }

      final List<Map<String, Object?>> planning = submissions
          .where(isPlanning)
          .toList();
      final List<Map<String, Object?>> completedPlanning = planning
          .where(completed)
          .toList();
      final List<Map<String, Object?>> draftPlanning = planning
          .where((Map<String, Object?> entry) => !completed(entry))
          .toList();
      final List<Map<String, Object?>> intermediate = submissions
          .where((Map<String, Object?> entry) => !isPlanning(entry))
          .toList();
      final List<Map<String, Object?>> completedIntermediate = intermediate
          .where(completed)
          .toList();

      final List<List<_PreviousCropRecord>> groups =
          <List<_PreviousCropRecord>>[];
      final Set<String> fetched = <String>{};

      Future<void> fetchBatch(List<Map<String, Object?>> entries) async {
        final List<Map<String, Object?>> pending = <Map<String, Object?>>[
          for (final Map<String, Object?> entry in entries)
            if (fetched.add(_scalarText(entry['submission_id']))) entry,
        ];
        for (int start = 0; start < pending.length; start += 6) {
          final int end = start + 6 < pending.length
              ? start + 6
              : pending.length;
          groups.addAll(
            await Future.wait(<Future<List<_PreviousCropRecord>>>[
              for (final Map<String, Object?> entry in pending.sublist(
                start,
                end,
              ))
                details(entry),
            ]),
          );
        }
      }

      await fetchBatch(<Map<String, Object?>>[
        ...completedPlanning.take(3),
        ...completedIntermediate.take(4),
        if (completedPlanning.isEmpty) ...draftPlanning.take(6),
      ]);

      final List<_PreviousCropRecord> registerRecords = await registerFuture;
      bool foundCompletedPlanning() =>
          hasCrop(registerRecords, planning: true) ||
          groups.any(
            (List<_PreviousCropRecord> group) =>
                group.any((_PreviousCropRecord r) => r.completed) &&
                hasCrop(group, planning: true),
          );

      // Empty drafts are common. Continue to older plans when needed.
      final List<Map<String, Object?>> remaining =
          <Map<String, Object?>>[...completedPlanning, ...draftPlanning]
              .where(
                (Map<String, Object?> entry) =>
                    !fetched.contains(_scalarText(entry['submission_id'])),
              )
              .toList();
      for (
        int start = 0;
        start < remaining.length && fetched.length < 42;
        start += 6
      ) {
        if (foundCompletedPlanning()) {
          break;
        }
        final bool foundDraft = groups.any(
          (List<_PreviousCropRecord> group) => hasCrop(group, planning: true),
        );
        if (foundDraft && !completed(remaining[start])) {
          break;
        }
        final int end = start + 6 < remaining.length
            ? start + 6
            : remaining.length;
        await fetchBatch(remaining.sublist(start, end));
      }

      if (!groups.any(hasCrop) && !hasCrop(registerRecords)) {
        await fetchBatch(
          intermediate
              .where((Map<String, Object?> entry) => !completed(entry))
              .take(4)
              .toList(),
        );
      }

      final List<List<_PreviousCropRecord>> all = <List<_PreviousCropRecord>>[
        ...groups,
        if (registerRecords.isNotEmpty) registerRecords,
      ];

      // Keep the registered stages separate so each stage retains its order.
      final Map<String, List<_PreviousCropRecord>> grouped =
          <String, List<_PreviousCropRecord>>{};
      for (final List<_PreviousCropRecord> group in all) {
        for (final _PreviousCropRecord record in group) {
          grouped
              .putIfAbsent(record.group, () => <_PreviousCropRecord>[])
              .add(record);
        }
      }

      int groupStage(List<_PreviousCropRecord> group) {
        for (final _PreviousCropRecord record in group) {
          final int stage = _cropStageOrder(record.section);
          if (stage > 0) {
            return stage;
          }
        }
        return 0;
      }

      final List<List<_PreviousCropRecord>> sorted = grouped.values
          .where(
            (List<_PreviousCropRecord> group) =>
                groupStage(group) < currentStage,
          )
          .toList();
      final Map<List<_PreviousCropRecord>, int> positions =
          Map<List<_PreviousCropRecord>, int>.identity();
      for (int i = 0; i < sorted.length; i++) {
        positions[sorted[i]] = i;
      }
      sorted.sort((a, b) {
        final bool aDone = a.first.completed;
        final bool bDone = b.first.completed;
        if (aDone != bDone) {
          return aDone ? -1 : 1;
        }
        final bool aCrop = hasCrop(a);
        final bool bCrop = hasCrop(b);
        if (aCrop != bCrop) {
          return aCrop ? -1 : 1;
        }
        // Use the most recent preceding stage first, then planning.
        final int byStage = groupStage(b).compareTo(groupStage(a));
        if (byStage != 0) {
          return byStage;
        }
        return positions[a]!.compareTo(positions[b]!);
      });

      final List<Map<String, Object?>?> farmerResults = await farmerFuture;
      return _StageCropData(
        records: <_PreviousCropRecord>[
          for (final List<_PreviousCropRecord> group in sorted) ...group,
        ],
        farmer: _planningRecord(_asMap(farmerResults[0]?['data'])),
        plots: farmerLandRecordsFromResponse(farmerResults[1]),
      );
    }

    final Future<_StageCropData> future = load().catchError(
      (Object _) => const _StageCropData(),
    );
    _stageCropData = future;
    return future;
  }

  String _stageNormalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^(crop_|season_)'), '')
        .replaceAll(RegExp(r'[\s_-]+'), '');
  }

  bool _stageSameCrop(RegistryIntakeSection section, String a, String b) {
    if (a.isEmpty || b.isEmpty) {
      return false;
    }
    if (_stageNormalize(a) == _stageNormalize(b)) {
      return true;
    }
    return _samePlanningCrop(section, a, b);
  }

  Set<String> _stageLandIds(_StageCropData data, String land) {
    if (land.isEmpty) {
      return <String>{};
    }
    final Set<String> ids = <String>{land};
    for (final Map<String, Object?> raw in data.plots) {
      final Map<String, Object?> plot = _planningRecord(raw);
      final Set<String> plotIds = <String>{
        for (final String key in const <String>[
          'record_name',
          'land_id',
          'plot_id',
          'internal_record_id',
        ])
          if (_scalarText(plot[key]).isNotEmpty) _scalarText(plot[key]),
      };
      if (plotIds.contains(land)) {
        ids.addAll(plotIds);
      }
    }
    return ids;
  }

  bool _stageCompatible(String a, String b) {
    return a.isEmpty || b.isEmpty || _stageNormalize(a) == _stageNormalize(b);
  }

  bool _stageIsCluster(RegistryIntakeSection section) {
    return section.id.toLowerCase().contains('cluster') ||
        section.title.toLowerCase().contains('cluster');
  }

  bool _stageIsCrop(_PreviousCropRecord record) {
    return !record.cluster &&
        _cropStageOrder(record.section) > 0 &&
        !record.section.toLowerCase().contains('infestation') &&
        (record.land.isNotEmpty || record.crop.isNotEmpty);
  }

  String _stageCurrentValue(String key) {
    for (final RegistryIntakeSection section
        in _schema?.sections ?? const <RegistryIntakeSection>[]) {
      if (section.isList) {
        continue;
      }
      for (final Map<String, Object?> row
          in _records[section.id] ?? const <Map<String, Object?>>[]) {
        final String value = _text(row[key]);
        if (value.isNotEmpty) {
          return value;
        }
      }
    }
    return '';
  }

  bool _stageUserChose(String key) {
    for (final List<Map<String, Object?>> rows in _records.values) {
      for (final Map<String, Object?> row in rows) {
        if (_wasManuallyEdited(row, key)) {
          return true;
        }
      }
    }
    return false;
  }

  List<_PreviousCropRecord> _stageContextRecords(_StageCropData data) {
    final List<_PreviousCropRecord> records = data.records;
    final String chosenYear = _stageUserChose('crop_year')
        ? _stageCurrentValue('crop_year')
        : '';
    final String chosenSeason = _stageUserChose('production_season')
        ? _stageCurrentValue('production_season')
        : '';

    bool allowed(_PreviousCropRecord record) =>
        _stageCompatible(chosenYear, record.year) &&
        _stageCompatible(chosenSeason, record.recordSeason);

    // Anchor the form to the latest completed plan when one is available.
    _PreviousCropRecord? primary;
    for (final bool completedOnly in const <bool>[true, false]) {
      for (final _PreviousCropRecord record in records) {
        if (_stageIsCrop(record) &&
            _cropStageOrder(record.section) == 1 &&
            (!completedOnly || record.completed) &&
            allowed(record)) {
          primary = record;
          break;
        }
      }
      if (primary != null) {
        break;
      }
    }
    if (primary == null) {
      for (final _PreviousCropRecord record in records) {
        if ((_stageIsCrop(record) || record.cluster) && allowed(record)) {
          primary = record;
          break;
        }
      }
    }
    if (primary == null) {
      for (final _PreviousCropRecord record in records) {
        if (allowed(record)) {
          primary = record;
          break;
        }
      }
    }
    if (primary == null) {
      return const <_PreviousCropRecord>[];
    }
    final _PreviousCropRecord anchor = primary;
    final List<_PreviousCropRecord> compatible = <_PreviousCropRecord>[
      for (final _PreviousCropRecord record in records)
        if (allowed(record) &&
            _stageCompatible(anchor.year, record.year) &&
            _stageCompatible(anchor.recordSeason, record.recordSeason))
          record,
    ];
    // Keep completed intermediate stages ahead for their actual values,
    // while placing the anchor plan before older plans.
    return <_PreviousCropRecord>[
      for (final _PreviousCropRecord record in compatible)
        if (record.completed && _cropStageOrder(record.section) > 1) record,
      for (final _PreviousCropRecord record in compatible)
        if (record.group == anchor.group &&
            !(record.completed && _cropStageOrder(record.section) > 1))
          record,
      for (final _PreviousCropRecord record in compatible)
        if (record.group != anchor.group &&
            !(record.completed && _cropStageOrder(record.section) > 1))
          record,
    ];
  }

  List<String> _stageFieldSources(String key) {
    const Map<String, List<String>> aliases = <String, List<String>>{
      'season': <String>['season', 'production_season'],
      'production_season': <String>['production_season', 'season'],
      'cluster_season': <String>[
        'cluster_season',
        'season',
        'production_season',
      ],
      'commodity': <String>['commodity', 'crop', 'crop_name'],
      'primary_commodity': <String>['primary_commodity', 'commodity'],
      'land_area': <String>['land_area', 'area_in_hectare', 'land_size'],
      'ownership_type': <String>[
        'ownership_type',
        'land_ownership_type',
        'land_ownership',
      ],
      'soil_fertility_type': <String>['soil_fertility_type', 'soil_fertility'],
      'seed_variety': <String>['seed_variety', 'crop_variety', 'variety'],
      'actual_crop_area': <String>[
        'actual_crop_area',
        'area_sown',
        'planned_area',
      ],
      'area_sown': <String>['area_sown', 'actual_crop_area', 'planned_area'],
      'area_harvested': <String>[
        'area_harvested',
        'area_sown',
        'actual_crop_area',
        'planned_area',
      ],
      'cluster_area_sown': <String>[
        'cluster_area_sown',
        'cluster_plan',
        'cluster_area_hectare',
      ],
      'cluster_area_harvested': <String>[
        'cluster_area_harvested',
        'cluster_area_sown',
        'cluster_plan',
      ],
      'actual_growth_duration_days': <String>[
        'actual_growth_duration_days',
        'growth_duration_days',
      ],
      'actual_seed_class': <String>['actual_seed_class', 'seed_class'],
      'actual_seed_source': <String>['actual_seed_source', 'seed_source'],
      'actual_seed_qty': <String>['actual_seed_qty', 'planned_seed_qty'],
      'seed_qty': <String>['seed_qty', 'actual_seed_qty', 'planned_seed_qty'],
      'actual_fertilizer_type': <String>[
        'actual_fertilizer_type',
        'fertilizer_type',
        'planned_fertilizer_type',
      ],
      'fertilizer_type': <String>[
        'fertilizer_type',
        'actual_fertilizer_type',
        'planned_fertilizer_type',
      ],
      'actual_fertilizer_qty': <String>[
        'actual_fertilizer_qty',
        'fertilizer_qty',
        'planned_fertilizer_qty',
      ],
      'fertilizer_qty': <String>[
        'fertilizer_qty',
        'actual_fertilizer_qty',
        'planned_fertilizer_qty',
      ],
      'actual_labor': <String>['actual_labor', 'planned_labor'],
      'actual_labour': <String>['actual_labour', 'planned_labor'],
      'actual_yield': <String>['actual_yield', 'expected_yield'],
      'qty_harvested': <String>[
        'qty_harvested',
        'actual_yield',
        'expected_yield',
      ],
      'cluster_plan': <String>['cluster_plan', 'planned_area'],
      'fayda_id': <String>['fayda_id', 'fayda_fan_id', 'foundational_id'],
      'fayda_fan_id': <String>['fayda_fan_id', 'fayda_id', 'foundational_id'],
    };
    final List<String>? known = aliases[key];
    if (known != null) {
      return known;
    }
    if (key.startsWith('actual_') && !key.contains('date')) {
      final String base = key.substring('actual_'.length);
      return <String>[key, 'planned_$base', base];
    }
    return <String>[key];
  }

  Future<void> _fillStageSection(RegistryIntakeSection section) {
    if (!_isLaterCropStage || !mounted) {
      return Future<void>.value();
    }
    final RegistryFarmer farmer = _farmer;
    final Future<_StageCropData> loading = _loadStageCropData();
    final Future<void> task = _stageFillQueue.then((_) async {
      try {
        final _StageCropData data = await loading;
        if (!mounted || !identical(farmer, _farmer)) {
          return;
        }
        await _applyStageSection(section, data, farmer);
      } on Object {
        // Leave the form available for manual entry.
      }
      if (mounted && identical(farmer, _farmer)) {
        setState(() {});
      }
    });
    _stageFillQueue = task;
    return task;
  }

  Future<void> _applyStageSection(
    RegistryIntakeSection section,
    _StageCropData data,
    RegistryFarmer farmer,
  ) async {
    final List<_PreviousCropRecord> records = _stageContextRecords(data);
    final bool cluster = _stageIsCluster(section);
    final bool infestation = section.id.toLowerCase().contains('infestation');
    List<Map<String, Object?>> rows = _records.putIfAbsent(
      section.id,
      () => <Map<String, Object?>>[],
    );

    if (section.isList && !_stageInitializedSections.contains(section.id)) {
      _stageInitializedSections.add(section.id);
      final List<_PreviousCropRecord> candidates = <_PreviousCropRecord>[
        for (final _PreviousCropRecord record in records)
          if (cluster
              ? record.cluster &&
                    (record.land.isNotEmpty ||
                        _planningValue(record.values['cluster_name'])
                            .isNotEmpty)
              : _stageIsCrop(record))
            record,
      ];
      if (!infestation && candidates.isNotEmpty) {
        // Create one row for each crop or cluster in the primary saved form.
        _PreviousCropRecord primary = candidates.first;
        for (final _PreviousCropRecord record in candidates) {
          if (record.completed && _cropStageOrder(record.section) == 1) {
            primary = record;
            break;
          }
        }
        final List<_PreviousCropRecord> primaryRows = <_PreviousCropRecord>[];
        final Set<String> unique = <String>{};
        for (final _PreviousCropRecord record in candidates) {
          if (record.group != primary.group) {
            continue;
          }
          final String identity =
              '${record.land}|${cluster ? _planningValue(record.values['cluster_name']) : _stageNormalize(record.crop)}';
          final bool conflicts = section.fields.any((
            RegistryIntakeField field,
          ) {
            if ((field.key != 'land_id' && field.key != 'cluster_land_id') ||
                field.equalsPath.isEmpty) {
              return false;
            }
            final String expected = _priorLandId(equalsPath: field.equalsPath);
            return expected.isNotEmpty &&
                record.land.isNotEmpty &&
                record.land != expected;
          });
          if (!conflicts && unique.add(identity)) {
            primaryRows.add(record);
          }
        }

        for (int i = 0; i < primaryRows.length; i++) {
          if (i < rows.length) {
            _stageRowSources[rows[i]] = primaryRows[i];
            continue;
          }
          final Map<String, Object?> row = _blank(section);
          _applyAutofill(section, row, rows.length);
          // Each additional row belongs to its own planned land.
          if (i > 0) {
            for (final String key in const <String>[
              'land_id',
              'cluster_land_id',
            ]) {
              if (row.containsKey(key)) {
                _setPlanningValue(section, rows.length, row, key, '');
              }
            }
          }
          _stageRowSources[row] = primaryRows[i];
          rows.add(row);
          if (i == 0) {
            _expanded.add('${section.id}:0');
          }
        }
      }
    }

    rows = List<Map<String, Object?>>.of(rows);
    for (final Map<String, Object?> row in rows) {
      if (!mounted || !identical(farmer, _farmer)) {
        return;
      }
      await _applyStageRow(section, row, data, records, farmer);
    }
  }

  Future<void> _applyStageRow(
    RegistryIntakeSection section,
    Map<String, Object?> row,
    _StageCropData data,
    List<_PreviousCropRecord> records,
    RegistryFarmer farmer,
  ) async {
    int indexOf() => (_records[section.id] ?? <Map<String, Object?>>[])
        .indexWhere((Map<String, Object?> item) => identical(item, row));
    if (indexOf() < 0) {
      return;
    }
    final bool cluster = _stageIsCluster(section);
    final bool infestation = section.id.toLowerCase().contains('infestation');
    final _PreviousCropRecord? assigned = _stageRowSources[row];

    String land = _first(<String>[
      _text(row['land_id']),
      _text(row['cluster_land_id']),
    ]);
    final String landKey = _fieldByKey(section, 'land_id') != null
        ? 'land_id'
        : 'cluster_land_id';

    if (section.isList && land.isEmpty) {
      if (_wasManuallyEdited(row, landKey)) {
        return;
      }
      land = assigned?.land ?? '';
      if (land.isEmpty) {
        // An additional row added by the user can use another planned crop.
        final Set<String> used = <String>{};
        for (final Map<String, Object?> other
            in _records[section.id] ?? const <Map<String, Object?>>[]) {
          if (!identical(other, row)) {
            used.add('${_text(other[landKey])}|${_text(other['commodity'])}');
          }
        }
        for (final _PreviousCropRecord record in records) {
          if ((cluster ? record.cluster : _stageIsCrop(record)) &&
              record.land.isNotEmpty &&
              !used.contains('${record.land}|${record.crop}')) {
            land = record.land;
            _stageRowSources[row] = record;
            break;
          }
        }
      }
      if (land.isEmpty) {
        land = _priorLandId();
      }
    }

    final Set<String> landIds = _stageLandIds(data, land);
    String crop = _text(row['commodity']);
    if (crop.isEmpty && !_wasManuallyEdited(row, 'commodity')) {
      final _PreviousCropRecord? source = _stageRowSources[row];
      if (source != null &&
          !source.cluster &&
          (land.isEmpty || landIds.contains(source.land))) {
        crop = source.crop;
      }
      if (crop.isEmpty) {
        for (final _PreviousCropRecord record in records) {
          if (_stageIsCrop(record) &&
              record.crop.isNotEmpty &&
              (land.isEmpty || landIds.contains(record.land))) {
            crop = record.crop;
            break;
          }
        }
      }
    }

    bool sameLand(_PreviousCropRecord record) =>
        land.isNotEmpty && landIds.contains(record.land);

    final List<_PreviousCropRecord> matchingCrops = <_PreviousCropRecord>[
      for (final _PreviousCropRecord record in records)
        if (_stageIsCrop(record) &&
            (sameLand(record) || (land.isEmpty && record.land.isEmpty)) &&
            (crop.isEmpty ||
                record.crop.isEmpty ||
                _stageSameCrop(section, crop, record.crop)))
          record,
    ];
    final List<_PreviousCropRecord> matchingClusters = <_PreviousCropRecord>[
      for (final _PreviousCropRecord record in records)
        if (record.cluster && sameLand(record)) record,
    ];

    Map<String, Object?> plot = const <String, Object?>{};
    for (final Map<String, Object?> raw in data.plots) {
      final Map<String, Object?> candidate = _planningRecord(raw);
      if (landIds.any(
        (String id) => const <String>[
          'record_name',
          'land_id',
          'plot_id',
          'internal_record_id',
        ].any((String key) => _scalarText(candidate[key]) == id),
      )) {
        plot = candidate;
        break;
      }
    }

    final List<Map<String, Object?>> common = <Map<String, Object?>>[
      for (final _PreviousCropRecord record in records)
        if (!record.cluster &&
            _cropStageOrder(record.section) == 0 &&
            !record.section.toLowerCase().contains('infestation'))
          record.values,
    ];

    final List<Map<String, Object?>> sources;
    if (!section.isList) {
      sources = <Map<String, Object?>>[
        ...common,
        for (final _PreviousCropRecord record in records)
          if (_stageIsCrop(record)) record.values,
        data.farmer,
      ];
    } else if (cluster) {
      sources = <Map<String, Object?>>[
        for (final _PreviousCropRecord record in matchingClusters)
          record.values,
        for (final _PreviousCropRecord record in matchingCrops) record.values,
      ];
    } else if (infestation) {
      sources = <Map<String, Object?>>[
        for (final _PreviousCropRecord record in records)
          if (record.section.toLowerCase().contains('infestation') &&
              sameLand(record) &&
              (crop.isEmpty ||
                  record.crop.isEmpty ||
                  _stageSameCrop(section, crop, record.crop)))
            record.values,
        for (final _PreviousCropRecord record in matchingCrops)
          <String, Object?>{
            'land_id': record.land,
            'commodity': record.crop,
            'cluster_status': record.values['cluster_status'],
          },
      ];
    } else {
      sources = <Map<String, Object?>>[
        for (final _PreviousCropRecord record in matchingCrops) record.values,
      ];
    }

    final String initialLand = _text(row[landKey]);
    final String initialCrop = _text(row['commodity']);
    bool active() =>
        mounted &&
        identical(farmer, _farmer) &&
        indexOf() >= 0 &&
        (_text(row[landKey]) == initialLand ||
            (_text(row[landKey]) == land && initialLand.isEmpty)) &&
        (_text(row['commodity']) == initialCrop ||
            (_text(row['commodity']) == _stageFilledCrop(row)));

    bool canFill(String key) {
      if (_wasManuallyEdited(row, key)) {
        return false;
      }
      if (_text(row[key]).isEmpty) {
        return true;
      }
      final int index = indexOf();
      return index >= 0 &&
          _isAutofilled(section, index, key) &&
          !(_stageFilled[row]?.contains(key) ?? false);
    }

    void set(String key, Object value) {
      final int index = indexOf();
      if (index < 0) {
        return;
      }
      _setPlanningValue(section, index, row, key, value);
      final Set<String> filled = _stageFilled[row] ?? <String>{};
      filled.add(key);
      _stageFilled[row] = filled;
    }

    Future<void> fill(RegistryIntakeField field, Object? raw) async {
      final String key = field.key;
      if (raw == null || !active() || !canFill(key)) {
        return;
      }
      if (field.picksMany) {
        final Object? decoded = _planningDecode(raw);
        final List<String> values = decoded is List
            ? <String>[
                for (final Object? item in decoded)
                  if (_planningValue(item).isNotEmpty) _planningValue(item),
              ]
            : _strings(decoded);
        if (values.isEmpty) {
          return;
        }
        final RegistryIntakeSource? source = field.source;
        if (source != null) {
          await _loadOptions(
            field,
            parent: source.dependsOnParent
                ? _text(row[field.parentKey])
                : (source.parent == 'ET' ? 'ET' : ''),
          );
        }
        if (!active() || !canFill(key)) {
          return;
        }
        final List<RegistryIntakeOption> options = field.options.isNotEmpty
            ? field.options
            : _loadedOptions(field, row);
        final List<String> resolved = <String>[];
        for (final String value in values) {
          final RegistryIntakeOption? match = _matchOption(options, value);
          if (match != null && _optionAllowed(field, row, match)) {
            resolved.add(match.id);
          } else if (options.isEmpty) {
            resolved.add(value);
          }
        }
        if (resolved.isNotEmpty) {
          set(key, resolved);
        }
        return;
      }

      String value = _planningValue(raw);
      if (value.isEmpty || value.toLowerCase() == 'null') {
        return;
      }
      if (key == 'land_id' || key == 'cluster_land_id') {
        set(key, value);
        return;
      }
      String resolved = await _validatedPlanningValue(
        section,
        row,
        field,
        value,
      );
      if (resolved.isEmpty && field.chooses && !field.picksMany) {
        final List<RegistryIntakeOption> options = field.options.isNotEmpty
            ? field.options
            : _loadedOptions(field, row);
        // The saved value is still usable if the option list is unavailable.
        if (options.isEmpty) {
          resolved = value;
        }
      }
      if (resolved.isEmpty || !active() || !canFill(key)) {
        return;
      }
      value = resolved;
      set(key, value);
    }

    const Set<String> skipped = <String>{
      'farmer_id',
      'internal_record_id',
      'link_internal_record_id',
      'submission_id',
      'record_name',
      'application_reference',
      'infestation_id',
      'record_status',
      'created_at',
      'created_by',
      'geo_code_hierarchy_json',
      'geo_lowest_level_value_id',
      'crop_map_location',
    };
    const Set<String> locationKeys = <String>{
      'region',
      'zone',
      'woreda',
      'kebele',
      'other_kebele',
      'sub_kebele',
      'cluster_region',
      'cluster_zone',
      'cluster_woreda',
      'cluster_kebele',
    };
    const Set<String> clusterKeys = <String>{
      'cluster_id',
      'cluster_name',
      'cluster_status',
      'cluster_season',
      'agro_ecological_zone',
      'cluster_area_hectare',
      'cluster_area_timad',
      'cluster_area_sown',
      'cluster_area_harvested',
      'cluster_plan',
      'fpc_type',
      'leader',
      'co_leader',
      'coordinator',
      'secretary',
      'secondary_commodity',
      'number_of_smallholders',
    };

    // Fill identifying fields first so dependent dropdowns can resolve.
    final List<RegistryIntakeField> fields = <RegistryIntakeField>[
      ...section.fields.where(
        (RegistryIntakeField f) =>
            f.key == 'land_id' ||
            f.key == 'cluster_land_id' ||
            f.key == 'commodity',
      ),
      ...section.fields.where(
        (RegistryIntakeField f) =>
            f.key != 'land_id' &&
            f.key != 'cluster_land_id' &&
            f.key != 'commodity',
      ),
    ];

    for (final RegistryIntakeField field in fields) {
      if (!active()) {
        return;
      }
      final String key = field.key;
      if (skipped.contains(key) ||
          field.widget == 'oan-ethiopian-twin' ||
          field.widget == 'oan-geo-point' ||
          field.widget == 'geo-hierarchy' ||
          field.picksAnimal ||
          key == 'latitude' ||
          key == 'longitude' ||
          key == 'crop_latitude' ||
          key == 'crop_longitude' ||
          !canFill(key)) {
        continue;
      }

      if (key == 'land_id' || key == 'cluster_land_id') {
        if (land.isNotEmpty) {
          await fill(field, land);
        }
        continue;
      }
      if (key == 'commodity' && crop.isNotEmpty) {
        await fill(field, crop);
        if (_text(row[key]).isNotEmpty) {
          continue;
        }
      }

      // Keep the currently signed-in development agent.
      if (const <String>{
            'da_name',
            'da_mobile_number',
            'surveyor_name',
            'surveyor_mobile_number',
          }.contains(key) &&
          _text(row[key]).isNotEmpty) {
        continue;
      }

      final List<Map<String, Object?>> fieldSources = <Map<String, Object?>>[
        ...sources,
      ];
      if (section.isList && !cluster && clusterKeys.contains(key)) {
        fieldSources.addAll(<Map<String, Object?>>[
          for (final _PreviousCropRecord record in matchingClusters)
            record.values,
        ]);
      }
      if (section.isList && !infestation) {
        if (locationKeys.contains(key) ||
            const <String>{
              'land_area',
              'ownership_type',
              'soil_fertility_type',
            }.contains(key)) {
          fieldSources.add(plot);
        }
        if (locationKeys.contains(key) ||
            const <String>{
              'season',
              'production_season',
              'crop_year',
              'supervisor_name',
              'supervisor_mobile_number',
            }.contains(key)) {
          fieldSources.addAll(common);
        }
        if (locationKeys.contains(key)) {
          fieldSources.add(data.farmer);
        }
      }

      for (final Map<String, Object?> source in fieldSources) {
        Object? raw;
        if (key == 'fayda_fan_id' || key == 'fayda_id') {
          raw = _faydaFrom(source);
        } else if (key == 'is_plot_registered') {
          raw = source[key];
          if (_planningValue(raw).isEmpty) {
            final String inverse = _planningValue(
              source['is_plot_not_registered'],
            );
            if (inverse == 'true' || inverse == 'false') {
              raw = inverse == 'true' ? 'false' : 'true';
            }
          }
        } else if (key == 'is_plot_not_registered') {
          raw = source[key];
          if (_planningValue(raw).isEmpty) {
            final String inverse = _planningValue(source['is_plot_registered']);
            if (inverse == 'true' || inverse == 'false') {
              raw = inverse == 'true' ? 'false' : 'true';
            }
          }
        } else {
          for (final String alias in _stageFieldSources(key)) {
            final Object? candidate = source[alias];
            if (field.picksMany) {
              if (_strings(_planningDecode(candidate)).isNotEmpty) {
                raw = candidate;
                break;
              }
            } else if (_planningValue(candidate).isNotEmpty) {
              raw = candidate;
              break;
            }
          }
        }

        if (_planningValue(raw).isEmpty &&
            const <String>{
              'region',
              'zone',
              'woreda',
              'kebele',
            }.contains(key)) {
          final Object? hierarchy = _planningMap(
            source['geo_code_hierarchy_json'],
          )['hierarchy'];
          if (hierarchy is List) {
            for (final Object? item in hierarchy) {
              final Map<String, Object?> entry = _asMap(item);
              if (_text(entry['level']) == key ||
                  _text(entry['level_mnemonic']) == key) {
                raw = entry['level_value_id'];
                break;
              }
            }
          }
          if (_planningValue(raw).isEmpty) {
            raw = source['${key}_name'];
          }
        }

        // Common farmer records must not supply unrelated crop values.
        if (!section.isList &&
            !const <String>{
              'fayda_fan_id',
              'fayda_id',
              'farmer_name',
              'crop_year',
              'production_season',
              'season',
              'region',
              'zone',
              'woreda',
              'kebele',
              'other_kebele',
              'sub_kebele',
              'supervisor_name',
              'supervisor_mobile_number',
              'da_name',
              'da_mobile_number',
              'phone',
            }.contains(key)) {
          continue;
        }

        await fill(field, raw);
        if (!active()) {
          return;
        }
        if (_stageFilled[row]?.contains(key) ?? false) {
          break;
        }
      }
    }

    final RegistryIntakeField? clusterStatus = _fieldByKey(
      section,
      'cluster_status',
    );
    if (section.isList &&
        clusterStatus != null &&
        active() &&
        canFill('cluster_status') &&
        matchingClusters.any(
          (_PreviousCropRecord record) =>
              _planningValue(record.values['cluster_name']).isNotEmpty ||
              _planningValue(record.values['cluster_id']).isNotEmpty,
        )) {
      final RegistryIntakeSource? source = clusterStatus.source;
      if (source != null) {
        await _loadOptions(
          clusterStatus,
          parent: source.dependsOnParent
              ? _text(row[clusterStatus.parentKey])
              : (source.parent == 'ET' ? 'ET' : ''),
        );
      }
      final List<RegistryIntakeOption> options =
          clusterStatus.options.isNotEmpty
          ? clusterStatus.options
          : _loadedOptions(clusterStatus, row);
      for (final RegistryIntakeOption option in options) {
        if (const <String>{
          'cluster',
          'clustered',
        }.contains(option.id.toLowerCase())) {
          await fill(
            clusterStatus,
            clusterStatus.picksMany ? <String>[option.id] : option.id,
          );
          break;
        }
      }
    }

    for (final (String, String) pair in const <(String, String)>[
      ('latitude', 'longitude'),
      ('crop_latitude', 'crop_longitude'),
    ]) {
      if (!active()) {
        return;
      }
      if (_fieldByKey(section, pair.$1) == null ||
          _fieldByKey(section, pair.$2) == null ||
          !canFill(pair.$1) ||
          !canFill(pair.$2)) {
        continue;
      }
      (String, String)? coordinates;
      for (final Map<String, Object?> source in <Map<String, Object?>>[
        ...sources,
        plot,
        ...common,
        data.farmer,
      ]) {
        if (pair.$1 == 'crop_latitude') {
          coordinates = _planningPair(
            source['crop_latitude'],
            source['crop_longitude'],
          );
        }
        coordinates ??= _planningCoordinates(source);
        if (coordinates != null) {
          break;
        }
      }
      if (coordinates != null) {
        set(pair.$1, coordinates.$1);
        set(pair.$2, coordinates.$2);
      }
    }

    // Use crop master data for descriptive fields missing from earlier forms.
    final RegistryIntakeField? commodityField = _fieldByKey(
      section,
      'commodity',
    );
    final String selectedCrop = _text(row['commodity']);
    if (commodityField != null && selectedCrop.isNotEmpty && active()) {
      final RegistryIntakeSource? source = commodityField.source;
      if (source != null && !source.dependsOnParent) {
        await _loadOptions(
          commodityField,
          parent: source.parent == 'ET' ? 'ET' : '',
        );
      }
      final List<RegistryIntakeOption> options =
          commodityField.options.isNotEmpty
          ? commodityField.options
          : _loadedOptions(commodityField, row);
      RegistryIntakeOption? match = _matchOption(options, selectedCrop);
      if (match == null) {
        for (final RegistryIntakeOption option in options) {
          if (_stageSameCrop(section, option.id, selectedCrop)) {
            match = option;
            break;
          }
        }
      }
      if (match != null) {
        for (final RegistryIntakeField field in section.fields) {
          final String key = field.key;
          String attribute = '';
          switch (key) {
            case 'local_name':
            case 'scientific_name':
            case 'growth_duration_days':
            case 'cropping_system':
            case 'crop_category':
            case 'plot_category':
              attribute = key;
            case 'actual_growth_duration_days':
              attribute = 'growth_duration_days';
          }
          if (attribute.isNotEmpty && canFill(key)) {
            await fill(field, _cropAttribute(match.attributes, attribute));
          }
        }
      }
    }

    if (active()) {
      final RegistryIntakeField? hectares = _fieldByKey(
        section,
        'cluster_area_hectare',
      );
      final num? timad = num.tryParse(_text(row['cluster_area_timad']));
      if (hectares != null &&
          timad != null &&
          _text(row['cluster_area_hectare']).isEmpty &&
          !_wasManuallyEdited(row, 'cluster_area_hectare')) {
        set('cluster_area_hectare', (timad * 0.25).toString());
      }
      final int index = indexOf();
      for (final RegistryIntakeField field in section.fields) {
        if (_stageFilled[row]?.contains(field.key) ?? false) {
          _applyFieldEffects(section, index, field, row);
        }
      }
    }
  }

  String _stageFilledCrop(Map<String, Object?> row) {
    return (_stageFilled[row]?.contains('commodity') ?? false)
        ? _text(row['commodity'])
        : '\u0000';
  }

  Future<void> _changeStageSelection(
    RegistryIntakeSection section,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    if (!_isLaterCropStage) {
      return;
    }
    final bool land = field.key == 'land_id' || field.key == 'cluster_land_id';
    final bool crop = field.key == 'commodity';
    final bool context =
        field.key == 'crop_year' || field.key == 'production_season';
    if (!land && !crop && !context) {
      return;
    }

    void clear(RegistryIntakeSection target) {
      final List<Map<String, Object?>> rows =
          _records[target.id] ?? <Map<String, Object?>>[];
      for (int i = 0; i < rows.length; i++) {
        final Map<String, Object?> current = rows[i];
        if (!context && !identical(current, row)) {
          continue;
        }
        final Set<String> filled = _stageFilled[current] ?? <String>{};
        for (final String key in filled.toList()) {
          if (_wasManuallyEdited(current, key)) {
            continue;
          }
          if (crop &&
              const <String>{
                'land_id',
                'cluster_land_id',
                'land_area',
                'ownership_type',
                'soil_fertility_type',
                'region',
                'zone',
                'woreda',
                'kebele',
                'latitude',
                'longitude',
                'season',
              }.contains(key)) {
            continue;
          }
          final RegistryIntakeField? targetField = _fieldByKey(target, key);
          _setPlanningValue(
            target,
            i,
            current,
            key,
            targetField?.picksMany == true ? <String>[] : '',
          );
        }
        _stageFilled[current] = null;
        _stageRowSources[current] = null;
      }
    }

    if (context) {
      for (final RegistryIntakeSection target
          in _schema?.sections ?? const <RegistryIntakeSection>[]) {
        clear(target);
      }
    } else {
      clear(section);
    }
    if (mounted) {
      setState(() {});
    }
    if (context) {
      final RegistryIntakeForm? schema = _schema;
      if (schema != null) {
        for (int i = 0; i <= _step && i < schema.sections.length; i++) {
          await _fillStageSection(schema.sections[i]);
        }
      }
    } else {
      await _fillStageSection(section);
    }
  }

  Future<void> _selectPlanningLand(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
    String id,
  ) async {
    RegistryIntakeOption? selected;
    for (final RegistryIntakeOption option in _landOptions) {
      if (option.id == id) {
        selected = option;
        break;
      }
    }
    if (selected == null) {
      return;
    }
    final Map<String, Object?> plot = selected.attributes;
    final String previous = _text(row[field.key]);

    void fill(
      RegistryIntakeSection target,
      int targetIndex,
      Map<String, Object?> targetRow,
      String landId,
    ) {
      final Map<String, String> values = _planningValues(
        _isPlanningDetails(target) ? target : section,
        plot,
      );
      if (_text(targetRow['land_id']) != landId) {
        _clearAdditionalPlanningValues(target, targetIndex, targetRow);
      }
      _setPlanningValue(target, targetIndex, targetRow, 'land_id', landId);
      for (final RegistryIntakeField other in target.fields) {
        if (other.key == 'land_id' || !values.containsKey(other.key)) {
          continue;
        }
        if (!_isPlanningDetails(target) &&
            (!other.readOnly ||
                !const <String>{
                  'region',
                  'zone',
                  'woreda',
                  'kebele',
                  'latitude',
                  'longitude',
                }.contains(other.key))) {
          continue;
        }
        if (!_canFillPlanningField(target, targetIndex, other, targetRow)) {
          continue;
        }
        final String value = values[other.key] ?? '';
        _setPlanningValue(
          target,
          targetIndex,
          targetRow,
          other.key,
          other.picksMany ? _strings(value) : value,
        );
      }
      _autofilled['${target.id}:$targetIndex']?.remove('land_id');
    }

    final List<(RegistryIntakeSection, Map<String, Object?>)> changed =
        <(RegistryIntakeSection, Map<String, Object?>)>[(section, row)];
    setState(() {
      row[field.key] = id;
      _openMenu = null;
      fill(section, index, row, id);

      // Keep carried cluster land IDs consistent when the user goes back
      // and chooses a different plot.
      final RegistryIntakeForm? schema = _schema;
      if (schema != null && previous.isNotEmpty && previous != id) {
        final int start = schema.sections.indexOf(section);
        for (int i = start + 1; i < schema.sections.length; i++) {
          final RegistryIntakeSection later = schema.sections[i];
          if (_fieldByKey(later, 'land_id') == null ||
              !later.title.toLowerCase().contains('cluster')) {
            continue;
          }
          final List<Map<String, Object?>> rows =
              _records[later.id] ?? <Map<String, Object?>>[];
          for (int j = 0; j < rows.length; j++) {
            if (_text(rows[j]['land_id']) == previous &&
                _isAutofilled(later, j, 'land_id')) {
              fill(later, j, rows[j], id);
              _autofilled
                  .putIfAbsent('${later.id}:$j', () => <String>{})
                  .add('land_id');
              changed.add((later, rows[j]));
            }
          }
        }
      }
    });

    try {
      for (final (RegistryIntakeSection target, Map<String, Object?> targetRow)
          in changed) {
        await _resolveAutofill(target, targetRow);
      }
      if (mounted && _text(row['land_id']) == id) {
        await _derivePlanningValues(section, index);
      }
    } on Object {
      // Keep the selected land if its descriptive options cannot be loaded.
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _fillCarriedClusterLand(RegistryIntakeSection section) {
    final RegistryIntakeForm? schema = _schema;
    if (schema == null) {
      return;
    }
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      final Map<String, Object?> row = rows[index];
      final String landId = _text(row['land_id']);
      if (landId.isEmpty) {
        continue;
      }
      Map<String, Object?>? source;
      for (final RegistryIntakeSection earlier in schema.sections) {
        if (earlier.fields.any(
          (RegistryIntakeField field) => _isPlanningLand(earlier, field),
        )) {
          for (final Map<String, Object?> candidate
              in _records[earlier.id] ?? <Map<String, Object?>>[]) {
            if (_text(candidate['land_id']) == landId) {
              source = candidate;
              break;
            }
          }
        }
        if (source != null) {
          break;
        }
      }
      if (source == null) {
        continue;
      }
      for (final RegistryIntakeField field in section.fields) {
        if (!field.readOnly ||
            !const <String>{
              'region',
              'zone',
              'woreda',
              'kebele',
              'latitude',
              'longitude',
            }.contains(field.key)) {
          continue;
        }
        final String value = _text(source[field.key]);
        if (value.isEmpty) {
          continue;
        }
        row[field.key] = value;
        _autofilled
            .putIfAbsent('${section.id}:$index', () => <String>{})
            .add(field.key);
        final TextEditingController? controller =
            _controllers['${section.id}:$index:${field.key}'];
        if (controller != null) {
          controller.text = value;
        }
      }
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
    if (_isPlanningDetails(section)) {
      Map<String, Object?> plot = const <String, Object?>{};
      for (final RegistryIntakeOption option in _landOptions) {
        if (option.id == _text(row['land_id'])) {
          plot = option.attributes;
          break;
        }
      }
      final Map<String, String> values = _planningValues(section, plot);
      for (final RegistryIntakeField field in section.fields) {
        final String value = values[field.key] ?? '';
        if (field.key != 'land_id' &&
            !field.picksMany &&
            value.isNotEmpty &&
            _canFillPlanningField(section, rows.length, field, row)) {
          _setPlanningValue(section, rows.length, row, field.key, value);
        }
      }
    }
    _applySeedEffects(section, rows.length, row);
    await _resolveAutofill(section, row);
    if (_isPlanningDetails(section)) {
      // The new row is not in the list yet.
      rows.add(row);
      try {
        await _derivePlanningValues(section, rows.length - 1);
      } finally {
        rows.remove(row);
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      rows.add(row);
      _expanded
        ..clear()
        ..add('${section.id}:${rows.length - 1}');
    });
    if (_isPlanningDetails(section)) {
      unawaited(_fillAdditionalPlanningValues(section, row));
    } else if (_isPlanningCluster(section)) {
      unawaited(_fillAdditionalClusterValues(section));
    } else if (_isLaterCropStage) {
      unawaited(_fillStageSection(section));
    } else if (_isLivestock) {
      _livestock.touched = true;
      _livestock.errors.remove(section.id);
      _deriveLivestock(section);
    }
  }

  void _removeRecord(RegistryIntakeSection section, int index) {
    final List<Map<String, Object?>> rows = _records[section.id]!;
    if (rows.length <= 1 && section.needsRecord) {
      return;
    }
    if (_isLivestock) {
      if (!_livestockSaved(section)) {
        _removeLivestockRecord(section, index);
      }
      return;
    }
    setState(() {
      rows.removeAt(index);
      _expanded.remove('${section.id}:$index');
    });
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
                      else if (_isLivestock && _error != null)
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
                          key: _isLivestock
                              ? const Key('livestock-intake-error')
                              : null,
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
        if (_isLivestock && _livestock.restored) ...<Widget>[
          _livestockDraftNotice(),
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
                if (_livestockSaved(section)) ...<Widget>[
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
                if (_error != null &&
                    !_isLivestock &&
                    _error != _submitError) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.priceDown,
                    ),
                  ),
                ],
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
      onTap: index < _step && !(_isLivestock && _busy)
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
      if (_isLivestock && rows.isEmpty) _livestockEmptyList(),
      for (int index = 0; index < rows.length; index++) ...<Widget>[
        _recordCard(section, index, rows[index], l10n),
        const SizedBox(height: 12),
      ],
      if (_isLivestock && _livestock.errors[section.id] != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _livestockErrorText(
            section.id,
            _livestock.errors[section.id]!,
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _livestockSaved(section)
              ? null
              : () => _addRecord(section),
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
                if (!_livestockSaved(section))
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
      final String errorKey = _cropErrorKey(section, index, field.key);
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _field(section, index, field, row),
              if (_cropFieldErrors[errorKey] != null)
                _livestockErrorText(errorKey, _cropFieldErrors[errorKey]!),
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
    final bool required = field.requiredIn(
      row,
      hideUntilShown: widget.formName == 'livestock',
    );
    final bool cultivationLocked =
        _cultivationFieldLocked(section, index, field, row);
    final bool readOnlyField = field.readOnly || cultivationLocked;
    final bool planningLand = _isPlanningLand(section, field);
    if (_isLivestock &&
        (field.readOnly ||
            field.computesAge ||
            _livestockSaved(section) ||
            (!section.isList &&
                field.key != 'farmer_id' &&
                _livestock.locked.contains(field.key)))) {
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
    if (planningLand || field.chooses || field.options.isNotEmpty) {
      final String menuId = '${section.id}:$index:${field.key}';
      final List<RegistryIntakeOption> options = planningLand
          ? _landOptions
          : _optionsFor(field, row);
      return ReportFieldLabel(
        label: field.label,
        required: required,
        child: AppSelectMenu(
          label: '',
          hint: field.placeholder.isEmpty || planningLand
              ? AppLocalizations.of(context).cropSelectNamed(field.label)
              : field.placeholder,
          value: planningLand
              ? _planningLandLabel(row, field)
              : _labelFor(field, row),
          open: _openMenu == menuId,
          options: <AppSelectOption>[
            for (final RegistryIntakeOption option in options)
              AppSelectOption(
                id: option.id,
                label: planningLand
                    ? _planningLandOptionLabel(option, field)
                    : option.label,
              ),
          ],
          selectedId: field.picksMany ? '' : _text(row[field.key]),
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
          text: _isLivestock ? _livestockDateLabel(value) : value,
          hint: field.placeholder.isEmpty
              ? AppLocalizations.of(context).cropSelectNamed(field.label)
              : field.placeholder,
          autofilled: auto,
          icon: Icons.calendar_today_outlined,
          menu: true,
          onTap: readOnlyField
              ? null
              : () => _pickDate(section, index, field, row),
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
        hint: readOnlyField && controller.text.isEmpty
            ? AppLocalizations.of(context).cropFilledByForm
            : (field.placeholder.isEmpty
                  ? AppLocalizations.of(context).cropEnterNamed(field.label)
                  : field.placeholder),
        autofilled: auto || (readOnlyField && controller.text.isNotEmpty),
        readOnly:
            readOnlyField ||
            (_isLivestock &&
                field.key == 'farmer_id' &&
                _text(row[field.key]).isNotEmpty) ||
            (_isCropPlanning &&
                field.key == 'land_id' &&
                (section.id == 'cropsown_cluster_details_section_01' ||
                    section.title.toLowerCase().contains('cluster'))),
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
          if (_isLaterCropStage &&
              (field.key == 'land_id' || field.key == 'cluster_land_id')) {
            unawaited(_changeStageSelection(section, field, row));
          }
          if (field.key == 'cluster_area_timad') {
            _syncClusterHectares(section, index, row, next);
          }
          if (_isLivestock) {
            if (_livestock.errors.containsKey(
              _livestockErrorKey(section, index, field.key),
            )) {
              setState(() => _clearLivestockError(section, index, field.key));
            }
            if (field.numeric) {
              final String? negative = registryNegativeNumberMessage(field, next);
              if (negative != null) {
                _livestock.errors[_livestockErrorKey(section, index, field.key)] =
                    negative;
              }
            }
            if (section.isList) {
              _refreshLivestockCount(section);
            }
          } else if (field.numeric) {
            final String id = _cropErrorKey(section, index, field.key);
            final String? negative = registryNegativeNumberMessage(field, next);
            setState(() {
              if (negative == null) {
                _cropFieldErrors.remove(id);
              } else {
                _cropFieldErrors[id] = negative;
              }
            });
          }
        },
      ),
    );
  }

  void _syncClusterHectares(
    RegistryIntakeSection section,
    int index,
    Map<String, Object?> row,
    String timad,
  ) {
    final num? value = num.tryParse(timad.replaceAll(',', ''));
    if (value == null) {
      return;
    }
    final String hectares = (value * 0.25).toString();
    row['cluster_area_hectare'] = hectares;
    _autofilled
        .putIfAbsent('${section.id}:$index', () => <String>{})
        .add('cluster_area_hectare');
    final RegistryIntakeField? field = _fieldByKey(
      section,
      'cluster_area_hectare',
    );
    if (field != null) {
      _controller(section, index, field, row).text = hectares;
    }
    setState(() {});
  }

  Widget _footer(AppLocalizations l10n) {
    final int sections = _schema?.sections.length ?? 0;
    return ReportStepFooter(
      onPrevious: _step == 0 || _busy ? null : _previous,
      onNext: _busy ? null : _saveNext,
      onSaveDraft: _isLivestock ? () => _saveLivestockDraft(l10n) : null,
      nextLabel: _isLivestock && _step == sections - 1
          ? l10n.cropSubmitAction
          : null,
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

class _PreviousCropRecord {
  const _PreviousCropRecord({
    required this.section,
    required this.values,
    required this.cluster,
    this.submissionId = '',
    this.year = '',
    this.season = '',
    this.group = '',
    this.completed = false,
  });

  final String section;
  final Map<String, Object?> values;
  final bool cluster;
  final String submissionId;
  final String year;
  final String season;
  final String group;
  final bool completed;

  String get land => _first(<String>[
    _planningValue(values['land_id']),
    _planningValue(values['cluster_land_id']),
  ]);

  String get crop => _first(<String>[
    for (final String key in const <String>[
      'commodity',
      'commodity_id',
      'commodity_code',
      'crop',
      'crop_name',
    ])
      _planningValue(values[key]),
  ]);

  String get recordSeason => _first(<String>[
    _planningValue(values['season']),
    _planningValue(values['production_season']),
    season,
  ]);
}

class _StageCropData {
  const _StageCropData({
    this.records = const <_PreviousCropRecord>[],
    this.farmer = const <String, Object?>{},
    this.plots = const <Map<String, Object?>>[],
  });

  final List<_PreviousCropRecord> records;
  final Map<String, Object?> farmer;
  final List<Map<String, Object?>> plots;
}

int _cropStageOrder(String value) {
  final String text = value.toLowerCase();
  if (text.contains('planning')) return 1;
  if (text.contains('cultivation')) return 2;
  if (text.contains('sowing')) return 3;
  if (text.contains('harvest')) return 4;
  return 0;
}

String _cropFormStage(String formId) {
  return const <String, String>{
        '5bf0068c-ce19-46f8-874c-7147997f793b': 'planning',
        '6be15ab9-0f1b-4c38-995f-395d52a1b17a': 'cultivation',
        '4a7c2c98-0ffb-41d8-8fea-f22349823675': 'sowing',
        '52150a37-153d-496d-9cd9-2a3815d6e13b': 'harvesting',
      }[formId] ??
      '';
}

List<_PreviousCropRecord> _previousCropRecords(
  Map<String, Object?> data, {
  String submissionId = '',
  Map<String, Object?> summary = const <String, Object?>{},
  bool includeCommon = false,
  String group = '',
  bool completed = false,
  String tab = '',
}) {
  final List<(String, Map<String, Object?>)> sections =
      <(String, Map<String, Object?>)>[];
  void walk(Object? node, int depth) {
    if (depth > 8) {
      return;
    }
    if (node is List) {
      for (final Object? item in node) {
        walk(item, depth + 1);
      }
    } else if (node is Map) {
      final Map<String, Object?> map = _asMap(node);
      final String id = _scalarText(map['section_id']);
      final Object? records =
          map['records'] ?? map['section_payload'] ?? map['rows'];
      if (id.isNotEmpty && records is List) {
        for (final Object? record in records) {
          if (record is Map) {
            sections.add((id, _planningRecord(_asMap(record))));
          }
        }
        return;
      }
      // Registered crop sections can identify themselves only by register.
      if (id.isEmpty &&
          map.containsKey('section_register_id') &&
          records is List) {
        for (final Object? record in records) {
          if (record is! Map) {
            continue;
          }
          final Map<String, Object?> values = _planningRecord(_asMap(record));
          final String register = _scalarText(map['section_register_id']);
          final String stage = tab.contains('cultivation')
              ? 'cultivation'
              : tab.contains('sowing')
              ? 'sowing'
              : tab.contains('harvest')
              ? 'harvest'
              : 'planning';
          String inferred;
          if (register == '0c0343ca-bac1-5c41-ae5d-72476fa21033') {
            inferred = 'cropsown_planning_details_section_01';
          } else if (register == '62098187-a3f7-517a-be6d-b25da981153e') {
            inferred = 'cropsown_cluster_details_section_01';
          } else if (values.containsKey('infestation_type') ||
              values.containsKey('infestation_id')) {
            inferred = 'cropsown_infestation_details_section_01';
          } else if (values.containsKey('cluster_name') &&
                  !values.containsKey('commodity') ||
              values.containsKey('primary_commodity') ||
              values.containsKey('fpc_type')) {
            inferred = stage == 'planning'
                ? 'cropsown_cluster_details_section_01'
                : 'cropsown_${stage}_cluster_details_section_01';
          } else if (values.containsKey('commodity') ||
              values.containsKey('land_id')) {
            inferred = 'cropsown_${stage}_details_section_01';
          } else {
            inferred = 'crop_farmer_lookup';
          }
          sections.add((inferred, values));
        }
        return;
      }
      for (final String key in const <String>[
        'tabs',
        'sections',
        'section_payloads',
        'records',
      ]) {
        walk(map[key], depth + 1);
      }
    }
  }

  walk(data, 0);
  final Map<String, Object?> flatSummary = _planningRecord(summary);
  final Map<String, Object?> flatData = _planningRecord(data);
  if (sections.isEmpty &&
      (_planningValue(flatData['commodity']).isNotEmpty ||
          _planningValue(flatData['primary_commodity']).isNotEmpty)) {
    final bool cluster =
        _planningValue(flatData['commodity']).isEmpty &&
        _planningValue(flatData['primary_commodity']).isNotEmpty;
    sections.add((
      cluster
          ? 'cropsown_cluster_details_section_01'
          : 'cropsown_planning_details_section_01',
      flatData,
    ));
  }

  String context(List<String> keys) {
    return _first(<String>[
      for (final (String, Map<String, Object?>) section in sections)
        for (final String key in keys) _planningValue(section.$2[key]),
      for (final String key in keys) _planningValue(flatSummary[key]),
    ]);
  }

  final String year = context(const <String>['crop_year']);
  final String season = context(const <String>['production_season', 'season']);
  final List<_PreviousCropRecord> result = <_PreviousCropRecord>[];
  for (final (String id, Map<String, Object?> values) in sections) {
    final String lower = id.toLowerCase();
    final bool cluster = lower.contains('cluster');
    final bool crop =
        lower.contains('planning_details') ||
        lower.contains('cultivation_details') ||
        lower.contains('sowing_details') ||
        lower.contains('harvest_details') ||
        lower.contains('harvesting_details');
    final bool extra =
        includeCommon &&
        (lower == 'crop_farmer_lookup' ||
            lower.contains('intake_season') ||
            lower.contains('location_section') ||
            lower.contains('intake_record') ||
            lower.contains('infestation'));
    if (!cluster && !crop && !extra) {
      continue;
    }
    result.add(
      _PreviousCropRecord(
        section: id,
        values: values,
        cluster: cluster,
        submissionId: submissionId,
        year: year,
        season: season,
        group: group,
        completed: completed,
      ),
    );
  }
  return result;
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

String _faydaFrom(Map<String, Object?> record) {
  final Map<String, Object?> flat = Map<String, Object?>.from(record);
  final Object? fields = record['fields'];
  if (fields is List) {
    for (final Object? item in fields) {
      final Map<String, Object?> field = _asMap(item);
      final String name = _first(<String>[
        _scalarText(field['field_name']),
        _scalarText(field['mnemonic']),
        _scalarText(field['name']),
      ]);
      if (name.isNotEmpty && _scalarText(flat[name]).isEmpty) {
        flat[name] = field['value'] ?? field['field_value'];
      }
    }
  }
  final List<String> candidates = <String>[
    for (final String key in <String>[
      'fayda_fan_id',
      'foundational_id',
      'fayda_id',
      'link_foundational_id',
    ])
      _scalarText(flat[key]),
  ];
  for (final String candidate in candidates) {
    if (RegExp(r'^\d{16}$').hasMatch(candidate.replaceAll(' ', ''))) {
      return candidate.replaceAll(' ', '');
    }
  }
  return _first(candidates);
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
