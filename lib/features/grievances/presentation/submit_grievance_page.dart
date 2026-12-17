import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/add_photo_well.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/option_row.dart';
import '../../../core/widgets/picker_field.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../profile/application/remote_profile.dart';
import '../application/grievance_list.dart';
import '../data/grievance_api.dart';
import '../data/grievance_catalog.dart';
import '../data/grievance_files.dart';
import 'grievance_pickers.dart';

class SubmitGrievancePage extends ConsumerStatefulWidget {
  const SubmitGrievancePage({super.key});

  @override
  ConsumerState<SubmitGrievancePage> createState() =>
      _SubmitGrievancePageState();
}

class _SubmitGrievancePageState extends ConsumerState<SubmitGrievancePage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _fayda = TextEditingController();
  final TextEditingController _phoneField = TextEditingController();
  final TextEditingController _emailField = TextEditingController();
  final TextEditingController _provider = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _outcome = TextEditingController();
  int _step = 0;
  String _submitter = 'farmer';
  String _channel = 'mobile';
  String _category = 'credit';
  String _type = 'misuse';
  String _region = 'addis';
  List<AdminArea> _regions = const <AdminArea>[];
  List<AdminArea> _zones = const <AdminArea>[];
  List<AdminArea> _woredas = const <AdminArea>[];
  List<AdminArea> _kebeles = const <AdminArea>[];
  List<String> _providers = const <String>[];
  bool _providersLoaded = false;
  bool _busy = false;
  String _error = '';
  String _zone = '';
  String _woreda = 'akaki';
  String _kebele = 'kebele01';
  bool _anonymous = false;
  bool _contact = true;
  bool _consent = false;
  bool _showFayda = true;
  bool _revealFayda = false;
  bool _phoneDirty = false;
  bool _emailDirty = false;
  bool _applyingContact = false;
  String _evidenceName = '';

  bool get _remote => _regions.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderChanged);
    _fayda.addListener(_onProviderChanged);
    _phoneField.addListener(_onPhoneEdited);
    _emailField.addListener(_onEmailEdited);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyProfileContacts();
    });
  }

  void _onPhoneEdited() {
    if (!_applyingContact) {
      _phoneDirty = true;
    }
  }

  void _onEmailEdited() {
    if (!_applyingContact) {
      _emailDirty = true;
    }
  }

  void _applyProfileContacts() {
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String phone =
        ref.read(remoteProfileProvider).value?.profile?.phone.trim() ?? '';
    final String email =
        ref.read(remoteProfileProvider).value?.profile?.email.trim() ?? '';
    _syncContact(
      _phoneField,
      phone.isEmpty ? l10n.grievancePhoneSample : phone,
      _phoneDirty,
    );
    _syncContact(_emailField, email, _emailDirty);
  }

  void _syncContact(
    TextEditingController controller,
    String value,
    bool dirty,
  ) {
    if (dirty || controller.text == value) {
      return;
    }
    _applyingContact = true;
    controller.text = value;
    _applyingContact = false;
  }

  void _onProviderChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    _fayda.removeListener(_onProviderChanged);
    _phoneField.removeListener(_onPhoneEdited);
    _emailField.removeListener(_onEmailEdited);
    _name.dispose();
    _fayda.dispose();
    _phoneField.dispose();
    _emailField.dispose();
    _provider.dispose();
    _description.dispose();
    _outcome.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step -= 1);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    ref.listen(remoteProfileProvider, (Object? previous, Object? next) {
      _applyProfileContacts();
    });
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          setState(() => _step -= 1);
        }
      },
      child: BusyOverlay(
        busy: _busy,
        child: Scaffold(
          backgroundColor: pageBackground(context),
          body: Column(
            children: <Widget>[
              LightAppBar(
                title: l10n.submitGrievanceTitle,
                showReadScreen: false,
                onBack: _back,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: <Widget>[
                    _Steps(step: _step, l10n: l10n),
                    const SizedBox(height: 20),
                    if (_step == 0) ..._identity(l10n),
                    if (_step == 1) ..._details(l10n),
                    if (_step == 2) ..._review(l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _identity(AppLocalizations l10n) {
    final String fayda = _fayda.text.trim();
    return <Widget>[
      PickerField(
        label: l10n.grievanceFieldSubmitterType,
        hint: '',
        value: grievanceSubmitterName(l10n, _submitter),
        onTap: () => _pickSubmitter(context),
      ),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.grievanceFieldChannel,
        hint: '',
        value: grievanceChannelName(l10n, _channel),
        onTap: () => _pickChannel(context),
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.fullName,
        controller: _name,
        hint: l10n.grievanceNameHint,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.faydaId,
        controller: _fayda,
        hint: l10n.grievanceFaydaHint,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        obscureText: fayda.isNotEmpty && !_showFayda,
        suffixIcon: _showFayda
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        onSuffix: () => setState(() => _showFayda = !_showFayda),
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.grievanceFieldContactNumber,
        controller: _phoneField,
        hint: l10n.grievancePhoneHint,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.grievanceFieldContactEmail,
        controller: _emailField,
        hint: l10n.grievanceEmailHint,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
      ),
      const SizedBox(height: 20),
      AppButton(
        label: l10n.grievanceSaveContinue,
        onPressed: _busy ? null : _continueIdentity,
      ),
    ];
  }

  List<Widget> _details(AppLocalizations l10n) {
    return <Widget>[
      PickerField(
        label: l10n.grievanceFieldCategory,
        hint: '',
        value: grievanceCategoryName(l10n, _category),
        onTap: () => _pickCategory(context),
      ),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.grievanceDetailsType,
        hint: '',
        value: grievanceTypeName(l10n, _type),
        onTap: () => _pickType(context),
      ),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.grievanceFieldRegion,
        hint: '',
        icon: Icons.location_on_outlined,
        value: _regionName(l10n),
        onTap: () => _pickRegion(context),
      ),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.grievanceFieldZone,
        hint: l10n.grievanceZoneHint,
        value: _zoneLabel(l10n),
        onTap: _pickZone,
      ),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.grievanceFieldWoreda,
        hint: l10n.grievanceWoredaHint,
        value: _woredaLabel(l10n),
        onTap: _pickWoreda,
      ),
      const SizedBox(height: 14),
      PickerField(
        label: l10n.grievanceFieldKebele,
        hint: l10n.grievanceKebeleHint,
        value: _kebeleLabel(l10n),
        onTap: _pickKebele,
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.grievanceFieldProvider,
        controller: _provider,
        hint: l10n.grievanceProviderHint,
        textInputAction: TextInputAction.next,
      ),
      if (_providersLoaded && _providerMatches.isEmpty) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          l10n.grievanceProviderEmpty,
          style: AppText.listSubtitle.copyWith(color: AppColors.hint),
        ),
      ],
      for (final String name in _providerChoices) ...<Widget>[
        const SizedBox(height: 8),
        OptionRow(
          title: name,
          selected: name == _provider.text.trim(),
          bordered: name != _provider.text.trim(),
          onTap: () => _provider.text = name,
        ),
      ],
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.grievanceFieldDescription,
        controller: _description,
        hint: l10n.grievanceDescriptionHint,
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 14),
      AppTextField(
        label: l10n.grievanceFieldOutcome,
        controller: _outcome,
        hint: l10n.grievanceOutcomeHint,
        textInputAction: TextInputAction.done,
      ),
      const SizedBox(height: 16),
      Text(l10n.grievanceFieldEvidence.toUpperCase(), style: AppText.meta),
      const SizedBox(height: 8),
      AddPhotoWell(
        label: l10n.attachEvidence,
        background: AppColors.statusFill,
        onTap: _pickEvidence,
      ),
      const SizedBox(height: 8),
      Text(
        _evidenceName.isEmpty ? l10n.grievanceEvidenceHint : _evidenceName,
        style: AppText.listSubtitle.copyWith(color: AppColors.hint),
      ),
      const SizedBox(height: 20),
      AppButton(
        label: l10n.grievanceSaveContinue,
        onPressed: () => setState(() => _step = 2),
      ),
    ];
  }

  List<Widget> _review(AppLocalizations l10n) {
    final String description = _description.text.trim();
    final String provider = _provider.text.trim();
    final String outcome = _outcome.text.trim();
    final String place = <String>[
      _regionName(l10n),
      if (_zoneLabel(l10n) case final String zone) zone,
      if (_woredaLabel(l10n) case final String woreda) woreda,
      if (_kebeleLabel(l10n) case final String kebele) kebele,
    ].join(', ');
    return <Widget>[
      Text(l10n.grievanceTicketNotice, style: AppText.section),
      const SizedBox(height: 16),
      DecoratedBox(
        decoration: BoxDecoration(
          color: AppTone.card,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: <Widget>[
              _ReviewRow(
                label: l10n.grievanceFieldSubmitterType,
                value: grievanceSubmitterName(l10n, _submitter),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewChannel,
                value: grievanceChannelName(l10n, _channel),
              ),
              _ReviewRow(label: l10n.fullName, value: _shown(_name.text, l10n)),
              _ReviewRow(
                label: l10n.faydaId,
                value: _faydaReview(l10n),
                icon: _fayda.text.trim().isEmpty
                    ? null
                    : (_revealFayda
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                onIcon: _fayda.text.trim().isEmpty
                    ? null
                    : () => setState(() => _revealFayda = !_revealFayda),
              ),
              _ReviewRow(
                label: l10n.grievanceFieldContactNumber,
                value: _shown(_phoneField.text, l10n),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewEmail,
                value: _shown(_emailField.text, l10n),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewService,
                value: grievanceCategoryName(l10n, _category),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewType,
                value: grievanceTypeName(l10n, _type),
              ),
              _ReviewRow(label: l10n.grievanceReviewLocation, value: place),
              _ReviewRow(
                label: l10n.grievanceFieldDescription,
                value: _shown(description, l10n),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewProvider,
                value: _shown(provider, l10n),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewOutcome,
                value: _shown(outcome, l10n),
              ),
              _ReviewRow(
                label: l10n.grievanceReviewAttachments,
                value: _evidenceName.isEmpty
                    ? l10n.grievanceNoFile
                    : _evidenceName,
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      _CheckRow(
        checked: _anonymous,
        label: l10n.grievanceAnonymous,
        onChanged: (bool value) => setState(() => _anonymous = value),
      ),
      _CheckRow(
        checked: _contact,
        label: l10n.grievanceContactMe,
        onChanged: (bool value) => setState(() => _contact = value),
      ),
      _CheckRow(
        checked: _consent,
        label: l10n.grievanceConsentShare,
        onChanged: (bool value) => setState(() => _consent = value),
      ),
      if (_error.isNotEmpty) ...<Widget>[
        const SizedBox(height: 12),
        Text(
          _error,
          style: AppText.listSubtitle.copyWith(color: AppColors.error),
        ),
      ],
      const SizedBox(height: 16),
      AppButton(label: l10n.submitGrievance, onPressed: () => _submit(l10n)),
    ];
  }

  String _shown(String value, AppLocalizations l10n) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return l10n.notProvided;
    }
    return trimmed;
  }

  String _faydaReview(AppLocalizations l10n) {
    final String fayda = _fayda.text.trim();
    if (fayda.isEmpty) {
      return l10n.notProvided;
    }
    if (_revealFayda) {
      return fayda;
    }
    return List<String>.filled(fayda.length, '•').join();
  }

  Future<void> _pickEvidence() async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: grievanceAttachmentExtensions.toList(),
      );
      if (!mounted || file == null || file.name.trim().isEmpty) {
        return;
      }
      if (!grievanceAttachmentAllowed(file.name)) {
        debugPrint('Grievance attachment skipped (type): ${file.name}');
        setState(() => _error = AppLocalizations.of(context).grievanceFileTypes);
        return;
      }
      setState(() => _evidenceName = file.name.trim());
    } on Object {
      // The picker is unavailable when no files can be chosen.
    }
  }

  Future<void> _pickSubmitter(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceSubmitterPage(selectedId: _submitter),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _submitter = id);
  }

  Future<void> _pickChannel(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceChannelPage(selectedId: _channel),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _channel = id);
  }

  Future<void> _pickCategory(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceCategoryPage(selectedId: _category),
      ),
    );
    if (!mounted || id == null || id == _category) {
      return;
    }
    final List<String> types = grievanceTypes[id] ?? grievanceTypes['credit']!;
    setState(() {
      _category = id;
      if (!types.contains(_type)) {
        _type = types.first;
      }
    });
  }

  Future<void> _pickType(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            GrievanceTypePage(categoryId: _category, selectedId: _type),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _type = id);
  }

  String _regionName(AppLocalizations l10n) {
    for (final AdminArea area in _regions) {
      if (area.id == _region) {
        return area.name;
      }
    }
    return grievanceRegionName(l10n, _region);
  }

  Future<void> _continueIdentity() async {
    setState(() => _busy = true);
    final List<AdminArea> areas = await _loadRegions();
    final List<String>? providers = await _loadProviderNames();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (areas.isNotEmpty) {
        _regions = areas;
        final String current = _regionName(AppLocalizations.of(context));
        for (final AdminArea area in areas) {
          if (area.id == _region || area.name == current) {
            if (area.id != _region) {
              _clearPlaces();
            }
            _region = area.id;
            break;
          }
        }
      }
      if (providers != null) {
        _providers = providers;
        _providersLoaded = true;
      }
      _step = 1;
    });
  }

  void _clearPlaces() {
    _zone = '';
    _woreda = '';
    _kebele = '';
    _zones = const <AdminArea>[];
    _woredas = const <AdminArea>[];
    _kebeles = const <AdminArea>[];
  }

  Future<List<AdminArea>> _loadRegions() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return const <AdminArea>[];
    }
    final GrievanceApi api = GrievanceApi(ref.read(apiClientProvider));
    try {
      await ref.read(accountStoreProvider).keepSession(await api.refresh());
    } on Object {
      // The region request still runs with the current session.
    }
    try {
      final result = await api.regions();
      if (!result.ok) {
        return const <AdminArea>[];
      }
      return areasFromResponse(result.json);
    } on Object {
      return const <AdminArea>[];
    }
  }

  Future<void> _pickRegion(BuildContext context) async {
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            GrievanceRegionPage(selectedId: _region, areas: _regions),
      ),
    );
    if (!mounted || id == null || id == _region) {
      return;
    }
    if (_remote) {
      setState(() {
        _region = id;
        _clearPlaces();
      });
      return;
    }
    final List<String>? woredas = grievanceWoredas[id];
    final List<String>? zones = grievanceZones[id];
    setState(() {
      _region = id;
      if (woredas != null && !woredas.contains(_woreda)) {
        _woreda = woredas.first;
      }
      if (zones != null && !zones.contains(_zone)) {
        _zone = '';
      }
    });
  }

  Future<void> _pickZone() async {
    if (_remote) {
      setState(() => _busy = true);
      final List<AdminArea> zones = await _loadChild('Zone', _region);
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _zones = zones;
      });
    }
    if (!mounted) {
      return;
    }
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceZonePage(
          regionId: _region,
          selectedId: _zone,
          areas: _zones,
          remote: _remote,
        ),
      ),
    );
    if (!mounted || id == null || id == _zone) {
      return;
    }
    setState(() {
      _zone = id;
      if (_remote) {
        _woreda = '';
        _kebele = '';
        _woredas = const <AdminArea>[];
        _kebeles = const <AdminArea>[];
      }
    });
  }

  Future<void> _pickWoreda() async {
    if (_remote && _zone.isNotEmpty) {
      setState(() => _busy = true);
      final List<AdminArea> woredas = await _loadChild('Woreda', _zone);
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _woredas = woredas;
      });
    }
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceWoredaPage(
          regionId: _region,
          selectedId: _woreda,
          regionName: _remote
              ? (_zoneLabel(l10n) ?? _regionName(l10n))
              : _regionName(l10n),
          areas: _woredas,
          remote: _remote,
        ),
      ),
    );
    if (!mounted || id == null || id == _woreda) {
      return;
    }
    setState(() {
      _woreda = id;
      if (_remote) {
        _kebele = '';
        _kebeles = const <AdminArea>[];
      }
    });
  }

  Future<void> _pickKebele() async {
    if (_remote && _woreda.isNotEmpty) {
      setState(() => _busy = true);
      final List<AdminArea> kebeles = await _loadChild('Kebele', _woreda);
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _kebeles = kebeles;
      });
    }
    if (!mounted) {
      return;
    }
    final String? id = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => GrievanceKebelePage(
          selectedId: _kebele,
          areas: _kebeles,
          remote: _remote,
        ),
      ),
    );
    if (!mounted || id == null) {
      return;
    }
    setState(() => _kebele = id);
  }

  Future<List<AdminArea>> _loadChild(String level, String parent) async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return const <AdminArea>[];
    }
    try {
      final ApiResult result = await GrievanceApi(ref.read(apiClientProvider))
          .areas(level: level, parent: parent);
      if (!result.ok) {
        return const <AdminArea>[];
      }
      return areasFromResponse(result.json);
    } on Object {
      return const <AdminArea>[];
    }
  }

  Future<List<String>?> _loadProviderNames() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return null;
    }
    try {
      final ApiResult result = await GrievanceApi(ref.read(apiClientProvider))
          .providers();
      if (!result.ok) {
        return null;
      }
      return providersFromResponse(result.json);
    } on Object {
      return null;
    }
  }

  List<String> get _providerMatches {
    final String query = _provider.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _providers;
    }
    return <String>[
      for (final String name in _providers)
        if (name.toLowerCase().contains(query)) name,
    ];
  }

  List<String> get _providerChoices {
    if (!_providersLoaded || _provider.text.trim().isEmpty) {
      return const <String>[];
    }
    return _providerMatches.take(6).toList();
  }

  String? _areaName(List<AdminArea> areas, String id) {
    for (final AdminArea area in areas) {
      if (area.id == id) {
        return area.name;
      }
    }
    return null;
  }

  String? _zoneLabel(AppLocalizations l10n) {
    if (_zone.isEmpty) {
      return null;
    }
    return _areaName(_zones, _zone) ?? grievanceZoneName(l10n, _zone);
  }

  String? _woredaLabel(AppLocalizations l10n) {
    if (_woreda.isEmpty) {
      return null;
    }
    return _areaName(_woredas, _woreda) ?? grievanceWoredaName(l10n, _woreda);
  }

  String? _kebeleLabel(AppLocalizations l10n) {
    if (_kebele.isEmpty) {
      return null;
    }
    return _areaName(_kebeles, _kebele) ?? grievanceKebeleName(l10n, _kebele);
  }

  String _administrativeArea() {
    for (final String id in <String>[_kebele, _woreda, _zone, _region]) {
      if (id.contains('-')) {
        return id;
      }
    }
    return _region;
  }

  String _clientUuid() {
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

  Future<void> _submit(AppLocalizations l10n) async {
    final String details = _description.text.trim();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (online) {
      setState(() {
        _busy = true;
        _error = '';
      });
      final SubmittedTicket? ticket = await _post(l10n, details);
      if (!mounted) {
        return;
      }
      if (ticket == null) {
        setState(() {
          _busy = false;
          _error = _error.isEmpty ? l10n.grievanceSubmitFailed : _error;
        });
        return;
      }
      _remember(
        l10n,
        details: details,
        reference: ticket.ticket,
        id: ticket.ticket,
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      return;
    }
    final int serial = 12346 + ref.read(grievanceListProvider).length;
    _remember(
      l10n,
      details: details,
      id: 'new-$serial',
      reference: grievanceReference(
        regionId: _region,
        woredaId: _woreda,
        categoryId: _category,
        serial: serial,
      ),
    );
    Navigator.of(context).pop();
  }

  Future<SubmittedTicket?> _post(AppLocalizations l10n, String details) async {
    final GrievanceApi api = GrievanceApi(ref.read(apiClientProvider));
    try {
      await ref.read(accountStoreProvider).keepSession(await api.refresh());
    } on Object {
      // The submit request still runs with the current session.
    }
    final String email = _emailField.text.trim();
    final String phone = _phoneField.text.trim();
    final String fayda = _fayda.text.trim();
    final String provider = _provider.text.trim();
    final String outcome = _outcome.text.trim();
    final String name = _name.text.trim();
    try {
      final ApiResult result = await api.submit(<String, Object?>{
        'client_submission_uuid': _clientUuid(),
        'submitter_name': name,
        'submitter_type': grievanceSubmitterName(l10n, _submitter),
        'submission_channel': grievanceChannelName(l10n, _channel),
        'contact_mobile': phone.isEmpty ? l10n.grievancePhoneSample : phone,
        if (email.isNotEmpty) 'contact_email': email,
        if (fayda.isNotEmpty) 'fayda_id': fayda,
        'service_category': grievanceCategoryName(l10n, _category),
        'grievance_type_name': grievanceTypeName(l10n, _type),
        'description': details,
        if (outcome.isNotEmpty) 'desired_outcome': outcome,
        if (provider.isNotEmpty) 'service_provider': provider,
        'administrative_area': _administrativeArea(),
        'location': <String>[
          if (_kebeleLabel(l10n) case final String kebele) kebele,
          if (_woredaLabel(l10n) case final String woreda) woreda,
          if (_zoneLabel(l10n) case final String zone) zone,
          _regionName(l10n),
        ].join(', '),
        'is_anonymous': _anonymous,
        'allow_contact': _contact,
        'consent_to_share': _consent,
      });
      final SubmittedTicket? ticket = submittedFromResponse(result.json);
      if (!result.ok || ticket == null) {
        _error = result.message ?? '';
        return null;
      }
      return ticket;
    } on Object {
      return null;
    }
  }

  void _remember(
    AppLocalizations l10n, {
    required String details,
    required String id,
    required String reference,
  }) {
    ref
        .read(grievanceListProvider.notifier)
        .add(
          GrievanceRecord(
            id: id,
            reference: reference,
            categoryId: _remote
                ? grievanceCategoryName(l10n, _category)
                : _category,
            typeId: _remote ? grievanceTypeName(l10n, _type) : _type,
            regionId: _remote ? _regionName(l10n) : _region,
            woredaId: _remote ? (_woredaLabel(l10n) ?? '') : _woreda,
            kebele: _kebeleLabel(l10n) ?? '',
            statusId: 'submitted',
            filed: '14 Oct 2026',
            updated: '14 Oct 2026',
            title: details.isEmpty ? grievanceTypeName(l10n, _type) : details,
            description: details.isEmpty ? l10n.grievanceHelpBody : details,
            place: <String>[
              if (_kebeleLabel(l10n) case final String kebele) kebele,
              if (_woredaLabel(l10n) case final String woreda) woreda,
              if (_zoneLabel(l10n) case final String zone) zone,
              _regionName(l10n),
            ].join(', '),
          ),
        );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.step, required this.l10n});

  final int step;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final List<String> labels = <String>[
      l10n.grievanceStepIdentity,
      l10n.grievanceStepDetails,
      l10n.grievanceStepReview,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int index = 0; index < labels.length; index++) ...<Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: _line(index > 0, index <= step)),
                    _dot(index + 1, index == step, index < step),
                    Expanded(
                      child: _line(index < labels.length - 1, index < step),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(
                    fontSize: 12,
                    height: 1.3,
                    color: index == step
                        ? AppColors.textPrimary
                        : AppColors.hint,
                    fontWeight: index == step
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _line(bool visible, bool filled) {
    return Container(
      height: 2,
      color: visible
          ? (filled ? AppColors.primary : AppColors.buttonBorder)
          : const Color(0x00000000),
    );
  }

  Widget _dot(int number, bool current, bool done) {
    final bool active = current || done;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.surface,
        shape: BoxShape.circle,
        border: active ? null : Border.all(color: AppColors.buttonBorder),
      ),
      child: SizedBox.square(
        dimension: 28,
        child: Center(
          child: Text(
            '$number',
            style: TextStyle(
              color: active ? AppColors.onFilled : AppColors.hint,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
    this.icon,
    this.onIcon,
  });

  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: Text(label.toUpperCase(), style: AppText.meta)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.listTitle.copyWith(fontSize: 14),
            ),
          ),
          if (icon != null) ...<Widget>[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onIcon,
              behavior: HitTestBehavior.opaque,
              child: Icon(icon, size: 18, color: AppColors.body),
            ),
          ],
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.checked,
    required this.label,
    required this.onChanged,
  });

  final bool checked;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              checked ? Icons.check_box : Icons.check_box_outline_blank,
              color: AppColors.primary,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: AppText.listSubtitle.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
