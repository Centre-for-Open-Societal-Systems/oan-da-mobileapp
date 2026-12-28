import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../visits/presentation/visit_widgets.dart';
import '../data/grievance_catalog.dart';
import '../data/grievance_files.dart';
import '../data/grievance_voice_mp3.dart';

/// Raise form opened from the grievance queue or a farmer profile.
///
/// For myself is the starting mode from the queue. A farmer profile starts
/// on behalf of that farmer, with the farmer id and name filled in.
/// Options and the woreda kebele list fill the dropdowns and the DA record
/// fields. Save draft and Submit do not post.
class DaRaiseGrievancePage extends ConsumerStatefulWidget {
  const DaRaiseGrievancePage({super.key, this.farmer});

  /// When set, the form opens on behalf of this farmer.
  final RegistryFarmer? farmer;

  @override
  ConsumerState<DaRaiseGrievancePage> createState() =>
      _DaRaiseGrievancePageState();
}

class _DaRaiseGrievancePageState extends ConsumerState<DaRaiseGrievancePage> {
  final TextEditingController _farmerId = TextEditingController();
  final TextEditingController _farmerName = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _mobile = TextEditingController();
  String _kebeleName = '';
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _outcome = TextEditingController();

  bool _forFarmer = false;
  bool _consent = true;
  bool _anonymous = false;
  bool _submitting = false;
  String _error = '';
  String _email = '';
  String _fallbackName = '';
  String _fallbackPhone = '';
  String _areaId = '';
  String _regionName = '';
  String _zoneName = '';
  String _woredaName = '';
  int _placeLoad = 0;
  List<DaKebeleArea> _regions = const <DaKebeleArea>[];
  final String _clientOpId = newClientOpId();
  DaGrievanceOptions? _options;
  String? _submitter;
  String? _category;
  String? _type;
  final String _priority = 'medium';
  final List<_RaisedFile> _attachments = <_RaisedFile>[];
  Uint8List? _voiceBytes;
  bool _signedIn = false;
  bool _online = false;

  bool get _farmerLocked => widget.farmer != null;

  @override
  void initState() {
    super.initState();
    final RegistryFarmer? farmer = widget.farmer;
    if (farmer != null) {
      _forFarmer = true;
      _farmerId.text = farmer.regId.trim().isNotEmpty
          ? farmer.regId.trim()
          : farmer.farmerId.trim();
      _farmerName.text = farmer.name.trim();
    }
    _subject.addListener(_refreshForm);
    _description.addListener(_refreshForm);
    _name.addListener(_refreshForm);
    _mobile.addListener(_refreshForm);
    _farmerId.addListener(_refreshForm);
    _load();
  }

  @override
  void dispose() {
    _subject.removeListener(_refreshForm);
    _description.removeListener(_refreshForm);
    _name.removeListener(_refreshForm);
    _mobile.removeListener(_refreshForm);
    _farmerId.removeListener(_refreshForm);
    _farmerId.dispose();
    _farmerName.dispose();
    _name.dispose();
    _mobile.dispose();
    _subject.dispose();
    _description.dispose();
    _outcome.dispose();
    super.dispose();
  }

  void _refreshForm() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _isVoice =>
      _voiceBytes != null ||
      _attachments.any((_RaisedFile file) => grievanceIsAudioFile(file.name));

  bool get _fieldsValid {
    if (_forFarmer && _farmerId.text.trim().length < 3) {
      return false;
    }
    if ((_submitter ?? '').trim().isEmpty) {
      return false;
    }
    final String name = _name.text.trim().isNotEmpty
        ? _name.text.trim()
        : _fallbackName;
    final String mobile = _mobile.text.trim().isNotEmpty
        ? _mobile.text.trim()
        : _fallbackPhone;
    if (name.length < 2 || mobile.length < 6) {
      return false;
    }
    if ((_category ?? '').trim().isEmpty ||
        _submittedType.isEmpty ||
        _areaId.isEmpty) {
      return false;
    }
    return _subject.text.trim().length >= 20 &&
        (_isVoice || _description.text.trim().length >= 20);
  }

  bool get _canSubmit {
    if (_submitting || !_consent) {
      return false;
    }
    if (!_signedIn || !_online) {
      return true;
    }
    return _fieldsValid;
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted) {
      return;
    }
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    setState(() {
      _signedIn = account != null && account.token.isNotEmpty;
      _online = online;
    });
    if (account == null || account.token.isEmpty) {
      return;
    }
    _applyIdentity(account, null, null);
    if (!online) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    DaGrievanceOptions? options;
    DaOwnProfile? profile;
    DaAssignment? assignment;
    Map<String, Object?>? accountDetail;
    List<DaKebeleArea> regions = const <DaKebeleArea>[];
    try {
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.grievanceOptions(),
        api.myProfile(),
        api.me(),
        api.assignmentMe(),
        api.masterData(dataType: 'geo', fieldName: 'region', parent: 'ET'),
      ]);
      if (results[0].ok) {
        options = grievanceOptionsFromResponse(results[0].json);
      }
      if (results[1].ok) {
        profile = daOwnProfileFromResponse(results[1].json);
      }
      if (results[2].ok) {
        accountDetail = results[2].json;
      }
      if (results[3].ok) {
        assignment = assignmentFromResponse(results[3].json);
      }
      if (results[4].ok) {
        regions = _masterAreas(results[4].json);
      }
    } on Object {
      options = null;
    }
    if (!mounted) {
      return;
    }
    _applyIdentity(account, profile, accountDetail);
    setState(() {
      _regions = regions;
      _options = options;
      _submitter ??= _forFarmer
          ? (_submitterNamed(_options, 'IND', 'Individual Farmer') ??
                _developmentAgent(options))
          : _developmentAgent(options);
      _category ??= _defaultCategory(options);
    });
    await _autofillPlaces(
      api,
      profile: profile,
      assignment: assignment,
      account: account,
    );
  }

  void _useMode(bool forFarmer) {
    setState(() {
      _forFarmer = forFarmer;
      final String? next = forFarmer
          ? _submitterNamed(_options, 'IND', 'Individual Farmer')
          : _developmentAgent(_options);
      if (next != null) {
        _submitter = next;
      }
    });
    _load();
  }

  void _applyIdentity(
    LocalAccount account,
    DaOwnProfile? profile,
    Map<String, Object?>? accountDetail,
  ) {
    final String name = account.fullName.trim().isNotEmpty
        ? account.fullName.trim()
        : (profile?.fullName ?? '');
    final String phone =
        <String>[
              profile?.mobile ?? '',
              agentPhoneFromMe(accountDetail),
              account.phone,
              agentPhoneFromMe(jsonObject(account.serverBody)),
            ]
            .map((String value) => value.trim())
            .firstWhere((String value) => value.isNotEmpty, orElse: () => '');
    if (_name.text.trim().isEmpty && name.isNotEmpty) {
      _name.text = name;
    }
    if (_mobile.text.trim().isEmpty && phone.isNotEmpty) {
      _mobile.text = phone;
    }
    final String email = <String>[profile?.email ?? '', account.email]
        .map((String value) => value.trim())
        .firstWhere((String value) => value.isNotEmpty, orElse: () => '');
    if (_email.isEmpty && email.isNotEmpty) {
      _email = email;
    }
    if (_fallbackName.isEmpty && name.isNotEmpty) {
      _fallbackName = name;
    }
    if (_fallbackPhone.isEmpty && phone.isNotEmpty) {
      _fallbackPhone = phone;
    }
  }

  Future<void> _autofillPlaces(
    DaServicesApi api, {
    required DaOwnProfile? profile,
    required DaAssignment? assignment,
    required LocalAccount account,
  }) async {
    final int ticket = ++_placeLoad;
    final String code = _placeCode(<String>[
      profile?.kebele ?? '',
      assignment?.kebele ?? '',
      account.kebele,
    ]);
    RegistryFarmer? farmer;
    final bool knownPlace =
        (profile?.regionName.isNotEmpty ?? false) ||
        account.region.trim().isNotEmpty ||
        code.isNotEmpty;
    if (!knownPlace) {
      farmer = await _agentFarmer(api);
      if (!mounted || ticket != _placeLoad) {
        return;
      }
    }
    final DaKebeleArea? region = _matchArea(_regions, <String>[
      profile?.regionName ?? '',
      account.region,
      farmer?.region ?? '',
      _placePrefix(code, 4),
    ]);
    if (region == null || !mounted || ticket != _placeLoad) {
      return;
    }
    final List<DaKebeleArea> zones = await _geo(api, 'zone', region.code);
    if (!mounted || ticket != _placeLoad) {
      return;
    }
    final DaKebeleArea? zone = _matchArea(zones, <String>[
      profile?.zoneName ?? '',
      farmer?.zone ?? '',
      _placePrefix(code, 6),
    ]);
    List<DaKebeleArea> woredas = const <DaKebeleArea>[];
    DaKebeleArea? woreda;
    List<DaKebeleArea> kebeles = const <DaKebeleArea>[];
    DaKebeleArea? kebele;
    if (zone != null) {
      woredas = await _geo(api, 'woreda', zone.code);
      if (!mounted || ticket != _placeLoad) {
        return;
      }
      woreda = _matchArea(woredas, <String>[
        profile?.woredaName ?? '',
        assignment?.woreda ?? '',
        account.woreda,
        farmer?.woreda ?? '',
        _placePrefix(code, 8),
      ]);
      if (woreda != null) {
        kebeles = await _geo(api, 'kebele', woreda.code);
        if (!mounted || ticket != _placeLoad) {
          return;
        }
        kebele = _matchArea(kebeles, <String>[
          profile?.kebeleName ?? '',
          assignment?.kebeleName ?? '',
          farmer?.kebele ?? '',
          account.kebele,
          code,
        ]);
      }
    }
    if (!mounted || ticket != _placeLoad) {
      return;
    }
    setState(() {
      _regionName = region.name;
      _zoneName = zone?.name ?? '';
      _woredaName = woreda?.name ?? '';
      _kebeleName = kebele?.name ?? '';
      _areaId = kebele == null ? '' : _kebeleAreaId(kebele.code);
    });
  }

  Future<RegistryFarmer?> _agentFarmer(DaServicesApi api) async {
    try {
      final ApiResult result = await api.farmers(searchText: '', pageSize: 1);
      if (!result.ok) {
        return null;
      }
      final List<RegistryFarmer> rows = farmersFromResponse(result.json);
      if (rows.isEmpty) {
        return null;
      }
      return rows.first;
    } on Object {
      return null;
    }
  }

  Future<List<DaKebeleArea>> _geo(
    DaServicesApi api,
    String field,
    String parent,
  ) async {
    final ApiResult result = await api.masterData(
      dataType: 'geo',
      fieldName: field,
      parent: parent,
    );
    if (!result.ok) {
      return const <DaKebeleArea>[];
    }
    return _masterAreas(result.json);
  }

  String? _defaultCategory(DaGrievanceOptions? options) {
    if (options == null || options.categories.isEmpty) {
      return null;
    }
    for (final DaGrievanceCategoryOption category in options.categories) {
      if (category.preferred) {
        return category.label;
      }
    }
    return options.categories.first.label;
  }

  String? _developmentAgent(DaGrievanceOptions? options) {
    if (options == null) {
      return null;
    }
    for (final DaGrievanceChoice choice in options.submitterTypes) {
      if (choice.code == 'DA' || choice.label == 'Development Agent') {
        return choice.label;
      }
    }
    return null;
  }

  String? _submitterNamed(
    DaGrievanceOptions? options,
    String code,
    String label,
  ) {
    if (options == null) {
      return null;
    }
    for (final DaGrievanceChoice choice in options.submitterTypes) {
      if (choice.code == code || choice.label == label) {
        return choice.label;
      }
    }
    return null;
  }

  Future<void> _choose({
    required String title,
    required List<String> ids,
    required String Function(String id) label,
    required ValueChanged<String> onPicked,
    String? selected,
  }) async {
    if (ids.isEmpty || !mounted) {
      return;
    }
    final Set<String> seenLabels = <String>{};
    final List<String> uniqueIds = <String>[
      for (final String id in ids)
        if (seenLabels.add(grievanceOptionKey(label(id)))) id,
    ];
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext pageContext) {
          return _ChoicePage(
            title: title,
            ids: uniqueIds,
            label: label,
            selected: selected,
          );
        },
      ),
    );
    if (!mounted || id == null || id.isEmpty) {
      return;
    }
    setState(() => onPicked(id));
  }

  List<String> _submitterIds() {
    final DaGrievanceOptions? options = _options;
    if (options != null) {
      return <String>[
        for (final DaGrievanceChoice choice in options.submitterTypes)
          choice.label,
      ];
    }
    return grievanceSubmitterTypes;
  }

  List<String> _categoryIds() => uniqueGrievanceOptions(_allCategoryIds());

  List<String> _allCategoryIds() {
    final DaGrievanceOptions? options = _options;
    if (options != null && options.categories.isNotEmpty) {
      return <String>[
        for (final DaGrievanceCategoryOption category in options.categories)
          if (category.label.isNotEmpty) category.label,
      ];
    }
    return grievanceServiceCategories;
  }

  String get _selectedType {
    final List<String> types = _typeIds();
    final String type = _type?.trim() ?? '';
    if (type.isNotEmpty && types.contains(type)) {
      return type;
    }
    return '';
  }

  /// The API requires a type that belongs to the category. Without a choice,
  /// use the category's own Other type, else its first type.
  String get _submittedType {
    final String type = _selectedType;
    if (type.isNotEmpty) {
      return type;
    }
    final List<String> types = _typeIds();
    for (final String item in types) {
      if (item.trim().toLowerCase() == 'other') {
        return item;
      }
    }
    return types.isEmpty ? '' : types.first;
  }

  String _submittedCategory() {
    final String category = _category ?? '';
    for (final DaGrievanceCategoryOption item
        in _options?.categories ?? const <DaGrievanceCategoryOption>[]) {
      if (item.label == category) {
        return item.categoryForType(_submittedType);
      }
    }
    return category;
  }

  List<String> _typeIds() {
    return uniqueGrievanceOptions(
      _categoryTypeIds().where((String type) => type.trim().isNotEmpty),
    );
  }

  List<String> _categoryTypeIds() {
    final String category = _category?.trim() ?? '';
    if (category.isEmpty) {
      return const <String>[];
    }
    final DaGrievanceOptions? options = _options;
    if (options != null) {
      for (final DaGrievanceCategoryOption item in options.categories) {
        if (item.label == category) {
          return item.subcategories;
        }
      }
      return const <String>[];
    }
    final List<String>? exact = grievanceServiceTypes[category];
    if (exact != null) {
      return exact;
    }
    for (final MapEntry<String, List<String>> entry
        in grievanceServiceTypes.entries) {
      if (entry.key.trim().toLowerCase() == category.toLowerCase()) {
        return entry.value;
      }
    }
    return grievanceTypes[category] ?? const <String>[];
  }

  String _choiceLabel(
    AppLocalizations l10n,
    String? id,
    String empty, {
    required String Function(String id) catalog,
  }) {
    if (id == null) {
      return empty;
    }
    if (_options != null) {
      return id;
    }
    return catalog(id);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.grievanceRaise, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('raise-grievance-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Icon(
                              Icons.campaign_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.grievanceRaiseTitle,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    l10n.grievanceRaiseBody,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 12,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _Mode(
                                label: l10n.raiseOnBehalf,
                                selected: _forFarmer,
                                onTap: () => _useMode(true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _Mode(
                                label: l10n.raiseForMyself,
                                selected: !_forFarmer,
                                onTap: () => _useMode(false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _areaLine(l10n),
                        const SizedBox(height: 14),
                        if (_forFarmer) ...<Widget>[
                          if (_farmerLocked) ...<Widget>[
                            _Entry(
                              label: l10n.raiseFarmerId,
                              controller: _farmerId,
                              hint: l10n.raiseFarmerIdHint,
                              readOnly: true,
                              caption: l10n.raiseFromProfile,
                            ),
                            const SizedBox(height: 12),
                            _Entry(
                              label: l10n.raiseFarmerName,
                              controller: _farmerName,
                              hint: l10n.raiseNameHint,
                              readOnly: true,
                              required: false,
                              caption: l10n.raiseFromProfile,
                            ),
                          ] else ...<Widget>[
                            _Menu(
                              label: l10n.raiseFarmerId,
                              value: _farmerId.text.trim().isEmpty
                                  ? l10n.raiseSelect
                                  : _farmerId.text.trim(),
                              chosen: _farmerId.text.trim().isNotEmpty,
                              onTap: _pickFarmer,
                            ),
                            const SizedBox(height: 12),
                            _Entry(
                              label: l10n.raiseFarmerName,
                              controller: _farmerName,
                              hint: l10n.raiseNameHint,
                              readOnly: true,
                            ),
                          ],
                          const SizedBox(height: 12),
                        ],
                        ..._userFields(l10n),
                        ..._identityFields(l10n),
                        const SizedBox(height: 12),
                        _Check(
                          checked: _consent,
                          label: l10n.raiseConsentShare,
                          onTap: () => setState(() => _consent = !_consent),
                        ),
                        const SizedBox(height: 10),
                        _Check(
                          checked: _anonymous,
                          label: l10n.raiseAnonymous,
                          onTap: () => setState(() => _anonymous = !_anonymous),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.raiseRequiredNote,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (_error.isNotEmpty) ...<Widget>[
                          Text(
                            _error,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 13,
                              height: 1.35,
                              color: AppColors.priceDown,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.raiseSaveDraft,
                                filled: false,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: VisitActionButton(
                                label: l10n.submit,
                                enabled: _canSubmit,
                                onPressed: _submit,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _areaLine(AppLocalizations l10n) {
    final String area = <String>[
      _regionName,
      _zoneName,
      _woredaName,
      _kebeleName,
    ].where((String part) => part.trim().isNotEmpty).join(' › ');
    final String prefix = l10n.raiseYourArea('');
    return Text.rich(
      TextSpan(
        style: AppText.listSubtitle.copyWith(
          fontSize: 13,
          height: 1.35,
          color: AppTone.ink,
        ),
        children: <InlineSpan>[
          TextSpan(text: prefix),
          TextSpan(
            text: area,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  List<Widget> _userFields(AppLocalizations l10n) {
    return <Widget>[
      _Entry(
        label: l10n.raiseSubject,
        controller: _subject,
        hint: l10n.raiseSubjectHint,
        caption: l10n.raiseSubjectRule,
        captionError: _subject.text.trim().length < 20,
      ),
      const SizedBox(height: 12),
      _Entry(
        label: l10n.grievanceDescriptionHeading,
        controller: _description,
        hint: l10n.raiseIssueHint,
        required: !_isVoice,
        caption: _isVoice
            ? l10n.raiseDescriptionOptional
            : l10n.raiseDescriptionRule,
        captionError: !_isVoice && _description.text.trim().length < 20,
      ),
      const SizedBox(height: 12),
      _Label(l10n.raiseVoiceNote, required: false),
      const SizedBox(height: 8),
      _VoiceNote(
        onChanged: (Uint8List? bytes) {
          setState(() {
            _voiceBytes = bytes != null && bytes.isNotEmpty ? bytes : null;
          });
        },
      ),
      const SizedBox(height: 8),
      Text(
        l10n.raiseVoiceHint,
        style: AppText.listSubtitle.copyWith(fontSize: 12, height: 1.35),
      ),
      const SizedBox(height: 16),
      Text(
        l10n.raiseAttachments,
        style: AppText.listTitle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 10),
      _AttachmentPicker(onBrowse: _pickAttachments),
      for (int index = 0; index < _attachments.length; index++)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: _AttachmentRow(
            file: _attachments[index],
            removeLabel: l10n.grievanceRemove,
            onRemove: () => setState(() => _attachments.removeAt(index)),
          ),
        ),
      const SizedBox(height: 12),
      _Entry(
        label: l10n.grievanceFieldOutcome,
        controller: _outcome,
        hint: l10n.raiseOutcomeHint,
        required: false,
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _identityFields(AppLocalizations l10n) {
    return <Widget>[
      _Menu(
        label: l10n.grievanceFieldSubmitterType,
        value: _choiceLabel(
          l10n,
          _submitter,
          l10n.raiseSelect,
          catalog: (String id) => grievanceSubmitterName(l10n, id),
        ),
        chosen: _submitter != null,
        onTap: () => _choose(
          title: l10n.grievanceFieldSubmitterType,
          ids: _submitterIds(),
          selected: _submitter,
          label: (String id) => _choiceLabel(
            l10n,
            id,
            id,
            catalog: (String item) => grievanceSubmitterName(l10n, item),
          ),
          onPicked: (String id) => _submitter = id,
        ),
      ),
      const SizedBox(height: 12),
      _Entry(
        label: l10n.raiseSubmitterName,
        controller: _name,
        hint: l10n.raiseNameHint,
        caption: l10n.raiseNameRule,
      ),
      const SizedBox(height: 12),
      _Entry(
        label: l10n.raiseMobile,
        controller: _mobile,
        hint: l10n.raiseMobileHint,
        keyboard: TextInputType.phone,
        caption: l10n.raiseMobileRule,
      ),
      const SizedBox(height: 12),
      _Menu(
        label: l10n.raiseServiceCategory,
        value: _choiceLabel(
          l10n,
          _category,
          _options == null ? l10n.raiseMark : l10n.raiseSelect,
          catalog: (String id) => grievanceCategoryName(l10n, id),
        ),
        chosen: _category != null,
        onTap: () => _choose(
          title: l10n.raiseServiceCategory,
          ids: _categoryIds(),
          selected: _category,
          label: (String id) => _choiceLabel(
            l10n,
            id,
            id,
            catalog: (String item) => grievanceCategoryName(l10n, item),
          ),
          onPicked: (String id) {
            if (_category != id) {
              _type = null;
            }
            _category = id;
          },
        ),
      ),
      const SizedBox(height: 12),
      _Menu(
        label: l10n.raiseGrievanceType,
        required: false,
        value: _choiceLabel(
          l10n,
          _selectedType.isEmpty ? null : _selectedType,
          _options == null ? l10n.raiseMark : l10n.raiseSelect,
          catalog: (String id) => grievanceTypeName(l10n, id),
        ),
        chosen: _selectedType.isNotEmpty,
        onTap: () => _choose(
          title: l10n.raiseGrievanceType,
          ids: _typeIds(),
          selected: _selectedType,
          label: (String id) => _choiceLabel(
            l10n,
            id,
            id,
            catalog: (String item) => grievanceTypeName(l10n, item),
          ),
          onPicked: (String id) => _type = id,
        ),
      ),
      const SizedBox(height: 12),
    ];
  }

  String _priorityValue() {
    return switch (_priority) {
      'high' => 'High',
      'low' => 'Low',
      _ => 'Medium',
    };
  }

  Future<void> _pickFarmer() async {
    final RegistryFarmer? farmer = await Navigator.of(context)
        .push<RegistryFarmer>(
          MaterialPageRoute<RegistryFarmer>(
            builder: (_) => const _FarmerPickPage(),
          ),
        );
    if (!mounted || farmer == null) {
      return;
    }
    final String id = farmer.regId.trim().isNotEmpty
        ? farmer.regId.trim()
        : farmer.farmerId.trim();
    setState(() {
      _farmerId.text = id;
      _farmerName.text = farmer.name.trim();
    });
  }

  Future<void> _pickAttachments() async {
    if (_attachments.length >= _attachmentLimit) {
      return;
    }
    try {
      final List<PlatformFile> picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: grievanceAttachmentExtensions.toList(),
      );
      if (!mounted || picked.isEmpty) {
        return;
      }
      final AppLocalizations l10n = AppLocalizations.of(context);
      final List<_RaisedFile> next = <_RaisedFile>[];
      bool tooLarge = false;
      bool wrongType = false;
      for (final PlatformFile file in picked) {
        if (_attachments.length + next.length >= _attachmentLimit) {
          break;
        }
        final String name = file.name.trim();
        if (name.isEmpty) {
          continue;
        }
        final Uint8List bytes = await file.readAsBytes();
        if (bytes.isEmpty) {
          debugPrint('Grievance attachment skipped (empty): $name');
          continue;
        }
        final String? uploadName = grievanceUploadName(name, bytes);
        if (uploadName == null) {
          wrongType = true;
          debugPrint('Grievance attachment skipped (type): $name');
          continue;
        }
        if (bytes.length > _attachmentMaxBytes) {
          tooLarge = true;
          debugPrint('Grievance attachment skipped (size): $uploadName');
          continue;
        }
        final bool duplicate = <_RaisedFile>[..._attachments, ...next].any(
          (_RaisedFile file) =>
              file.name == uploadName && listEquals(file.bytes, bytes),
        );
        if (duplicate) {
          continue;
        }
        debugPrint(
          'Grievance attachment added: $uploadName (${bytes.length} bytes)',
        );
        next.add(
          _RaisedFile(
            name: uploadName,
            bytes: bytes,
            sizeLabel: _fileSize(bytes.length),
          ),
        );
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _attachments.addAll(next);
        _error = <String>[
          if (wrongType) l10n.grievanceFileTypes,
          if (tooLarge) l10n.raiseAttachTooLarge,
        ].join('\n');
      });
    } on Object catch (error) {
      debugPrint('Grievance attachment pick failed: $error');
    }
  }

  Future<void> _submit() async {
    if (!_consent || _submitting) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (account == null || account.token.isEmpty || !online) {
      debugPrint(
        'Raise grievance blocked: '
        '${account == null || account.token.isEmpty ? 'signed out' : 'offline'}',
      );
      Navigator.of(context).pop();
      return;
    }
    if (!_fieldsValid) {
      debugPrint('Raise grievance blocked: form is incomplete');
      setState(() {});
      return;
    }
    setState(() {
      _submitting = true;
      _error = '';
    });
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    debugPrint(
      'Raise grievance files: voice=${_voiceBytes?.length ?? 0} '
      'attachments=${_attachments.length}',
    );
    try {
      final ApiResult result = await api.raiseGrievance(
        _payload(),
        files: <({String name, List<int> bytes})>[
          if (_voiceBytes != null)
            (name: grievanceVoiceFileName(_voiceBytes!), bytes: _voiceBytes!),
          for (final _RaisedFile file in _attachments)
            if (grievanceAttachmentAllowed(file.name))
              (name: file.name, bytes: file.bytes),
        ],
      );
      if (!mounted) {
        return;
      }
      if (!grievanceWasRaised(result)) {
        final String message = grievanceFailureText(result);
        debugPrint(
          'Raise grievance rejected: '
          '${result.statusCode} ${message.isEmpty ? result.body : message}',
        );
        setState(() {
          _submitting = false;
          _error = message.isEmpty
              ? AppLocalizations.of(context).grievanceSubmitFailed
              : message;
        });
        return;
      }
      final String? ticket = grievanceRaisedTicketId(result);
      debugPrint('Raise grievance submitted: ${ticket ?? result.statusCode}');
      final String caseId = ticket ?? '';
      final AppLocalizations l10n = AppLocalizations.of(context);
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => AppSuccessPage(
            title: l10n.grievanceSubmitSuccessTitle,
            message: caseId.isEmpty
                ? l10n.grievanceSubmittedOk
                : l10n.grievanceSubmitSuccessBody(caseId),
          ),
        ),
      );
      if (!mounted) {
        return;
      }
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(ticket ?? true);
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Raise grievance failed: $error\n$stackTrace');
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = AppLocalizations.of(context).grievanceSubmitFailed;
      });
    }
  }

  Map<String, Object?> _payload() {
    final String area = grievanceAdministrativeArea(areaId: _areaId, code: '');
    final String name = _name.text.trim().isNotEmpty
        ? _name.text.trim()
        : _fallbackName;
    final String mobile = _mobile.text.trim().isNotEmpty
        ? _mobile.text.trim()
        : _fallbackPhone;
    return <String, Object?>{
      'subject': _subject.text.trim(),
      'description': grievanceSubmissionDescription(
        _description.text,
        voice: _isVoice,
      ),
      if (_isVoice) 'skip_duplicate_check': 1,
      if (_forFarmer) 'priority': _priorityValue(),
      'raised_for': _forFarmer ? 'Farmer' : 'Self',
      if (_forFarmer) 'farmer_id': _farmerId.text.trim(),
      'submitter_type': _submitter ?? '',
      'submitter_name': name,
      'contact_mobile': mobile,
      if (!_forFarmer) 'contact_email': _email,
      'administrative_area': area,
      'administrative_unit': _registryCode(_kebeleName) ? '' : _kebeleName,
      'service_category': _submittedCategory(),
      'grievance_type': _submittedType,
      'desired_outcome': _outcome.text.trim(),
      'consent_given': _consent ? 1 : 0,
      'is_anonymous': _anonymous ? 1 : 0,
      'client_op_id': _clientOpId,
    };
  }
}

bool _registryCode(String value) {
  return RegExp(r'^ET\d{1,11}$').hasMatch(value.trim());
}

List<DaKebeleArea> _masterAreas(Map<String, Object?>? json) {
  return <DaKebeleArea>[
    for (final MasterValue row in masterDataFromResponse(json))
      DaKebeleArea(
        id: row.code.isNotEmpty ? row.code : row.id,
        name: row.name,
        code: row.code.isNotEmpty ? row.code : row.id,
      ),
  ];
}

DaKebeleArea? _matchArea(List<DaKebeleArea> areas, List<String> hints) {
  for (final String hint in hints) {
    final String key = hint.trim().toLowerCase();
    if (key.isEmpty) {
      continue;
    }
    for (final DaKebeleArea area in areas) {
      if (area.name.toLowerCase() == key ||
          area.code.toLowerCase() == key ||
          area.id.toLowerCase() == key) {
        return area;
      }
    }
  }
  return null;
}

String _placeCode(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (RegExp(r'^ET\d{8,}$').hasMatch(trimmed)) {
      return trimmed;
    }
  }
  return '';
}

String _placePrefix(String code, int length) {
  if (code.length < length) {
    return '';
  }
  return code.substring(0, length);
}

String _kebeleAreaId(String code) {
  final String trimmed = code.trim();
  if (trimmed.startsWith('kebele-')) {
    return trimmed.substring('kebele-'.length);
  }
  return trimmed;
}

String newClientOpId() {
  final Random random = Random.secure();
  final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final String raw = bytes
      .map((int value) => value.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${raw.substring(0, 8)}-${raw.substring(8, 12)}-'
      '${raw.substring(12, 16)}-${raw.substring(16, 20)}-${raw.substring(20)}';
}

class _Mode extends StatelessWidget {
  const _Mode({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppTone.ink;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : const Color(0xFFF2F4F7),
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFD0D5DD),
          ),
        ),
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.listTitle.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.required = true});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text.toUpperCase(),
        style: AppText.meta,
        children: <InlineSpan>[
          if (required)
            const TextSpan(
              text: '*',
              style: TextStyle(color: AppColors.priceDown),
            ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.label,
    required this.controller,
    required this.hint,
    this.required = true,
    this.keyboard,
    this.readOnly = false,
    this.caption,
    this.captionError = false,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool required;
  final TextInputType? keyboard;
  final bool readOnly;
  final String? caption;
  final bool captionError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Label(label, required: required),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? _) {
            final bool filled = AppFieldStyle.hasText(controller.text);
            return TextField(
              controller: controller,
              readOnly: readOnly,
              keyboardType: keyboard,
              style: AppFieldStyle.textStyle(filled),
              decoration: AppFieldStyle.decoration(
                filled: filled,
                hintText: hint,
              ),
            );
          },
        ),
        if (caption != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            caption!,
            style: AppText.listSubtitle.copyWith(
              fontSize: 12,
              height: 1.3,
              color: captionError ? AppColors.priceDown : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _FarmerPickPage extends ConsumerStatefulWidget {
  const _FarmerPickPage();

  @override
  ConsumerState<_FarmerPickPage> createState() => _FarmerPickPageState();
}

class _FarmerPickPageState extends ConsumerState<_FarmerPickPage> {
  final TextEditingController _search = TextEditingController();
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    try {
      final ApiResult listed = await DaServicesApi(ref.read(apiClientProvider))
          .farmersAll(searchText: '', pageSize: 500);
      if (!mounted) {
        return;
      }
      setState(() {
        final Set<String> seenFarmers = <String>{};
        _farmers = listed.ok
            ? <RegistryFarmer>[
                for (final RegistryFarmer farmer in farmersFromResponse(
                  listed.json,
                ))
                  if (_uniqueFarmer(farmer, seenFarmers)) farmer,
              ]
            : const <RegistryFarmer>[];
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  bool _uniqueFarmer(RegistryFarmer farmer, Set<String> seen) {
    final String id = farmer.farmerId.trim().isNotEmpty
        ? farmer.farmerId.trim()
        : farmer.regId.trim();
    return id.isEmpty || seen.add(id);
  }

  bool _matches(RegistryFarmer farmer, String query) {
    final String haystack = <String>[
      farmer.name,
      farmer.regId,
      farmer.farmerId,
      farmer.phone,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }

  String _rowId(RegistryFarmer farmer) {
    if (farmer.regId.trim().isNotEmpty) {
      return farmer.regId.trim();
    }
    return farmer.farmerId.trim();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String query = _search.text.trim().toLowerCase();
    final List<RegistryFarmer> shown = <RegistryFarmer>[
      for (final RegistryFarmer farmer in _farmers)
        if (query.isEmpty || _matches(farmer, query)) farmer,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LightAppBar(title: l10n.raiseFarmerId, showReadScreen: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: ListenableBuilder(
              listenable: _search,
              builder: (BuildContext context, Widget? _) {
                final bool filled = AppFieldStyle.hasText(_search.text);
                return TextField(
                  key: const Key('raise-farmer-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: AppFieldStyle.textStyle(filled),
                  decoration: AppFieldStyle.decoration(
                    filled: filled,
                    hintText: l10n.raiseFarmerSearchHint,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final RegistryFarmer farmer = shown[index];
                      final String id = _rowId(farmer);
                      final String meta = <String>[
                        id,
                        farmer.kebele.trim(),
                      ].where((String part) => part.isNotEmpty).join(' · ');
                      return Material(
                        color: AppColors.statusFill,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(12),
                          ),
                          onTap: () => Navigator.of(context).pop(farmer),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  farmer.name,
                                  style: AppText.listTitle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                if (meta.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Text(
                                    meta,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChoicePage extends StatelessWidget {
  const _ChoicePage({
    required this.title,
    required this.ids,
    required this.label,
    required this.selected,
  });

  final String title;
  final List<String> ids;
  final String Function(String id) label;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: title, showReadScreen: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
              child: Column(
                children: <Widget>[
                  for (final String id in ids)
                    ListTile(
                      selected: id == selected,
                      selectedTileColor: AppColors.greenBackground,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      title: Text(
                        label(id),
                        style: AppText.listTitle.copyWith(
                          color: id == selected ? AppColors.visitGreen : null,
                        ),
                      ),
                      trailing: id == selected
                          ? const Icon(
                              Icons.check,
                              color: AppColors.visitGreen,
                              size: 22,
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(id),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.label,
    required this.value,
    required this.chosen,
    required this.onTap,
    this.required = true,
  });

  final String label;
  final String value;
  final bool chosen;
  final VoidCallback onTap;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Label(label, required: required),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: AppFieldStyle.box(chosen),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFieldStyle.textStyle(chosen),
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, color: AppFieldStyle.caret),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({
    required this.checked,
    required this.label,
    required this.onTap,
  });

  final bool checked;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            checked ? Icons.check_box : Icons.check_box_outline_blank,
            color: checked ? AppColors.primary : AppColors.body,
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(
                fontSize: 13,
                height: 1.35,
                color: AppTone.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceNote extends StatefulWidget {
  const _VoiceNote({required this.onChanged});

  /// The saved clip, or null once it is deleted.
  final ValueChanged<Uint8List?> onChanged;

  @override
  State<_VoiceNote> createState() => _VoiceNoteState();
}

class _VoiceNoteState extends State<_VoiceNote> {
  _VoicePhase _phase = _VoicePhase.idle;
  int _elapsed = 0;
  int _position = 0;
  bool _playing = false;
  Timer? _timer;
  AudioRecorder? _recorder;
  bool _capturing = false;
  StreamSubscription<Uint8List>? _pcmSub;
  List<Uint8List> _pcmChunks = <Uint8List>[];
  int _captureRate = 44100;
  AudioPlayer? _player;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<void>? _completeSub;
  String? _path;
  Uint8List? _bytes;

  @override
  void dispose() {
    _timer?.cancel();
    _positionSub?.cancel();
    _completeSub?.cancel();
    unawaited(_pcmSub?.cancel().then((_) {}, onError: (_, _) {}));
    final AudioRecorder? recorder = _recorder;
    final AudioPlayer? player = _player;
    _recorder = null;
    _player = null;
    if (recorder != null) {
      unawaited(recorder.dispose().then((_) {}, onError: (_, _) {}));
    }
    if (player != null) {
      unawaited(player.dispose().then((_) {}, onError: (_, _) {}));
    }
    super.dispose();
  }

  Future<void> _record() async {
    _timer?.cancel();
    try {
      await _player?.stop();
    } on Object {
      // A new take replaces the previous playback.
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _phase = _VoicePhase.recording;
      _elapsed = 0;
      _position = 0;
      _playing = false;
      _path = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _phase != _VoicePhase.recording) {
        return;
      }
      setState(() => _elapsed += 1);
      if (_elapsed >= 3 * 60) {
        unawaited(_stop());
      }
    });
    _pcmChunks = <Uint8List>[];
    await _pcmSub?.cancel();
    _pcmSub = null;
    final AudioRecorder recorder = AudioRecorder();
    _recorder = recorder;
    try {
      if (!await recorder.hasPermission()) {
        debugPrint('Grievance voice: microphone permission denied');
        return;
      }
      try {
        final Stream<Uint8List> stream = await recorder.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 44100,
            numChannels: 1,
          ),
        );
        _pcmSub = stream.listen(
          (Uint8List chunk) {
            if (chunk.isNotEmpty) {
              _pcmChunks.add(Uint8List.fromList(chunk));
            }
          },
          onError: (Object error) {
            debugPrint('Grievance voice chunk failed: $error');
          },
        );
        _capturing = true;
        _captureRate = 44100;
        debugPrint('Grievance voice recording');
      } on Object catch (error) {
        debugPrint('Grievance voice stream failed: $error');
        final String path =
            '${(await getTemporaryDirectory()).path}/grievance-voice-${DateTime.now().millisecondsSinceEpoch}.wav';
        await recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: 44100,
            numChannels: 1,
          ),
          path: path,
        );
        _capturing = true;
        _captureRate = 44100;
        _path = path;
        debugPrint('Grievance voice recording file $path');
      }
    } on Object catch (error) {
      debugPrint('Grievance voice failed to start: $error');
    }
  }

  Future<void> _stop() async {
    _timer?.cancel();
    String? path = _path;
    final bool captured = _capturing;
    _capturing = false;
    Uint8List? bytes;
    if (captured) {
      try {
        path = await _recorder?.stop() ?? path;
      } on Object catch (error) {
        debugPrint('Grievance voice stop failed: $error');
        path = _path;
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
      await _pcmSub?.cancel();
      _pcmSub = null;
      try {
        await _recorder?.dispose();
      } on Object {
        // The file is already closed. Playback needs the session released.
      }
      _recorder = null;
      final Uint8List pcm = _joinPcm(_pcmChunks);
      _pcmChunks = <Uint8List>[];
      if (pcm.isNotEmpty) {
        bytes = grievanceWavFromPcm(pcm, sampleRate: _captureRate, channels: 1);
        debugPrint('Grievance voice captured ${pcm.length} pcm bytes');
      } else {
        bytes = await _readClip(path);
        debugPrint('Grievance voice file ${bytes?.length ?? 0} bytes at $path');
      }
      if (bytes != null && bytes.isNotEmpty) {
        final Uint8List recorded = bytes;
        final Uint8List? mp3 = await grievanceWavToMp3(recorded).timeout(
          const Duration(seconds: 20),
          onTimeout: () {
            debugPrint(
              'Grievance voice MP3 encode timed out; WAV will be sent',
            );
            return null;
          },
        );
        if (!mounted) {
          return;
        }
        if (mp3 != null && mp3.isNotEmpty) {
          bytes = mp3;
          path = await _writeClip(mp3, 'mp3') ?? path;
          debugPrint(
            'Grievance voice ready: voice-note.mp3 (${mp3.length} bytes)',
          );
        } else {
          bytes = recorded;
          path = await _writeClip(recorded, 'wav') ?? path;
          debugPrint(
            'Grievance voice ready: voice-note.wav (${recorded.length} bytes)',
          );
        }
      } else {
        debugPrint('Grievance voice stopped with no audio');
      }
    } else {
      final AudioRecorder? recorder = _recorder;
      _recorder = null;
      if (recorder != null) {
        unawaited(recorder.dispose().then((_) {}, onError: (_, _) {}));
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _phase = _VoicePhase.ready;
      _path = path;
      _bytes = bytes;
      _position = 0;
      _playing = false;
    });
    widget.onChanged(bytes != null && bytes.isNotEmpty ? bytes : Uint8List(0));
  }

  Uint8List _joinPcm(List<Uint8List> chunks) {
    final int total = chunks.fold<int>(
      0,
      (int sum, Uint8List chunk) => sum + chunk.length,
    );
    if (total == 0) {
      return Uint8List(0);
    }
    final Uint8List pcm = Uint8List(total);
    int offset = 0;
    for (final Uint8List chunk in chunks) {
      pcm.setRange(offset, offset + chunk.length, chunk);
      offset += chunk.length;
    }
    return pcm;
  }

  Future<String?> _writeClip(Uint8List bytes, String extension) async {
    try {
      final File file = File(
        '${(await getTemporaryDirectory()).path}/grievance-voice-${DateTime.now().millisecondsSinceEpoch}.$extension',
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } on Object {
      return null;
    }
  }

  Future<Uint8List?> _readClip(String? path) async {
    if (path == null || path.isEmpty) {
      return null;
    }
    final String filePath = path.startsWith('file://')
        ? path.substring('file://'.length)
        : path;
    try {
      final File file = File(filePath);
      if (!file.existsSync() || file.lengthSync() == 0) {
        return null;
      }
      return await file.readAsBytes();
    } on Object {
      return null;
    }
  }

  String? _filePath(String? path) {
    if (path == null || path.isEmpty) {
      return null;
    }
    return path.startsWith('file://') ? path.substring('file://'.length) : path;
  }

  Future<String?> _clipFile() async {
    final String? saved = _filePath(_path);
    if (saved != null) {
      final File file = File(saved);
      if (file.existsSync() && file.lengthSync() > 0) {
        return saved;
      }
    }
    final Uint8List? bytes = _bytes;
    if (bytes == null || bytes.isEmpty) {
      return null;
    }
    try {
      final String extension = grievanceAudioExtension(bytes) == 'wav'
          ? 'wav'
          : 'mp3';
      final File file = File(
        '${(await getTemporaryDirectory()).path}/grievance-voice-play.$extension',
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } on Object {
      return null;
    }
  }

  void _watch(AudioPlayer player) {
    _positionSub ??= player.onPositionChanged.listen((Duration position) {
      if (!mounted) {
        return;
      }
      setState(() => _position = position.inSeconds);
    });
    _completeSub ??= player.onPlayerComplete.listen((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _playing = false;
        _position = 0;
      });
    });
  }

  Future<void> _toggle() async {
    final AudioPlayer player = _player ??= AudioPlayer();
    _watch(player);
    if (_playing) {
      try {
        await player.pause();
      } on Object {
        // The button returns to play even if pause fails.
      }
      if (mounted) {
        setState(() => _playing = false);
      }
      return;
    }
    final String? filePath = await _clipFile();
    if (!mounted || filePath == null) {
      return;
    }
    try {
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      try {
        await player.setAudioContext(
          AudioContext(
            iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
            android: const AudioContextAndroid(
              isSpeakerphoneOn: true,
              audioMode: AndroidAudioMode.normal,
              contentType: AndroidContentType.speech,
              usageType: AndroidUsageType.media,
              audioFocus: AndroidAudioFocus.gain,
            ),
          ),
        );
      } on Object {
        // Playback still starts if the session was already set.
      }
      await player.setVolume(1);
      await player.setReleaseMode(ReleaseMode.stop);
      if (player.state == PlayerState.paused) {
        await player.resume();
      } else {
        await player.play(
          DeviceFileSource(filePath),
          volume: 1,
          mode: PlayerMode.mediaPlayer,
          position: Duration(seconds: _position),
        );
      }
      if (mounted) {
        setState(() => _playing = true);
      }
    } on Object catch (error) {
      debugPrint('Grievance voice playback failed: $error');
      if (mounted) {
        setState(() => _playing = false);
      }
    }
  }

  Future<void> _delete() async {
    _timer?.cancel();
    await _positionSub?.cancel();
    await _completeSub?.cancel();
    _positionSub = null;
    _completeSub = null;
    final AudioPlayer? player = _player;
    _player = null;
    if (player != null) {
      try {
        await player.stop();
      } on Object {
        // Clearing the note does not depend on the player.
      }
      unawaited(player.dispose().then((_) {}, onError: (_, _) {}));
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _phase = _VoicePhase.idle;
      _elapsed = 0;
      _position = 0;
      _playing = false;
      _path = null;
      _bytes = null;
    });
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return switch (_phase) {
      _VoicePhase.idle => Align(
        alignment: Alignment.centerLeft,
        child: _VoiceButton(
          icon: Icons.mic_none,
          label: l10n.raiseRecord,
          onTap: _record,
        ),
      ),
      _VoicePhase.recording => Row(
        children: <Widget>[
          const Icon(Icons.circle, color: AppColors.priceDown, size: 12),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '${l10n.raiseRecording} ${_clock(_elapsed)}',
              overflow: TextOverflow.ellipsis,
              style: AppText.listTitle.copyWith(fontSize: 15),
            ),
          ),
          const SizedBox(width: 12),
          _VoiceButton(label: l10n.raiseStop, onTap: _stop),
        ],
      ),
      _VoicePhase.ready => Row(
        children: <Widget>[
          Expanded(child: _playerBar()),
          const SizedBox(width: 8),
          _VoiceButton(label: l10n.raiseDelete, onTap: _delete),
        ],
      ),
    };
  }

  Widget _playerBar() {
    final int total = _elapsed == 0 ? 1 : _elapsed;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.statusFill,
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: <Widget>[
            GestureDetector(
              onTap: _toggle,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  _playing ? Icons.pause : Icons.play_arrow,
                  color: AppTone.ink,
                ),
              ),
            ),
            Flexible(
              child: Text(
                '${_clock(_position)} / ${_clock(_elapsed)}',
                overflow: TextOverflow.ellipsis,
                style: AppText.listTitle.copyWith(fontSize: 12),
              ),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (TapDownDetails details) {
                  final RenderBox? box =
                      context.findRenderObject() as RenderBox?;
                  final double width = box?.size.width ?? 1;
                  final double factor = (details.localPosition.dx / width)
                      .clamp(0, 1);
                  final int seconds = (factor * total).round();
                  setState(() => _position = seconds);
                  _player?.seek(Duration(seconds: seconds));
                },
                child: SizedBox(
                  height: 24,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: <Widget>[
                      const ColoredBox(
                        color: AppColors.buttonBorder,
                        child: SizedBox(height: 3, width: double.infinity),
                      ),
                      FractionallySizedBox(
                        widthFactor: (_position / total).clamp(0, 1),
                        child: const ColoredBox(
                          color: AppColors.textPrimary,
                          child: SizedBox(height: 3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Icon(Icons.volume_up, size: 16, color: AppColors.body),
            const Icon(Icons.more_vert, size: 16, color: AppColors.body),
          ],
        ),
      ),
    );
  }
}

enum _VoicePhase { idle, recording, ready }

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, color: AppColors.primary, size: 18),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppText.listTitle.copyWith(
                  fontSize: 14,
                  color: AppTone.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _clock(int seconds) {
  final int minutes = seconds ~/ 60;
  final int rest = seconds % 60;
  return '$minutes:${rest.toString().padLeft(2, '0')}';
}

const int _attachmentLimit = 10;
const int _attachmentMaxBytes = 10 * 1024 * 1024;

class _RaisedFile {
  const _RaisedFile({
    required this.name,
    required this.bytes,
    required this.sizeLabel,
  });

  final String name;
  final Uint8List bytes;
  final String sizeLabel;
}

class _AttachmentPicker extends StatelessWidget {
  const _AttachmentPicker({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return CustomPaint(
      painter: const _DashPainter(color: AppColors.primary),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
        child: Column(
          children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.greenBackground,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.folder_outlined,
                  color: AppColors.visitGreen,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.raiseAttachTitle,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.raiseAttachRule,
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.35),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: onBrowse,
              behavior: HitTestBehavior.opaque,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  border: Border.all(color: AppColors.visitGreen),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.raiseBrowseFiles,
                    style: AppText.listTitle.copyWith(
                      fontSize: 14,
                      color: AppColors.visitGreen,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(
      0.7,
      0.7,
      max(0, size.width - 1.4),
      max(0, size.height - 1.4),
    );
    final Path path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)));
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    const double dash = 5;
    const double gap = 4;
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({
    required this.file,
    required this.removeLabel,
    required this.onRemove,
  });

  final _RaisedFile file;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  Icons.description_outlined,
                  color: AppColors.visitGreen,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    file.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    file.sizeLabel,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: Text(
                removeLabel,
                style: AppText.listTitle.copyWith(
                  fontSize: 14,
                  color: AppColors.priceDown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _fileSize(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  final double kb = bytes / 1024;
  if (kb < 1024) {
    return '${kb.round()} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
