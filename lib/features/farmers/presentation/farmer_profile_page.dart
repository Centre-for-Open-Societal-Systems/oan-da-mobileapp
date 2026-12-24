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
import '../../grievances/presentation/da_raise_grievance_page.dart';
import '../../reports/domain/farmer_crops.dart';
import '../../visits/presentation/plan_visit_page.dart';
import 'farmer_services_page.dart';

/// Registry profile opened from a beneficiary row.
class FarmerProfilePage extends ConsumerStatefulWidget {
  const FarmerProfilePage({
    super.key,
    required this.farmer,
    this.profile,
    this.plots,
    this.pendingUpdates,
    this.photoUrl,
    this.prefetched = false,
  });

  final RegistryFarmer farmer;
  final FarmerRegistryProfile? profile;
  final List<FarmerPlot>? plots;
  final int? pendingUpdates;
  final String? photoUrl;

  /// Profile, update status, photo, and plots were already loaded.
  final bool prefetched;

  @override
  ConsumerState<FarmerProfilePage> createState() => _FarmerProfilePageState();
}

class _FarmerProfilePageState extends ConsumerState<FarmerProfilePage> {
  FarmerRegistryProfile? _profile;
  List<FarmerPlot> _plots = const <FarmerPlot>[];
  List<FarmerVisitRecord> _visits = const <FarmerVisitRecord>[];
  List<FarmerLivestockEntry> _livestock = const <FarmerLivestockEntry>[];
  List<FarmerCrop> _cropRows = const <FarmerCrop>[];
  List<FarmerDocument> _documents = const <FarmerDocument>[];
  List<FarmerAdvisoryItem> _advisoryItems = const <FarmerAdvisoryItem>[];
  int _visitTotal = 0;
  int _pending = 0;
  String _photoUrl = '';
  int _tab = -1;
  int _cropTab = 0;
  int _livestockTab = 0;

  @override
  void initState() {
    super.initState();
    if (widget.prefetched) {
      _profile = widget.profile;
      _plots = widget.plots ?? const <FarmerPlot>[];
      _pending = widget.pendingUpdates ?? 0;
      _photoUrl = widget.photoUrl ?? '';
    }
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    final String registryId = widget.farmer.regId.isNotEmpty
        ? widget.farmer.regId
        : widget.farmer.farmerId;
    final String profileId = widget.farmer.farmerId.isNotEmpty
        ? widget.farmer.farmerId
        : registryId;
    if (registryId.isEmpty) {
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = widget.prefetched
          ? await Future.wait(<Future<ApiResult>>[
              api.farmerVisitsAll(registryId),
              api.farmerLivestock(registryId),
            ])
          : await Future.wait(<Future<ApiResult>>[
              api.farmerProfile(profileId),
              api.farmerPlots(registryId),
              api.farmerVisitsAll(registryId),
              api.farmerUpdateStatus(registryId),
              api.farmerLivestock(registryId),
            ]);
      if (!mounted) {
        return;
      }
      setState(() {
        if (widget.prefetched) {
          if (results[0].ok) {
            final FarmerVisitPage page = farmerVisitsFromResponse(
              results[0].json,
            );
            _visits = page.visits;
            _visitTotal = page.total;
          }
          if (results[1].ok) {
            _livestock = farmerLivestockFromResponse(results[1].json);
          }
          return;
        }
        if (results[0].ok) {
          _profile = farmerProfileFromResponse(results[0].json);
        }
        if (results[1].ok) {
          _plots = farmerPlotsFromResponse(results[1].json);
        }
        if (results[2].ok) {
          final FarmerVisitPage page = farmerVisitsFromResponse(
            results[2].json,
          );
          _visits = page.visits;
          _visitTotal = page.total;
        }
        if (results[3].ok) {
          _pending = farmerPendingUpdatesFromResponse(results[3].json);
        }
        if (results[4].ok) {
          _livestock = farmerLivestockFromResponse(results[4].json);
        }
      });
      await _loadProfileExtras(api, registryId);
    } on Object {
      return;
    }
  }

  Future<void> _loadProfileExtras(DaServicesApi api, String registryId) async {
    try {
      final List<ApiResult> extras = await Future.wait(<Future<ApiResult>>[
        api.farmerCrops(registryId, source: 'submission'),
        api.farmerCrops(registryId, source: 'register'),
        api.farmerDocuments(registryId),
        api.farmerAttachments(registryId),
        api.farmerAdvisory(registryId),
      ]);
      if (!mounted) {
        return;
      }
      final List<FarmerCrop> submitted = extras[0].ok
          ? farmerCropsFromResponse(extras[0].json)
          : const <FarmerCrop>[];
      final List<FarmerCrop> registered = extras[1].ok
          ? farmerCropsFromResponse(extras[1].json)
          : const <FarmerCrop>[];
      final List<FarmerDocument> documents = <FarmerDocument>[
        if (extras[2].ok) ...farmerDocumentsFromResponse(extras[2].json),
        if (extras[3].ok)
          ...farmerDocumentsFromResponse(extras[3].json, fallbackKind: 'Visit'),
      ];
      setState(() {
        _cropRows = submitted.isNotEmpty ? submitted : registered;
        _documents = documents;
        if (extras[4].ok) {
          _advisoryItems = farmerAdvisoryFromResponse(extras[4].json);
        }
      });
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FarmerRegistryProfile? profile = _profile;
    final String name = profile != null && profile.name.isNotEmpty
        ? profile.name
        : widget.farmer.name;
    final String place = profile?.place.isNotEmpty == true
        ? profile!.place
        : <String>[
            widget.farmer.woreda,
            widget.farmer.region,
          ].where((String part) => part.isNotEmpty).join(', ');
    final String phone = profile != null && profile.phoneLabel.isNotEmpty
        ? profile.phoneLabel
        : displayFarmerPhone(widget.farmer.phone);
    final String email = profile != null && profile.email.isNotEmpty
        ? profile.email
        : l10n.farmerProfileEmailNa;
    final String regId = profile != null && profile.regId.isNotEmpty
        ? profile.regId
        : widget.farmer.regId;
    final String kebele = profile != null && profile.kebele.isNotEmpty
        ? profile.kebele
        : widget.farmer.kebele;
    final String woreda = profile?.woreda.isNotEmpty == true
        ? profile!.woreda
        : widget.farmer.woreda;
    final String region = profile?.region.isNotEmpty == true
        ? profile!.region
        : widget.farmer.region;
    final String lastVisit = profile != null && profile.lastVisitDate.isNotEmpty
        ? grievanceDateLabel(profile.lastVisitDate)
        : l10n.farmerProfileDash;
    final bool active = profile?.active ?? true;
    final String status = active
        ? l10n.farmerProfileActive
        : profile!.verificationState;
    final FarmerLivestockEntry? livestock = _livestock.isEmpty
        ? null
        : _livestock.first;
    final int heads = _livestock.fold<int>(
      0,
      (int sum, FarmerLivestockEntry entry) => sum + entry.headCount,
    );
    final String livestockId = livestock?.id ?? '';
    final String livestockStatus = _livestock.isEmpty
        ? l10n.farmerProfileNoRecords
        : (livestock?.status.isNotEmpty == true
              ? livestock!.status
              : l10n.farmerProfileNoRecords);

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.farmerProfileBar, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('farmer-profile-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _Avatar(
                            initials: widget.farmer.initials,
                            photoUrl: _photoUrl,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: AppText.listTitle.copyWith(
                                          fontSize: 16,
                                          height: 1.25,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _Pill(
                                      label: status,
                                      color: AppColors.primary,
                                      fill: AppColors.greenBackground,
                                      icon: Icons.check_circle,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _Pill(
                                  label: l10n.farmerProfileSource,
                                  color: const Color(0xFF1D4ED8),
                                  fill: const Color(0xFFEFF6FF),
                                  dot: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (place.isNotEmpty)
                        _Meta(icon: Icons.place_outlined, label: place),
                      if (phone.isNotEmpty)
                        _Meta(icon: Icons.phone_outlined, label: phone),
                      _Meta(icon: Icons.mail_outline, label: email),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _TileGrid(
                  columns: 3,
                  children: <Widget>[
                    _Action(
                      icon: Icons.event_available_outlined,
                      title: l10n.planVisit,
                      body: l10n.farmerProfilePlanVisitBody,
                      onTap: () => _open(const PlanVisitPage()),
                    ),
                    _Action(
                      icon: Icons.work_outline,
                      title: l10n.farmerProfileServices,
                      body: l10n.farmerProfileServicesBody,
                      onTap: () => _open(
                        FarmerServicesPage(
                          name: name,
                          farmerId: regId.isNotEmpty
                              ? regId
                              : widget.farmer.farmerId,
                          place: place,
                          phone: phone,
                          email: email == l10n.farmerProfileEmailNa
                              ? ''
                              : email,
                          woreda: woreda,
                          kebele: kebele,
                          photoUrl: _photoUrl,
                          initials: widget.farmer.initials,
                          landSize:
                              profile == null || profile.totalLandArea <= 0
                              ? ''
                              : formatHectares(profile.totalLandArea),
                        ),
                      ),
                    ),
                    _Action(
                      icon: Icons.warning_amber_outlined,
                      title: l10n.grievanceRaise,
                      body: l10n.farmerProfileRaiseBody,
                      onTap: () => _open(const DaRaiseGrievancePage()),
                    ),
                  ],
                ),
                if (_pending > 0) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    l10n.farmerProfilePending(_pending),
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  ),
                ],
                const SizedBox(height: 12),
                _Stat(
                  label: l10n.farmerProfileTotalPlots,
                  value: '${_plots.length}',
                  color: AppColors.primary,
                  fill: AppColors.greenBackground,
                  icon: Icons.grid_view_rounded,
                ),
                const SizedBox(height: 10),
                _Stat(
                  label: l10n.farmerProfileTotalLand,
                  value: l10n.farmerProfileLandValue(
                    formatHectares(profile?.totalLandArea ?? 0),
                  ),
                  color: const Color(0xFF2563EB),
                  fill: const Color(0xFFEFF6FF),
                  icon: Icons.crop_free,
                ),
                const SizedBox(height: 10),
                _Stat(
                  label: l10n.farmerProfileVisits,
                  value: '$_visitTotal',
                  color: const Color(0xFF7C3AED),
                  fill: const Color(0xFFF5F3FF),
                  icon: Icons.event_available_outlined,
                ),
                const SizedBox(height: 10),
                _Stat(
                  label: l10n.farmerProfileLastVisit,
                  value: lastVisit,
                  color: const Color(0xFFDC2626),
                  fill: const Color(0xFFFEF2F2),
                  icon: Icons.calendar_month_outlined,
                ),
                const SizedBox(height: 12),
                _TileGrid(
                  columns: 2,
                  children: <Widget>[
                    for (final (int index, String label) in <(int, String)>[
                      (0, l10n.farmerProfileHoldings),
                      (1, l10n.farmerProfileCropSown),
                      (2, l10n.farmerProfileLivestock),
                      (3, l10n.farmerProfileVisitHistory),
                      (4, l10n.farmerProfileDocuments),
                      (5, l10n.farmerProfileAdvisory),
                    ])
                      _SectionLink(
                        label: label,
                        selected: _tab == index,
                        onTap: () => setState(() => _tab = index),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_tab == 0) _holdings(l10n),
                if (_tab == 1) _crops(l10n, regId, name),
                if (_tab == 2)
                  _livestockView(
                    l10n,
                    regId: regId,
                    name: name,
                    region: livestock?.region.isNotEmpty == true
                        ? livestock!.region
                        : region,
                    woreda: livestock?.woreda.isNotEmpty == true
                        ? livestock!.woreda
                        : woreda,
                    kebele: livestock?.kebele.isNotEmpty == true
                        ? livestock!.kebele
                        : kebele,
                    livestockId: livestockId,
                    livestockStatus: livestockStatus,
                    heads: heads,
                    entry: livestock,
                  ),
                if (_tab == 3) _history(l10n),
                if (_tab == 4) _documentsView(l10n),
                if (_tab == 5) _advisory(l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget _holdings(AppLocalizations l10n) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.farmerProfileHoldingsTitle, style: AppText.section),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final String label in <String>[
                  l10n.farmerProfilePlot,
                  l10n.farmerProfileLandUse,
                  l10n.farmerProfileArea,
                  l10n.farmerProfileSoil,
                  l10n.farmerProfileKebele,
                  l10n.farmerProfileOwnership,
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      label,
                      style: AppText.listSubtitle.copyWith(fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_plots.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  l10n.farmerProfileNoPlots,
                  textAlign: TextAlign.center,
                  style: AppText.listTitle.copyWith(fontSize: 15),
                ),
              ),
            )
          else
            for (var index = 0; index < _plots.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _line(
                      l10n.farmerProfilePlot,
                      _plotName(l10n, _plots[index], index),
                    ),
                    _line(
                      l10n.farmerProfileLandUse,
                      _dash(l10n, _pretty(_plots[index].landUse)),
                    ),
                    _line(
                      l10n.farmerProfileArea,
                      _areaLabel(l10n, _plots[index].area),
                    ),
                    _line(
                      l10n.farmerProfileSoil,
                      _dash(l10n, _pretty(_plots[index].soil)),
                    ),
                    _line(
                      l10n.farmerProfileKebele,
                      _dash(l10n, _plots[index].kebele),
                    ),
                    _line(
                      l10n.farmerProfileOwnership,
                      _dash(l10n, _pretty(_plots[index].ownership)),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _crops(AppLocalizations l10n, String regId, String name) {
    final FarmerCrop? crop = _cropRows.isEmpty ? null : _cropRows.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Tabs(
          labels: <String>[
            l10n.farmerProfileCropSownTab,
            l10n.farmerProfilePlanning,
            l10n.farmerProfileCultivation,
            l10n.farmerProfileSowing,
            l10n.farmerProfileHarvest,
          ],
          index: _cropTab,
          onTap: (int index) => setState(() => _cropTab = index),
        ),
        const SizedBox(height: 12),
        if (_cropTab != 0)
          _emptyNote(l10n.farmerProfileNoRecords)
        else ...<Widget>[
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.farmerProfileIdentity, style: AppText.section),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileFarmerId,
                  _dash(l10n, regId),
                  l10n.farmerProfileFarmerName,
                  _dash(l10n, name),
                ),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileFayda,
                  _dash(l10n, crop?.faydaId ?? ''),
                  l10n.farmerProfileCropYear,
                  _dash(l10n, crop?.year ?? ''),
                ),
                const SizedBox(height: 14),
                _field(l10n.farmerProfileSeason, l10n.farmerProfileDash),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.farmerProfileAddress, style: AppText.section),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileHierarchy,
                  _dash(l10n, crop?.place ?? ''),
                  l10n.farmerProfileLatitude,
                  l10n.farmerProfileDash,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_cropRows.isEmpty)
            _emptyNote(l10n.farmerProfileNoCrops)
          else
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final FarmerCrop item in _cropRows) ...<Widget>[
                    Text(
                      item.reference.isEmpty
                          ? item.submissionId
                          : item.reference,
                      style: AppText.listTitle.copyWith(fontSize: 15),
                    ),
                    if (item.status.isNotEmpty ||
                        item.approvalStatus.isNotEmpty)
                      Text(
                        item.status.isNotEmpty
                            ? item.status
                            : item.approvalStatus,
                        style: AppText.listSubtitle.copyWith(fontSize: 13),
                      ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _livestockView(
    AppLocalizations l10n, {
    required String regId,
    required String name,
    required String region,
    required String woreda,
    required String kebele,
    required String livestockId,
    required String livestockStatus,
    required int heads,
    FarmerLivestockEntry? entry,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (_livestock.isEmpty)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.farmerProfileNoLivestockTitle,
                    style: AppText.listTitle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.farmerProfileNoLivestockBody(
                      regId.isEmpty ? name : regId,
                    ),
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 13,
                      color: const Color(0xFF1D4ED8),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        _Tabs(
          labels: <String>[
            l10n.farmerProfileTabFarmer,
            l10n.farmerProfileTabLivestock,
            l10n.farmerProfileTabHealth,
            l10n.farmerProfileTabBreeding,
          ],
          index: _livestockTab,
          onTap: (int index) => setState(() => _livestockTab = index),
        ),
        const SizedBox(height: 12),
        if (_livestockTab != 0)
          _livestockRecords(l10n, entry)
        else ...<Widget>[
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.farmerProfileLivestockRecord, style: AppText.section),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileTabFarmer,
                  _dash(l10n, name),
                  l10n.farmerProfileFarmerId,
                  _dash(l10n, regId),
                ),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileFayda,
                  _dash(l10n, entry?.fayda ?? ''),
                  l10n.farmerProfileFarmerName,
                  _dash(l10n, name),
                ),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileLivestockId,
                  _dash(l10n, livestockId),
                  l10n.farmerProfileStatus,
                  _dash(l10n, livestockStatus),
                ),
                const SizedBox(height: 14),
                _field(l10n.farmerProfileHeadCount, '$heads'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.farmerProfileSurveyPersonnel, style: AppText.section),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileDaName,
                  _dash(l10n, entry?.daName ?? ''),
                  l10n.farmerProfileDaMobile,
                  _dash(l10n, entry?.daMobile ?? ''),
                ),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileSupervisor,
                  _dash(l10n, entry?.supervisor ?? ''),
                  l10n.farmerProfileSupervisorMobile,
                  _dash(l10n, entry?.supervisorMobile ?? ''),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.farmerProfileLocation, style: AppText.section),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileLocation,
                  _dash(l10n, region),
                  l10n.farmerProfileZone,
                  _dash(l10n, entry?.zone ?? ''),
                ),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileWoreda,
                  _dash(l10n, woreda),
                  l10n.farmerProfileKebele,
                  _dash(l10n, kebele),
                ),
                const SizedBox(height: 14),
                _pair(
                  l10n.farmerProfileLatitude,
                  _dash(l10n, entry?.latitude ?? ''),
                  l10n.farmerProfileLongitude,
                  _dash(l10n, entry?.longitude ?? ''),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _livestockRecords(AppLocalizations l10n, FarmerLivestockEntry? entry) {
    final List<FarmerLivestockRecord> rows = switch (_livestockTab) {
      1 => entry?.animals ?? const <FarmerLivestockRecord>[],
      2 => <FarmerLivestockRecord>[...?entry?.health, ...?entry?.vaccinations],
      _ => <FarmerLivestockRecord>[...?entry?.breeding, ...?entry?.vital],
    };
    if (rows.isEmpty) {
      return _emptyNote(l10n.farmerProfileNoRecords);
    }
    return Column(
      children: <Widget>[
        for (final FarmerLivestockRecord row in rows) ...<Widget>[
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(row.title, style: AppText.section),
                const SizedBox(height: 12),
                for (final ({String label, String value}) field in row.fields)
                  _line(field.label, field.value),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _documentsView(AppLocalizations l10n) {
    if (_documents.isEmpty) {
      return _emptyNote(l10n.farmerProfileNoDocuments);
    }
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final FarmerDocument document in _documents)
            _line(
              document.kind,
              document.when.isEmpty
                  ? document.name
                  : '${document.name} · ${document.when}',
            ),
        ],
      ),
    );
  }

  Widget _history(AppLocalizations l10n) {
    if (_visits.isEmpty) {
      return _emptyNote(l10n.farmerProfileNoRecords);
    }
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.farmerProfileVisitHistoryTitle, style: AppText.section),
          const SizedBox(height: 12),
          for (final FarmerVisitRecord visit in _visits)
            _VisitRow(visit: visit),
        ],
      ),
    );
  }

  Widget _advisory(AppLocalizations l10n) {
    if (_advisoryItems.isNotEmpty) {
      return _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final FarmerAdvisoryItem item in _advisoryItems) ...<Widget>[
              Text(
                item.question,
                style: AppText.listTitle.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text(
                item.answer.isEmpty ? l10n.farmerProfileDash : item.answer,
                style: AppText.listSubtitle.copyWith(
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
    }
    return _Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: <Widget>[
            const Icon(
              Icons.add_card_outlined,
              color: AppColors.toggleOff,
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.farmerProfileNoAdvisoryTitle,
              textAlign: TextAlign.center,
              style: AppText.listTitle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.farmerProfileNoAdvisoryBody,
              textAlign: TextAlign.center,
              style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyNote(String message) {
    return _Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.listSubtitle.copyWith(fontSize: 14),
          ),
        ),
      ),
    );
  }

  String _dash(AppLocalizations l10n, String value) {
    return value.isEmpty ? l10n.farmerProfileDash : value;
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text('$label: $value', style: AppText.listSubtitle),
    );
  }

  Widget _pair(
    String leftLabel,
    String leftValue,
    String rightLabel,
    String rightValue,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: _field(leftLabel, leftValue)),
        const SizedBox(width: 12),
        Expanded(child: _field(rightLabel, rightValue)),
      ],
    );
  }

  Widget _field(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: AppText.listSubtitle.copyWith(fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(value, style: AppText.listTitle.copyWith(fontSize: 15)),
      ],
    );
  }
}

class _VisitRow extends StatelessWidget {
  const _VisitRow({required this.visit});

  final FarmerVisitRecord visit;

  @override
  Widget build(BuildContext context) {
    final RegistrySchedule when = registrySchedule(visit.scheduledAt);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: 10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  visit.title,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
                if (visit.outcome.isNotEmpty)
                  Text(
                    visit.outcome,
                    style: AppText.listSubtitle.copyWith(fontSize: 13),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                when.date,
                style: AppText.listSubtitle.copyWith(fontSize: 12),
              ),
              if (when.time.isNotEmpty)
                Text(
                  when.time,
                  style: AppText.listSubtitle.copyWith(fontSize: 12),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.labels, required this.index, required this.onTap});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onTap(i),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppColors.greenBackground
                        : AppColors.surface,
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    border: Border(
                      bottom: BorderSide(
                        color: i == index
                            ? AppColors.primary
                            : AppColors.buttonBorder,
                        width: i == index ? 2 : 1,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      labels[i],
                      style: AppText.listTitle.copyWith(
                        fontSize: 13,
                        color: i == index
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (var start = 0; start < children.length; start += columns) {
      final int end = start + columns > children.length
          ? children.length
          : start + columns;
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: start == 0 ? 0 : 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var index = start; index < end; index++) ...<Widget>[
                if (index != start) const SizedBox(width: 10),
                Expanded(child: children[index]),
              ],
              for (var pad = end - start; pad < columns; pad++) ...<Widget>[
                const SizedBox(width: 10),
                const Expanded(child: SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _SectionLink extends StatelessWidget {
  const _SectionLink({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTone.card,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.buttonBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.listTitle.copyWith(fontSize: 14),
                ),
              ),
              Icon(Icons.chevron_right, color: AppTone.muted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
    required this.fill,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final Color fill;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: color, child: const SizedBox(width: 4)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              label,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              value,
                              style: AppText.listTitle.copyWith(fontSize: 22),
                            ),
                          ],
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: fill,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(10),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(icon, color: color, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.title,
    required this.body,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTone.card,
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
          child: Column(
            children: <Widget>[
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.greenBackground,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.listTitle.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    required this.fill,
    this.icon,
    this.dot = false,
  });

  final String label;
  final Color color;
  final Color fill;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: color),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: icon == null && !dot
            ? Text(
                label,
                style: AppText.listSubtitle.copyWith(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (dot)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 7),
                    )
                  else
                    Icon(icon, color: color, size: 14),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.listSubtitle.copyWith(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: AppColors.body),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.photoUrl});

  final String initials;
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    final Widget letters = DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 52,
        child: Center(
          child: Text(
            initials,
            style: AppText.listTitle.copyWith(
              color: AppColors.onFilled,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
    if (photoUrl.isEmpty) {
      return letters;
    }
    return ClipOval(
      child: Image.network(
        photoUrl,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
          return letters;
        },
      ),
    );
  }
}

final RegExp _plotUuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

String _plotName(AppLocalizations l10n, FarmerPlot plot, int index) {
  if (plot.plot.isEmpty || _plotUuid.hasMatch(plot.plot)) {
    return '${l10n.farmerProfilePlot} ${index + 1}';
  }
  return plot.plot;
}

String _pretty(String raw) {
  if (raw.isEmpty) {
    return raw;
  }
  var text = raw;
  if (text.startsWith('SF_')) {
    text = text.substring(3);
  }
  if (!text.contains('_') && text != text.toUpperCase()) {
    return text;
  }
  return text
      .split('_')
      .where((String part) => part.isNotEmpty)
      .map((String part) {
        final String lower = part.toLowerCase();
        return '${lower[0].toUpperCase()}${lower.substring(1)}';
      })
      .join(' ');
}

String _areaLabel(AppLocalizations l10n, String raw) {
  if (raw.isEmpty) {
    return l10n.farmerProfileDash;
  }
  if (raw.toLowerCase().contains('ha')) {
    return raw;
  }
  final double? value = double.tryParse(raw);
  if (value == null) {
    return raw;
  }
  return l10n.farmerProfileLandValue(formatHectares(value));
}
