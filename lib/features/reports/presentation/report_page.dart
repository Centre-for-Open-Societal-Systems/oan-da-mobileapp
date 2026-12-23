import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_field_style.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/search_clear_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../auth/presentation/session_expired_dialog.dart';
import '../../da/data/da_services.dart';
import '../domain/crop_geo.dart';
import '../domain/crop_intake.dart';
import '../domain/farmer_crops.dart';
import '../domain/livestock_search.dart';
import '../domain/report_farmer.dart';
import 'farmer_edit_page.dart';
import 'report_widgets.dart';

/// Crop or livestock report start. Search fills the farmer from the registry.
class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key, required this.kind});

  final ReportKind kind;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  final TextEditingController _id = TextEditingController();
  ReportFarmer? _farmer;
  List<FarmerCrop> _crops = const <FarmerCrop>[];
  String _regionId = '';
  String _zoneId = '';
  String _woredaId = '';
  String _plotId = '';
  String _plotArea = '';
  String _plotSoil = '';
  String _plotOwnership = '';
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  void _search(AppLocalizations l10n) {
    final String raw = _id.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _farmer = null;
        _crops = const <FarmerCrop>[];
        _regionId = '';
        _zoneId = '';
        _woredaId = '';
        _plotId = '';
        _plotArea = '';
        _plotSoil = '';
        _plotOwnership = '';
        _error = l10n.farmerIdRequired;
        _busy = false;
      });
      return;
    }
    if (widget.kind == ReportKind.crop) {
      _searchCrops(l10n, raw);
      return;
    }
    _searchLivestock(l10n, raw);
  }

  void _showLocal(AppLocalizations l10n, String raw) {
    final ReportFarmer? farmer = findReportFarmer(raw);
    setState(() {
      _farmer = farmer;
      _crops = const <FarmerCrop>[];
      _regionId = '';
      _zoneId = '';
      _woredaId = '';
      _plotId = '';
      _plotArea = '';
      _plotSoil = '';
      _plotOwnership = '';
      _error = farmer == null ? l10n.farmerNotFound : null;
      _busy = false;
    });
    ref.read(livestockPrefillProvider.notifier).clear();
  }

  Future<void> _searchCrops(AppLocalizations l10n, String raw) async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        _showLocal(l10n, raw);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final String token = account?.token ?? '';
    if (token.isEmpty || accessTokenExpired(token)) {
      setState(() {
        _farmer = null;
        _crops = const <FarmerCrop>[];
        _regionId = '';
        _zoneId = '';
        _woredaId = '';
        _plotId = '';
        _plotArea = '';
        _plotSoil = '';
        _plotOwnership = '';
        _error = l10n.authSessionExpired;
        _busy = false;
      });
      SessionPrompt.show();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    ApiResult? farmersResult;
    try {
      farmersResult = await api.farmersAll(searchText: raw, pageSize: 20);
    } on Object {
      farmersResult = null;
    }
    if (!mounted) {
      return;
    }
    if (farmersResult != null &&
        !farmersResult.ok &&
        farmersResult.status == ApiStatus.unauthorized) {
      setState(() {
        _farmer = null;
        _crops = const <FarmerCrop>[];
        _regionId = '';
        _zoneId = '';
        _woredaId = '';
        _plotId = '';
        _plotArea = '';
        _plotSoil = '';
        _plotOwnership = '';
        _error = l10n.authSessionExpired;
        _busy = false;
      });
      SessionPrompt.show();
      return;
    }
    final RegistryFarmer? registry = farmersResult != null && farmersResult.ok
        ? _matchFarmer(farmersFromResponse(farmersResult.json), raw)
        : null;
    if (registry == null) {
      _showLocal(l10n, raw);
      return;
    }
    final String farmerId = registry.regId.isNotEmpty ? registry.regId : raw;
    final List<ApiResult?> loaded = await Future.wait<ApiResult?>(
      <Future<ApiResult?>>[
        _load(() => api.farmerPlots(farmerId)),
        _load(() => api.farmerCrops(farmerId, source: 'submission')),
        _load(() => api.cropIntakeForm(form: 'cultivation')),
        _load(() => api.cropIntakeForm(form: 'sowing')),
        _load(() => api.cropIntakeForm(form: 'harvesting')),
      ],
    );
    if (!mounted) {
      return;
    }
    final List<FarmerPlot> plots = loaded[0] != null && loaded[0]!.ok
        ? farmerPlotsFromResponse(loaded[0]!.json)
        : const <FarmerPlot>[];
    final FarmerPlot? plot = plots.isEmpty ? null : plots.first;
    final ApiResult? cropsResult = loaded[1];
    final FarmerCropList? list = cropsResult != null && cropsResult.ok
        ? farmerCropListFromResponse(cropsResult.json)
        : null;
    final List<FarmerCrop> crops = list?.crops ?? const <FarmerCrop>[];
    final List<ApiResult?> details = await Future.wait<ApiResult?>(
      <Future<ApiResult?>>[
        for (final FarmerCrop crop in crops)
          if (crop.submissionId.isNotEmpty)
            _load(
              () => api.farmerCrops(farmerId, submissionId: crop.submissionId),
            ),
      ],
    );
    String regionId = '';
    String zoneId = '';
    String woredaId = '';
    for (final ApiResult? detail in details) {
      if (detail == null || !detail.ok) {
        continue;
      }
      final CropFieldValues values = cropValuesFromResponse(detail.json);
      final String region = values.value('', 'region');
      final String zone = values.value('', 'zone');
      final String woreda = values.value('', 'woreda');
      if (region.isEmpty && zone.isEmpty && woreda.isEmpty) {
        continue;
      }
      regionId = region;
      zoneId = zone;
      woredaId = woreda;
      break;
    }
    if (!mounted) {
      return;
    }
    final String fayda = crops
        .map((FarmerCrop crop) => crop.faydaId)
        .firstWhere((String id) => id.isNotEmpty, orElse: () => '');
    final String cropPlace = farmerCropPlace(crops);
    final String registryPlace = <String>[
      registry.kebele,
      registry.woreda,
      registry.region,
    ].where((String part) => part.isNotEmpty).join(' · ');
    setState(() {
      _farmer = ReportFarmer(
        id: farmerId,
        name: registry.name.isEmpty ? farmerId : registry.name,
        place: <String>[
          fayda,
          registryPlace.isNotEmpty ? registryPlace : cropPlace,
        ].where((String part) => part.isNotEmpty).join(' · '),
      );
      _crops = crops;
      _regionId = regionId;
      _zoneId = zoneId;
      _woredaId = woredaId;
      _plotId = plot?.plot ?? '';
      _plotArea = plot?.area ?? '';
      _plotSoil = plot?.soil ?? '';
      _plotOwnership = plot?.ownership ?? '';
      _error = null;
      _busy = false;
    });
  }

  String _submissionId() {
    for (final FarmerCrop crop in _crops) {
      if (crop.submissionId.isNotEmpty) {
        return crop.submissionId;
      }
    }
    return '';
  }

  Future<void> _searchLivestock(AppLocalizations l10n, String raw) async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        _showLocal(l10n, raw);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final String token = account?.token ?? '';
    if (token.isEmpty || accessTokenExpired(token)) {
      setState(() {
        _farmer = null;
        _crops = const <FarmerCrop>[];
        _regionId = '';
        _zoneId = '';
        _woredaId = '';
        _error = l10n.authSessionExpired;
        _busy = false;
      });
      SessionPrompt.show();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    final ApiResult? livestock = await _load(() => api.farmerLivestock(raw));
    if (!mounted) {
      return;
    }
    if (livestock != null &&
        !livestock.ok &&
        livestock.status == ApiStatus.unauthorized) {
      setState(() {
        _farmer = null;
        _crops = const <FarmerCrop>[];
        _regionId = '';
        _zoneId = '';
        _woredaId = '';
        _error = l10n.authSessionExpired;
        _busy = false;
      });
      SessionPrompt.show();
      return;
    }
    final LivestockSearch? found = livestock != null && livestock.ok
        ? livestockSearchFromResponse(livestock.json, raw)
        : null;
    if (found == null) {
      _showLocal(l10n, raw);
      return;
    }
    final List<ApiResult?> places = await Future.wait<ApiResult?>(
      <Future<ApiResult?>>[
        if (found.regionId.isNotEmpty)
          _load(
            () => api.livestockGeoLevels(levelId: 'l2', parent: found.regionId),
          ),
        if (found.zoneId.isNotEmpty)
          _load(
            () => api.livestockGeoLevels(levelId: 'l3', parent: found.zoneId),
          ),
        if (found.woredaId.isNotEmpty)
          _load(
            () => api.livestockGeoLevels(levelId: 'l4', parent: found.woredaId),
          ),
      ],
    );
    if (!mounted) {
      return;
    }
    List<CropGeoValue> values(int index) {
      if (index >= places.length) {
        return const <CropGeoValue>[];
      }
      final ApiResult? result = places[index];
      if (result == null || !result.ok) {
        return const <CropGeoValue>[];
      }
      return cropGeoValuesFromResponse(result.json);
    }

    var index = 0;
    final List<CropGeoValue> zones = found.regionId.isEmpty
        ? const <CropGeoValue>[]
        : values(index++);
    final List<CropGeoValue> woredas = found.zoneId.isEmpty
        ? const <CropGeoValue>[]
        : values(index++);
    final List<CropGeoValue> kebeles = found.woredaId.isEmpty
        ? const <CropGeoValue>[]
        : values(index);
    ref
        .read(livestockGeoListsProvider.notifier)
        .save(CropGeoLists(zones: zones, woredas: woredas, kebeles: kebeles));
    ref.read(livestockPrefillProvider.notifier).save(found.values);
    setState(() {
      _farmer = ReportFarmer(
        id: found.farmerId,
        name: found.name,
        place: found.place,
      );
      _crops = const <FarmerCrop>[];
      _regionId = found.regionId;
      _zoneId = found.zoneId;
      _woredaId = found.woredaId;
      _plotId = '';
      _plotArea = '';
      _plotSoil = '';
      _plotOwnership = '';
      _error = null;
      _busy = false;
    });
  }

  Future<ApiResult?> _load(Future<ApiResult> Function() call) async {
    try {
      return await call();
    } on Object {
      return null;
    }
  }

  RegistryFarmer? _matchFarmer(List<RegistryFarmer> farmers, String raw) {
    final String query = raw.trim().toUpperCase();
    if (query.isEmpty) {
      return null;
    }
    for (final RegistryFarmer farmer in farmers) {
      if (farmer.regId.toUpperCase() == query ||
          farmer.farmerId.toUpperCase() == query) {
        return farmer;
      }
    }
    return farmers.isEmpty ? null : farmers.first;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool crop = widget.kind == ReportKind.crop;
    final String title = crop
        ? l10n.cropReportTitle
        : l10n.livestockReportTitle;
    final String heading = crop
        ? l10n.submitCropReportTitle
        : l10n.submitLivestockReportTitle;
    final String intro = crop
        ? l10n.cropReportIntro
        : l10n.livestockReportIntro;
    if (crop) {
      ref.watch(cropPlanningIntakeProvider);
    }
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(
            title: title,
            spoken: <String>[
              title,
              heading,
              intro,
              l10n.findFarmer,
              l10n.farmerIdLabel,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                _IntroCard(
                  icon: crop ? Icons.grass_outlined : Icons.pets_outlined,
                  title: heading,
                  body: intro,
                ),
                const SizedBox(height: 12),
                _FindCard(
                  title: l10n.findFarmer,
                  hint: l10n.findFarmerHint,
                  label: l10n.farmerIdLabel,
                  fieldHint: l10n.farmerIdHint,
                  searchLabel: l10n.searchAction,
                  controller: _id,
                  error: _error,
                  busy: _busy,
                  onSearch: () => _search(l10n),
                ),
                if (_farmer != null) ...<Widget>[
                  const SizedBox(height: 12),
                  _FarmerResult(
                    farmer: _farmer!,
                    action: l10n.editAction,
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FarmerEditPage(
                            kind: widget.kind,
                            farmer: _farmer!,
                            submissionId: _submissionId(),
                            regionId: _regionId,
                            zoneId: _zoneId,
                            woredaId: _woredaId,
                            plotId: _plotId,
                            plotArea: _plotArea,
                            plotSoil: _plotSoil,
                            plotOwnership: _plotOwnership,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.greenBackground,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: SizedBox.square(
                dimension: 42,
                child: Center(
                  child: Icon(icon, color: AppColors.primary, size: 22),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppText.listTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    body,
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
      ),
    );
  }
}

class _FindCard extends StatelessWidget {
  const _FindCard({
    required this.title,
    required this.hint,
    required this.label,
    required this.fieldHint,
    required this.searchLabel,
    required this.controller,
    required this.error,
    required this.busy,
    required this.onSearch,
  });

  final String title;
  final String hint;
  final String label;
  final String fieldHint;
  final String searchLabel;
  final TextEditingController controller;
  final String? error;
  final bool busy;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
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
                        title,
                        style: AppText.listTitle.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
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
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.buttonBorder,
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                text: label.toUpperCase(),
                style: AppText.meta,
                children: const <InlineSpan>[
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.priceDown),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (BuildContext context, Widget? _) {
                      final bool filled = AppFieldStyle.hasText(
                        controller.text,
                      );
                      return TextField(
                        controller: controller,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => onSearch(),
                        style: AppFieldStyle.textStyle(filled),
                        decoration: AppFieldStyle.decoration(
                          filled: filled,
                          hintText: fieldHint,
                          suffixIcon: SearchClearButton(controller: controller),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Semantics(
                  button: true,
                  label: searchLabel,
                  child: GestureDetector(
                    onTap: onSearch,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: Text(
                          searchLabel,
                          style: AppText.listTitle.copyWith(
                            color: AppColors.onFilled,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (busy) ...<Widget>[
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ],
            if (error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                error!,
                style: AppText.listSubtitle.copyWith(
                  color: AppColors.priceDown,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FarmerResult extends StatelessWidget {
  const _FarmerResult({
    required this.farmer,
    required this.action,
    required this.onAction,
  });

  final ReportFarmer farmer;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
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
            OutlineAction(label: action, onTap: onAction),
          ],
        ),
      ),
    );
  }
}
