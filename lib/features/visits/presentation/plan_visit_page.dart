import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';
import 'visit_widgets.dart';

/// Visit loaded when Location is selected on this form.
const String _locationVisitName = 'DA-VIS-2026-0000145';

/// Field-visit plan opened from Start farm visit.
///
/// [loadFarmers] is set from Priority list Schedule. That tap searches the
/// registry for farmers and replaces the sample farmer card.
class PlanVisitPage extends ConsumerStatefulWidget {
  const PlanVisitPage({
    super.key,
    this.loadFarmers = false,
    this.selectedFarmers = const <RegistryFarmer>[],
  });

  final bool loadFarmers;

  /// Farmers chosen on My farmers. At most five are planned together.
  final List<RegistryFarmer> selectedFarmers;

  @override
  ConsumerState<PlanVisitPage> createState() => _PlanVisitPageState();
}

class _PlanVisitPageState extends ConsumerState<PlanVisitPage> {
  final TextEditingController _purpose = TextEditingController();
  final TextEditingController _location = TextEditingController();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _gatheringPurpose = TextEditingController();
  final TextEditingController _venue = TextEditingController();
  final TextEditingController _landmark = TextEditingController();
  final TextEditingController _latitude = TextEditingController();
  final TextEditingController _longitude = TextEditingController();
  final TextEditingController _farmerSearch = TextEditingController();
  DateTime _date = _calendarToday();
  String _time = '09:00AM';
  String _duration = '45 min';
  String _priority = '';
  String _type = '';
  bool _filled = false;
  bool _saving = false;
  bool _gathering = false;
  bool _batchPinned = false;
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  List<RegistryFarmer> _directory = const <RegistryFarmer>[];
  List<RegistryFarmer> _batch = const <RegistryFarmer>[];
  int _farmerIndex = 0;
  String _visitFarmerId = '';

  @override
  void initState() {
    super.initState();
    if (widget.selectedFarmers.isNotEmpty) {
      _batch = widget.selectedFarmers.take(20).toList();
      _farmers = _batch;
      _batchPinned = true;
    }
    if (widget.loadFarmers) {
      _loadFarmers();
    }
    _farmerSearch.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _loadFarmers() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .farmers();
      if (!mounted || !result.ok) {
        return;
      }
      final List<RegistryFarmer> farmers = farmersFromResponse(result.json);
      if (farmers.isEmpty) {
        return;
      }
      setState(() {
        _directory = farmers;
        if (!_batchPinned) {
          _farmers = farmers;
          _farmerIndex = 0;
        }
      });
    } on Object {
      return;
    }
  }

  RegistryFarmer? get _farmer {
    if (_farmers.isEmpty) {
      return null;
    }
    final int index = _farmerIndex.clamp(0, _farmers.length - 1);
    return _farmers[index];
  }

  List<RegistryFarmer> get _targets {
    final List<RegistryFarmer> chosen;
    if (_batchPinned && _batch.isNotEmpty) {
      chosen = _batch;
    } else {
      final RegistryFarmer? farmer = _farmer;
      chosen = farmer == null
          ? const <RegistryFarmer>[]
          : <RegistryFarmer>[farmer];
    }
    return chosen.take(_gathering ? 20 : 5).toList();
  }

  Future<void> _pickFarmer() async {
    final List<RegistryFarmer> farmers = _directory.isNotEmpty
        ? _directory
        : _farmers;
    if (farmers.isEmpty) {
      return;
    }
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      builder: (BuildContext context) {
        final double height = MediaQuery.sizeOf(context).height * 0.6;
        return SafeArea(
          child: SizedBox(
            height: height,
            child: ListView(
              children: <Widget>[
                for (var index = 0; index < farmers.length; index++)
                  ListTile(
                    title: Text(farmers[index].name),
                    subtitle: Text(farmers[index].meta),
                    onTap: () => Navigator.of(context).pop(index),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _batchPinned = false;
        _farmers = <RegistryFarmer>[farmers[picked]];
        _farmerIndex = 0;
        _batch = _farmers;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    _purpose.text = l10n.planPurposeValue;
    _location.text = l10n.planLocationValue;
    _priority = l10n.planPriorityHigh;
    _type = l10n.planTypeAdvisory;
    _filled = true;
  }

  @override
  void dispose() {
    _purpose.dispose();
    _location.dispose();
    _title.dispose();
    _gatheringPurpose.dispose();
    _venue.dispose();
    _landmark.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _farmerSearch.dispose();
    super.dispose();
  }

  void _invite(RegistryFarmer farmer, {required int limit}) {
    final String id = _farmerKey(farmer);
    if (id.isEmpty || _batch.length >= limit) {
      return;
    }
    if (_batch.any((RegistryFarmer item) => _farmerKey(item) == id)) {
      return;
    }
    setState(() {
      _batch = <RegistryFarmer>[..._batch, farmer];
      _batchPinned = true;
      _farmers = _batch;
      _farmerIndex = 0;
    });
  }

  void _uninvite(RegistryFarmer farmer) {
    final String id = _farmerKey(farmer);
    setState(() {
      _batch = <RegistryFarmer>[
        for (final RegistryFarmer item in _batch)
          if (_farmerKey(item) != id) item,
      ];
      _farmers = _batch;
      _farmerIndex = 0;
    });
  }

  Future<void> _pickDate() async {
    final DateTime today = _calendarToday();
    final DateTime initial = _date.isBefore(today) ? today : _date;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null && mounted) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _pick(List<String> options, ValueChanged<String> apply) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final String option in options)
                ListTile(
                  title: Text(option),
                  onTap: () => Navigator.of(context).pop(option),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => apply(picked));
    }
  }

  Future<void> _selectLocation() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .visit(_locationVisitName);
      if (!mounted || !result.ok) {
        return;
      }
      final DaVisitDetail? detail = visitFromResponse(result.json);
      if (detail == null) {
        return;
      }
      final AppLocalizations l10n = AppLocalizations.of(context);
      final int match = _farmers.indexWhere(
        (RegistryFarmer farmer) => farmer.regId == detail.farmerId,
      );
      setState(() {
        if (detail.place.isNotEmpty) {
          _location.text = detail.place;
        }
        if (detail.purpose.isNotEmpty) {
          _purpose.text = detail.purpose;
        }
        if (detail.durationMin > 0) {
          _duration = '${detail.durationMin} min';
        }
        if (detail.priority.isNotEmpty) {
          _priority = _priorityLabel(l10n, detail.priority);
        }
        if (detail.visitType.isNotEmpty) {
          _type = _matchingType(l10n, detail.visitType);
        }
        final DateTime? at = detail.scheduledAt;
        if (at != null) {
          final DateTime day = DateTime(at.year, at.month, at.day);
          final DateTime today = _calendarToday();
          _date = day.isBefore(today) ? today : day;
          _time = _clock(at);
        }
        if (match >= 0) {
          _farmerIndex = match;
          _visitFarmerId = '';
        } else if (detail.farmerId.isNotEmpty) {
          _visitFarmerId = detail.farmerId;
        }
      });
    } on Object {
      return;
    }
  }

  Future<void> _plan() async {
    if (_saving) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<RegistryFarmer> targets = _targets.where((
      RegistryFarmer farmer,
    ) {
      final String id = farmer.regId.isNotEmpty
          ? farmer.regId
          : farmer.farmerId;
      return id.isNotEmpty;
    }).toList();
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (account == null ||
        account.token.isEmpty ||
        !online ||
        targets.isEmpty) {
      _openSaved(context, l10n.visitPlannedTitle);
      return;
    }
    setState(() => _saving = true);
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    if (_batchPinned) {
      await _planSelection(api, account, targets, l10n);
      return;
    }
    final String user = registryUserId(account.serverBody);
    for (final RegistryFarmer farmer in targets) {
      final String farmerId = farmer.regId.isNotEmpty
          ? farmer.regId
          : farmer.farmerId;
      final String plotRef = await _plotRef(api, farmerId);
      try {
        final ApiResult result = await api.createVisit(<String, Object?>{
          'farmer_id': farmerId,
          'farmer_name': farmer.name,
          'date': _apiDate(_date),
          'time': _apiTime(_time),
          'visit_type': _visitTypeValue(l10n, _type),
          'purpose': _purpose.text.trim(),
          'duration_min': _durationMin(_duration),
          'priority': _priorityValue(l10n, _priority),
          if (plotRef.isNotEmpty) 'plot_ref': plotRef,
          'notify_farmer_sms': true,
          'client_op_id': newClientOpId(),
          'user': user.isNotEmpty ? user : account.email,
        });
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          setState(() => _saving = false);
          final String message = result.message ?? '';
          if (message.isNotEmpty) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
          return;
        }
      } on Object {
        if (mounted) {
          setState(() => _saving = false);
        }
        return;
      }
    }
    if (!mounted) {
      return;
    }
    _openSaved(context, l10n.visitPlannedTitle);
  }

  /// One post for every farmer chosen on My farmers.
  Future<void> _planSelection(
    DaServicesApi api,
    LocalAccount account,
    List<RegistryFarmer> targets,
    AppLocalizations l10n,
  ) async {
    final String operation = newClientOpId();
    final String user = registryUserId(account.serverBody);
    final List<Map<String, Object?>> visits = <Map<String, Object?>>[];
    for (final RegistryFarmer farmer in targets) {
      final String farmerId = farmer.regId.isNotEmpty
          ? farmer.regId
          : farmer.farmerId;
      final String plotRef = await _plotRef(api, farmerId);
      visits.add(<String, Object?>{
        'farmer_id': farmerId,
        'farmer_name': farmer.name,
        'date': _apiDate(_date),
        'time': _apiTime(_time),
        'visit_type': _visitTypeValue(l10n, _type),
        'purpose': _purpose.text.trim(),
        'duration_min': _durationMin(_duration),
        'priority': _priorityValue(l10n, _priority),
        if (plotRef.isNotEmpty) 'plot_ref': plotRef,
        'notify_farmer_sms': true,
        'client_op_id': '$operation-$farmerId',
      });
    }
    try {
      final ApiResult result = await api.createVisit(<String, Object?>{
        'user': user.isNotEmpty ? user : account.email,
        'visits': visits,
      });
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() => _saving = false);
        final String message = result.message ?? '';
        if (message.isNotEmpty) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
        return;
      }
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    _openSaved(context, l10n.visitPlannedTitle);
  }

  /// One post for every farmer invited to the gathering.
  Future<void> _planGathering() async {
    if (_saving) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<RegistryFarmer> targets = _targets.where((
      RegistryFarmer farmer,
    ) {
      return _farmerKey(farmer).isNotEmpty;
    }).toList();
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (account == null ||
        account.token.isEmpty ||
        !online ||
        targets.isEmpty) {
      _openSaved(context, l10n.gatheringPlannedTitle);
      return;
    }
    setState(() => _saving = true);
    final String user = registryUserId(account.serverBody);
    final String landmark = _landmark.text.trim();
    final double? latitude = double.tryParse(_latitude.text.trim());
    final double? longitude = double.tryParse(_longitude.text.trim());
    final String purpose = _gatheringPurpose.text.trim();
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .createGathering(<String, Object?>{
            'user': user.isNotEmpty ? user : account.email,
            'title': _title.text.trim(),
            'scheduled_at': '${_apiDate(_date)} ${_apiTime(_time)}:00',
            'location': <String, Object?>{
              'name': _venue.text.trim(),
              if (landmark.isNotEmpty) 'landmark': landmark,
              if (latitude != null) 'lat': latitude,
              if (longitude != null) 'lng': longitude,
            },
            'farmers': <Map<String, Object?>>[
              for (final RegistryFarmer farmer in targets)
                <String, Object?>{
                  'farmer_id': _farmerKey(farmer),
                  'farmer_name': farmer.name,
                  'phone': displayFarmerPhone(farmer.phone),
                },
            ],
            if (purpose.isNotEmpty) 'purpose': purpose,
            'notify_farmers_sms': true,
            'client_op_id': newClientOpId(),
          });
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() => _saving = false);
        final String message = result.message ?? '';
        if (message.isNotEmpty) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
        return;
      }
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    _openSaved(context, l10n.gatheringPlannedTitle);
  }

  Future<String> _plotRef(DaServicesApi api, String farmerId) async {
    try {
      final ApiResult plots = await api.farmerPlots(farmerId);
      if (!plots.ok) {
        return '';
      }
      final List<FarmerPlot> rows = farmerPlotsFromResponse(plots.json);
      if (rows.isEmpty) {
        return '';
      }
      return rows.first.plot;
    } on Object {
      return '';
    }
  }

  String _farmerKey(RegistryFarmer farmer) {
    return farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RegistryFarmer? farmer = _farmer;
    final String farmerName =
        farmer?.name ??
        (_visitFarmerId.isNotEmpty ? _visitFarmerId : l10n.planFarmerName);
    final String farmerMeta =
        farmer?.meta ??
        (_visitFarmerId.isNotEmpty ? _location.text : l10n.planFarmerMeta);
    final String initials = farmer != null && farmer.initials.isNotEmpty
        ? farmer.initials
        : _visitFarmerId.isNotEmpty
        ? _idInitials(_visitFarmerId)
        : 'LG';
    final List<String> types = <String>[
      l10n.planTypeAdvisory,
      l10n.planTypeCrop,
      l10n.planTypeServices,
      l10n.planTypeFollow,
    ];
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: l10n.planVisitGathering,
            centerTitle: true,
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('plan-visit-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                DecoratedBox(
                  decoration: visitCardDecoration(),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: <Widget>[
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(
                            dimension: 40,
                            child: Icon(
                              _gathering
                                  ? Icons.groups_outlined
                                  : Icons.place_outlined,
                              color: AppColors.onFilled,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _gathering
                                    ? l10n.planGatheringTitle
                                    : l10n.planFieldVisit,
                                style: AppText.listTitle.copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.planFieldVisitHint,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ModeTab(
                        label: l10n.planModeVisit,
                        selected: !_gathering,
                        onTap: () => setState(() => _gathering = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ModeTab(
                        label: l10n.planModeGathering,
                        selected: _gathering,
                        onTap: () => setState(() => _gathering = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_gathering)
                  ..._gatheringForm(l10n)
                else ...<Widget>[
                  if (_batch.isNotEmpty)
                    ..._selectedFarmers(l10n, limit: 5, label: l10n.planFarmers)
                  else
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.greenBackground,
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(
                          children: <Widget>[
                            DecoratedBox(
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.fromBorderSide(
                                  BorderSide(color: AppColors.primary),
                                ),
                              ),
                              child: SizedBox.square(
                                dimension: 40,
                                child: Center(
                                  child: Text(
                                    initials,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    farmerName,
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    farmerMeta,
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _OutlinePill(
                              label: l10n.planChange,
                              onTap: farmer == null ? () {} : _pickFarmer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(l10n.planVisitType.toUpperCase(), style: AppText.meta),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final String type in types)
                        _TypeChip(
                          label: type,
                          selected: type == _type,
                          onTap: () => setState(() => _type = type),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: l10n.planPurpose,
                    controller: _purpose,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  _ChoiceField(
                    label: l10n.planDate,
                    value: _slashDate(_date),
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 14),
                  _ChoiceField(
                    label: l10n.planTime,
                    value: _time,
                    onTap: () => _pick(const <String>[
                      '08:00AM',
                      '09:00AM',
                      '10:00AM',
                      '11:00AM',
                      '02:00PM',
                      '04:00PM',
                    ], (String value) => _time = value),
                  ),
                  const SizedBox(height: 14),
                  _ChoiceField(
                    label: l10n.planDuration,
                    value: _duration,
                    onTap: () => _pick(const <String>[
                      '30 min',
                      '45 min',
                      '60 min',
                      '90 min',
                    ], (String value) => _duration = value),
                  ),
                  const SizedBox(height: 14),
                  _ChoiceField(
                    label: l10n.planLocation,
                    value: _location.text,
                    onTap: _selectLocation,
                  ),
                  const SizedBox(height: 14),
                  _ChoiceField(
                    label: l10n.planPriority,
                    value: _priority,
                    onTap: () => _pick(<String>[
                      l10n.planPriorityHigh,
                      l10n.planPriorityMedium,
                      l10n.planPriorityLow,
                    ], (String value) => _priority = value),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.planAutoCompiled,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _OutlinePill(
                          label: l10n.visitSaveDraft,
                          onTap: () =>
                              _openSaved(context, l10n.draftSavedTitle),
                          wide: true,
                          ink: AppColors.outlinedLabel,
                          border: AppColors.homeCardBorder,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: VisitActionButton(
                          label: l10n.planVisit,
                          onPressed: _plan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _OutlinePill(
                    label: l10n.planCancel,
                    onTap: () => Navigator.of(context).pop(),
                    wide: true,
                    danger: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _selectedFarmers(
    AppLocalizations l10n, {
    required int limit,
    required String label,
  }) {
    final String query = _farmerSearch.text.trim().toLowerCase();
    final Set<String> invited = <String>{
      for (final RegistryFarmer farmer in _batch) _farmerKey(farmer),
    };
    final List<RegistryFarmer> available = <RegistryFarmer>[
      for (final RegistryFarmer farmer in _directory)
        if (!invited.contains(_farmerKey(farmer)))
          if (query.isEmpty ||
              farmer.name.toLowerCase().contains(query) ||
              farmer.regId.toLowerCase().contains(query) ||
              farmer.phone.toLowerCase().contains(query) ||
              farmer.kebele.toLowerCase().contains(query))
            farmer,
    ];
    final int shown = _batch.length.clamp(0, limit);
    return <Widget>[
      Text(label.toUpperCase(), style: AppText.meta),
      const SizedBox(height: 8),
      for (final RegistryFarmer farmer in _batch.take(limit))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _InvitedFarmer(
            farmer: farmer,
            onRemove: () => _uninvite(farmer),
            removeLabel: l10n.planRemove,
          ),
        ),
      Text(
        l10n.planSelectedCount(shown, limit),
        style: AppText.listSubtitle.copyWith(fontSize: 12),
      ),
      const SizedBox(height: 12),
      ListenableBuilder(
        listenable: _farmerSearch,
        builder: (BuildContext context, Widget? _) {
          final bool filled = AppFieldStyle.hasText(_farmerSearch.text);
          return TextField(
            key: const Key('plan-farmer-search'),
            controller: _farmerSearch,
            style: AppFieldStyle.textStyle(filled),
            decoration: AppFieldStyle.decoration(
              filled: filled,
              hintText: l10n.farmersSearchHint,
              prefixIcon: Icon(Icons.search, color: AppFieldStyle.ink(filled)),
            ),
          );
        },
      ),
      const SizedBox(height: 8),
      for (final RegistryFarmer farmer in available)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(
            Icons.check_box_outline_blank,
            color: AppColors.primary,
          ),
          title: Text(farmer.name, style: AppText.listTitle),
          subtitle: Text(
            '${farmer.regId} · ${displayFarmerPhone(farmer.phone)}',
            style: AppText.listSubtitle,
          ),
          onTap: () => _invite(farmer, limit: limit),
        ),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _gatheringForm(AppLocalizations l10n) {
    return <Widget>[
      ..._selectedFarmers(l10n, limit: 20, label: l10n.planInvitedFarmers),
      AppTextField(
        key: const Key('gathering-title'),
        label: l10n.planGatheringName,
        controller: _title,
      ),
      const SizedBox(height: 14),
      AppTextField(
        key: const Key('gathering-purpose'),
        label: l10n.visitsPurpose,
        controller: _gatheringPurpose,
        maxLines: 3,
      ),
      const SizedBox(height: 14),
      _ChoiceField(
        label: l10n.planDate,
        value: _slashDate(_date),
        onTap: _pickDate,
      ),
      const SizedBox(height: 14),
      _ChoiceField(
        label: l10n.planTime,
        value: _time,
        onTap: () => _pick(const <String>[
          '08:00AM',
          '09:00AM',
          '10:00AM',
          '11:00AM',
          '02:00PM',
          '04:00PM',
        ], (String value) => _time = value),
      ),
      const SizedBox(height: 14),
      AppTextField(
        key: const Key('gathering-venue'),
        label: l10n.planVenue,
        controller: _venue,
      ),
      const SizedBox(height: 14),
      AppTextField(
        key: const Key('gathering-landmark'),
        label: l10n.planLandmark,
        controller: _landmark,
      ),
      const SizedBox(height: 14),
      AppTextField(
        key: const Key('gathering-latitude'),
        label: l10n.planLatitude,
        controller: _latitude,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      const SizedBox(height: 14),
      AppTextField(
        key: const Key('gathering-longitude'),
        label: l10n.planLongitude,
        controller: _longitude,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.planAutoCompiled,
        style: AppText.listSubtitle.copyWith(fontSize: 12),
      ),
      const SizedBox(height: 16),
      Row(
        children: <Widget>[
          Expanded(
            child: _OutlinePill(
              label: l10n.planCancel,
              onTap: () => Navigator.of(context).pop(),
              wide: true,
              ink: AppColors.textPrimary,
              border: AppColors.toggleOff,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: VisitActionButton(
              label: l10n.planGatheringAction,
              onPressed: _planGathering,
            ),
          ),
        ],
      ),
    ];
  }
}

void _openSaved(BuildContext context, String title) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (BuildContext routeContext) {
        return Scaffold(
          backgroundColor: pageBackground(routeContext),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  SvgPicture.asset(
                    AppImages.attendanceCheck,
                    width: 80,
                    height: 80,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppText.pageTitle.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.visitSavedBody,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(),
                  VisitActionButton(
                    label: l10n.doneAction,
                    onPressed: () => Navigator.of(routeContext).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

String _visitTypeValue(AppLocalizations l10n, String label) {
  if (label == l10n.planTypeCrop) {
    return 'Crop Survey';
  }
  if (label == l10n.planTypeFollow) {
    return 'Follow';
  }
  return label;
}

String _priorityValue(AppLocalizations l10n, String label) {
  if (label == l10n.planPriorityMedium) {
    return 'Medium';
  }
  if (label == l10n.planPriorityLow) {
    return 'Low';
  }
  return 'High';
}

int _durationMin(String value) {
  final RegExpMatch? digits = RegExp(r'\d+').firstMatch(value);
  return int.tryParse(digits?.group(0) ?? '') ?? 45;
}

String _apiDate(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

String _apiTime(String clock) {
  final RegExpMatch? match = RegExp(
    r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
    caseSensitive: false,
  ).firstMatch(clock.trim());
  if (match == null) {
    return clock;
  }
  var hour = int.parse(match.group(1)!);
  final String minute = match.group(2)!;
  final String suffix = match.group(3)!.toUpperCase();
  if (suffix == 'PM' && hour < 12) {
    hour += 12;
  }
  if (suffix == 'AM' && hour == 12) {
    hour = 0;
  }
  return '${hour.toString().padLeft(2, '0')}:$minute';
}

String _priorityLabel(AppLocalizations l10n, String priority) {
  return switch (priority.toLowerCase()) {
    'high' => l10n.planPriorityHigh,
    'medium' => l10n.planPriorityMedium,
    'low' => l10n.planPriorityLow,
    _ => priority,
  };
}

String _matchingType(AppLocalizations l10n, String visitType) {
  final String needle = visitType.toLowerCase();
  for (final String type in <String>[
    l10n.planTypeAdvisory,
    l10n.planTypeCrop,
    l10n.planTypeServices,
    l10n.planTypeFollow,
  ]) {
    if (type.toLowerCase() == needle) {
      return type;
    }
  }
  return visitType;
}

String _clock(DateTime at) {
  final int hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
  final String suffix = at.hour >= 12 ? 'PM' : 'AM';
  return '${hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}$suffix';
}

String _idInitials(String id) {
  final String letters = id.replaceAll(RegExp(r'[^A-Za-z]'), '');
  if (letters.length >= 2) {
    return letters.substring(0, 2).toUpperCase();
  }
  return letters.toUpperCase();
}

DateTime _calendarToday() {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

String _slashDate(DateTime day) {
  final String date = day.day.toString().padLeft(2, '0');
  final String month = day.month.toString().padLeft(2, '0');
  return '$date/$month/${day.year}';
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? AppColors.confirmFill : AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(
              color: selected
                  ? AppColors.confirmFill
                  : AppColors.homeCardBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: AppText.listTitle.copyWith(
                fontSize: 13,
                color: selected ? AppColors.onFilled : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceField extends StatelessWidget {
  const _ChoiceField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label.toUpperCase(), style: AppText.meta),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: '$label $value',
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              decoration: AppFieldStyle.box(filled),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        value,
                        style: AppFieldStyle.textStyle(filled),
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, color: AppFieldStyle.caret),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OutlinePill extends StatelessWidget {
  const _OutlinePill({
    required this.label,
    required this.onTap,
    this.wide = false,
    this.danger = false,
    this.ink,
    this.border,
  });

  final String label;
  final VoidCallback onTap;
  final bool wide;
  final bool danger;
  final Color? ink;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final Color ink =
        this.ink ?? (danger ? AppColors.priceDown : AppColors.primary);
    final Color border = this.border ?? ink;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.all(Radius.circular(wide ? 10 : 20)),
            border: Border.all(color: border),
          ),
          child: SizedBox(
            width: wide ? double.infinity : null,
            height: wide ? 48 : null,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 12 : 14,
                vertical: wide ? 0 : 8,
              ),
              child: Center(
                child: Text(
                  label,
                  style: AppText.listTitle.copyWith(fontSize: 14, color: ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.buttonBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: SizedBox(
            height: 40,
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InvitedFarmer extends StatelessWidget {
  const _InvitedFarmer({
    required this.farmer,
    required this.onRemove,
    required this.removeLabel,
  });

  final RegistryFarmer farmer;
  final VoidCallback onRemove;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: Text(
                    farmer.initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    farmer.name,
                    style: AppText.listTitle.copyWith(fontSize: 15),
                  ),
                  Text(
                    '${farmer.regId} · ${displayFarmerPhone(farmer.phone)}',
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: Text(
                removeLabel,
                style: AppText.listTitle.copyWith(
                  fontSize: 13,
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
