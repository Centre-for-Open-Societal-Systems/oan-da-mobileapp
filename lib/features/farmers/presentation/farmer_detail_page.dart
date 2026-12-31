import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../data/farmer_detail_data.dart';
import 'farmer_detail_labels.dart';
import 'farmer_detail_widgets.dart';

/// Section opened from a farmer profile card.
enum FarmerProfileSection {
  holdings,
  crops,
  livestock,
  visits,
  documents,
  advisory,
}

/// Dedicated farmer-detail page for one profile section.
class FarmerProfileSectionPage extends ConsumerStatefulWidget {
  const FarmerProfileSectionPage({
    super.key,
    required this.section,
    required this.farmer,
    required this.name,
    required this.regId,
    required this.region,
    required this.woreda,
    required this.kebele,
    this.internalId = '',
    this.registryStatus = '',
  });

  final FarmerProfileSection section;
  final RegistryFarmer farmer;
  final String name;
  final String regId;
  final String region;
  final String woreda;
  final String kebele;

  /// `internal_record_id` from the farmer details call.
  final String internalId;
  final String registryStatus;

  @override
  ConsumerState<FarmerProfileSectionPage> createState() =>
      _FarmerProfileSectionPageState();
}

typedef _Document = ({FarmerDocument document, bool grievance});

class _FarmerProfileSectionPageState
    extends ConsumerState<FarmerProfileSectionPage> {
  FarmerHoldings _holdings = const FarmerHoldings();
  List<FarmerVisitRecord> _visits = const <FarmerVisitRecord>[];
  List<FarmerLivestockEntry> _livestock = const <FarmerLivestockEntry>[];
  List<CropDetailEntry> _crops = const <CropDetailEntry>[];
  List<_Document> _documents = const <_Document>[];
  List<FarmerAdvisoryItem> _advisory = const <FarmerAdvisoryItem>[];
  CropStageLoader? _stageLoader;
  final Map<String, CropStageData> _stages = <String, CropStageData>{};
  final Set<String> _stageLoading = <String>{};
  final Set<String> _stageFailed = <String>{};
  String _recordId = '';
  int _tab = 0;
  bool _loading = true;
  bool _failed = false;
  bool _partial = false;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _registryId => widget.regId.isNotEmpty
      ? widget.regId
      : widget.farmer.regId.isNotEmpty
      ? widget.farmer.regId
      : widget.farmer.farmerId;

  String get _detailsId {
    if (widget.internalId.isNotEmpty) {
      return widget.internalId;
    }
    return widget.farmer.farmerId.isNotEmpty
        ? widget.farmer.farmerId
        : _registryId;
  }

  void _retry() {
    setState(() {
      _loading = true;
      _failed = false;
      _partial = false;
      _offline = false;
      _tab = 0;
      _recordId = '';
      _stages.clear();
      _stageFailed.clear();
    });
    _load();
  }

  bool _broken(ApiResult result) =>
      !result.ok && result.status != ApiStatus.notFound;

  void _checkPair(List<ApiResult> results) {
    final int broken = results.where(_broken).length;
    _failed = broken == results.length;
    _partial = broken > 0 && !_failed;
  }

  Future<void> _load() async {
    try {
      final LocalAccount? account = await ref.read(accountStoreProvider).read();
      if (!mounted) {
        return;
      }
      if (account == null || account.token.isEmpty) {
        setState(() => _loading = false);
        return;
      }
      if (!await ref.read(connectivityPortProvider).isOnline) {
        _failed = true;
        _offline = true;
      } else if (mounted) {
        await _fetch(DaServicesApi(ref.read(apiClientProvider)));
      }
    } on Object {
      _failed = true;
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _fetch(DaServicesApi api) async {
    switch (widget.section) {
      case FarmerProfileSection.holdings:
        final ApiResult land = await api.farmerLandDetails(_detailsId);
        _failed = !land.ok;
        if (land.ok) {
          _holdings = farmerHoldingsFromResponse(land.json);
        }
      case FarmerProfileSection.crops:
        final List<ApiResult> crops = await Future.wait(<Future<ApiResult>>[
          api.farmerCrops(_registryId, source: 'submission'),
          api.farmerCrops(_registryId, source: 'register'),
        ]);
        _checkPair(crops);
        _crops = <CropDetailEntry>[
          for (final ApiResult result in crops)
            if (result.ok) ...cropDetailEntriesFromResponse(result.json),
        ];
        _stageLoader = CropStageLoader(api, _registryId, _crops);
        final List<CropDetailEntry> registers = _registers;
        _recordId = registers.isEmpty ? '' : registers.first.recordId;
      case FarmerProfileSection.livestock:
        final ApiResult livestock = await api.farmerLivestock(_registryId);
        _failed = _broken(livestock);
        if (livestock.ok) {
          _livestock = farmerLivestockFromResponse(livestock.json);
        }
      case FarmerProfileSection.visits:
        final ApiResult visits = await api.visits(
          farmerId: _registryId,
          limit: 50,
          start: 0,
        );
        _failed = _broken(visits);
        if (visits.ok) {
          _visits = farmerVisitsFromResponse(visits.json).visits;
        }
      case FarmerProfileSection.documents:
        final List<ApiResult> docs = await Future.wait(<Future<ApiResult>>[
          api.farmerDocuments(_registryId),
          api.farmerAttachments(_registryId),
        ]);
        _checkPair(docs);
        _documents = <_Document>[
          if (docs[0].ok)
            for (final FarmerDocument d in farmerDocumentsFromResponse(
              docs[0].json,
              fallbackKind: '',
            ))
              (document: d, grievance: true),
          if (docs[1].ok)
            for (final FarmerDocument d in farmerDocumentsFromResponse(
              docs[1].json,
              fallbackKind: '',
            ))
              (document: d, grievance: false),
        ];
      case FarmerProfileSection.advisory:
        final ApiResult advisory = await api.farmerAdvisory(_registryId);
        _failed = _broken(advisory);
        if (advisory.ok) {
          _advisory = farmerAdvisoryFromResponse(advisory.json);
        }
    }
  }

  String _title(AppLocalizations l10n) {
    return switch (widget.section) {
      FarmerProfileSection.holdings => l10n.farmerProfileHoldings,
      FarmerProfileSection.crops => l10n.farmerProfileCropSown,
      FarmerProfileSection.livestock => l10n.farmerProfileLivestock,
      FarmerProfileSection.visits => l10n.farmerProfileVisitHistory,
      FarmerProfileSection.documents => l10n.farmerProfileDocuments,
      FarmerProfileSection.advisory => l10n.farmerProfileAdvisory,
    };
  }

  List<String> _tabs(AppLocalizations l10n) {
    final String all = l10n.farmerProfileDocumentsAll;
    return switch (widget.section) {
      FarmerProfileSection.holdings => <String>[
        all,
        for (int i = 0; i < _holdings.plots.length; i++)
          _plotName(l10n, _holdings.plots[i].base, i),
      ],
      FarmerProfileSection.crops => <String>[
        l10n.farmerProfileCropSownTab,
        l10n.farmerProfilePlanning,
        l10n.farmerProfileCultivation,
        l10n.farmerProfileSowing,
        l10n.farmerProfileHarvest,
        l10n.farmerDetailProduction,
      ],
      FarmerProfileSection.livestock => <String>[
        l10n.farmerProfileTabFarmer,
        l10n.farmerProfileTabLivestock,
        l10n.farmerProfileTabHealth,
        l10n.farmerProfileTabBreeding,
        l10n.farmerProfileTabImports,
      ],
      FarmerProfileSection.visits => <String>[all, ..._visitStatuses],
      FarmerProfileSection.documents => <String>[
        '$all ${_documents.length}',
        '${l10n.farmerProfileVisitDocuments} ${_documentsIn(1).length}',
        '${l10n.farmerProfileGrievanceDocuments} ${_documentsIn(2).length}',
      ],
      FarmerProfileSection.advisory => <String>[
        all,
        l10n.farmerDetailAnswered,
        l10n.farmerDetailUnanswered,
      ],
    };
  }

  void _select(int index) {
    setState(() => _tab = index);
    if (widget.section == FarmerProfileSection.crops && index > 0) {
      _loadStage(CropStage.values[index - 1]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: _title(l10n), showReadScreen: false),
          if (_loading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_failed)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: <Widget>[
                  FarmerDetailMessage(
                    icon: _offline ? Icons.wifi_off : Icons.error_outline,
                    title: l10n.farmerDetailLoadError,
                    body: _offline ? l10n.farmerDetailOffline : '',
                    onRetry: _retry,
                  ),
                ],
              ),
            )
          else ...<Widget>[
            FarmerDetailTabs(labels: _tabs(l10n), index: _tab, onTap: _select),
            Expanded(
              child: ListView(
                key: ValueKey<String>('farmer-detail-$_tab'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: <Widget>[
                  if (_partial)
                    FarmerDetailMessage(
                      title: l10n.farmerDetailPartialError,
                      onRetry: _retry,
                    ),
                  ...switch (widget.section) {
                    FarmerProfileSection.holdings => _holdingsView(l10n),
                    FarmerProfileSection.crops => _cropsView(l10n),
                    FarmerProfileSection.livestock => _livestockView(l10n),
                    FarmerProfileSection.visits => _history(l10n),
                    FarmerProfileSection.documents => _documentsView(l10n),
                    FarmerProfileSection.advisory => _advisoryView(l10n),
                  },
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Holdings.

  List<Widget> _holdingsView(AppLocalizations l10n) {
    final FarmerHoldings h = _holdings;
    if (h.isEmpty) {
      return <Widget>[FarmerDetailMessage(title: l10n.farmerProfileNoPlots)];
    }
    String area(double? value) =>
        value == null ? '' : l10n.farmerProfileLandValue(formatHectares(value));
    return <Widget>[
      if (_tab == 0)
        FarmerDetailCard(
          title: l10n.farmerDetailHoldingsSummary,
          rows: <DetailRow>[
            _row(
              l10n.farmerProfileTotalPlots,
              '${h.totalPlots ?? h.plots.length}',
            ),
            _row(l10n.farmerProfileTotalLand, area(h.totalArea)),
            ..._present(<DetailRow>[
              _row(l10n.farmerDetailOwnedArea, area(h.ownedArea)),
              _row(l10n.farmerDetailRentedArea, area(h.rentedArea)),
              _row(l10n.farmerDetailSharedArea, area(h.sharedArea)),
              _row(l10n.farmerDetailFarmingType, _pretty(h.farmingType)),
              _row(l10n.consentShareLand, _pretty(h.ownership)),
            ]),
          ],
        ),
      for (int i = 0; i < h.plots.length; i++)
        if (_tab == 0 || _tab == i + 1) _plotCard(l10n, h.plots[i], i),
    ];
  }

  Widget _plotCard(AppLocalizations l10n, HoldingPlot plot, int index) {
    final bool? certificate = plot.certificate;
    return FarmerDetailCard(
      title: _plotName(l10n, plot.base, index),
      rows: <DetailRow>[
        ..._present(<DetailRow>[_row(l10n.cropLandId, plot.landId)]),
        _row(l10n.farmerProfileLandUse, _pretty(plot.base.landUse)),
        _row(l10n.farmerProfileArea, _areaLabel(l10n, plot.base.area)),
        _row(l10n.farmerProfileSoil, _pretty(plot.base.soil)),
        _row(l10n.farmerProfileKebele, plot.base.kebele),
        ..._present(<DetailRow>[
          _row(l10n.farmerDetailOtherKebele, plot.otherKebele),
        ]),
        _row(l10n.farmerProfileOwnership, _pretty(plot.base.ownership)),
        ..._present(<DetailRow>[
          _row(l10n.farmerDetailFarmingType, _pretty(plot.farmingType)),
          _row(l10n.farmerDetailAcquisition, _pretty(plot.acquisition)),
          _row(l10n.farmerDetailAcquiredOn, _when(plot.acquiredOn)),
          _row(
            l10n.farmerDetailCertificate,
            certificate == null
                ? ''
                : certificate
                ? l10n.cropYes
                : l10n.cropNo,
          ),
        ]),
        _row(
          l10n.farmerDetailGps,
          plot.gps.isEmpty ? l10n.farmerDetailNotRecorded : plot.gps,
        ),
        ..._present(<DetailRow>[
          _row(l10n.farmerDetailPlusCode, plot.plusCode),
          _row(l10n.farmerDetailNrlaisStatus, _pretty(plot.nrlaisStatus)),
          _row(l10n.farmerDetailNrlaisChecked, _when(plot.nrlaisCheckedAt)),
          _row(l10n.farmerProfileStatus, _pretty(plot.status)),
          _row(l10n.farmerDetailRemark, plot.remark),
        ]),
      ],
    );
  }

  // Crops.

  List<CropDetailEntry> get _registers =>
      _crops.where((CropDetailEntry e) => e.isRegister).toList();

  String _stageKey(CropStage stage) => '$_recordId|${stage.name}';

  Future<void> _loadStage(CropStage stage) async {
    final CropStageLoader? loader = _stageLoader;
    final String key = _stageKey(stage);
    if (loader == null ||
        _crops.isEmpty ||
        _stages.containsKey(key) ||
        _stageLoading.contains(key)) {
      return;
    }
    setState(() {
      _stageLoading.add(key);
      _stageFailed.remove(key);
    });
    CropStageData? data;
    try {
      data = await loader.load(stage, _recordId);
    } on Object {
      data = null;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _stageLoading.remove(key);
      if (data == null) {
        _stageFailed.add(key);
      } else {
        _stages[key] = data;
      }
    });
  }

  /// A value from the selected register record, the other crop rows, or a
  /// loaded stage.
  String _cropValue(String field) {
    final List<CropDetailEntry> order = <CropDetailEntry>[
      for (final CropDetailEntry e in _registers)
        if (e.recordId == _recordId) e,
      ...cropSubmissions(_crops),
      for (final CropDetailEntry e in _crops)
        if (e.submissionId.isEmpty && !e.isRegister) e,
    ];
    for (final CropDetailEntry e in order) {
      final String value = e.field(field);
      if (value.isNotEmpty) {
        return value;
      }
    }
    for (final CropStage stage in CropStage.values) {
      final String value = _stages[_stageKey(stage)]?.identity[field] ?? '';
      if (value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  List<Widget> _cropsView(AppLocalizations l10n) {
    if (_tab > 0) {
      return _stageView(l10n, CropStage.values[_tab - 1]);
    }
    String place = <String>[
      for (final String level in const <String>[
        'region_name',
        'zone_name',
        'woreda_name',
        'kebele_name',
      ])
        _cropValue(level),
    ].where((String part) => part.isNotEmpty).join(' · ');
    if (place.isEmpty) {
      place = _cropValue('place');
    }
    final List<CropDetailEntry> registers = _registers;
    final List<FarmerDetailCard> farmer = <FarmerDetailCard>[
      FarmerDetailCard(
        title: l10n.farmerProfileIdentity,
        rows: <DetailRow>[
          _row(l10n.farmerProfileFarmerId, widget.regId),
          _row(l10n.farmerProfileFarmerName, widget.name),
          _row(l10n.farmerProfileFayda, _cropValue('fayda_fan_id')),
          _row(l10n.farmerProfileCropYear, _cropValue('crop_year')),
          _row(
            l10n.farmerProfileSeason,
            _season(_cropValue('production_season')),
          ),
        ],
      ),
      FarmerDetailCard(
        title: l10n.farmerProfileAddress,
        rows: <DetailRow>[
          _row(l10n.farmerProfileHierarchy, place),
          _row(l10n.farmerProfileLatitude, _cropValue('latitude')),
          _row(l10n.farmerProfileLongitude, _cropValue('longitude')),
        ],
      ),
    ];
    return <Widget>[
      ...farmer,
      if (_crops.isEmpty &&
          farmer.every((FarmerDetailCard c) => _present(c.rows).isEmpty))
        FarmerDetailMessage(title: l10n.farmerProfileNoCrops),
      if (registers.length > 1) _hint(l10n.farmerDetailCropSelectHint),
      for (final CropDetailEntry e in registers)
        FarmerDetailCard(
          title: e.name.isEmpty ? l10n.farmerDetailCropRecord : e.name,
          badge: registers.length > 1 && e.recordId == _recordId
              ? l10n.beneficiariesSelected
              : '',
          rows: <DetailRow>[
            _row(l10n.farmerDetailCropSownId, e.reference),
            _row(l10n.farmerProfileStatus, _pretty(e.status)),
            _row(l10n.regionField, e.field('region_name')),
            _row(l10n.farmerProfileZone, e.field('zone_name')),
            _row(l10n.farmerProfileWoreda, e.field('woreda_name')),
            _row(l10n.farmerProfileKebele, e.field('kebele_name')),
            _row(l10n.farmerDetailCreatedBy, e.createdBy),
            _row(l10n.farmerDetailCreatedAt, _when(e.createdAt)),
            _row(l10n.farmerDetailApprovedBy, e.approvedBy),
            _row(l10n.farmerDetailUpdatedAt, _when(e.updatedAt)),
          ],
          footer: e.recordId == _recordId
              ? null
              : AppButton.secondary(
                  label: l10n.farmerDetailSelectRecord,
                  onPressed: () => setState(() => _recordId = e.recordId),
                ),
        ),
    ];
  }

  List<Widget> _stageView(AppLocalizations l10n, CropStage stage) {
    final String key = _stageKey(stage);
    final CropStageData? data = _stages[key];
    final String tab = _tabs(l10n)[_tab];
    final List<DetailRow> summary = stage != CropStage.production
        ? const <DetailRow>[]
        : <DetailRow>[
            _row(l10n.farmerDetailProductionId, _cropValue('production_id')),
            _row(
              l10n.farmerProfileSeason,
              _season(_cropValue('production_season')),
            ),
            _row(
              l10n.farmerProfileFarmerId,
              _or(_cropValue('farmer_id'), _registryId),
            ),
            _row(l10n.farmerProfileFayda, _cropValue('fayda_fan_id')),
            _row(l10n.farmerDetailFaydaFin, _cropValue('fayda_fin')),
            _row(
              l10n.farmerDetailRegistryStatus,
              _pretty(_or(widget.registryStatus, widget.farmer.status)),
            ),
          ];
    return <Widget>[
      if (summary.isNotEmpty)
        FarmerDetailCard(
          title: l10n.farmerDetailProductionSummary,
          rows: summary,
        ),
      if (_stageLoading.contains(key))
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        )
      else if (_stageFailed.contains(key))
        FarmerDetailMessage(
          icon: Icons.error_outline,
          title: l10n.farmerDetailLoadError,
          onRetry: () => _loadStage(stage),
        )
      else if (data == null || data.sections.isEmpty) ...<Widget>[
        if (_present(summary).isEmpty)
          FarmerDetailMessage(
            title: l10n.farmerProfileNoRecords,
            body: l10n.farmerDetailNoStage,
          ),
      ] else
        for (final CropStageSection section in data.sections)
          if (stage == CropStage.planning && section.rows.length > 1)
            FarmerDetailRecords(
              key: ValueKey<String>('$key|${section.id}'),
              title: _stageTitle(l10n, section, tab),
              records: <({String title, List<DetailRow> rows})>[
                for (int i = 0; i < section.rows.length; i++)
                  (
                    title: <String>[
                      '${l10n.farmerDetailRecord} ${i + 1}',
                      for (final DetailRow f in section.summary(i))
                        '${f.label == 'Created at' ? l10n.farmerDetailCreatedAt : f.label} ${_value(l10n, f.value)}',
                    ].join(' · '),
                    rows: <DetailRow>[
                      for (final DetailRow row in section.rows[i])
                        _row(row.label, _value(l10n, row.value)),
                    ],
                  ),
              ],
            )
          else
            for (int i = 0; i < section.rows.length; i++)
              FarmerDetailCard(
                title: _numbered(
                  _stageTitle(l10n, section, tab),
                  i,
                  section.rows.length,
                ),
                rows: <DetailRow>[
                  for (final DetailRow row in section.rows[i])
                    _row(row.label, _value(l10n, row.value)),
                ],
              ),
    ];
  }

  String _stageTitle(
    AppLocalizations l10n,
    CropStageSection section,
    String fallback,
  ) {
    return switch (section.id) {
      'cropsown_planning_details_section_01' => l10n.farmerDetailStagePlanning,
      'cropsown_cluster_details_section_01' => l10n.farmerDetailStageCluster,
      'cropsown_cultivation_details_section_01' =>
        l10n.farmerDetailStageCultivation,
      'cropsown_cultivation_cluster_details_section_01' =>
        l10n.farmerDetailStageCultivationCluster,
      'cropsown_sowing_details_section_01' => l10n.farmerDetailStageSowing,
      'cropsown_infestation_details_section_01' =>
        l10n.farmerDetailStageInfestation,
      'cropsown_harvest_details_section_01' => l10n.farmerDetailStageHarvest,
      _ => _or(section.title, fallback),
    };
  }

  // Livestock.

  List<Widget> _livestockView(AppLocalizations l10n) {
    final FarmerLivestockEntry? entry = _livestock.isEmpty
        ? null
        : _livestock.first;
    final bool showsFarmer =
        _tab == 0 &&
        <String>[
          widget.name,
          widget.regId,
          widget.region,
          widget.woreda,
          widget.kebele,
        ].any((String value) => value.isNotEmpty);
    return <Widget>[
      if (entry == null && !showsFarmer)
        FarmerDetailMessage(
          title: l10n.farmerProfileNoLivestockTitle,
          body: l10n.farmerProfileNoLivestockBody(
            _or(widget.regId, widget.name),
          ),
        ),
      ...switch (_tab) {
        1 => <Widget>[
          ..._livestockGroup(
            l10n,
            l10n.farmerProfileLivestock,
            entry?.animals,
            other: entry?.retagging,
          ),
          if (entry != null && entry.retagging.isNotEmpty)
            for (final FarmerLivestockRecord r in entry.retagging)
              _livestockCard(
                l10n,
                r.title.replaceFirst(
                  'Ear Tag Replacement',
                  l10n.farmerDetailLsEarTagReplacement,
                ),
                r,
              )
          else
            _unavailable(l10n, 'Ear Tag Replacement', <String>[
              for (final (String _, String label) in livestockRetaggingFields)
                label,
            ]),
        ],
        2 => <Widget>[
          ..._livestockGroup(
            l10n,
            l10n.farmerDetailLsHealthEventDetails,
            entry?.health,
            other: entry?.vaccinations,
          ),
          ..._livestockGroup(
            l10n,
            l10n.farmerDetailLsVaccinationDetails,
            entry?.vaccinations,
            other: entry?.health,
          ),
        ],
        3 => <Widget>[
          ..._livestockGroup(
            l10n,
            l10n.farmerDetailLsBreedingDetails,
            entry?.breeding,
            other: entry?.vital,
          ),
          ..._livestockGroup(
            l10n,
            l10n.farmerDetailLsVitalEventDetails,
            entry?.vital,
            other: entry?.breeding,
          ),
        ],
        4 => <Widget>[
          _unavailable(l10n, 'Import Batch Details', _livestockImportFields),
          _unavailable(l10n, 'Audit Log Details', _livestockAuditFields),
        ],
        _ => <Widget>[
          FarmerDetailCard(
            title: l10n.farmerProfileLivestockRecord,
            rows: <DetailRow>[
              _row(l10n.farmerProfileFarmerName, widget.name),
              _row(l10n.farmerProfileFarmerId, widget.regId),
              _row(l10n.farmerProfileFayda, entry?.fayda ?? ''),
              _row(
                entry?.isRecord == true
                    ? l10n.farmerDetailLivestockId
                    : l10n.farmerProfileLivestockId,
                entry?.id ?? '',
              ),
              _row(
                l10n.farmerProfileStatus,
                _or(entry?.status ?? '', l10n.farmerProfileNoRecords),
              ),
              _row(l10n.farmerProfileHeadCount, '${entry?.headCount ?? 0}'),
            ],
          ),
          FarmerDetailCard(
            title: l10n.farmerProfileSurveyPersonnel,
            rows: <DetailRow>[
              _row(l10n.farmerProfileDaName, entry?.daName ?? ''),
              _row(l10n.farmerProfileDaMobile, entry?.daMobile ?? ''),
              _row(l10n.farmerProfileSupervisor, entry?.supervisor ?? ''),
              _row(
                l10n.farmerProfileSupervisorMobile,
                entry?.supervisorMobile ?? '',
              ),
            ],
          ),
          FarmerDetailCard(
            title: l10n.farmerProfileLocation,
            rows: <DetailRow>[
              _row(
                l10n.farmerProfileLocation,
                _or(entry?.region ?? '', widget.region),
              ),
              _row(l10n.farmerProfileZone, entry?.zone ?? ''),
              _row(
                l10n.farmerProfileWoreda,
                _or(entry?.woreda ?? '', widget.woreda),
              ),
              _row(
                l10n.farmerProfileKebele,
                _or(entry?.kebele ?? '', widget.kebele),
              ),
              _row(l10n.farmerProfileLatitude, entry?.latitude ?? ''),
              _row(l10n.farmerProfileLongitude, entry?.longitude ?? ''),
            ],
          ),
        ],
      },
    ];
  }

  List<Widget> _livestockGroup(
    AppLocalizations l10n,
    String title,
    List<FarmerLivestockRecord>? records, {
    List<FarmerLivestockRecord>? other,
  }) {
    final List<FarmerLivestockRecord> rows =
        records ?? const <FarmerLivestockRecord>[];
    if (rows.isEmpty) {
      if (other != null && other.isNotEmpty) {
        return const <Widget>[];
      }
      return <Widget>[
        FarmerDetailCard(title: title, note: l10n.farmerProfileNoRecords),
      ];
    }
    const Set<String> unnamed = <String>{
      'Livestock',
      'Health event',
      'Vaccination',
      'breeding',
      'vital',
    };
    return <Widget>[
      for (int i = 0; i < rows.length; i++)
        _livestockCard(
          l10n,
          _numbered(
            unnamed.contains(rows[i].title)
                ? title
                : '$title · ${rows[i].title}',
            i,
            rows.length,
          ),
          rows[i],
        ),
    ];
  }

  Widget _livestockCard(
    AppLocalizations l10n,
    String title,
    FarmerLivestockRecord record,
  ) {
    return FarmerDetailCard(
      title: title,
      rows: <DetailRow>[
        for (final DetailRow f in record.fields)
          _row(livestockLabel(l10n, f.label), _value(l10n, f.value)),
      ],
    );
  }

  Widget _unavailable(AppLocalizations l10n, String title, List<String> rows) {
    return FarmerDetailCard(
      title: livestockLabel(l10n, title),
      note: l10n.farmerProfileImportsUnavailable,
      rows: <DetailRow>[
        for (final String label in rows) _row(livestockLabel(l10n, label), ''),
      ],
    );
  }

  // Visits.

  List<String> get _visitStatuses => <String>{
    for (final FarmerVisitRecord v in _visits)
      if (v.status.isNotEmpty) v.status,
  }.toList();

  List<Widget> _history(AppLocalizations l10n) {
    if (_visits.isEmpty) {
      return <Widget>[FarmerDetailMessage(title: l10n.farmerProfileNoVisits)];
    }
    final String status = _tab == 0 ? '' : _visitStatuses[_tab - 1];
    return <Widget>[
      for (final FarmerVisitRecord v in _visits)
        if (status.isEmpty || v.status == status) _visitCard(l10n, v),
    ];
  }

  Widget _visitCard(AppLocalizations l10n, FarmerVisitRecord visit) {
    final RegistrySchedule when = registrySchedule(visit.scheduledAt);
    return FarmerDetailCard(
      title: _or(visit.title, l10n.farmerProfileVisitHistoryTitle),
      rows: <DetailRow>[
        ..._present(<DetailRow>[
          _row(l10n.visitIdLabel, visit.id),
          _row(l10n.fieldPurpose, visit.purpose),
        ]),
        _row(l10n.farmerDetailOutcome, visit.outcome),
        _row(l10n.visitNextDate, when.date),
        _row(l10n.visitTime, when.time),
      ],
    );
  }

  // Documents.

  List<_Document> _documentsIn(int tab) => <_Document>[
    for (final _Document d in _documents)
      if (tab == 0 || d.grievance == (tab == 2)) d,
  ];

  List<Widget> _documentsView(AppLocalizations l10n) {
    final List<_Document> shown = _documentsIn(_tab);
    return <Widget>[
      _hint(l10n.farmerProfileDocumentsBody),
      if (shown.isEmpty)
        FarmerDetailMessage(title: l10n.farmerProfileNoDocuments),
      for (final _Document d in shown)
        FarmerDetailCard(
          title: d.document.name,
          rows: <DetailRow>[
            ..._present(<DetailRow>[
              _row(l10n.grievanceFieldType, _pretty(d.document.kind)),
            ]),
            _row(
              l10n.broadcastSource,
              d.grievance
                  ? l10n.farmerDetailSourceGrievance
                  : l10n.farmerDetailSourceVisit,
            ),
            _row(l10n.cropReference, d.document.reference),
            _row(l10n.farmerDetailCapturedOn, _when(d.document.when)),
          ],
        ),
    ];
  }

  // Advisory.

  List<Widget> _advisoryView(AppLocalizations l10n) {
    if (_advisory.isEmpty) {
      return <Widget>[
        FarmerDetailMessage(
          icon: Icons.add_card_outlined,
          title: l10n.farmerProfileNoAdvisoryTitle,
          body: l10n.farmerProfileNoAdvisoryBody,
        ),
      ];
    }
    final List<Widget> cards = <Widget>[
      for (int i = 0; i < _advisory.length; i++)
        if (_tab == 0 || _advisory[i].answer.isNotEmpty == (_tab == 1))
          FarmerDetailCard(
            title: '${l10n.visitAdvisoryQuestion} ${i + 1}',
            stacked: true,
            rows: <DetailRow>[
              _row(l10n.visitAdvisoryQuestion, _advisory[i].question),
              _row(
                l10n.visitAdvisoryAnswer,
                _or(_advisory[i].answer, l10n.farmerDetailNoAnswer),
              ),
              ..._present(<DetailRow>[
                _row(l10n.farmerDetailAskedOn, _when(_advisory[i].askedAt)),
                if (_advisory[i].updatedAt != _advisory[i].askedAt)
                  _row(
                    l10n.farmerDetailUpdatedOn,
                    _when(_advisory[i].updatedAt),
                  ),
              ]),
            ],
          ),
    ];
    return cards.isEmpty
        ? <Widget>[FarmerDetailMessage(title: l10n.farmerProfileNoRecords)]
        : cards;
  }

  Widget _hint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: AppText.listSubtitle.copyWith(fontSize: 13)),
    );
  }
}

DetailRow _row(String label, String value) => (label: label, value: value);

List<DetailRow> _present(List<DetailRow> rows) =>
    rows.where((DetailRow row) => row.value.isNotEmpty).toList();

String _or(String value, String fallback) => value.isEmpty ? fallback : value;

String _numbered(String title, int index, int count) =>
    count > 1 ? '$title (${index + 1}/$count)' : title;

String _when(String raw) {
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) {
    return registrySchedule(raw).date;
  }
  return RegExp(r'^\d{4}-\d{2}-\d{2}[ T]').hasMatch(raw)
      ? registryDateTime(raw)
      : raw;
}

String _value(AppLocalizations l10n, String raw) => switch (raw) {
  'Yes' => l10n.cropYes,
  'No' => l10n.cropNo,
  _ => raw,
};

String _season(String raw) =>
    _pretty(raw.startsWith('SEASON_') ? raw.substring(7) : raw);

final RegExp _plotUuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

String _plotName(AppLocalizations l10n, FarmerPlot plot, int index) {
  final String number = '${l10n.farmerProfilePlot} ${index + 1}';
  if (plot.plot.isEmpty || _plotUuid.hasMatch(plot.plot)) {
    return number;
  }
  return '$number: ${plot.plot}';
}

String _pretty(String raw) {
  if (raw.isEmpty) {
    return raw;
  }
  var text = raw;
  if (text.startsWith('SF_')) {
    text = text.substring(3);
  }
  final bool lower = RegExp(r'^[a-z]+$').hasMatch(text);
  if (!lower && !text.contains('_') && text != text.toUpperCase()) {
    return text;
  }
  return text
      .split('_')
      .where((String part) => part.isNotEmpty)
      .map((String part) {
        final String word = part.toLowerCase();
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}

String _areaLabel(AppLocalizations l10n, String raw) {
  if (raw.isEmpty || raw.toLowerCase().contains('ha')) {
    return raw;
  }
  final double? value = double.tryParse(raw);
  return value == null
      ? raw
      : l10n.farmerProfileLandValue(formatHectares(value));
}

const List<String> _livestockImportFields = <String>[
  'Batch ID',
  'Source System',
  'Status',
  'File Name',
  'File Document',
  'Total Rows',
  'Succeeded',
  'Failed',
  'Conflicts',
  'Error / Conflict Log',
  'Processed By',
  'Processed On',
];

const List<String> _livestockAuditFields = <String>[
  'Related Model',
  'Related Record',
  'Action',
  'User',
  'User Role',
  'Changes',
  'Timestamp',
  'IP Address',
  'Session ID',
];
