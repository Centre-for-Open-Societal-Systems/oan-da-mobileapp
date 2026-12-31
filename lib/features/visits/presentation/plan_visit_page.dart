import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_error_alert.dart';
import '../../../core/widgets/app_select_menu.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../farmers/presentation/farmer_picker_page.dart';
import '../../farmers/presentation/farmer_profile_avatar.dart';
import '../../grievances/presentation/da_raise_grievance_page.dart';

/// Field-visit plan opened from Start farm visit.
///
/// [loadFarmers] is set from Priority list Schedule. That tap searches the
/// registry for farmers and replaces the sample farmer card.
class PlanVisitPage extends ConsumerStatefulWidget {
  const PlanVisitPage({
    super.key,
    this.loadFarmers = false,
    this.selectedFarmers = const <RegistryFarmer>[],
    this.allowGathering = false,
    this.lockFarmer = false,
    this.kebeleCode = '',
  });

  final bool loadFarmers;

  /// Farmers chosen on My farmers. At most five are planned together.
  final List<RegistryFarmer> selectedFarmers;

  /// Gathering is offered only when plan visit opens from My farmers.
  final bool allowGathering;

  /// Farmer profile opens this farmer only, with no search or remove.
  final bool lockFarmer;

  /// Kebele used for the farmer-profile plan visit registry search.
  final String kebeleCode;

  @override
  ConsumerState<PlanVisitPage> createState() => _PlanVisitPageState();
}

class _PlanVisitPageState extends ConsumerState<PlanVisitPage> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _gatheringPurpose = TextEditingController();
  final TextEditingController _venue = TextEditingController();
  final TextEditingController _landmark = TextEditingController();
  final TextEditingController _latitude = TextEditingController();
  final TextEditingController _longitude = TextEditingController();
  final TextEditingController _priorityReason = TextEditingController();
  final Map<String, _FarmerSlot> _slots = <String, _FarmerSlot>{};
  DateTime _date = _calendarToday();
  String _time = _clockNow();
  final String _duration = '45 min';
  String _priority = '';
  String _type = '';
  String _openMenu = '';
  bool _filled = false;
  bool _saving = false;
  bool _gathering = false;
  bool _coordError = false;
  bool _notifySms = true;
  bool _batchPinned = false;
  List<RegistryFarmer> _directory = const <RegistryFarmer>[];
  List<RegistryFarmer> _batch = const <RegistryFarmer>[];
  late final Future<void> _farmersLoad;
  bool _farmersLoaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedFarmers.isNotEmpty) {
      _batch = widget.selectedFarmers.take(20).toList();
      _batchPinned = true;
      for (final RegistryFarmer farmer in _visitTargets) {
        _slotFor(farmer);
      }
    }
    _farmersLoad = _loadFarmers().whenComplete(() => _farmersLoaded = true);
    if (_visitTargets.isNotEmpty) {
      _loadLand();
    }
    _latitude.addListener(_refreshCoordError);
    _longitude.addListener(_refreshCoordError);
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
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      if (widget.lockFarmer) {
        String kebeleCode = widget.kebeleCode.trim();
        if (kebeleCode.isEmpty) {
          kebeleCode = await api.signedInKebeleCode();
        }
        await api.farmers(
          searchText: '',
          page: 1,
          pageSize: 50,
          kebeleCode: kebeleCode,
        );
        return;
      }
      final ApiResult result = await api.farmersAll();
      if (!mounted || !result.ok) {
        return;
      }
      final List<RegistryFarmer> farmers = farmersFromResponse(result.json);
      if (farmers.isEmpty) {
        return;
      }
      setState(() {
        _directory = farmers;
      });
    } on Object {
      return;
    }
  }

  Future<void> _loadLand() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    for (final RegistryFarmer farmer in List<RegistryFarmer>.from(
      _visitTargets,
    )) {
      await _loadFarmerLand(api, farmer);
    }
  }

  Future<void> _loadFarmerLand(DaServicesApi api, RegistryFarmer farmer) async {
    final _FarmerSlot slot = _slotFor(farmer);
    final String recordId = farmer.farmerId;
    if (recordId.isEmpty) {
      setState(() {
        slot.loading = false;
        slot.land = _emptyLand;
      });
      return;
    }
    setState(() => slot.loading = true);
    try {
      final ApiResult result = await api.farmerLandDetails(recordId);
      if (!mounted) {
        return;
      }
      FarmerLandDetails land = result.ok
          ? farmerLandDetailsFromResponse(result.json)
          : _emptyLand;
      if (result.ok && !land.hasLocationCodes) {
        land = await api.withVisitLocationCodes(farmer, land);
        if (!mounted) {
          return;
        }
      }
      setState(() {
        slot.land = land;
        slot.loading = false;
        if (land.plots.isNotEmpty && slot.plotRef.isEmpty) {
          slot.plotRef = land.plots.first.plotRef;
        }
      });
    } on Object {
      if (mounted) {
        setState(() => slot.loading = false);
      }
    }
  }

  List<RegistryFarmer> get _visitTargets {
    return _targets.take(5).toList();
  }

  List<RegistryFarmer> get _targets {
    final List<RegistryFarmer> chosen;
    if (_batchPinned && _batch.isNotEmpty) {
      chosen = _batch;
    } else {
      chosen = const <RegistryFarmer>[];
    }
    return chosen.take(_gathering ? 20 : 5).toList();
  }

  _FarmerSlot _slotFor(RegistryFarmer farmer) {
    final String key = _slotKey(farmer);
    return _slots.putIfAbsent(key, () {
      final _FarmerSlot slot = _FarmerSlot();
      slot.date = _date;
      slot.duration = _duration;
      slot.purpose.addListener(() {
        if (mounted) {
          setState(() {});
        }
      });
      return slot;
    });
  }

  String _slotKey(RegistryFarmer farmer) {
    if (farmer.farmerId.isNotEmpty) {
      return farmer.farmerId;
    }
    return farmer.regId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    _priority = l10n.planPriorityMedium;
    _type = l10n.planTypeCropSurvey;
    _filled = true;
  }

  @override
  void dispose() {
    _title.dispose();
    _gatheringPurpose.dispose();
    _venue.dispose();
    _landmark.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _priorityReason.dispose();
    for (final _FarmerSlot slot in _slots.values) {
      slot.purpose.dispose();
    }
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
    });
    _slotFor(farmer);
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    _loadFarmerLand(api, farmer);
  }

  void _uninvite(RegistryFarmer farmer) {
    final String id = _farmerKey(farmer);
    setState(() {
      _batch = <RegistryFarmer>[
        for (final RegistryFarmer item in _batch)
          if (_farmerKey(item) != id) item,
      ];
      if (_batch.isEmpty) {
        _batchPinned = widget.selectedFarmers.isNotEmpty;
      }
    });
  }

  Future<void> _pickDate({_FarmerSlot? slot}) async {
    final DateTime today = _calendarToday();
    final DateTime current = slot?.date ?? _date;
    final DateTime initial = current.isBefore(today) ? today : current;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null && mounted) {
      setState(() {
        final DateTime day = DateTime(picked.year, picked.month, picked.day);
        if (slot != null) {
          slot.date = day;
          if (planVisitTimeIsPast(day, slot.time)) {
            slot.time = _clockNow();
          }
        } else {
          _date = day;
          if (planVisitTimeIsPast(day, _time)) {
            _time = _clockNow();
          }
        }
      });
    }
  }

  Future<void> _pickTime({_FarmerSlot? slot}) async {
    final DateTime day = slot?.date ?? _date;
    final String current = slot?.time ?? _time;
    final TimeOfDay initial = planVisitTimeIsPast(day, current)
        ? TimeOfDay.now()
        : _parseClock(current);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) {
      return;
    }
    final String clock = _formatClock(picked);
    if (planVisitTimeIsPast(day, clock)) {
      await showAppErrorAlert(
        context,
        AppLocalizations.of(context).planTimePast,
      );
      return;
    }
    setState(() {
      if (slot != null) {
        slot.time = clock;
      } else {
        _time = clock;
      }
    });
  }

  void _toggleMenu(String id) {
    setState(() => _openMenu = _openMenu == id ? '' : id);
  }

  bool get _canPlanVisit {
    final List<RegistryFarmer> targets = _visitTargets;
    if (targets.isEmpty || _saving) {
      return false;
    }
    for (final RegistryFarmer farmer in targets) {
      final _FarmerSlot slot = _slotFor(farmer);
      if (slot.loading) {
        return false;
      }
      final FarmerLandDetails? land = slot.land;
      if (land == null) {
        return false;
      }
      if (slot.purpose.text.trim().isEmpty) {
        return false;
      }
    }
    return _type.isNotEmpty;
  }

  Future<void> _plan() async {
    if (_saving || !_canPlanVisit) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<RegistryFarmer> targets = _visitTargets.where((
      RegistryFarmer farmer,
    ) {
      return farmer.regId.isNotEmpty || farmer.farmerId.isNotEmpty;
    }).toList();
    for (final RegistryFarmer farmer in targets) {
      final _FarmerSlot slot = _slotFor(farmer);
      if (slot.land == null) {
        return;
      }
      if (planVisitTimeIsPast(slot.date, slot.time)) {
        await showAppErrorAlert(context, l10n.planTimePast);
        return;
      }
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (account == null || account.token.isEmpty || !online) {
      return;
    }
    setState(() => _saving = true);
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final String user = registryUserId(account.serverBody);
    final List<String> saved = <String>[];
    for (final RegistryFarmer farmer in targets) {
      final _FarmerSlot slot = _slotFor(farmer);
      FarmerLandDetails land = slot.land!;
      if (!land.hasLocationCodes) {
        try {
          land = await api.withVisitLocationCodes(farmer, land);
        } on Object {
          if (mounted) {
            setState(() => _saving = false);
          }
          return;
        }
        if (!mounted) {
          return;
        }
        slot.land = land;
      }
      if (!land.hasLocationCodes) {
        setState(() => _saving = false);
        await showAppErrorAlert(context, l10n.planLocationCodesMissing);
        return;
      }
      final LandPlot? plot = land.plots.isEmpty
          ? null
          : land.plots.firstWhere(
              (LandPlot item) => item.plotRef == slot.plotRef,
              orElse: () => land.plots.first,
            );
      final String farmerId = farmer.regId.isNotEmpty
          ? farmer.regId
          : land.regId;
      final String farmerName = farmer.name.isNotEmpty
          ? farmer.name
          : land.name;
      try {
        final ApiResult result = await api.createVisit(<String, Object?>{
          'farmer_id': farmerId,
          'farmer_name': farmerName,
          'visit_type': _visitTypeValue(l10n, _type),
          'purpose': slot.purpose.text.trim(),
          'duration_min': _durationMin(slot.duration),
          'priority': _priorityValue(l10n, _priority),
          'priority_reason': _priorityReason.text.trim(),
          'plot_ref': plot?.plotRef ?? '',
          'plot_name': plot?.name ?? '',
          'region_code': land.regionCode,
          'zone_code': land.zoneCode,
          'woreda_code': land.woredaCode,
          'kebele_code': land.kebeleCode,
          'notify_farmer_sms': _notifySms,
          'farmer_mobile': displayFarmerPhone(
            farmer.phone.isNotEmpty ? farmer.phone : land.phone,
          ),
          'client_op_id': newClientOpId(),
          'user': user.isNotEmpty ? user : account.email,
          'scheduled_date': _apiDate(slot.date),
          'scheduled_time': _apiTime(slot.time),
        });
        if (!mounted) {
          return;
        }
        if (!result.ok) {
          setState(() => _saving = false);
          final String message = result.message ?? '';
          if (message.isNotEmpty) {
            await showAppErrorAlert(context, message);
          }
          return;
        }
        saved.add(
          _plannedVisitLine(
            l10n,
            type: _visitTypeValue(l10n, _type),
            farmer: farmerName,
            date: _longDate(slot.date),
            time: _apiTime(slot.time),
            id: visitIdFromResponse(result.json),
          ),
        );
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
    _openAdded(context, l10n.visitPlannedTitle, message: saved.join('\n'));
  }

  void _refreshCoordError() {
    if (!mounted) {
      return;
    }
    if (_coordError && !_coordsPartial) {
      setState(() => _coordError = false);
      return;
    }
    if (_coordError) {
      setState(() {});
    }
  }

  bool get _coordsPartial {
    final bool latitude = _latitude.text.trim().isNotEmpty;
    final bool longitude = _longitude.text.trim().isNotEmpty;
    return latitude != longitude;
  }

  /// One post for every farmer invited to the gathering.
  Future<void> _planGathering() async {
    if (_saving) {
      return;
    }
    if (_coordsPartial) {
      setState(() => _coordError = true);
      return;
    }
    final String latitudeText = _latitude.text.trim();
    final String longitudeText = _longitude.text.trim();
    final double? latitude = double.tryParse(latitudeText);
    final double? longitude = double.tryParse(longitudeText);
    if (latitudeText.isNotEmpty &&
        longitudeText.isNotEmpty &&
        (latitude == null || longitude == null)) {
      setState(() => _coordError = true);
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (planVisitTimeIsPast(_date, _time)) {
      await showAppErrorAlert(context, l10n.planTimePast);
      return;
    }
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
      _openAdded(context, l10n.gatheringPlannedTitle);
      return;
    }
    setState(() {
      _saving = true;
      _coordError = false;
    });
    final String user = registryUserId(account.serverBody);
    final String landmark = _landmark.text.trim();
    final bool sendCoords =
        _latitude.text.trim().isNotEmpty && _longitude.text.trim().isNotEmpty;
    final String purpose = _gatheringPurpose.text.trim();
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .createGathering(<String, Object?>{
            'user': user.isNotEmpty ? user : account.email,
            'title': _title.text.trim(),
            'purpose': purpose,
            'scheduled_date': _apiDate(_date),
            'scheduled_time': _apiTime(_time),
            'location': <String, Object?>{
              'name': _venue.text.trim(),
              'landmark': landmark,
              if (sendCoords) 'lat': latitude,
              if (sendCoords) 'lng': longitude,
            },
            'farmers': <Map<String, Object?>>[
              for (final RegistryFarmer farmer in targets)
                <String, Object?>{
                  'farmer_id': _farmerKey(farmer),
                  'farmer_name': farmer.name,
                  'phone': displayFarmerPhone(farmer.phone),
                },
            ],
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
          await showAppErrorAlert(context, message);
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
    _openAdded(context, l10n.gatheringPlannedTitle);
  }

  String _farmerKey(RegistryFarmer farmer) {
    return farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;
  }

  LandPlot? _pickedPlot(_FarmerSlot slot) {
    final FarmerLandDetails? land = slot.land;
    if (land == null) {
      return null;
    }
    for (final LandPlot plot in land.plots) {
      if (plot.plotRef == slot.plotRef) {
        return plot;
      }
    }
    return land.plots.isEmpty ? null : land.plots.first;
  }

  String _farmerMeta(AppLocalizations l10n, RegistryFarmer farmer) {
    final FarmerLandDetails? land = _slots[_slotKey(farmer)]?.land;
    final String kebele = land != null && land.kebele.isNotEmpty
        ? land.kebele
        : farmer.kebele;
    final double hectares = land != null && land.landHectares > 0
        ? land.landHectares
        : farmer.landHectares;
    final int heads = land?.heads ?? 0;
    final String ha = hectares == hectares.roundToDouble()
        ? '${hectares.round()}'
        : '$hectares';
    final String id = farmer.regId.isNotEmpty
        ? farmer.regId
        : (land?.regId ?? farmer.farmerId);
    return '$id · $kebele · — ${l10n.planHaHeads(ha, heads)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: widget.allowGathering
                ? l10n.planVisitGathering
                : l10n.planVisit,
            centerTitle: true,
            showReadScreen: false,
          ),
          Expanded(
            child: ListView(
              key: const Key('plan-visit-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                if (widget.allowGathering) ...<Widget>[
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
                ],
                if (widget.allowGathering && _gathering)
                  ..._gatheringForm(l10n)
                else
                  ..._visitForm(l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _visitForm(AppLocalizations l10n) {
    final List<RegistryFarmer> selected = _visitTargets;
    final bool batch = selected.length > 1;
    return <Widget>[
      if (!widget.lockFarmer) ...<Widget>[
        _farmerPickerField(l10n),
        const SizedBox(height: 14),
      ],
      _FieldLabel(l10n.planFarmers),
      if (!widget.lockFarmer) ...<Widget>[
        const SizedBox(height: 4),
        Text(
          l10n.planSelectedCount(selected.length, 5),
          style: AppText.listSubtitle.copyWith(fontSize: 12),
        ),
      ],
      const SizedBox(height: 8),
      if (selected.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.planFarmerEmpty,
            style: AppText.listSubtitle.copyWith(fontSize: 13),
          ),
        ),
      for (final RegistryFarmer farmer in selected)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: batch
              ? _BatchFarmerCard(
                  farmer: farmer,
                  meta: _farmerMeta(l10n, farmer),
                  slot: _slotFor(farmer),
                  l10n: l10n,
                  plot: _pickedPlot(_slotFor(farmer)),
                  onRemove: () => _uninvite(farmer),
                  onDate: () => _pickDate(slot: _slotFor(farmer)),
                  onTime: () => _pickTime(slot: _slotFor(farmer)),
                  durationOpen: _openMenu == 'duration-${_slotKey(farmer)}',
                  plotOpen: _openMenu == 'plot-${_slotKey(farmer)}',
                  onDurationOpen: () =>
                      _toggleMenu('duration-${_slotKey(farmer)}'),
                  onDuration: (String value) => setState(() {
                    _slotFor(farmer).duration = value;
                    _openMenu = '';
                  }),
                  onPlotOpen: () => _toggleMenu('plot-${_slotKey(farmer)}'),
                  onPlot: (String value) => setState(() {
                    _slotFor(farmer).plotRef = value;
                    _openMenu = '';
                  }),
                  onPurpose: () => setState(() {}),
                )
              : _SelectedFarmerCard(
                  farmer: farmer,
                  meta: _farmerMeta(l10n, farmer),
                  removeLabel: l10n.planRemove,
                  onRemove: widget.lockFarmer ? null : () => _uninvite(farmer),
                ),
        ),
      if (batch) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          l10n.planBatchTypeHint,
          style: AppText.listSubtitle.copyWith(fontSize: 13),
        ),
        const SizedBox(height: 14),
      ] else
        const SizedBox(height: 14),
      _FieldLabel(l10n.planVisitType),
      const SizedBox(height: 8),
      SingleChildScrollView(
        key: const Key('plan-visit-types'),
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: <Widget>[
            for (final String type in <String>[
              l10n.planTypeCropSurvey,
              l10n.planTypeLivestock,
              l10n.planTypeServices,
              l10n.planTypeFollow,
              l10n.planTypeAdvisory,
            ])
              _TypeChip(
                label: type,
                selected: type == _type,
                onTap: () => setState(() => _type = type),
              ),
          ],
        ),
      ),
      if (!batch && selected.length == 1) ...<Widget>[
        const SizedBox(height: 14),
        _PlanTextField(
          key: const Key('plan-purpose'),
          label: l10n.planPurposeObjective,
          controller: _slotFor(selected.first).purpose,
          hint: l10n.planPurposeHint,
          minLines: 2,
          maxLines: 4,
        ),
        const SizedBox(height: 14),
        _ChoiceField(
          label: l10n.planDate,
          value: _longDate(_slotFor(selected.first).date),
          onTap: () => _pickDate(slot: _slotFor(selected.first)),
        ),
        const SizedBox(height: 14),
        _ChoiceField(
          label: l10n.planTime,
          value: _slotFor(selected.first).time,
          onTap: () => _pickTime(slot: _slotFor(selected.first)),
        ),
        const SizedBox(height: 14),
        _PlanSelect(
          key: const Key('plan-duration'),
          label: l10n.planDuration,
          hint: l10n.planDuration,
          value: _slotFor(selected.first).duration,
          open: _openMenu == 'duration',
          panelHint: l10n.planDuration,
          options: const <AppSelectOption>[
            AppSelectOption(id: '30 min', label: '30 min'),
            AppSelectOption(id: '45 min', label: '45 min'),
            AppSelectOption(id: '60 min', label: '60 min'),
            AppSelectOption(id: '90 min', label: '90 min'),
          ],
          selectedId: _slotFor(selected.first).duration,
          onOpen: () => _toggleMenu('duration'),
          onSelect: (String value) => setState(() {
            _slotFor(selected.first).duration = value;
            _openMenu = '';
          }),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.planTodayOrLater,
          style: AppText.listSubtitle.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 14),
        _PlanSelect(
          key: const Key('plan-priority'),
          label: l10n.planPriority,
          hint: l10n.planPriority,
          value: _priority,
          open: _openMenu == 'priority',
          panelHint: l10n.planPriority,
          options: <AppSelectOption>[
            AppSelectOption(
              id: l10n.planPriorityHigh,
              label: l10n.planPriorityHigh,
            ),
            AppSelectOption(
              id: l10n.planPriorityMedium,
              label: l10n.planPriorityMedium,
            ),
            AppSelectOption(
              id: l10n.planPriorityLow,
              label: l10n.planPriorityLow,
            ),
          ],
          selectedId: _priority,
          onOpen: () => _toggleMenu('priority'),
          onSelect: (String value) => setState(() {
            _priority = value;
            _openMenu = '';
          }),
        ),
        const SizedBox(height: 14),
        _PlanTextField(
          key: const Key('plan-priority-reason'),
          label: l10n.planPriorityReason,
          controller: _priorityReason,
          hint: l10n.planPriorityReasonHint,
        ),
        const SizedBox(height: 14),
        _FieldLabel(l10n.planLocation),
        const SizedBox(height: 8),
        _LocationCard(
          l10n: l10n,
          farmerKey: _slotKey(selected.first),
          slot: _slotFor(selected.first),
          plot: _pickedPlot(_slotFor(selected.first)),
          compactGps: true,
          plotOpen: _openMenu == 'plot-${_slotKey(selected.first)}',
          onPlotOpen: () => _toggleMenu('plot-${_slotKey(selected.first)}'),
          onPlot: (String value) => setState(() {
            _slotFor(selected.first).plotRef = value;
            _openMenu = '';
          }),
        ),
      ],
      if (batch) ...<Widget>[
        const SizedBox(height: 14),
        _PlanSelect(
          key: const Key('plan-priority'),
          label: l10n.planPriority,
          hint: l10n.planPriority,
          value: _priority,
          open: _openMenu == 'priority',
          panelHint: l10n.planPriority,
          options: <AppSelectOption>[
            AppSelectOption(
              id: l10n.planPriorityHigh,
              label: l10n.planPriorityHigh,
            ),
            AppSelectOption(
              id: l10n.planPriorityMedium,
              label: l10n.planPriorityMedium,
            ),
            AppSelectOption(
              id: l10n.planPriorityLow,
              label: l10n.planPriorityLow,
            ),
          ],
          selectedId: _priority,
          onOpen: () => _toggleMenu('priority'),
          onSelect: (String value) => setState(() {
            _priority = value;
            _openMenu = '';
          }),
        ),
        const SizedBox(height: 14),
        _PlanTextField(
          key: const Key('plan-priority-reason'),
          label: l10n.planPriorityReason,
          controller: _priorityReason,
          hint: l10n.planPriorityReasonHint,
        ),
      ],
      const SizedBox(height: 8),
      MergeSemantics(
        key: const Key('plan-notify-sms'),
        child: Semantics(
          checked: _notifySms,
          child: InkWell(
            onTap: () => setState(() => _notifySms = !_notifySms),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: <Widget>[
                  AppCheckbox(value: _notifySms),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.planNotifySms,
                      style: AppText.listTitle.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 16),
      AppButtonPair(
        primary: AppButton(
          key: const Key('plan-visit-submit'),
          label: l10n.planVisit,
          onPressed: _canPlanVisit ? _plan : null,
        ),
        secondary: AppButton.secondary(
          label: l10n.planCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    ];
  }

  Widget _farmerPickerField(AppLocalizations l10n) {
    return _PlanSelect(
      key: const Key('plan-farmer-picker'),
      label: '',
      hint: l10n.beneficiariesSelectFarmers,
      value: '',
      open: false,
      options: const <AppSelectOption>[],
      selectedId: '',
      onOpen: () => _pickFarmers(limit: 5),
      onSelect: (_) {},
    );
  }

  List<RegistryFarmer> get _farmerPool =>
      _directory.isNotEmpty ? _directory : _batch;

  Future<void> _pickFarmers({required int limit}) async {
    final Set<String> invited = <String>{
      for (final RegistryFarmer farmer in _batch) _farmerKey(farmer),
    };
    final Set<String>? chosen = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute<Set<String>>(
        builder: (BuildContext context) {
          final AppLocalizations l10n = AppLocalizations.of(context);
          return FutureBuilder<void>(
            future: _farmersLoad,
            builder: (BuildContext context, AsyncSnapshot<void> _) {
              return FarmerPickerPage(
                farmers: _farmerPool,
                selected: invited,
                keyOf: _farmerKey,
                matches: _matchesFarmer,
                loading: !_farmersLoaded,
                limit: limit,
                limitLabel: l10n.planSelectedCount,
              );
            },
          );
        },
      ),
    );
    if (!mounted || chosen == null) {
      return;
    }
    for (final RegistryFarmer farmer in List<RegistryFarmer>.from(_batch)) {
      if (!chosen.contains(_farmerKey(farmer))) {
        _uninvite(farmer);
      }
    }
    final Map<String, RegistryFarmer> pool = <String, RegistryFarmer>{};
    for (final RegistryFarmer farmer in _farmerPool) {
      pool.putIfAbsent(_farmerKey(farmer), () => farmer);
    }
    for (final String id in chosen) {
      final RegistryFarmer? farmer = pool[id];
      if (farmer != null) {
        _invite(farmer, limit: limit);
      }
    }
  }

  bool _matchesFarmer(RegistryFarmer farmer, String query) {
    return farmer.name.toLowerCase().contains(query) ||
        farmer.regId.toLowerCase().contains(query) ||
        farmer.phone.toLowerCase().contains(query) ||
        displayFarmerPhone(farmer.phone).toLowerCase().contains(query) ||
        farmer.kebele.toLowerCase().contains(query);
  }

  List<Widget> _invitedGatheringFarmers(AppLocalizations l10n) {
    final List<RegistryFarmer> invited = _targets;
    return <Widget>[
      _FieldLabel(l10n.planInvitedFarmers),
      const SizedBox(height: 8),
      if (invited.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.planEmptyNa,
            style: AppText.listSubtitle.copyWith(fontSize: 13),
          ),
        ),
      for (final RegistryFarmer farmer in invited)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _InvitedFarmer(
            farmer: farmer,
            name: _shown(l10n, farmer.name),
            meta:
                '${_shown(l10n, farmer.regId)} · ${_shown(l10n, displayFarmerPhone(farmer.phone))}',
            onRemove: () => _uninvite(farmer),
            removeLabel: l10n.planRemove,
          ),
        ),
    ];
  }

  List<Widget> _gatheringForm(AppLocalizations l10n) {
    return <Widget>[
      DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(color: AppColors.homeCardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.greenBackground,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(
                  dimension: 40,
                  child: Icon(Icons.groups, color: AppColors.primary, size: 22),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.planGatheringTitle,
                      style: AppText.listTitle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.planFieldVisitHint,
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      ..._invitedGatheringFarmers(l10n),
      const SizedBox(height: 8),
      _PlanTextField(
        key: const Key('gathering-title'),
        label: l10n.planGatheringName,
        controller: _title,
        hint: l10n.planGatheringTitleHint,
      ),
      const SizedBox(height: 14),
      _PlanTextField(
        key: const Key('gathering-purpose'),
        label: l10n.planGatheringPurpose,
        controller: _gatheringPurpose,
        hint: l10n.planGatheringPurposeHint,
        maxLines: 3,
      ),
      const SizedBox(height: 14),
      _ChoiceField(
        label: l10n.planDate,
        value: _shown(l10n, _slashDate(_date)),
        onTap: _pickDate,
      ),
      const SizedBox(height: 14),
      _ChoiceField(
        label: l10n.planTime,
        value: _shown(l10n, _time),
        onTap: () => _pickTime(),
      ),
      const SizedBox(height: 14),
      _PlanTextField(
        key: const Key('gathering-venue'),
        label: l10n.planVenue,
        controller: _venue,
        hint: l10n.planVenueHint,
        icon: Icons.location_on_outlined,
      ),
      const SizedBox(height: 14),
      _PlanTextField(
        key: const Key('gathering-landmark'),
        label: l10n.planLandmark,
        controller: _landmark,
        hint: l10n.planLandmarkHint,
      ),
      const SizedBox(height: 14),
      _PlanTextField(
        key: const Key('gathering-latitude'),
        label: l10n.planLatitude,
        controller: _latitude,
        hint: l10n.planLatitudeHint,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
      ),
      const SizedBox(height: 14),
      _PlanTextField(
        key: const Key('gathering-longitude'),
        label: l10n.planLongitude,
        controller: _longitude,
        hint: l10n.planLongitudeHint,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
      ),
      if (_coordError) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          l10n.planLatLngBoth,
          key: const Key('gathering-latlng-error'),
          style: AppText.listSubtitle.copyWith(
            fontSize: 12,
            color: AppColors.error,
          ),
        ),
      ],
      const SizedBox(height: 8),
      Text(
        l10n.planAutoCompiled,
        style: AppText.listSubtitle.copyWith(fontSize: 12),
      ),
      const SizedBox(height: 16),
      AppButtonPair(
        primary: AppButton(
          label: l10n.planGatheringAction,
          onPressed: _planGathering,
        ),
        secondary: AppButton.secondary(
          label: l10n.planCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    ];
  }

  String _shown(AppLocalizations l10n, String value) {
    return value.trim().isEmpty ? l10n.planEmptyNa : value;
  }
}

class _FarmerSlot {
  _FarmerSlot() : purpose = TextEditingController();

  final TextEditingController purpose;
  DateTime date = _calendarToday();
  String time = _clockNow();
  String duration = '45 min';
  String plotRef = '';
  FarmerLandDetails? land;
  bool loading = true;
}

void _openAdded(BuildContext context, String title, {String? message}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      builder: (_) =>
          AppSuccessPage(title: title, message: message ?? l10n.visitSavedBody),
    ),
  );
}

String _plannedVisitLine(
  AppLocalizations l10n, {
  required String type,
  required String farmer,
  required String date,
  required String time,
  required String id,
}) {
  if (id.isEmpty) {
    return l10n.visitPlannedBodyNoId(type, farmer, date, time);
  }
  return l10n.visitPlannedBody(type, farmer, date, time, id);
}

const FarmerLandDetails _emptyLand = FarmerLandDetails(
  regId: '',
  name: '',
  kebele: '',
  phone: '',
  landHectares: 0,
  heads: 0,
  regionCode: '',
  zoneCode: '',
  woredaCode: '',
  kebeleCode: '',
  plots: <LandPlot>[],
);

String _visitTypeValue(AppLocalizations l10n, String label) {
  if (label == l10n.planTypeCrop || label == l10n.planTypeCropSurvey) {
    return 'Crop Survey';
  }
  if (label == l10n.planTypeLivestock) {
    return 'Livestock Survey';
  }
  if (label == l10n.planTypeFollow) {
    return 'Follow-up';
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

String _clockNow() {
  return _formatClock(TimeOfDay.now());
}

/// True when [day] is today and [clock] is earlier than the current minute.
/// A later date may use any time. The current minute is allowed.
bool planVisitTimeIsPast(DateTime day, String clock, {DateTime? now}) {
  final DateTime at = now ?? DateTime.now();
  final DateTime today = DateTime(at.year, at.month, at.day);
  final DateTime date = DateTime(day.year, day.month, day.day);
  if (date.isAfter(today)) {
    return false;
  }
  if (date.isBefore(today)) {
    return true;
  }
  final TimeOfDay picked = _parseClock(clock);
  return picked.hour * 60 + picked.minute < at.hour * 60 + at.minute;
}

String _formatClock(TimeOfDay time) {
  final int hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final String suffix = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $suffix';
}

TimeOfDay _parseClock(String clock) {
  final RegExpMatch? match = RegExp(
    r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
    caseSensitive: false,
  ).firstMatch(clock.trim());
  if (match == null) {
    return TimeOfDay.now();
  }
  var hour = int.parse(match.group(1)!);
  final int minute = int.parse(match.group(2)!);
  final String suffix = match.group(3)!.toUpperCase();
  if (suffix == 'PM' && hour < 12) {
    hour += 12;
  }
  if (suffix == 'AM' && hour == 12) {
    hour = 0;
  }
  return TimeOfDay(hour: hour, minute: minute);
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

String _longDate(DateTime day) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${day.day} ${months[day.month - 1]} ${day.year}';
}

/// Look of the fields on this screen only.
abstract final class _PlanFieldStyle {
  static const BorderRadius radius = BorderRadius.all(Radius.circular(12));
  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 13,
  );

  static Color get fill => AppTone.card;

  static Color get readOnlyFill =>
      AppTone.isDark ? AppColors.primaryPressed : AppColors.greenBackground;

  static Color get edge =>
      AppTone.isDark ? AppColors.hint : AppColors.homeCardBorder;

  static Color get icon =>
      AppTone.isDark ? AppColors.darkMuted : AppColors.hint;

  static TextStyle text(bool filled) =>
      AppFieldStyle.textStyle(filled).copyWith(fontWeight: FontWeight.w400);
}

/// Uppercase label above a field. A trailing asterisk is drawn in red.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final String text = label.toUpperCase();
    final TextStyle style = AppText.meta.copyWith(
      fontSize: 12,
      letterSpacing: 0.5,
    );
    if (!text.endsWith('*')) {
      return Text(text, style: style);
    }
    return Text.rich(
      TextSpan(
        text: text.substring(0, text.length - 1),
        children: <InlineSpan>[
          TextSpan(
            text: '*',
            style: TextStyle(color: AppTone.negative),
          ),
        ],
      ),
      style: style,
    );
  }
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
            color: selected ? AppColors.primary : _PlanFieldStyle.fill,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(
              color: selected ? AppColors.primary : _PlanFieldStyle.edge,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Text(
              label,
              style: AppText.listTitle.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? AppColors.onFilled : AppTone.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanTextField extends StatelessWidget {
  const _PlanTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.icon,
    this.keyboardType,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final TextInputType? keyboardType;

  /// Set for a field that wraps over several lines and keeps the Done key.
  final int? minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: _PlanFieldStyle.radius,
      borderSide: BorderSide(color: color),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FieldLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: minLines == null ? keyboardType : TextInputType.text,
          textInputAction: minLines == null ? null : TextInputAction.done,
          maxLines: maxLines,
          minLines: minLines ?? (maxLines > 1 ? maxLines : null),
          style: _PlanFieldStyle.text(true),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: _PlanFieldStyle.fill,
            hintText: hint,
            hintStyle: _PlanFieldStyle.text(false),
            contentPadding: _PlanFieldStyle.padding,
            prefixIcon: icon == null
                ? null
                : Icon(icon, size: 20, color: _PlanFieldStyle.icon),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            border: border(_PlanFieldStyle.edge),
            enabledBorder: border(_PlanFieldStyle.edge),
            focusedBorder: border(AppFieldStyle.caret),
          ),
        ),
      ],
    );
  }
}

/// Bordered box of a picker or read-only field.
class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.text,
    this.filled = true,
    this.icon,
    this.chevron = Icons.keyboard_arrow_down,
    this.open = false,
    this.readOnly = false,
  });

  final String text;
  final bool filled;
  final IconData? icon;
  final IconData? chevron;
  final bool open;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: readOnly ? _PlanFieldStyle.readOnlyFill : _PlanFieldStyle.fill,
        borderRadius: _PlanFieldStyle.radius,
        border: Border.all(
          color: readOnly
              ? _PlanFieldStyle.readOnlyFill
              : open
              ? AppFieldStyle.caret
              : _PlanFieldStyle.edge,
        ),
      ),
      child: Padding(
        padding: _PlanFieldStyle.padding,
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20, color: _PlanFieldStyle.icon),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _PlanFieldStyle.text(filled),
              ),
            ),
            if (chevron != null) ...<Widget>[
              const SizedBox(width: 8),
              Icon(
                chevron,
                size: 20,
                color: readOnly ? AppColors.toggleOff : _PlanFieldStyle.icon,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The shared option menu with this screen's label and field.
class _PlanSelect extends StatelessWidget {
  const _PlanSelect({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.open,
    required this.options,
    required this.selectedId,
    required this.onOpen,
    required this.onSelect,
    this.panelHint,
    this.icon,
    this.readOnly = false,
  });

  final String label;
  final String hint;
  final String value;
  final bool open;
  final List<AppSelectOption> options;
  final String selectedId;
  final VoidCallback onOpen;
  final ValueChanged<String> onSelect;
  final String? panelHint;
  final IconData? icon;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final bool filled = AppFieldStyle.hasText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (label.isNotEmpty) ...<Widget>[
          _FieldLabel(label),
          const SizedBox(height: 8),
        ],
        AppSelectMenu(
          label: '',
          hint: hint,
          value: value,
          open: open,
          options: options,
          selectedId: selectedId,
          onOpen: onOpen,
          onSelect: onSelect,
          panelHint: panelHint,
          field: _FieldBox(
            text: filled ? value : hint,
            filled: filled,
            icon: icon,
            open: open,
            readOnly: readOnly,
            chevron: open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          ),
        ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FieldLabel(label),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: '$label $value',
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: _FieldBox(text: value),
          ),
        ),
      ],
    );
  }
}

class _OutlinePill extends StatelessWidget {
  const _OutlinePill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const Color ink = AppColors.primary;
    const Color border = ink;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: border),
          ),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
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
            color: selected ? AppColors.primary : AppColors.surface,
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
                  color: selected ? AppColors.onFilled : AppColors.textPrimary,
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
    required this.name,
    required this.meta,
    required this.onRemove,
    required this.removeLabel,
  });

  final RegistryFarmer farmer;
  final String name;
  final String meta;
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
            FarmerProfileAvatar.of(farmer),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name, style: AppText.listTitle.copyWith(fontSize: 15)),
                  Text(
                    meta,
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

class _SelectedFarmerCard extends StatelessWidget {
  const _SelectedFarmerCard({
    required this.farmer,
    required this.meta,
    required this.removeLabel,
    required this.onRemove,
  });

  final RegistryFarmer farmer;
  final String meta;
  final String removeLabel;
  final VoidCallback? onRemove;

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
            FarmerProfileAvatar.of(farmer),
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
                    meta,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (onRemove != null)
              _OutlinePill(label: removeLabel, onTap: onRemove!),
          ],
        ),
      ),
    );
  }
}

class _BatchFarmerCard extends StatelessWidget {
  const _BatchFarmerCard({
    required this.farmer,
    required this.meta,
    required this.slot,
    required this.l10n,
    required this.plot,
    required this.onRemove,
    required this.onDate,
    required this.onTime,
    required this.durationOpen,
    required this.plotOpen,
    required this.onDurationOpen,
    required this.onDuration,
    required this.onPlotOpen,
    required this.onPlot,
    required this.onPurpose,
  });

  final RegistryFarmer farmer;
  final String meta;
  final _FarmerSlot slot;
  final AppLocalizations l10n;
  final LandPlot? plot;
  final bool durationOpen;
  final bool plotOpen;
  final VoidCallback onRemove;
  final VoidCallback onDate;
  final VoidCallback onTime;
  final VoidCallback onDurationOpen;
  final ValueChanged<String> onDuration;
  final VoidCallback onPlotOpen;
  final ValueChanged<String> onPlot;
  final VoidCallback onPurpose;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.greenBackground,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                FarmerProfileAvatar.of(farmer),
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
                        meta,
                        style: AppText.listSubtitle.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _OutlinePill(label: l10n.planRemove, onTap: onRemove),
              ],
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppTone.card,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _ChoiceField(
                      label: l10n.planDate,
                      value: _longDate(slot.date),
                      onTap: onDate,
                    ),
                    const SizedBox(height: 14),
                    _ChoiceField(
                      label: l10n.planTime,
                      value: slot.time,
                      onTap: onTime,
                    ),
                    const SizedBox(height: 14),
                    _PlanSelect(
                      label: l10n.planDuration,
                      hint: l10n.planDuration,
                      value: slot.duration,
                      open: durationOpen,
                      panelHint: l10n.planDuration,
                      options: const <AppSelectOption>[
                        AppSelectOption(id: '30 min', label: '30 min'),
                        AppSelectOption(id: '45 min', label: '45 min'),
                        AppSelectOption(id: '60 min', label: '60 min'),
                        AppSelectOption(id: '90 min', label: '90 min'),
                      ],
                      selectedId: slot.duration,
                      onOpen: onDurationOpen,
                      onSelect: onDuration,
                    ),
                    const SizedBox(height: 10),
                    _PlanTextField(
                      key: Key('plan-purpose-${farmer.farmerId}'),
                      label: l10n.planPurposeObjective,
                      controller: slot.purpose,
                      hint: l10n.planPurposeHint,
                      minLines: 2,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 10),
                    _LocationCard(
                      l10n: l10n,
                      farmerKey: farmer.farmerId,
                      slot: slot,
                      plot: plot,
                      compactGps: false,
                      plotOpen: plotOpen,
                      onPlotOpen: onPlotOpen,
                      onPlot: onPlot,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.l10n,
    required this.farmerKey,
    required this.slot,
    required this.plot,
    required this.compactGps,
    required this.plotOpen,
    required this.onPlotOpen,
    required this.onPlot,
  });

  final AppLocalizations l10n;
  final String farmerKey;
  final _FarmerSlot slot;
  final LandPlot? plot;
  final bool compactGps;
  final bool plotOpen;
  final VoidCallback onPlotOpen;
  final ValueChanged<String> onPlot;

  @override
  Widget build(BuildContext context) {
    final bool missing = slot.land != null && !slot.land!.hasPlot;
    final String gpsNote = missing
        ? l10n.planFromPickedPlot
        : (plot == null || plot!.hasGps
              ? l10n.planFromPickedPlot
              : l10n.planNoGps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (missing)
          _PlanSelect(
            key: Key('plan-plot-$farmerKey'),
            label: l10n.planPlotReference,
            hint: l10n.planNoPlots,
            value: '',
            icon: Icons.location_on_outlined,
            readOnly: true,
            open: false,
            options: const <AppSelectOption>[],
            selectedId: '',
            onOpen: () {},
            onSelect: (_) {},
          )
        else
          _PlanSelect(
            key: Key('plan-plot-$farmerKey'),
            label: l10n.planPlotReference,
            hint: l10n.planSelectPlot,
            value: plot?.name ?? '',
            icon: Icons.location_on_outlined,
            open: plotOpen,
            panelHint: l10n.planSelectPlot,
            options: <AppSelectOption>[
              for (final LandPlot item
                  in slot.land?.plots ?? const <LandPlot>[])
                AppSelectOption(id: item.plotRef, label: item.name),
            ],
            selectedId: slot.plotRef,
            onOpen: onPlotOpen,
            onSelect: onPlot,
          ),
        const SizedBox(height: 10),
        _ReadField(
          label: l10n.planLatitude,
          value: plot?.hasGps == true ? '${plot!.latitude}' : l10n.visitsDash,
        ),
        const SizedBox(height: 14),
        _ReadField(
          label: l10n.planLongitude,
          value: plot?.hasGps == true ? '${plot!.longitude}' : l10n.visitsDash,
        ),
        const SizedBox(height: 6),
        Text(
          missing ? l10n.planNoPlots : l10n.planFromPlots,
          style: AppText.listSubtitle.copyWith(
            fontSize: 12,
            color: AppTone.muted,
          ),
        ),
        if (!missing && (plot == null || !plot!.hasGps)) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            compactGps ? l10n.planNoGps : gpsNote,
            style: AppText.listSubtitle.copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _ReadField extends StatelessWidget {
  const _ReadField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FieldLabel(label),
        const SizedBox(height: 8),
        _FieldBox(text: value, chevron: null, readOnly: true),
      ],
    );
  }
}
