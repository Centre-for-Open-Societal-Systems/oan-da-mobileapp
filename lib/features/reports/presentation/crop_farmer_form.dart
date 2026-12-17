import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../domain/crop_geo.dart';
import '../domain/crop_plan_options.dart';
import '../domain/farmer_crops.dart';
import '../domain/report_farmer.dart';
import 'crop_submit_page.dart';
import 'report_fields.dart';
import 'report_widgets.dart';

typedef _Labeled = ReportFieldLabel;
typedef _Box = ReportFieldBox;
typedef _SownMenu = ReportMenuField;

/// Crop farmer edit form. The harvesting submit runs after the last step.
class CropFarmerEditView extends ConsumerStatefulWidget {
  const CropFarmerEditView({
    super.key,
    required this.header,
    required this.farmer,
    this.submissionId = '',
    this.regionId = '',
    this.zoneId = '',
    this.woredaId = '',
    this.plotId = '',
    this.plotArea = '',
    this.plotSoil = '',
    this.plotOwnership = '',
  });

  final List<Widget> header;
  final ReportFarmer farmer;
  final String submissionId;
  final String regionId;
  final String zoneId;
  final String woredaId;
  final String plotId;
  final String plotArea;
  final String plotSoil;
  final String plotOwnership;

  @override
  ConsumerState<CropFarmerEditView> createState() => _CropFarmerEditViewState();
}

class _CropFarmerEditViewState extends ConsumerState<CropFarmerEditView> {
  static const int _tabs = 5;

  int _tab = 0;
  bool _identityOpen = true;
  bool _sownAddressOpen = true;
  String _openMenu = '';
  String _regionId = '';
  String _zoneId = '';
  String _woredaId = '';
  String _kebeleId = '';
  String _seasonId = '';
  int _placeTicket = 0;
  bool _planningOpen = true;
  bool _planAddressOpen = true;
  bool _cultivationOpen = true;
  bool _cultClusterOpen = true;
  bool _sowingOpen = true;
  bool _infestationOpen = true;
  bool _harvestOpen = true;
  bool _yearApplied = false;
  bool _planApplied = false;

  final Map<String, TextEditingController> _text =
      <String, TextEditingController>{};
  final Map<String, String> _picked = <String, String>{};

  @override
  void initState() {
    super.initState();
    for (final String key in const <String>[
      'landArea',
      'startMonth',
      'startDay',
      'endMonth',
      'endDay',
      'growth',
      'plannedArea',
      'yield',
      'seedQty',
      'fertQty',
      'labour',
      'planHa',
      'collectedLand',
      'collectedQuintal',
      'collectedHa',
    ]) {
      _text[key] = TextEditingController();
    }
    for (final String key in const <String>[
      'cropYear',
      'latitude',
      'longitude',
      'reference',
      'landId',
      'gps',
      'localName',
      'scientific',
      'daName',
      'daPhone',
      'supervisorName',
      'supervisorPhone',
      'fpcName',
      'subKebele',
      'plotLat',
      'plotLng',
      'timad',
      'smallholders',
      'clusterId',
      'establishedGc',
      'cultivatedHa',
      'startGc',
      'endGc',
      'plannedGc',
      'plannedEc',
    ]) {
      _text[key] = TextEditingController();
    }
    _seedPlan();
    _stageZeros();
    _applyPlot();
    _spreadControllers();
    _regionId = widget.regionId;
    _zoneId = widget.zoneId;
    _woredaId = widget.woredaId;
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _text.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _sample => widget.farmer.id == sampleFarmer.id;

  void _seedPlan() {
    if (!_sample) {
      _text['cultivatedHa']!.text = '0';
      return;
    }
    void text(String key, String value) => _text[key]!.text = value;
    text('landId', 'TEST-LAND-e3e6b34dd142');
    text('landArea', '2');
    text('gps', '8.59,39.12');
    text('startGc', '01/01/2026');
    text('endGc', '31/12/2026');
    text('startMonth', '1');
    text('startDay', '1');
    text('endMonth', '12');
    text('endDay', '31');
    text('localName', 'Synthetic maize');
    text('scientific', 'Zea mays');
    text('plannedGc', '13/11/2026');
    text('growth', '120');
    text('plannedArea', '1');
    text('yield', '20');
    text('seedQty', '5');
    text('fertQty', '10');
    text('labour', '2');
    text('daName', 'Api Officer');
    text('daPhone', '0910000000');
    text('supervisorName', 'Api Supervisor');
    text('supervisorPhone', '0910000000');
    text('fpcName', 'Synthetic Cluster odogldennbecelhi');
    text('establishedGc', '05/08/2026');
    text('subKebele', 'Synthetic');
    text('plotLat', '8.59');
    text('plotLng', '39.12');
    text('reference', 'TEST-e3e6b34d');
    text('timad', '8');
    text('cultivatedHa', '0');
    text('planHa', '1');
    text('collectedLand', '2');
    text('collectedQuintal', '10');
    text('collectedHa', '1');
    text('smallholders', '2');
    _picked.addAll(<String, String>{
      'plotCategory': 'ANNUAL_CROP',
      'ownership': 'OWNER',
      'soil': 'High',
      'planRegion': 'ET01',
      'planZone': 'ET0101',
      'planWoreda': 'ET010101',
      'planKebele': 'ET01010101',
      'season': 'meher',
      'crop': 'Teff',
      'category': 'Cereal',
      'croppingSystem': 'CSYS_PURE',
      'seedType': 'SEED_IMPROVED',
      'seedSource': 'SEEDSRC_COOPERATIVE',
      'variety': 'Teff Quncho',
      'fertilizer': 'Urea',
      'water': 'Rainfed',
      'method': 'SURFACE',
      'frequency': 'DAILY',
      'agro': 'AEZ_BEREHA',
      'primary': 'Teff',
      'secondary': 'Teff',
      'fpcType': 'Green',
      'leader': 'Synthetic Leader',
      'coLeader': 'Synthetic Deputy',
      'coordinator': 'Synthetic Coordinator',
      'secretary': 'Synthetic Secretary',
    });
  }

  void _next() {
    if (_tab >= _tabs - 1) {
      _openSubmit();
      return;
    }
    _advance();
  }

  void _openSubmit() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String crop = _firstPicked(<String>['harCrop', 'crop']);
    final String variety = _picked['variety'] ?? '';
    final String area = _firstText(<String>['harArea', 'plannedArea']);
    final List<String> cropParts = <String>[
      crop,
      if (variety.isNotEmpty) variety,
      if (area.isNotEmpty) '$area ha',
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CropSubmitPage(
          farmerName: widget.farmer.name,
          farmerId: widget.farmer.id,
          crop: cropParts.where((String part) => part.isNotEmpty).join(' · '),
          year: _text['cropYear']?.text.trim() ?? '',
          season: _choiceName(_seasons(l10n), _picked['season'] ?? ''),
          body: _harvestBody(),
        ),
      ),
    );
  }

  Map<String, Object?> _harvestBody() {
    final Map<String, Object?> extra = <String, Object?>{};
    void text(String api, String key) {
      final String value = _text[key]?.text.trim() ?? '';
      if (value.isNotEmpty && value != '0') {
        extra[api] = value;
      }
    }

    void number(String api, String key) {
      final String value = _text[key]?.text.trim() ?? '';
      final int? whole = int.tryParse(value);
      final double? decimal = double.tryParse(value);
      if (value.isEmpty || value == '0') {
        return;
      }
      extra[api] = whole ?? decimal ?? value;
    }

    text('cluster_name', 'harFpcName');
    text('da_name', 'harDaName');
    text('da_mobile_number', 'harDaPhone');
    text('supervisor_name', 'harSupervisorName');
    text('supervisor_mobile_number', 'harSupervisorPhone');
    number('area_harvested', 'harArea');
    number('post_harvest_loss_pct', 'harLoss');
    number('qty_stored', 'harStored');
    number('qty_sold', 'harSold');
    final String maturity = _picked['harMaturity'] ?? '';
    if (maturity.isNotEmpty) {
      extra['crop_maturity_status'] = maturity;
    }
    final String cluster = _picked['harClusterStatus'] ?? '';
    if (cluster.isNotEmpty) {
      extra['cluster_status'] = cluster;
    }
    return cropHarvestPayload(
      farmerId: widget.farmer.id,
      faydaId: _fayda(),
      cropYear: _text['cropYear']?.text.trim() ?? '',
      seasonId: _picked['season'] ?? '',
      landId: _firstText(<String>['harLandId', 'landId']),
      commodity: _firstPicked(<String>['harCrop', 'crop']),
      harvestDate: _text['harDate']?.text.trim() ?? '',
      qtyHarvested: _text['harQuantity']?.text.trim() ?? '',
      extra: extra,
    );
  }

  String _fayda() {
    String fayda = _sample ? '4821 7735 1000' : '';
    if (widget.submissionId.isNotEmpty) {
      final String saved =
          ref
              .read(
                cropSubmissionProvider(
                  '${widget.farmer.id}|${widget.submissionId}',
                ),
              )
              .asData
              ?.value
              .value('', 'fayda_id') ??
          '';
      if (saved.isNotEmpty) {
        fayda = saved;
      }
    }
    return fayda.replaceAll(' ', '');
  }

  String _firstText(List<String> keys) {
    for (final String key in keys) {
      final String value = _text[key]?.text.trim() ?? '';
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  String _firstPicked(List<String> keys) {
    for (final String key in keys) {
      final String value = _picked[key] ?? '';
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  void _advance() {
    if (!mounted || _tab >= _tabs - 1) {
      return;
    }
    setState(() => _tab += 1);
  }

  void _previous() {
    if (_tab <= 0) {
      return;
    }
    setState(() => _tab -= 1);
  }

  List<CropGeoValue> _seasons(AppLocalizations l10n) {
    return <CropGeoValue>[
      CropGeoValue(id: 'meher', name: l10n.cropSeasonMeher),
      CropGeoValue(id: 'belg', name: l10n.cropSeasonBelg),
      CropGeoValue(id: 'irrigation', name: l10n.cropSeasonIrrigation),
    ];
  }

  String _choiceName(List<CropGeoValue> values, String id) {
    for (final CropGeoValue value in values) {
      if (value.id == id) {
        return value.name;
      }
    }
    return '';
  }

  void _toggleMenu(String key) {
    setState(() => _openMenu = _openMenu == key ? '' : key);
  }

  Future<void> _selectSeason(String id) async {
    setState(() {
      _seasonId = id;
      _openMenu = '';
    });
  }

  Future<void> _selectRegion(String id) async {
    setState(() {
      _regionId = id;
      _zoneId = '';
      _woredaId = '';
      _kebeleId = '';
      _openMenu = '';
    });
    _writePlaces(
      zones: const <CropGeoValue>[],
      woredas: const <CropGeoValue>[],
      kebeles: const <CropGeoValue>[],
    );
    if (id.isEmpty) {
      return;
    }
    await _fetchPlaces('l2', id);
  }

  Future<void> _selectZone(String id) async {
    setState(() {
      _zoneId = id;
      _woredaId = '';
      _kebeleId = '';
      _openMenu = '';
    });
    _writePlaces(
      woredas: const <CropGeoValue>[],
      kebeles: const <CropGeoValue>[],
    );
    if (id.isEmpty) {
      return;
    }
    await _fetchPlaces('l3', id);
  }

  Future<void> _selectWoreda(String id) async {
    setState(() {
      _woredaId = id;
      _kebeleId = '';
      _openMenu = '';
    });
    _writePlaces(kebeles: const <CropGeoValue>[]);
    if (id.isEmpty) {
      return;
    }
    await _fetchPlaces('l4', id);
  }

  Future<void> _selectKebele(String id) async {
    setState(() {
      _kebeleId = id;
      _openMenu = '';
    });
  }

  void _writePlaces({
    List<CropGeoValue>? zones,
    List<CropGeoValue>? woredas,
    List<CropGeoValue>? kebeles,
  }) {
    final CropGeoLists current = ref.read(cropGeoListsProvider);
    ref
        .read(cropGeoListsProvider.notifier)
        .save(
          CropGeoLists(
            regions: current.regions,
            zones: zones ?? current.zones,
            woredas: woredas ?? current.woredas,
            kebeles: kebeles ?? current.kebeles,
          ),
        );
  }

  /// Loads the next place list for the id the user just chose.
  Future<void> _fetchPlaces(String levelId, String parent) async {
    final int ticket = ++_placeTicket;
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted ||
        ticket != _placeTicket ||
        account == null ||
        account.token.isEmpty) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .cropGeoLevels(levelId: levelId, parent: parent);
      if (!mounted || ticket != _placeTicket || !result.ok) {
        return;
      }
      final List<CropGeoValue> values = cropGeoValuesFromResponse(result.json);
      if (levelId == 'l2') {
        _writePlaces(zones: values);
      } else if (levelId == 'l3') {
        _writePlaces(woredas: values);
      } else if (levelId == 'l4') {
        _writePlaces(kebeles: values);
      }
    } on Object {
      return;
    }
  }

  Future<void> _choose(String key, List<String> options) async {
    if (options.isEmpty) {
      return;
    }
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppTone.card,
      builder: (BuildContext context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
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
      setState(() => _picked[key] = picked);
    }
  }

  Future<void> _chooseDate(String key) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 20),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) {
      return;
    }
    final String day = picked.day.toString().padLeft(2, '0');
    final String month = picked.month.toString().padLeft(2, '0');
    _text[key]!.text = '$day/$month/${picked.year}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CropFieldValues submission = widget.submissionId.isEmpty
        ? const CropFieldValues()
        : ref
                  .watch(
                    cropSubmissionProvider(
                      '${widget.farmer.id}|${widget.submissionId}',
                    ),
                  )
                  .asData
                  ?.value ??
              const CropFieldValues();
    final String year = submission.value('', 'crop_year');
    if (!_yearApplied && year.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _yearApplied) {
          return;
        }
        _yearApplied = true;
        _text['cropYear']!.text = year;
      });
    }
    final CropPlanFill plan = cropPlanFromValues(submission);
    if (!_planApplied && !plan.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _planApplied) {
          return;
        }
        _planApplied = true;
        setState(() {
          for (final MapEntry<String, String> entry in plan.text.entries) {
            final TextEditingController? current = _text[entry.key];
            if (current == null) {
              _text[entry.key] = TextEditingController(text: entry.value);
            } else {
              current.text = entry.value;
            }
          }
          _picked.addAll(plan.picked);
          _applyPlot();
          _spreadControllers();
          _placeFromPlan();
        });
      });
    }
    final CropGeoLists geo = ref.watch(cropGeoListsProvider);
    final Map<String, String> locked = _locked(submission, geo);
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              ...widget.header,
              const SizedBox(height: 12),
              _Tabs(
                labels: <String>[
                  l10n.cropSownTab,
                  l10n.stagePlanning,
                  l10n.cropCultivationTab,
                  l10n.stageSowing,
                  l10n.stageHarvesting,
                ],
                counts: const <String>['2', '38', '', '', ''],
                selected: _tab,
                onTap: (int index) => setState(() => _tab = index),
              ),
              const SizedBox(height: 12),
              if (_tab == 0) ..._sown(l10n, locked, geo),
              if (_tab == 1) ..._planning(l10n),
              if (_tab == 2) ..._cultivation(l10n),
              if (_tab == 3) ..._sowing(l10n),
              if (_tab == 4) ..._harvest(l10n),
            ],
          ),
        ),
        ReportStepFooter(onPrevious: _previous, onNext: _next),
      ],
    );
  }

  List<Widget> _sown(
    AppLocalizations l10n,
    Map<String, String> locked,
    CropGeoLists geo,
  ) {
    return <Widget>[
      _Section(
        title: l10n.cropFarmerIdentity,
        open: _identityOpen,
        onToggle: () => setState(() => _identityOpen = !_identityOpen),
        children: <Widget>[
          _lockedField(l10n.farmerIdLabel, locked['farmerId'] ?? ''),
          _lockedField(l10n.cropFarmerName, locked['name'] ?? ''),
          _lockedField(l10n.cropFaydaId, locked['fayda'] ?? ''),
          _entry(l10n.cropYear, 'cropYear', hint: l10n.cropYearHint),
          _SownMenu(
            label: l10n.cropProductionSeason,
            hint: l10n.cropSelectProductionSeason,
            value: _choiceName(_seasons(l10n), _seasonId),
            open: _openMenu == 'season',
            options: _seasons(l10n),
            selectedId: _seasonId,
            onOpen: () => _toggleMenu('season'),
            onSelect: _selectSeason,
          ),
        ],
      ),
      const SizedBox(height: 12),
      _Section(
        title: l10n.cropAddressLocation,
        open: _sownAddressOpen,
        onToggle: () => setState(() => _sownAddressOpen = !_sownAddressOpen),
        children: <Widget>[
          _SownMenu(
            label: l10n.cropRegion,
            hint: l10n.raiseSelectRegion,
            value: _choiceName(geo.regions, _regionId),
            open: _openMenu == 'region',
            options: geo.regions,
            selectedId: _regionId,
            onOpen: () => _toggleMenu('region'),
            onSelect: _selectRegion,
          ),
          _SownMenu(
            label: l10n.reportFieldZone,
            hint: l10n.raiseSelectZone,
            value: _choiceName(geo.zones, _zoneId),
            open: _openMenu == 'zone',
            options: geo.zones,
            selectedId: _zoneId,
            onOpen: () => _toggleMenu('zone'),
            onSelect: _selectZone,
          ),
          _SownMenu(
            label: l10n.cropWoreda,
            hint: l10n.raiseSelectWoreda,
            value: _choiceName(geo.woredas, _woredaId),
            open: _openMenu == 'woreda',
            options: geo.woredas,
            selectedId: _woredaId,
            onOpen: () => _toggleMenu('woreda'),
            onSelect: _selectWoreda,
          ),
          _SownMenu(
            label: l10n.reportFieldKebele,
            hint: l10n.raiseSelectKebele,
            value: _choiceName(geo.kebeles, _kebeleId),
            open: _openMenu == 'kebele',
            options: geo.kebeles,
            selectedId: _kebeleId,
            onOpen: () => _toggleMenu('kebele'),
            onSelect: _selectKebele,
          ),
          _entry(
            l10n.cropGeoLatitude,
            'latitude',
            hint: l10n.cropEnterLatitude,
            required: false,
          ),
          _entry(
            l10n.cropGeoLongitude,
            'longitude',
            hint: l10n.cropEnterLongitude,
            required: false,
          ),
        ],
      ),
    ];
  }

  void _applyPlot() {
    if ((_text['landId']?.text.trim() ?? '').isEmpty &&
        widget.plotId.isNotEmpty) {
      _controller('landId').text = widget.plotId;
    }
    if ((_text['landArea']?.text.trim() ?? '').isEmpty &&
        widget.plotArea.isNotEmpty) {
      _controller('landArea').text = widget.plotArea;
    }
    if ((_picked['soil'] ?? '').isEmpty && widget.plotSoil.isNotEmpty) {
      _picked['soil'] = cropPlanChoice(widget.plotSoil, cropSoilOptions);
    }
    if ((_picked['ownership'] ?? '').isEmpty &&
        widget.plotOwnership.isNotEmpty) {
      _picked['ownership'] = widget.plotOwnership;
    }
  }

  void _spreadControllers() {
    final Map<String, String> text = <String, String>{
      for (final MapEntry<String, TextEditingController> entry in _text.entries)
        entry.key: entry.value.text,
    };
    final Map<String, String> picked = Map<String, String>.from(_picked);
    spreadCropFields(text, picked);
    for (final MapEntry<String, String> entry in text.entries) {
      final TextEditingController? current = _text[entry.key];
      if (current == null) {
        _text[entry.key] = TextEditingController(text: entry.value);
      } else if (current.text.isEmpty || current.text == '0') {
        current.text = entry.value;
      }
    }
    for (final MapEntry<String, String> entry in picked.entries) {
      if ((_picked[entry.key] ?? '').isEmpty) {
        _picked[entry.key] = entry.value;
      }
    }
  }

  void _placeFromPlan() {
    if (_regionId.isEmpty && (_picked['planRegion'] ?? '').isNotEmpty) {
      _regionId = _picked['planRegion']!;
    }
    if (_zoneId.isEmpty && (_picked['planZone'] ?? '').isNotEmpty) {
      _zoneId = _picked['planZone']!;
    }
    if (_woredaId.isEmpty && (_picked['planWoreda'] ?? '').isNotEmpty) {
      _woredaId = _picked['planWoreda']!;
    }
    if (_kebeleId.isEmpty && (_picked['planKebele'] ?? '').isNotEmpty) {
      _kebeleId = _picked['planKebele']!;
    }
    if (_seasonId.isEmpty && (_picked['season'] ?? '').isNotEmpty) {
      _seasonId = _picked['season']!;
    }
  }

  TextEditingController _controller(String key) {
    return _text.putIfAbsent(key, () => TextEditingController());
  }

  void _stageZeros() {
    for (final String key in const <String>[
      'cultStartMonth',
      'cultStartDay',
      'cultEndMonth',
      'cultEndDay',
      'cultGrowth',
      'cultArea',
      'cultYield',
      'cultSeedQty',
      'cultFertQty',
      'cultTimad',
      'cultHa',
      'cultPlan',
      'cultCollectedLand',
      'cultCollectedQuintal',
      'cultCollectedHa',
      'cultSmallholders',
      'cultClusterStartMonth',
      'cultClusterStartDay',
      'cultClusterEndMonth',
      'cultClusterEndDay',
      'sowCultivatedHa',
      'sowAreaCluster',
      'sowArea',
      'sowFertQty',
      'harArea',
      'harQuantity',
      'harLoss',
      'harStored',
      'harSold',
      'harYieldKg',
      'harYieldPerformance',
      'harFertEfficiency',
      'harLandUse',
      'harSeedProductivity',
    ]) {
      _text.putIfAbsent(key, () => TextEditingController(text: '0'));
    }
  }

  Widget _multi(String label, String key, String hint, List<String> options) {
    final Set<String> selected = (_picked[key] ?? '')
        .split(',')
        .where((String item) => item.isNotEmpty)
        .toSet();
    return _SownMenu(
      label: label,
      hint: hint,
      value: selected.join(', '),
      open: _openMenu == 'plan-$key',
      options: cropPlanChoices(options),
      selectedId: '',
      onOpen: () => _toggleMenu('plan-$key'),
      onSelect: (String id) async {
        if (id.isEmpty) {
          setState(() {
            _picked[key] = '';
            _openMenu = '';
          });
          return;
        }
        setState(() {
          if (!selected.add(id)) {
            selected.remove(id);
          }
          _picked[key] = selected.join(',');
        });
      },
    );
  }

  Widget _codes(String label, String key, String hint, List<String> options) {
    return _planMenu(label, key, hint: hint, options: cropPlanChoices(options));
  }

  Widget _yesNo(String label, String key) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String selected = _picked[key] ?? '';
    Widget choice(String value, String text) {
      return InkWell(
        onTap: () => setState(() => _picked[key] = value),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              selected == value
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected == value ? AppColors.primary : AppColors.body,
              size: 22,
            ),
            const SizedBox(width: 6),
            Text(text, style: AppText.listSubtitle),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppText.listTitle.copyWith(
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            choice('true', l10n.cropYes),
            const SizedBox(width: 24),
            choice('false', l10n.cropNo),
          ],
        ),
      ],
    );
  }

  List<Widget> _peopleFields(AppLocalizations l10n, String prefix) {
    return <Widget>[
      _entry(
        l10n.cropDaName,
        '${prefix}DaName',
        hint: l10n.cropEnterDaName,
        required: false,
      ),
      _entry(
        l10n.cropDaMobile,
        '${prefix}DaPhone',
        hint: l10n.cropEnterDaMobile,
        required: false,
      ),
      _entry(
        l10n.cropSupervisorName,
        '${prefix}SupervisorName',
        hint: l10n.cropEnterSupervisorName,
        required: false,
      ),
      _entry(
        l10n.cropSupervisorMobile,
        '${prefix}SupervisorPhone',
        hint: l10n.cropEnterSupervisorMobile,
        required: false,
      ),
    ];
  }

  List<Widget> _cultivation(AppLocalizations l10n) {
    return <Widget>[
      _Section(
        title: l10n.stageCultivation,
        open: _cultivationOpen,
        onToggle: () => setState(() => _cultivationOpen = !_cultivationOpen),
        children: <Widget>[
          _planMenu(
            l10n.cropPlotRegistered,
            'cultPlotRegistered',
            hint: l10n.cropSelectPlotRegistered,
            options: cropPlotRegisteredChoices,
          ),
          _entry(l10n.cropLandId, 'cultLandId', required: false),
          _entry(l10n.cropTotalLandArea, 'cultLandArea', required: false),
          _planMenu(
            l10n.cropSeason,
            'cultSeason',
            required: true,
            hint: l10n.cropSelectSeason,
            options: _seasons(l10n),
          ),
          _dateField(l10n.cropStartGc, 'cultStartGc'),
          _dateField(l10n.cropEndGc, 'cultEndGc'),
          _entry(l10n.cropStartMonth, 'cultStartMonth', required: false),
          _entry(l10n.cropStartDay, 'cultStartDay', required: false),
          _entry(l10n.cropEndMonth, 'cultEndMonth', required: false),
          _entry(l10n.cropEndDay, 'cultEndDay', required: false),
          _codes(
            l10n.cropCrop,
            'cultCrop',
            l10n.cropSelectCrop,
            cropCommodityOptions,
          ),
          _codes(
            l10n.cropCategory,
            'cultCategory',
            l10n.cropSelectCategory,
            cropCategoryOptions,
          ),
          _entry(
            l10n.cropLocalName,
            'cultLocalName',
            hint: l10n.cropEnterLocalName,
            required: false,
          ),
          _entry(
            l10n.cropScientificName,
            'cultScientific',
            hint: l10n.cropEnterScientificName,
            required: false,
          ),
          _codes(
            l10n.cropCroppingSystem,
            'cultSystem',
            l10n.cropSelectCroppingSystem,
            cropCroppingSystemOptions,
          ),
          _dateField(l10n.cropActualCultivationGc, 'cultDateGc'),
          _dateField(l10n.cropActualCultivationEc, 'cultDateEc', muted: true),
          _entry(l10n.cropActualGrowth, 'cultGrowth', required: false),
          _entry(l10n.cropActualArea, 'cultArea', required: false),
          _entry(l10n.cropActualYield, 'cultYield', required: false),
          _codes(
            l10n.cropCultivationType,
            'cultType',
            l10n.cropSelectCultivationType,
            cropCultivationTypeOptions,
          ),
          _planMenu(
            l10n.cropLandPrepMethod,
            'cultLandPrep',
            hint: l10n.cropSelectLandPrep,
            options: const <CropGeoValue>[],
          ),
          _codes(
            l10n.cropSeedType,
            'cultSeedType',
            l10n.cropSelectSeedType,
            cropSeedTypeOptions,
          ),
          _codes(
            l10n.cropSeedSource,
            'cultSeedSource',
            l10n.cropSelectSeedSource,
            cropSeedSourceOptions,
          ),
          _codes(
            l10n.cropVarietyLabel,
            'cultVariety',
            l10n.cropSelectVariety,
            cropVarietyOptions,
          ),
          _entry(l10n.cropActualSeedQty, 'cultSeedQty', required: false),
          _codes(
            l10n.cropActualFertilizerType,
            'cultFertilizer',
            l10n.cropSelectActualFertilizer,
            cropFertilizerOptions,
          ),
          _entry(l10n.cropActualFertilizerQty, 'cultFertQty', required: false),
          _codes(
            l10n.cropWaterSource,
            'cultWater',
            l10n.cropSelectWater,
            cropWaterOptions,
          ),
          _codes(
            l10n.cropMethod,
            'cultMethod',
            l10n.cropSelectMethod,
            cropMethodOptions,
          ),
          _codes(
            l10n.cropFrequency,
            'cultFrequency',
            l10n.cropSelectFrequency,
            cropFrequencyOptions,
          ),
          ..._peopleFields(l10n, 'cult'),
        ],
      ),
      const SizedBox(height: 12),
      _Section(
        title: l10n.cropCultivationCluster,
        open: _cultClusterOpen,
        onToggle: () => setState(() => _cultClusterOpen = !_cultClusterOpen),
        children: _clusterFields(l10n, 'cult'),
      ),
    ];
  }

  List<Widget> _clusterFields(AppLocalizations l10n, String prefix) {
    return <Widget>[
      _entry(
        l10n.cropLandId,
        '${prefix}ClusterLand',
        hint: l10n.cropEnterLandId,
        required: false,
      ),
      _entry(
        l10n.cropClusterId,
        '${prefix}ClusterId',
        hint: l10n.cropEnterClusterId,
        required: false,
        muted: true,
      ),
      _entry(
        l10n.cropFpcName,
        '${prefix}FpcName',
        hint: l10n.cropEnterFpcName,
        required: false,
      ),
      _planMenu(
        l10n.cropSeason,
        '${prefix}ClusterSeason',
        hint: l10n.cropSelectSeason,
        options: _seasons(l10n),
      ),
      _dateField(l10n.cropStartGc, '${prefix}ClusterStartGc'),
      _dateField(l10n.cropEndGc, '${prefix}ClusterEndGc'),
      _entry(
        l10n.cropStartMonth,
        '${prefix}ClusterStartMonth',
        required: false,
      ),
      _entry(l10n.cropStartDay, '${prefix}ClusterStartDay', required: false),
      _entry(l10n.cropEndMonth, '${prefix}ClusterEndMonth', required: false),
      _entry(l10n.cropEndDay, '${prefix}ClusterEndDay', required: false),
      _dateField(l10n.cropEstablishingGc, '${prefix}EstablishedGc'),
      _dateField(
        l10n.cropEstablishingEc,
        '${prefix}EstablishedEc',
        muted: true,
      ),
      _planMenu(
        l10n.cropRegion,
        '${prefix}Region',
        hint: l10n.raiseSelectRegion,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.reportFieldZone,
        '${prefix}Zone',
        hint: l10n.raiseSelectZone,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropWoreda,
        '${prefix}Woreda',
        hint: l10n.raiseSelectWoreda,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.reportFieldKebele,
        '${prefix}Kebele',
        hint: l10n.raiseSelectKebele,
        options: const <CropGeoValue>[],
      ),
      _entry(l10n.cropSubKebele, '${prefix}SubKebele', required: false),
      _codes(
        l10n.cropAgroZone,
        '${prefix}Agro',
        l10n.cropSelectAgro,
        cropAgroOptions,
      ),
      _entry(
        l10n.cropPlotLatitude,
        '${prefix}Lat',
        hint: l10n.cropEnterPlotLat,
        required: false,
      ),
      _entry(
        l10n.cropPlotLongitude,
        '${prefix}Lng',
        hint: l10n.cropEnterPlotLng,
        required: false,
      ),
      _entry(
        l10n.cropReference,
        '${prefix}Reference',
        hint: l10n.cropReferenceHint,
        required: false,
      ),
      _codes(
        l10n.cropPrimaryCommodity,
        '${prefix}Primary',
        l10n.cropSelectPrimary,
        cropCommodityOptions,
      ),
      _codes(
        l10n.cropSecondaryCommodity,
        '${prefix}Secondary',
        l10n.cropSelectSecondary,
        cropCommodityOptions,
      ),
      _codes(
        l10n.cropFpcType,
        '${prefix}FpcType',
        l10n.cropSelectFpcType,
        cropFpcTypeOptions,
      ),
      _planMenu(
        l10n.cropLeader,
        '${prefix}Leader',
        hint: l10n.cropSelectLeader,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropCoLeader,
        '${prefix}CoLeader',
        hint: l10n.cropSelectCoLeader,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropCoordinator,
        '${prefix}Coordinator',
        hint: l10n.cropSelectCoordinator,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropSecretary,
        '${prefix}Secretary',
        hint: l10n.cropSelectSecretary,
        options: const <CropGeoValue>[],
      ),
      _entry(l10n.cropAreaTimad, '${prefix}Timad', required: false),
      _entry(l10n.cropAreaHa, '${prefix}Ha', required: false, muted: true),
      _entry(l10n.cropActualPlan, '${prefix}Plan', required: false),
      _entry(
        l10n.cropActualCollectedLand,
        '${prefix}CollectedLand',
        required: false,
      ),
      _entry(
        l10n.cropActualCollectedQuintal,
        '${prefix}CollectedQuintal',
        required: false,
      ),
      _entry(
        l10n.cropActualCollectedCombiner,
        '${prefix}CollectedHa',
        required: false,
      ),
      _codes(
        l10n.cropWaterSource,
        '${prefix}Water',
        l10n.cropSelectWater,
        cropWaterOptions,
      ),
      _codes(
        l10n.cropMethod,
        '${prefix}Method',
        l10n.cropSelectMethod,
        cropMethodOptions,
      ),
      _codes(
        l10n.cropFrequency,
        '${prefix}Frequency',
        l10n.cropSelectFrequency,
        cropFrequencyOptions,
      ),
      _entry(l10n.cropSmallholders, '${prefix}Smallholders', required: false),
      ..._peopleFields(l10n, prefix),
    ];
  }

  List<Widget> _sowing(AppLocalizations l10n) {
    return <Widget>[
      _Section(
        title: l10n.cropSowingDetails,
        open: _sowingOpen,
        onToggle: () => setState(() => _sowingOpen = !_sowingOpen),
        children: <Widget>[
          _entry(l10n.cropLandId, 'sowLandId', required: false),
          _multi(
            l10n.cropClusterStatus,
            'sowClusterStatus',
            l10n.cropSelectClusterStatus,
            cropClusterStatusOptions,
          ),
          _entry(
            l10n.cropClusterId,
            'sowClusterId',
            hint: l10n.cropEnterClusterId,
            required: false,
            muted: true,
          ),
          _entry(
            l10n.cropFpcName,
            'sowFpcName',
            hint: l10n.cropEnterFpcName,
            required: false,
          ),
          _planMenu(
            l10n.cropSeasonCluster,
            'sowClusterSeason',
            hint: l10n.cropSelectSeasonCluster,
            options: _seasons(l10n),
          ),
          _codes(
            l10n.cropAgroZone,
            'sowAgro',
            l10n.cropSelectAgro,
            cropAgroOptions,
          ),
          _entry(l10n.cropAreaHa, 'sowCultivatedHa', required: false),
          _entry(l10n.cropAreaSownCluster, 'sowAreaCluster', required: false),
          _yesNo(l10n.cropPestOccurrence, 'sowPest'),
          _planMenu(
            l10n.cropSeason,
            'sowSeason',
            hint: l10n.cropSelectSeason,
            options: _seasons(l10n),
          ),
          _entry(l10n.cropAreaSown, 'sowArea', required: true),
          _codes(
            l10n.cropActualCropName,
            'sowCrop',
            l10n.cropSelectActualCrop,
            cropCommodityOptions,
          ),
          _dateField(l10n.cropSowingDateGc, 'sowDateGc'),
          _dateField(l10n.cropSowingDateEc, 'sowDateEc', muted: true),
          _codes(
            l10n.cropActualFertilizerType,
            'sowFertilizer',
            l10n.cropSelectActualFertilizer,
            cropFertilizerOptions,
          ),
          _entry(l10n.cropActualFertilizerQty, 'sowFertQty', required: false),
          _yesNo(l10n.cropPestOccurrence, 'sowPestDetail'),
          ..._peopleFields(l10n, 'sow'),
        ],
      ),
      const SizedBox(height: 12),
      _Section(
        title: l10n.cropInfestationDetails,
        open: _infestationOpen,
        onToggle: () => setState(() => _infestationOpen = !_infestationOpen),
        children: _infestation(l10n),
      ),
    ];
  }

  List<Widget> _infestation(AppLocalizations l10n) {
    return <Widget>[
      _entry(
        l10n.cropIncidentId,
        'infIncident',
        hint: l10n.cropEnterIncidentId,
        required: false,
        muted: true,
      ),
      _entry(
        l10n.cropLandId,
        'infLandId',
        hint: l10n.cropEnterLandId,
        required: false,
      ),
      _multi(
        l10n.cropClusterStatus,
        'infClusterStatus',
        l10n.cropSelectClusterStatus,
        cropClusterStatusOptions,
      ),
      _entry(
        l10n.cropFpcName,
        'infFpcName',
        hint: l10n.cropEnterFpcName,
        required: false,
      ),
      _planMenu(
        l10n.cropCropAffected,
        'infCrop',
        hint: l10n.cropSelectCropAffected,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropInfestationType,
        'infType',
        hint: l10n.cropSelectInfestationType,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropPestType,
        'infPestType',
        hint: l10n.cropSelectPestType,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropPestName,
        'infPestName',
        hint: l10n.cropSelectPestName,
        options: const <CropGeoValue>[],
      ),
      _planMenu(
        l10n.cropControlPest,
        'infControlPest',
        hint: l10n.cropSelectControlPest,
        options: const <CropGeoValue>[],
      ),
      _codes(
        l10n.cropPesticideType,
        'infPesticideType',
        l10n.cropSelectPesticideType,
        cropPesticideTypeOptions,
      ),
      _entry(
        l10n.cropPesticideName,
        'infPesticideName',
        hint: l10n.cropEnterPesticideName,
        required: false,
      ),
      _entry(
        l10n.cropApplicationFrequency,
        'infPestFrequency',
        hint: l10n.cropEnterApplicationFrequency,
        required: false,
      ),
      _planMenu(
        l10n.cropWeedType,
        'infWeedType',
        hint: l10n.cropSelectWeedType,
        options: const <CropGeoValue>[],
      ),
      _entry(
        l10n.cropWeedName,
        'infWeedName',
        hint: l10n.cropEnterWeedName,
        required: false,
      ),
      _codes(
        l10n.cropControlWeed,
        'infControlWeed',
        l10n.cropSelectControlWeed,
        cropControlMethodOptions,
      ),
      _codes(
        l10n.cropWeedicideType,
        'infWeedicideType',
        l10n.cropSelectWeedicideType,
        cropWeedicideTypeOptions,
      ),
      _entry(
        l10n.cropWeedicideName,
        'infWeedicideName',
        hint: l10n.cropEnterWeedicideName,
        required: false,
      ),
      _entry(
        l10n.cropApplicationFrequency,
        'infWeedFrequency',
        hint: l10n.cropEnterApplicationFrequency,
        required: false,
      ),
      _planMenu(
        l10n.cropDiseaseType,
        'infDiseaseType',
        hint: l10n.cropSelectDiseaseType,
        options: const <CropGeoValue>[],
      ),
      _entry(
        l10n.cropDiseaseName,
        'infDiseaseName',
        hint: l10n.cropEnterDiseaseName,
        required: false,
      ),
      _codes(
        l10n.cropControlDisease,
        'infControlDisease',
        l10n.cropSelectControlDisease,
        cropControlMethodOptions,
      ),
      _codes(
        l10n.cropFungicideType,
        'infFungicideType',
        l10n.cropSelectFungicideType,
        cropFungicideTypeOptions,
      ),
      _entry(
        l10n.cropFungicideName,
        'infFungicideName',
        hint: l10n.cropEnterFungicideName,
        required: false,
      ),
      _entry(
        l10n.cropApplicationFrequency,
        'infDiseaseFrequency',
        hint: l10n.cropEnterApplicationFrequency,
        required: false,
      ),
      _codes(
        l10n.cropNutrientType,
        'infNutrientType',
        l10n.cropSelectNutrientType,
        cropNutrientTypeOptions,
      ),
      _entry(
        l10n.cropNutrientName,
        'infNutrientName',
        hint: l10n.cropEnterNutrientName,
        required: false,
      ),
      _codes(
        l10n.cropControlNutrient,
        'infControlNutrient',
        l10n.cropSelectControlNutrient,
        cropNutrientControlOptions,
      ),
      _codes(
        l10n.cropAmendmentType,
        'infAmendmentType',
        l10n.cropSelectAmendmentType,
        cropAmendmentTypeOptions,
      ),
      _entry(
        l10n.cropAmendmentName,
        'infAmendmentName',
        hint: l10n.cropEnterAmendmentName,
        required: false,
      ),
      _entry(
        l10n.cropApplicationFrequency,
        'infNutrientFrequency',
        hint: l10n.cropEnterApplicationFrequency,
        required: false,
      ),
      _codes(
        l10n.cropShockType,
        'infShockType',
        l10n.cropSelectShockType,
        cropShockTypeOptions,
      ),
      _entry(
        l10n.cropShockEvent,
        'infShockEvent',
        hint: l10n.cropEnterShockEvent,
        required: false,
      ),
      _codes(
        l10n.cropControlClimate,
        'infControlClimate',
        l10n.cropSelectControlClimate,
        cropClimateControlOptions,
      ),
      _codes(
        l10n.cropRecoveryType,
        'infRecoveryType',
        l10n.cropSelectRecoveryType,
        cropRecoveryTypeOptions,
      ),
      _entry(
        l10n.cropRecoveryName,
        'infRecoveryName',
        hint: l10n.cropEnterRecoveryName,
        required: false,
      ),
      _entry(
        l10n.cropApplicationFrequency,
        'infClimateFrequency',
        hint: l10n.cropEnterApplicationFrequency,
        required: false,
      ),
      _codes(
        l10n.cropGrowthStage,
        'infGrowth',
        l10n.cropSelectGrowthStage,
        cropGrowthStageOptions,
      ),
      _dateField(l10n.cropObservationGc, 'infObservedGc'),
      _dateField(l10n.cropObservationEc, 'infObservedEc', muted: true),
      _codes(
        l10n.cropSeverity,
        'infSeverity',
        l10n.cropSelectSeverity,
        cropSeverityOptions,
      ),
      _entry(
        l10n.cropEstimatedDamage,
        'infDamage',
        hint: l10n.cropEnterEstimatedDamage,
        required: false,
      ),
    ];
  }

  List<Widget> _harvest(AppLocalizations l10n) {
    return <Widget>[
      _Section(
        title: l10n.cropHarvestDetails,
        open: _harvestOpen,
        onToggle: () => setState(() => _harvestOpen = !_harvestOpen),
        children: <Widget>[
          _entry(l10n.cropLandId, 'harLandId', required: false),
          _multi(
            l10n.cropClusterStatus,
            'harClusterStatus',
            l10n.cropSelectClusterStatus,
            cropClusterStatusOptions,
          ),
          _entry(
            l10n.cropFpcName,
            'harFpcName',
            hint: l10n.cropEnterFpcName,
            required: false,
          ),
          _planMenu(
            l10n.cropMaturity,
            'harMaturity',
            hint: l10n.cropSelectMaturity,
            options: const <CropGeoValue>[],
          ),
          _dateField(l10n.cropHarvestDate, 'harDate'),
          _entry(l10n.cropAreaHarvested, 'harArea', required: false),
          _entry(l10n.cropQuantityHarvested, 'harQuantity', required: false),
          _entry(l10n.cropPostHarvestLoss, 'harLoss', required: false),
          _entry(l10n.cropQuantityStored, 'harStored', required: false),
          _entry(l10n.cropQuantitySold, 'harSold', required: false),
          _codes(
            l10n.cropActualCropName,
            'harCrop',
            l10n.cropSelectActualCrop,
            cropCommodityOptions,
          ),
          _entry(l10n.cropYieldKg, 'harYieldKg', required: false, muted: true),
          _entry(
            l10n.cropYieldPerformance,
            'harYieldPerformance',
            required: false,
            muted: true,
          ),
          _entry(
            l10n.cropFertilizerEfficiency,
            'harFertEfficiency',
            required: false,
            muted: true,
          ),
          _entry(
            l10n.cropLandUtilization,
            'harLandUse',
            required: false,
            muted: true,
          ),
          _entry(
            l10n.cropSeedProductivity,
            'harSeedProductivity',
            required: false,
            muted: true,
          ),
          ..._peopleFields(l10n, 'har'),
        ],
      ),
    ];
  }

  List<Widget> _planPeople(AppLocalizations l10n) {
    return <Widget>[
      _entry(l10n.cropDaName, 'daName', required: false),
      _entry(l10n.cropDaMobile, 'daPhone', required: false),
      _entry(l10n.cropSupervisorName, 'supervisorName', required: false),
      _entry(l10n.cropSupervisorMobile, 'supervisorPhone', required: false),
    ];
  }

  List<Widget> _planning(AppLocalizations l10n) {
    return <Widget>[
      _Section(
        title: l10n.cropPlanningDetails,
        open: _planningOpen,
        onToggle: () => setState(() => _planningOpen = !_planningOpen),
        children: <Widget>[
          _planMenu(
            l10n.cropPlotRegistered,
            'plotRegistered',
            hint: l10n.cropSelectPlotRegistered,
            options: cropPlotRegisteredChoices,
          ),
          _entry(l10n.cropLandId, 'landId'),
          _planMenu(
            l10n.cropPlotCategory,
            'plotCategory',
            hint: l10n.cropSelectPlotCategory,
            options: cropPlanChoices(cropPlotCategoryOptions),
          ),
          _planMenu(
            l10n.cropOwnershipType,
            'ownership',
            hint: l10n.cropSelectOwnership,
            options: cropPlanChoices(cropOwnershipOptions),
          ),
          _entry(l10n.cropTotalLandArea, 'landArea', required: false),
          _planMenu(
            l10n.cropSoilFertility,
            'soil',
            hint: l10n.cropSelectSoil,
            options: cropPlanChoices(cropSoilOptions),
          ),
          _planMenu(l10n.cropRegion, 'planRegion'),
          _planMenu(l10n.reportFieldZone, 'planZone'),
          _planMenu(l10n.cropWoreda, 'planWoreda'),
          _planMenu(l10n.reportFieldKebele, 'planKebele'),
          _entry(l10n.cropGps, 'gps', required: false),
          _planMenu(
            l10n.cropSeason,
            'season',
            required: true,
            hint: l10n.cropSelectSeason,
            options: _seasons(l10n),
          ),
          _dateField(l10n.cropStartGc, 'startGc'),
          _dateField(l10n.cropEndGc, 'endGc'),
          _entry(l10n.cropStartMonth, 'startMonth', required: false),
          _entry(l10n.cropStartDay, 'startDay', required: false),
          _entry(l10n.cropEndMonth, 'endMonth', required: false),
          _entry(l10n.cropEndDay, 'endDay', required: false),
          _planMenu(
            l10n.cropCrop,
            'crop',
            required: true,
            hint: l10n.cropSelectCrop,
            options: cropPlanChoices(cropCommodityOptions),
          ),
          _planMenu(
            l10n.cropCategory,
            'category',
            hint: l10n.cropSelectCategory,
            options: cropPlanChoices(cropCategoryOptions),
          ),
          _entry(l10n.cropLocalName, 'localName', required: false),
          _entry(l10n.cropScientificName, 'scientific', required: false),
          _planMenu(
            l10n.cropCroppingSystem,
            'croppingSystem',
            hint: l10n.cropSelectCroppingSystem,
            options: cropPlanChoices(cropCroppingSystemOptions),
          ),
          _dateField(l10n.cropPlannedDateGc, 'plannedGc'),
          _dateField(l10n.cropPlannedDateEc, 'plannedEc', muted: true),
          _entry(l10n.cropGrowthDuration, 'growth', required: false),
          _entry(l10n.cropPlannedArea, 'plannedArea', required: false),
          _entry(l10n.cropExpectedYield, 'yield', required: false),
          _planMenu(
            l10n.cropSeedType,
            'seedType',
            hint: l10n.cropSelectSeedType,
            options: cropPlanChoices(cropSeedTypeOptions),
          ),
          _planMenu(
            l10n.cropSeedSource,
            'seedSource',
            hint: l10n.cropSelectSeedSource,
            options: cropPlanChoices(cropSeedSourceOptions),
          ),
          _planMenu(
            l10n.cropVarietyLabel,
            'variety',
            hint: l10n.cropSelectVariety,
            options: cropPlanChoices(cropVarietyOptions),
          ),
          _entry(l10n.cropSeedQuantity, 'seedQty', required: false),
          _planMenu(
            l10n.cropFertilizerType,
            'fertilizer',
            hint: l10n.cropSelectFertilizer,
            options: cropPlanChoices(cropFertilizerOptions),
          ),
          _entry(l10n.cropFertilizerQuantity, 'fertQty', required: false),
          _entry(l10n.cropPlannedLabour, 'labour', required: false),
          _planMenu(
            l10n.cropWaterSource,
            'water',
            hint: l10n.cropSelectWater,
            options: cropPlanChoices(cropWaterOptions),
          ),
          _planMenu(
            l10n.cropMethod,
            'method',
            hint: l10n.cropSelectMethod,
            options: cropPlanChoices(cropMethodOptions),
          ),
          _planMenu(
            l10n.cropFrequency,
            'frequency',
            hint: l10n.cropSelectFrequency,
            options: cropPlanChoices(cropFrequencyOptions),
          ),
          ..._planPeople(l10n),
        ],
      ),
      const SizedBox(height: 12),
      _Section(
        title: l10n.cropClusterDetails,
        open: _planAddressOpen,
        onToggle: () => setState(() => _planAddressOpen = !_planAddressOpen),
        children: <Widget>[
          _entry(l10n.cropLandId, 'landId'),
          _entry(
            l10n.cropClusterId,
            'clusterId',
            hint: l10n.cropEnterClusterId,
            required: false,
            muted: true,
          ),
          _entry(l10n.cropFpcName, 'fpcName', required: false),
          _planMenu(
            l10n.cropSeason,
            'season',
            hint: l10n.cropSelectSeason,
            options: _seasons(l10n),
          ),
          _dateField(l10n.cropStartGc, 'startGc'),
          _dateField(l10n.cropEndGc, 'endGc'),
          _entry(l10n.cropStartMonth, 'startMonth', required: false),
          _entry(l10n.cropStartDay, 'startDay', required: false),
          _entry(l10n.cropEndMonth, 'endMonth', required: false),
          _entry(l10n.cropEndDay, 'endDay', required: false),
          _dateField(l10n.cropEstablishingGc, 'establishedGc'),
          _dateField(l10n.cropEstablishingEc, 'plannedEc', muted: true),
          _planMenu(l10n.cropRegion, 'planRegion'),
          _planMenu(l10n.reportFieldZone, 'planZone'),
          _planMenu(l10n.cropWoreda, 'planWoreda'),
          _planMenu(l10n.reportFieldKebele, 'planKebele'),
          _entry(l10n.cropSubKebele, 'subKebele', required: false),
          _planMenu(
            l10n.cropAgroZone,
            'agro',
            hint: l10n.cropSelectAgro,
            options: cropPlanChoices(cropAgroOptions),
          ),
          _entry(l10n.cropPlotLatitude, 'plotLat', required: false),
          _entry(l10n.cropPlotLongitude, 'plotLng', required: false),
          _entry(l10n.cropReference, 'reference', required: false),
          _planMenu(
            l10n.cropPrimaryCommodity,
            'primary',
            hint: l10n.cropSelectPrimary,
            options: cropPlanChoices(cropCommodityOptions),
          ),
          _planMenu(
            l10n.cropSecondaryCommodity,
            'secondary',
            hint: l10n.cropSelectSecondary,
            options: cropPlanChoices(cropCommodityOptions),
          ),
          _planMenu(
            l10n.cropFpcType,
            'fpcType',
            hint: l10n.cropSelectFpcType,
            options: cropPlanChoices(cropFpcTypeOptions),
          ),
          _planMenu(
            l10n.cropLeader,
            'leader',
            hint: l10n.cropSelectLeader,
            options: const <CropGeoValue>[],
          ),
          _planMenu(
            l10n.cropCoLeader,
            'coLeader',
            hint: l10n.cropSelectCoLeader,
            options: const <CropGeoValue>[],
          ),
          _planMenu(
            l10n.cropCoordinator,
            'coordinator',
            hint: l10n.cropSelectCoordinator,
            options: const <CropGeoValue>[],
          ),
          _planMenu(
            l10n.cropSecretary,
            'secretary',
            hint: l10n.cropSelectSecretary,
            options: const <CropGeoValue>[],
          ),
          _entry(l10n.cropAreaTimad, 'timad', required: false),
          _entry(l10n.cropAreaHa, 'cultivatedHa', required: false, muted: true),
          _entry(l10n.cropPlanHa, 'planHa', required: false),
          _entry(l10n.cropCollectedLand, 'collectedLand', required: false),
          _entry(
            l10n.cropCollectedQuintal,
            'collectedQuintal',
            required: false,
          ),
          _entry(l10n.cropCollectedCombiner, 'collectedHa', required: false),
          _planMenu(
            l10n.cropWaterSource,
            'water',
            hint: l10n.cropSelectWater,
            options: cropPlanChoices(cropWaterOptions),
          ),
          _planMenu(
            l10n.cropMethod,
            'method',
            hint: l10n.cropSelectMethod,
            options: cropPlanChoices(cropMethodOptions),
          ),
          _planMenu(
            l10n.cropFrequency,
            'frequency',
            hint: l10n.cropSelectFrequency,
            options: cropPlanChoices(cropFrequencyOptions),
          ),
          _entry(l10n.cropSmallholders, 'smallholders', required: false),
          ..._planPeople(l10n),
        ],
      ),
    ];
  }

  Widget _planMenu(
    String label,
    String key, {
    bool required = false,
    String hint = '',
    List<CropGeoValue>? options,
  }) {
    final String selected = _picked[key] ?? '';
    final List<CropGeoValue> choices = <CropGeoValue>[
      ...?options,
      if (selected.isNotEmpty &&
          (options == null ||
              !options.any((CropGeoValue option) => option.id == selected)))
        CropGeoValue(id: selected, name: selected),
    ];
    return _SownMenu(
      label: label,
      hint: hint,
      value: _choiceName(choices, selected),
      required: required,
      open: _openMenu == 'plan-$key',
      options: choices,
      selectedId: selected,
      onOpen: () => _toggleMenu('plan-$key'),
      onSelect: (String id) async {
        setState(() {
          _picked[key] = id;
          _openMenu = '';
        });
      },
    );
  }

  Map<String, String> _locked(CropFieldValues submission, CropGeoLists geo) {
    if (_sample) {
      return <String, String>{
        'farmerId': sampleFarmer.id,
        'name': sampleFarmer.name,
        'fayda': '4821 7735 1000',
        'hierarchy': 'Oromia > West Shewa > Bako Tibe > Bako Tibe',
        'lat': '9.1182',
        'lng': '37.0564',
        'gps': '9.1182, 37.0564',
        'plotRegistered': 'No',
        'landId': 'LND-BA-001-04',
        'plotCategory': 'Farm land',
        'ownership': 'Certified holding (Level 2)',
        'landArea': '1.2',
        'soil': 'Medium',
        'region': 'Oromia',
        'zone': 'West Shewa',
        'woreda': 'Bako Tibe',
        'kebele': 'Bako Tibe',
        'crop': 'Teff',
        'variety': 'Quncho (DZ-Cr-387)',
        'category': 'Cereal',
        'localName': 'Xaafii',
        'scientific': 'Eragrostis tef',
        'daName': 'Tadesse Alemu',
        'daPhone': '9876 - 543 - 210',
        'supervisor': 'Almaz Tesfaye',
        'supervisorPhone': '9876 - 543 - 210',
        'clusterId': 'CL-BA-014',
        'fpcName': 'Bako Tibe Teff Farmer Production Cluster',
        'establishedGc': '10-03-2024',
        'establishedEc': '01-07-2016',
        'subKebele': 'Got 03',
        'agro': 'Weyna Dega (mid-highland)',
        'primary': 'Teff',
        'secondary': 'Barley',
        'fpcType': 'Seed multiplication',
        'leader': 'Gudina Tolesa',
        'coLeader': 'Ayantu Bekele',
        'coordinator': 'Bekele Fayisa',
        'secretary': 'Lensa Abdisa',
        'timad': '192',
        'cultivatedHa': '48',
        'smallholders': '64',
      };
    }
    final String region = _placeName(
      geo.regions,
      widget.regionId,
      submission.value('', 'region'),
    );
    final String zone = _placeName(
      geo.zones,
      widget.zoneId,
      submission.value('', 'zone'),
    );
    final String woreda = _placeName(
      geo.woredas,
      widget.woredaId,
      submission.value('', 'woreda'),
    );
    final String kebele = submission.value('', 'kebele_name').isNotEmpty
        ? submission.value('', 'kebele_name')
        : submission.value('', 'kebele');
    final String lat = submission.value('', 'latitude');
    final String lng = submission.value('', 'longitude');
    final String hierarchy = <String>[
      region,
      zone,
      woreda,
      kebele,
    ].where((String part) => part.isNotEmpty).join(' > ');
    return <String, String>{
      'farmerId': widget.farmer.id,
      'name': widget.farmer.name,
      'fayda': submission.value('', 'fayda_id'),
      'hierarchy': hierarchy.isNotEmpty
          ? hierarchy
          : widget.farmer.place.replaceAll(' · ', ' > '),
      'lat': lat,
      'lng': lng,
      'gps': <String>[
        lat,
        lng,
      ].where((String part) => part.isNotEmpty).join(', '),
      'region': region,
      'zone': zone,
      'woreda': woreda,
      'kebele': kebele,
      'crop': submission.value('', 'crop'),
      'landId': submission.value('', 'land_id'),
    };
  }

  Widget _lockedField(String label, String value) {
    return _Labeled(
      label: label,
      auto: true,
      child: _Box(text: value),
    );
  }

  Widget _lockedMenu(String label, String value) {
    return _Labeled(
      label: label,
      auto: true,
      child: _Box(text: value, menu: true),
    );
  }

  Widget _entry(
    String label,
    String key, {
    String hint = '',
    bool required = true,
    bool muted = false,
  }) {
    return _Labeled(
      label: label,
      required: required,
      child: _Box(controller: _controller(key), hint: hint, muted: muted),
    );
  }

  Widget _menuField(
    String label,
    String key, {
    required String hint,
    required List<String> options,
    bool required = true,
  }) {
    final String selected = _picked[key] ?? '';
    return _Labeled(
      label: label,
      required: required,
      child: _Box(
        text: selected,
        hint: hint,
        menu: true,
        onTap: () => _choose(key, options),
      ),
    );
  }

  Widget _dateField(String label, String key, {bool muted = false}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _Labeled(
      label: label,
      child: _Box(
        controller: _controller(key),
        hint: l10n.cropDateSlash,
        icon: muted ? null : Icons.calendar_today_outlined,
        iconAtEnd: true,
        muted: muted,
        onTap: muted ? null : () => _chooseDate(key),
      ),
    );
  }

  Widget _phone(String label, String number) {
    return _Labeled(
      label: label,
      auto: true,
      child: Row(
        children: <Widget>[
          const SizedBox(width: 108, child: _Box(text: '+255', menu: true)),
          const SizedBox(width: 8),
          Expanded(child: _Box(text: number)),
        ],
      ),
    );
  }
}

String _placeName(List<CropGeoValue> values, String id, String fallback) {
  for (final CropGeoValue value in values) {
    if (value.id == id && value.name.isNotEmpty) {
      return value.name;
    }
  }
  return fallback;
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.labels,
    required this.counts,
    required this.selected,
    required this.onTap,
  });

  final List<String> labels;
  final List<String> counts;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (var index = 0; index < labels.length; index++)
            _Tab(
              label: labels[index],
              count: counts[index],
              selected: index == selected,
              onTap: () => onTap(index),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = selected ? AppColors.primary : AppColors.body;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(right: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.primary : const Color(0x00000000),
                width: 3,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Row(
              children: <Widget>[
                Text(label, style: AppText.listTitle.copyWith(color: ink)),
                if (count.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 6),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : AppColors.statusFill,
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      child: Text(
                        count,
                        style: AppText.meta.copyWith(
                          color: selected
                              ? AppColors.onFilled
                              : AppColors.textPrimary,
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
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.open,
    required this.onToggle,
    required this.children,
  });

  final String title;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Column(
        children: <Widget>[
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(title, style: AppText.section)),
                  Icon(
                    open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          if (open && children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: Column(
                children: <Widget>[
                  for (
                    var index = 0;
                    index < children.length;
                    index++
                  ) ...<Widget>[
                    if (index > 0) const SizedBox(height: 16),
                    children[index],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
