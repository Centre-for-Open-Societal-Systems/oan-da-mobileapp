import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../domain/crop_geo.dart';
import '../domain/livestock_intake.dart';
import '../domain/report_farmer.dart';
import 'crop_farmer_form.dart';
import 'livestock_intake_view.dart';
import 'report_stage_page.dart';
import 'report_widgets.dart';

/// Farmer chosen for a report. Registry fields are described as auto-filled,
/// then the crop or livestock stages open the stage form.
class FarmerEditPage extends ConsumerStatefulWidget {
  const FarmerEditPage({
    super.key,
    required this.kind,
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

  final ReportKind kind;
  final ReportFarmer farmer;

  /// Crop submission opened from the farmer's crop list.
  final String submissionId;

  /// Crop-sown place ids used to load zone, woreda, and kebele lists.
  final String regionId;
  final String zoneId;
  final String woredaId;
  final String plotId;
  final String plotArea;
  final String plotSoil;
  final String plotOwnership;

  @override
  ConsumerState<FarmerEditPage> createState() => _FarmerEditPageState();
}

const List<String> _cropForms = <String>[
  'planning',
  'cultivation',
  'sowing',
  'harvesting',
];

class _FarmerEditPageState extends ConsumerState<FarmerEditPage> {
  late int _current;
  LivestockIntakeForm? _intake;

  @override
  void initState() {
    super.initState();
    _current = widget.kind == ReportKind.crop ? 1 : 0;
    if (widget.kind == ReportKind.crop) {
      _loadGeo();
    } else {
      _loadIntake();
    }
  }

  /// Livestock edit loads the intake schema. A miss keeps the stage list.
  Future<void> _loadIntake() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    final ApiResult result = await DaServicesApi(
      ref.read(apiClientProvider),
    ).livestockIntakeForm();
    if (!mounted || !result.ok) {
      return;
    }
    final LivestockIntakeForm? form = livestockIntakeFromResponse(result.json);
    if (form == null || form.tabs.isEmpty) {
      return;
    }
    setState(() => _intake = form);
  }

  /// Regions, then the farmer's zone, woreda, and kebele lists.
  Future<void> _loadGeo() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final int epoch = ref.read(cropGeoListsProvider.notifier).epoch;
    final List<ApiResult?> loaded = await Future.wait<ApiResult?>(
      <Future<ApiResult?>>[
        _geo(api, 'l1'),
        if (widget.regionId.isNotEmpty) _geo(api, 'l2', widget.regionId),
        if (widget.zoneId.isNotEmpty) _geo(api, 'l3', widget.zoneId),
        if (widget.woredaId.isNotEmpty) _geo(api, 'l4', widget.woredaId),
      ],
    );
    if (!mounted || ref.read(cropGeoListsProvider.notifier).epoch != epoch) {
      return;
    }
    List<CropGeoValue> values(int index) {
      if (index >= loaded.length) {
        return const <CropGeoValue>[];
      }
      final ApiResult? result = loaded[index];
      if (result == null || !result.ok) {
        return const <CropGeoValue>[];
      }
      return cropGeoValuesFromResponse(result.json);
    }

    var index = 0;
    final List<CropGeoValue> regions = values(index++);
    final List<CropGeoValue> zones = widget.regionId.isEmpty
        ? const <CropGeoValue>[]
        : values(index++);
    final List<CropGeoValue> woredas = widget.zoneId.isEmpty
        ? const <CropGeoValue>[]
        : values(index++);
    final List<CropGeoValue> kebeles = widget.woredaId.isEmpty
        ? const <CropGeoValue>[]
        : values(index);
    ref
        .read(cropGeoListsProvider.notifier)
        .save(
          CropGeoLists(
            regions: regions,
            zones: zones,
            woredas: woredas,
            kebeles: kebeles,
          ),
        );
  }

  Future<ApiResult?> _geo(
    DaServicesApi api,
    String levelId, [
    String parent = '',
  ]) async {
    try {
      return await api.cropGeoLevels(levelId: levelId, parent: parent);
    } on Object {
      return null;
    }
  }

  List<String> _stages(AppLocalizations l10n) {
    if (widget.kind == ReportKind.crop) {
      return <String>[
        l10n.stagePlanning,
        l10n.stageCultivation,
        l10n.stageSowing,
        l10n.stageHarvesting,
      ];
    }
    return <String>[
      l10n.stageLivestockHolding,
      l10n.stageHerdComposition,
      l10n.stageHealthVaccination,
      l10n.stageFeedingWater,
      l10n.stageProductionSales,
    ];
  }

  Future<void> _openStage(List<String> stages, int index) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ReportStagePage(
          title: stages[index],
          intakeForm: widget.kind == ReportKind.crop ? _cropForms[index] : null,
          farmerId: widget.farmer.id,
          submissionId: widget.submissionId,
        ),
      ),
    );
    if (saved == true &&
        mounted &&
        index >= _current &&
        index < stages.length - 1) {
      setState(() => _current = index + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool crop = widget.kind == ReportKind.crop;
    final String title = crop ? l10n.cropFarmerEdit : l10n.livestockFarmerEdit;
    final List<String> stages = _stages(l10n);
    final ReportFarmer farmer = widget.farmer;
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: title,
            spoken: <String>[
              title,
              l10n.findFarmer,
              l10n.farmerAutoAssigned,
              farmer.name,
              l10n.fieldsAutofilled(farmer.name),
              l10n.fieldsAutofilledBody,
              if (crop) l10n.cropSownTab,
              if (crop) l10n.cropFarmerIdentity,
              if (crop) l10n.cropPlanningDetails,
              ...stages,
            ].join('. '),
          ),
          Expanded(
            child: crop
                ? CropFarmerEditView(
                    header: _header(l10n, farmer),
                    farmer: farmer,
                    submissionId: widget.submissionId,
                    regionId: widget.regionId,
                    zoneId: widget.zoneId,
                    woredaId: widget.woredaId,
                    plotId: widget.plotId,
                    plotArea: widget.plotArea,
                    plotSoil: widget.plotSoil,
                    plotOwnership: widget.plotOwnership,
                  )
                : _intake == null
                ? ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: <Widget>[
                      ..._header(l10n, farmer),
                      const SizedBox(height: 12),
                      ReportStageList(
                        titles: stages,
                        current: _current,
                        onTap: (int index) => _openStage(stages, index),
                      ),
                    ],
                  )
                : LivestockIntakeView(
                    form: _intake!,
                    header: _header(l10n, farmer),
                    farmerId: farmer.id,
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _header(AppLocalizations l10n, ReportFarmer farmer) {
    return <Widget>[
      DecoratedBox(
        decoration: reportCardDecoration(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.person_search_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.findFarmer,
                          style: AppText.listTitle.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.farmerAutoAssigned,
                          style: AppText.listSubtitle.copyWith(
                            fontSize: 13,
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
                  FarmerAvatar(initials: farmer.initials),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(farmer.name, style: AppText.listTitle),
                        const SizedBox(height: 2),
                        Text(
                          '${farmer.id} · ${farmer.place}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listSubtitle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlineAction(
                    label: l10n.changeAction,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.greenBackground,
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.info_outline,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.fieldsAutofilled(farmer.name),
                      style: AppText.listTitle.copyWith(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.fieldsAutofilledBody,
                      style: AppText.listSubtitle.copyWith(
                        color: AppColors.toggleOnEnd,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }
}
