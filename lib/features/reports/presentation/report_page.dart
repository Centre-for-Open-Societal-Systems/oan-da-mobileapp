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
import '../domain/registry_intake_error.dart';
import '../domain/report_farmer.dart';
import 'crop_farmer_pick_page.dart';
import 'crop_registry_intake_page.dart';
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
  RegistryFarmer? _registryFarmer;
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
  bool _cropFormsReady = false;
  List<CropSownForm> _cropForms = const <CropSownForm>[];
  String _selectedFormLabel = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadIntakeForms();
      }
    });
  }

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _loadIntakeForms() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _cropFormsReady = true);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final String token = account?.token ?? '';
    if (token.isEmpty || accessTokenExpired(token)) {
      if (mounted) {
        setState(() {
          _cropFormsReady = true;
          _error = l10n.authSessionExpired;
        });
        SessionPrompt.show();
      }
      return;
    }
    final String formName = widget.kind == ReportKind.crop
        ? 'cropsown'
        : 'livestock';
    final ApiResult? listed = await _load(
      () =>
          DaServicesApi(ref.read(apiClientProvider))
              .intakeForms(formName: formName),
    );
    if (!mounted) {
      return;
    }
    if (listed != null &&
        !listed.ok &&
        listed.status == ApiStatus.unauthorized) {
      setState(() {
        _cropFormsReady = true;
        _error = l10n.authSessionExpired;
      });
      SessionPrompt.show();
      return;
    }
    final List<CropSownForm> forms = listed != null && listed.ok
        ? cropSownFormsFromResponse(listed.json)
        : const <CropSownForm>[];
    setState(() {
      _cropForms = forms;
      _cropFormsReady = true;
      if (listed != null && !listed.ok && listed.statusCode != 0) {
        _error = describeRegistryIntakeError(listed);
      } else if (listed == null || !listed.ok || forms.isEmpty) {
        _error = widget.kind == ReportKind.crop
            ? l10n.cropFormsUnavailable
            : l10n.livestockFormsUnavailable;
      }
    });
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
    if (widget.kind == ReportKind.crop || widget.kind == ReportKind.livestock) {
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

  Future<void> _pickCropFarmer(AppLocalizations l10n) async {
    if (_busy) {
      return;
    }
    final RegistryFarmer? chosen = await Navigator.of(context)
        .push<RegistryFarmer>(
          MaterialPageRoute<RegistryFarmer>(
            builder: (_) => const CropFarmerPickPage(),
          ),
        );
    if (chosen == null || !mounted) {
      return;
    }
    _loadChosenCropFarmer(chosen);
  }

  void _loadChosenCropFarmer(RegistryFarmer registry) {
    final String farmerId = registry.regId.isNotEmpty
        ? registry.regId
        : registry.farmerId;
    final String place = <String>[
      registry.kebele,
      registry.woreda,
      registry.region,
    ].where((String part) => part.isNotEmpty).join(' · ');
    setState(() {
      _registryFarmer = registry;
      _farmer = ReportFarmer(
        id: farmerId,
        name: registry.name.isEmpty ? farmerId : registry.name,
        place: place,
      );
      _crops = const <FarmerCrop>[];
      _regionId = '';
      _zoneId = '';
      _woredaId = '';
      _plotId = '';
      _plotArea = '';
      _plotSoil = '';
      _plotOwnership = '';
      _selectedFormLabel = '';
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

  Future<void> _openLivestockForm() async {
    if (_cropForms.isEmpty) {
      return;
    }
    await _openCropForm(_cropForms.first);
  }

  Future<void> _openCropForm(CropSownForm form) async {
    final RegistryFarmer? farmer = _registryFarmer;
    if (farmer == null) {
      return;
    }
    setState(() => _selectedFormLabel = form.label);
    final String? result = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => CropRegistryIntakePage(
          form: form,
          farmer: farmer,
          formName: widget.kind == ReportKind.livestock
              ? 'livestock'
              : 'cropsown',
          finalizeOnConfirm: widget.kind == ReportKind.livestock,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    if (result == 'startOver') {
      setState(() {
        _registryFarmer = null;
        _farmer = null;
        _selectedFormLabel = '';
      });
    }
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
    final bool registrySurvey = crop || widget.kind == ReportKind.livestock;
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
              if (registrySurvey) l10n.cropFarmerLabel else l10n.farmerIdLabel,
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
                if (registrySurvey)
                  _CropFarmerCard(
                    title: l10n.findFarmer,
                    hint: crop
                        ? l10n.findFarmerHint
                        : l10n.livestockFindFarmerHint,
                    label: l10n.cropFarmerLabel,
                    fieldHint: _farmer?.name ?? l10n.cropSelectFarmer,
                    selected: _farmer != null,
                    error: _error,
                    busy: _busy || !_cropFormsReady,
                    onSelect: () => _pickCropFarmer(l10n),
                  )
                else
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
                  if (crop)
                    _CropFormCard(
                      farmer: _farmer!,
                      hint: l10n.cropSelectForm,
                      value: _selectedFormLabel,
                      forms: _cropForms,
                      onSelect: _openCropForm,
                    )
                  else if (widget.kind == ReportKind.livestock)
                    _LivestockContinueCard(
                      farmer: _farmer!,
                      enabled: _cropForms.isNotEmpty && !_busy,
                      onContinue: _openLivestockForm,
                    )
                  else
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

class _CropFarmerCard extends StatelessWidget {
  const _CropFarmerCard({
    required this.title,
    required this.hint,
    required this.label,
    required this.fieldHint,
    required this.selected,
    required this.error,
    required this.busy,
    required this.onSelect,
  });

  final String title;
  final String hint;
  final String label;
  final String fieldHint;
  final bool selected;
  final String? error;
  final bool busy;
  final VoidCallback onSelect;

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
                text: label,
                style: AppText.listTitle.copyWith(fontSize: 16),
                children: const <InlineSpan>[
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: AppColors.priceDown),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: fieldHint,
              child: GestureDetector(
                key: const Key('crop-select-farmer'),
                onTap: busy ? null : onSelect,
                behavior: HitTestBehavior.opaque,
                child: DecoratedBox(
                  decoration: AppFieldStyle.box(selected),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              fieldHint,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppFieldStyle.textStyle(selected),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: AppFieldStyle.caret,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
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

class _CropFormCard extends StatelessWidget {
  const _CropFormCard({
    required this.farmer,
    required this.hint,
    required this.value,
    required this.forms,
    required this.onSelect,
  });

  final ReportFarmer farmer;
  final String hint;
  final String value;
  final List<CropSownForm> forms;
  final ValueChanged<CropSownForm> onSelect;

  String get _initials {
    final List<String> parts = farmer.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '';
    }
    String letter(String word) => word.substring(0, 1).toUpperCase();
    if (parts.length == 1) {
      return letter(parts.first);
    }
    return '${letter(parts.first)}${letter(parts[1])}';
  }

  Future<void> _open(BuildContext context) async {
    if (forms.isEmpty) {
      return;
    }
    final RenderBox button = context.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final Offset origin = button.localToGlobal(Offset.zero, ancestor: overlay);
    final CropSownForm? chosen = await showMenu<CropSownForm>(
      context: context,
      position: RelativeRect.fromLTRB(
        origin.dx,
        origin.dy + button.size.height + 4,
        overlay.size.width - origin.dx - button.size.width,
        0,
      ),
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      items: <PopupMenuEntry<CropSownForm>>[
        for (final CropSownForm form in forms)
          PopupMenuItem<CropSownForm>(
            value: form,
            child: Text(
              form.label,
              style: AppText.listTitle.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
      ],
    );
    if (chosen != null) {
      onSelect(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool filled = value.trim().isNotEmpty;
    return DecoratedBox(
      decoration: reportCardDecoration(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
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
                    _initials,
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
                    farmer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listTitle.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    farmer.id,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 148,
              child: Builder(
                builder: (BuildContext fieldContext) {
                  return Semantics(
                    button: true,
                    label: filled ? value : hint,
                    child: GestureDetector(
                      key: const Key('crop-select-form'),
                      onTap: () => _open(fieldContext),
                      behavior: HitTestBehavior.opaque,
                      child: DecoratedBox(
                        decoration: AppFieldStyle.box(filled),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    filled ? value : hint,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFieldStyle.textStyle(filled),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppFieldStyle.caret,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LivestockContinueCard extends StatelessWidget {
  const _LivestockContinueCard({
    required this.farmer,
    required this.enabled,
    required this.onContinue,
  });

  final ReportFarmer farmer;
  final bool enabled;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                    farmer.id,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.listSubtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('livestock-continue'),
              onPressed: enabled ? onContinue : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onFilled,
              ),
              child: Text(l10n.continueAction),
            ),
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
