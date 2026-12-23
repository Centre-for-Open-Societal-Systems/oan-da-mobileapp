import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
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
import '../domain/registry_intake.dart';
import 'crop_farmer_pick_page.dart';
import 'report_fields.dart';
import 'report_widgets.dart';

/// Crop sown intake form rendered from `registry_intake_form`.
class CropRegistryIntakePage extends ConsumerStatefulWidget {
  const CropRegistryIntakePage({
    super.key,
    required this.form,
    required this.farmer,
  });

  final CropSownForm form;
  final RegistryFarmer farmer;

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
  bool _loading = true;
  bool _busy = false;
  String _submissionId = '';
  String _internalRecordId = '';
  String _daName = '';
  String _daMobile = '';
  bool _savedLeading = false;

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
    _daName = account?.fullName ?? '';
    _daMobile = account?.phone ?? '';
    try {
      final ApiResult signedIn = await _api.me();
      if (signedIn.ok) {
        final Map<String, Object?> data = _asMap(signedIn.json?['data']);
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
          ? registryIntakeFromResponse(result.json)
          : null;
      if (schema == null || schema.sections.isEmpty) {
        setState(() {
          _loading = false;
          _error = (result.message ?? '').isEmpty
              ? l10n.cropFormsUnavailable
              : result.message;
        });
        return;
      }
      _schema = schema;
      _seedRecords();
      await _loadSectionOptions(schema.sections.first);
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
      if (section.isList) {
        _expanded.add('${section.id}:0');
      }
    }
  }

  Map<String, Object?> _blank(RegistryIntakeSection section) {
    return <String, Object?>{
      for (final RegistryIntakeField field in section.fields)
        field.key: field.picksMany ? <String>[] : '',
    };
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
    final Map<String, String> values = <String, String>{
      'farmer_id': _farmer.regId.isNotEmpty ? _farmer.regId : _farmer.farmerId,
      'fayda_id': _farmer.foundationalId,
      'da_name': _daName,
      'da_mobile_number': _daMobile,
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
    ]);
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    for (int index = 0; index < rows.length; index++) {
      await _resolveAutofill(section, rows[index]);
    }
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
    if (!field.visibleIn(row)) {
      return false;
    }
    final RegistryIntakeCondition? rule = field.condition;
    if (rule == null || rule.action != 'show') {
      return true;
    }
    final RegistryIntakeField? controller = _fieldByKey(section, rule.field);
    if (controller == null || identical(controller, field)) {
      return true;
    }
    return _fieldVisible(section, controller, row);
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
    if (field.options.isNotEmpty) {
      return field.options;
    }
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
    final RegistryFarmer? chosen = await Navigator.of(context)
        .push<RegistryFarmer>(
          MaterialPageRoute<RegistryFarmer>(
            builder: (_) => const CropFarmerPickPage(),
          ),
        );
    if (chosen == null || !mounted) {
      return;
    }
    setState(() {
      _farmer = chosen;
      _submissionId = '';
      _internalRecordId = '';
      _savedLeading = false;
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
    if (schema != null) {
      await _loadSectionOptions(schema.sections.first);
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _startOver() {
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
    final String? problem = _validate(section, l10n);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final bool last = _step == schema.sections.length - 1;
    final bool leading = _isLeading(schema, _step);
    final bool nextLeading = !last && _isLeading(schema, _step + 1) && leading;
    setState(() {
      _busy = true;
      _error = null;
      _openMenu = null;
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
      setState(() {
        _busy = false;
        _error = (result.message ?? '').isEmpty
            ? AppLocalizations.of(context).cropFormsUnavailable
            : result.message;
      });
      return false;
    }
    final RegistryIntakeSave saved = registryIntakeSaveFromResponse(
      result.json,
    );
    if (saved.submissionId.isNotEmpty) {
      _submissionId = saved.submissionId;
    }
    if (saved.internalRecordId.isNotEmpty && _internalRecordId.isEmpty) {
      _internalRecordId = saved.internalRecordId;
    }
    return true;
  }

  Map<String, Object?> _payloadRow(
    RegistryIntakeSection section,
    Map<String, Object?> row,
  ) {
    final Map<String, Object?> payload = <String, Object?>{};
    for (final RegistryIntakeField field in section.fields) {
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
    return payload;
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

  String? _validate(RegistryIntakeSection section, AppLocalizations l10n) {
    final List<Map<String, Object?>> rows =
        _records[section.id] ?? const <Map<String, Object?>>[];
    if (section.isList && section.needsRecord && rows.isEmpty) {
      return l10n.cropFieldRequired;
    }
    for (final Map<String, Object?> row in rows) {
      for (final RegistryIntakeField field in section.fields) {
        if (!_fieldVisible(section, field, row)) {
          continue;
        }
        final String value = field.picksMany
            ? _strings(row[field.key]).join(',')
            : _text(row[field.key]);
        if (field.requiredIn(row) && value.isEmpty) {
          return '${field.label}: ${l10n.cropFieldRequired}';
        }
        if (field.equalsPath.isNotEmpty && value.isNotEmpty) {
          final String expected = _priorLandId(equalsPath: field.equalsPath);
          if (expected.isNotEmpty && value != expected) {
            return field.equalsMessage.isEmpty
                ? field.label
                : field.equalsMessage;
          }
        }
        if (value.isEmpty || field.pattern.isEmpty) {
          continue;
        }
        final RegExp? pattern = _pattern(field.pattern);
        if (pattern != null && !pattern.hasMatch(value)) {
          return field.patternMessage.isEmpty
              ? field.label
              : field.patternMessage;
        }
      }
    }
    return null;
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
                    '${section.title}: ${l10n.cropRecordCount((_records[section.id] ?? const <Map<String, Object?>>[]).length)}',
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
      },
    );
    if (submit == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDate(
    RegistryIntakeSection section,
    int index,
    RegistryIntakeField field,
    Map<String, Object?> row,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) {
      return;
    }
    final String value =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      row[field.key] = value;
      _autofilled['${section.id}:$index']?.remove(field.key);
      _controller(section, index, field, row).text = value;
    });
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
      _autofilled['${section.id}:$index']?.remove(field.key);
      _clearDependents(section, index, field, row);
    });
    for (final RegistryIntakeField child in section.fields) {
      if (child.parentKey == field.key) {
        await _loadOptions(child, parent: id);
      }
    }
    if (mounted) {
      setState(() {});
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
    await _resolveAutofill(section, row);
    if (!mounted) {
      return;
    }
    setState(() {
      rows.add(row);
      _expanded
        ..clear()
        ..add('${section.id}:${rows.length - 1}');
    });
  }

  void _removeRecord(RegistryIntakeSection section, int index) {
    final List<Map<String, Object?>> rows = _records[section.id]!;
    if (rows.length <= 1 && section.needsRecord) {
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
            title: l10n.cropFarmerLabel,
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
                      _footer(l10n),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _body(RegistryIntakeForm schema, AppLocalizations l10n) {
    final RegistryIntakeSection section = schema.sections[_step];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: <Widget>[
        _farmerCard(l10n),
        const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                if (section.isList)
                  ..._listSection(section, l10n)
                else
                  ..._fields(section, 0, sectionFields: section.fields),
                if (_error != null) ...<Widget>[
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (int index = 0; index < schema.sections.length; index++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _tab(schema.sections[index], index),
            ),
        ],
      ),
    );
  }

  Widget _tab(RegistryIntakeSection section, int index) {
    final bool active = index == _step;
    final int count =
        (_records[section.id] ?? const <Map<String, Object?>>[]).length;
    return GestureDetector(
      onTap: index < _step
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
      for (int index = 0; index < rows.length; index++) ...<Widget>[
        _recordCard(section, index, rows[index], l10n),
        const SizedBox(height: 12),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: () => _addRecord(section),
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
    final List<Widget> children = <Widget>[];
    for (final RegistryIntakeField field in visible) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _field(section, index, field, row),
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
    final bool required = field.requiredIn(row);
    if (field.chooses || field.options.isNotEmpty) {
      final String menuId = '${section.id}:$index:${field.key}';
      final List<RegistryIntakeOption> options = _optionsFor(field, row);
      return ReportFieldLabel(
        label: field.label,
        required: required,
        child: AppSelectMenu(
          label: '',
          hint: field.placeholder.isEmpty
              ? AppLocalizations.of(context).cropSelectNamed(field.label)
              : field.placeholder,
          value: _labelFor(field, row),
          open: _openMenu == menuId,
          fill: auto ? AppColors.greenBackground : AppColors.surface,
          options: <AppSelectOption>[
            for (final RegistryIntakeOption option in options)
              AppSelectOption(id: option.id, label: option.label),
          ],
          selectedId: field.picksMany ? '' : _text(row[field.key]),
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
          text: value,
          hint: field.placeholder.isEmpty
              ? AppLocalizations.of(context).cropSelectNamed(field.label)
              : field.placeholder,
          autofilled: auto,
          icon: Icons.calendar_today_outlined,
          menu: true,
          onTap: field.readOnly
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
        hint: field.readOnly && controller.text.isEmpty
            ? AppLocalizations.of(context).cropFilledByForm
            : (field.placeholder.isEmpty
                  ? AppLocalizations.of(context).cropEnterNamed(field.label)
                  : field.placeholder),
        autofilled: auto || (field.readOnly && controller.text.isNotEmpty),
        readOnly: field.readOnly,
        keyboardType: field.numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        onChanged: (String value) {
          row[field.key] = value;
          _autofilled['${section.id}:$index']?.remove(field.key);
          if (field.key == 'cluster_area_timad') {
            _syncClusterHectares(section, index, row, value);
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
    return ReportStepFooter(
      onPrevious: _step == 0 || _busy ? null : _previous,
      onNext: _busy ? null : _saveNext,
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
