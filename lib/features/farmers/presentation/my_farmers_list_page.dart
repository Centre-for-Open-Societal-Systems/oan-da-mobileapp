import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../../core/widgets/list_shimmer.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../reports/domain/crop_geo.dart';
import '../../reports/presentation/report_fields.dart';
import '../../visits/presentation/plan_visit_page.dart';
import 'farmer_profile_page.dart';
import 'farmers_widgets.dart';

/// Approved farmers in the agent's scope.
class MyFarmersListPage extends ConsumerStatefulWidget {
  const MyFarmersListPage({super.key});

  @override
  ConsumerState<MyFarmersListPage> createState() => _MyFarmersListPageState();
}

class _MyFarmersListPageState extends ConsumerState<MyFarmersListPage> {
  final TextEditingController _search = TextEditingController();
  final Set<String> _selected = <String>{};
  final Set<String> _expanded = <String>{};
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  bool _loading = true;
  String? _openingId;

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
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      const int pageSize = 10;
      final ApiResult first = await api.farmers(
        searchText: '',
        page: 1,
        pageSize: pageSize,
      );
      if (!mounted) {
        return;
      }
      if (!first.ok) {
        setState(() => _loading = false);
        return;
      }
      final List<RegistryFarmer> farmers = farmersFromResponse(first.json);
      final int pages = farmersPageCountFromResponse(first.json);
      for (var page = 2; page <= pages && page <= 50; page++) {
        final ApiResult next = await api.farmers(
          searchText: '',
          page: page,
          pageSize: pageSize,
        );
        if (!mounted) {
          return;
        }
        if (!next.ok) {
          break;
        }
        farmers.addAll(farmersFromResponse(next.json));
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _farmers = farmers;
        _loading = false;
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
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
        children: <Widget>[
          LightAppBar(title: l10n.myFarmers, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('farmers-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                FarmerSearchBar(
                  controller: _search,
                  hint: l10n.farmersSearchHint,
                  onChanged: (_) => setState(() {}),
                  onDownload: () {},
                ),
                const SizedBox(height: 12),
                if (_selected.isEmpty)
                  _PlanButton(
                    label: l10n.farmersPlanGathering,
                    onTap: () => _planVisit(const <RegistryFarmer>[]),
                  )
                else
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _PlanButton(
                          label: l10n.farmersPlanGatheringCount(
                            _selected.length,
                          ),
                          onTap: () => _planVisit(<RegistryFarmer>[
                            for (final RegistryFarmer farmer in _farmers)
                              if (_selected.contains(_registryId(farmer)))
                                farmer,
                          ]),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PlanButton(
                          label: l10n.farmersAddModel(_selected.length),
                          filled: true,
                          onTap: _addModel,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                if (_loading)
                  const ListShimmer(key: Key('farmers-shimmer'), rows: 5)
                else if (shown.isEmpty)
                  _EmptyFarmers(l10n: l10n)
                else
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTone.card,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      border: Border.all(color: AppColors.buttonBorder),
                    ),
                    child: Column(
                      children: <Widget>[
                        for (var index = 0; index < shown.length; index++)
                          _FarmerTile(
                            farmer: shown[index],
                            divider: index > 0,
                            status: l10n.farmerProfileActive,
                            selected: _selected.contains(
                              _registryId(shown[index]),
                            ),
                            expanded: _expanded.contains(
                              _registryId(shown[index]),
                            ),
                            busy: _openingId == _registryId(shown[index]),
                            onSelected: () => setState(() {
                              final String id = _registryId(shown[index]);
                              if (_selected.contains(id)) {
                                _selected.remove(id);
                                _expanded.remove(id);
                              } else {
                                _selected.add(id);
                                _expanded.add(id);
                              }
                            }),
                            onExpand: () => setState(() {
                              final String id = _registryId(shown[index]);
                              if (_expanded.contains(id)) {
                                _expanded.remove(id);
                              } else {
                                _expanded.add(id);
                              }
                            }),
                            onTap: () => _open(shown[index]),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _open(RegistryFarmer farmer) async {
    if (_openingId != null) {
      return;
    }
    final String id = farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;
    setState(() => _openingId = id);
    FarmerRegistryProfile? profile;
    List<FarmerPlot>? plots;
    int? pending;
    String? photoUrl;
    var prefetched = false;
    try {
      final LocalAccount? account = await ref.read(accountStoreProvider).read();
      final bool online = await ref.read(connectivityPortProvider).isOnline;
      if (account != null &&
          account.token.isNotEmpty &&
          online &&
          id.isNotEmpty) {
        final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
        final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
          api.farmerProfile(id),
          api.farmerUpdateStatus(id),
          api.farmerPhoto(id),
          api.farmerPlots(id),
        ]);
        prefetched = true;
        if (results[0].ok) {
          profile = farmerProfileFromResponse(results[0].json);
        }
        if (results[1].ok) {
          pending = farmerPendingUpdatesFromResponse(results[1].json);
        }
        if (results[2].ok) {
          photoUrl = farmerPhotoUrlFromResponse(results[2].json);
        }
        if (results[3].ok) {
          plots = farmerPlotsFromResponse(results[3].json);
        }
      }
    } on Object {
      prefetched = false;
    }
    if (!mounted) {
      return;
    }
    setState(() => _openingId = null);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FarmerProfilePage(
          farmer: farmer,
          profile: profile,
          plots: plots,
          pendingUpdates: pending,
          photoUrl: photoUrl,
          prefetched: prefetched,
        ),
      ),
    );
  }

  void _planVisit(List<RegistryFarmer> chosen) {
    final List<RegistryFarmer> farmers = chosen.take(20).toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PlanVisitPage(loadFarmers: true, selectedFarmers: farmers),
      ),
    );
  }

  Future<void> _addModel() async {
    final List<RegistryFarmer> chosen = <RegistryFarmer>[
      for (final RegistryFarmer farmer in _farmers)
        if (_selected.contains(_registryId(farmer))) farmer,
    ];
    if (chosen.isEmpty) {
      return;
    }
    final bool? added = await showDialog<bool>(
      context: context,
      builder: (_) => _AddModelDialog(farmers: chosen),
    );
    if (added == true && mounted) {
      setState(_selected.clear);
    }
  }

  bool _matches(RegistryFarmer farmer, String query) {
    final String haystack = <String>[
      farmer.name,
      farmer.regId,
      farmer.farmerId,
      farmer.phone,
      farmer.kebele,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }
}

String _registryId(RegistryFarmer farmer) {
  return farmer.regId.isNotEmpty ? farmer.regId : farmer.farmerId;
}

class _PlanButton extends StatelessWidget {
  const _PlanButton({
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? AppColors.onFilled : AppColors.primary;
    return Material(
      color: filled ? AppColors.primary : AppColors.surface,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: AppColors.primary),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (!filled) ...<Widget>[
                    const Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: AppText.listTitle.copyWith(
                      color: foreground,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FarmerTile extends StatelessWidget {
  const _FarmerTile({
    required this.farmer,
    required this.divider,
    required this.status,
    required this.selected,
    required this.expanded,
    required this.busy,
    required this.onSelected,
    required this.onExpand,
    required this.onTap,
  });

  final RegistryFarmer farmer;
  final bool divider;
  final String status;
  final bool selected;
  final bool expanded;
  final bool busy;
  final VoidCallback onSelected;
  final VoidCallback onExpand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String phone = displayFarmerPhone(farmer.phone);
    final String detail = <String>[
      farmer.regId,
      phone,
    ].where((String part) => part.isNotEmpty).join(' · ');
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Column(
        children: <Widget>[
          InkWell(
            onTap: busy ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 10, 12),
              child: Row(
                children: <Widget>[
                  GestureDetector(
                    key: Key('farmer-select-${farmer.regId}'),
                    onTap: onSelected,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(4),
                          ),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.toggleOff,
                          ),
                        ),
                        child: SizedBox.square(
                          dimension: 16,
                          child: selected
                              ? const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: AppColors.onFilled,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.creditFill,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Center(
                        child: Text(
                          farmer.initials,
                          style: AppText.listTitle.copyWith(
                            color: AppColors.primary,
                            fontSize: 13,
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.listTitle.copyWith(fontSize: 15),
                        ),
                        if (detail.isNotEmpty)
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle.copyWith(fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.creditFill,
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        status,
                        style: AppText.listSubtitle.copyWith(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : GestureDetector(
                          key: Key('farmer-expand-${farmer.regId}'),
                          onTap: onExpand,
                          behavior: HitTestBehavior.opaque,
                          child: Icon(
                            expanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: AppColors.body,
                            size: 20,
                          ),
                        ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.statusFill,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    children: <Widget>[
                      _DetailLine(
                        label: l10n.farmerProfileKebele,
                        value: farmer.kebele.isEmpty ? '—' : farmer.kebele,
                      ),
                      _DetailLine(
                        label: l10n.farmersLand,
                        value: _landLabel(farmer.landHectares),
                      ),
                      _DetailLine(
                        label: l10n.farmersPlots,
                        value: '${farmer.plotCount}',
                      ),
                      _DetailLine(
                        label: l10n.farmersApprovedDate,
                        value: _approvedDate(farmer.registeredAt),
                      ),
                      _DetailLine(
                        label: l10n.farmersAction,
                        value: l10n.farmersView,
                        actionKey: Key('farmer-view-${farmer.regId}'),
                        onTap: busy ? null : onTap,
                      ),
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

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.onTap,
    this.actionKey,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final Text valueText = Text(
      value,
      style: AppText.listTitle.copyWith(
        color: onTap == null ? AppColors.textPrimary : AppColors.primary,
        fontSize: 13,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppText.listSubtitle.copyWith(
              fontSize: 11,
              letterSpacing: 0.6,
            ),
          ),
          const Spacer(),
          if (onTap == null)
            valueText
          else
            GestureDetector(key: actionKey, onTap: onTap, child: valueText),
        ],
      ),
    );
  }
}

String _landLabel(double hectares) {
  if (hectares == hectares.roundToDouble()) {
    return '${hectares.toInt()} ha';
  }
  return '$hectares ha';
}

String _approvedDate(String raw) {
  if (raw.isEmpty) {
    return '—';
  }
  final DateTime? parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return raw;
  }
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
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}

class _EmptyFarmers extends StatelessWidget {
  const _EmptyFarmers({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 320),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 48),
          child: Column(
            children: <Widget>[
              const Icon(
                Icons.badge_outlined,
                color: AppColors.toggleOff,
                size: 36,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.farmersEmptyTitle,
                textAlign: TextAlign.center,
                style: AppText.listTitle.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.farmersEmptyBody,
                textAlign: TextAlign.center,
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddModelDialog extends ConsumerStatefulWidget {
  const _AddModelDialog({required this.farmers});

  final List<RegistryFarmer> farmers;

  @override
  ConsumerState<_AddModelDialog> createState() => _AddModelDialogState();
}

class _AddModelDialogState extends ConsumerState<_AddModelDialog> {
  List<BeneficiarySegment> _packages = const <BeneficiarySegment>[];
  String _segment = '';
  bool _open = false;
  bool _loading = true;
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .beneficiarySegments();
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        if (result.ok) {
          _packages = beneficiarySegmentsFromResponse(result.json);
        } else {
          _error = result.message ?? '';
        }
      });
    } on Object {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _add() async {
    if (_segment.isEmpty || _saving) {
      return;
    }
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    final bool online = await ref.read(connectivityPortProvider).isOnline;
    if (!mounted) {
      return;
    }
    if (account == null || account.token.isEmpty || !online) {
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
    try {
      final ApiResult result = await api.addModelFarmers(
        farmers: widget.farmers,
        segment: _segment,
      );
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        setState(() {
          _saving = false;
          _error = result.message ?? '';
        });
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
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    String title = '';
    for (final BeneficiarySegment item in _packages) {
      if (item.name == _segment) {
        title = item.title;
        break;
      }
    }
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 640),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.farmersAddModelTitle,
                    style: AppText.section.copyWith(fontSize: 20),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              widget.farmers.length == 1
                  ? l10n.farmersSelectedOne
                  : l10n.farmersSelectedMany(widget.farmers.length),
              style: AppText.listSubtitle,
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              ReportMenuField(
                label: l10n.beneficiariesSegment,
                hint: l10n.beneficiariesSelectSegment,
                required: true,
                value: title,
                open: _open,
                options: <CropGeoValue>[
                  for (final BeneficiarySegment item in _packages)
                    CropGeoValue(id: item.name, name: item.title),
                ],
                selectedId: _segment,
                onOpen: () => setState(() => _open = !_open),
                onSelect: (String id) async {
                  setState(() {
                    _segment = id;
                    _open = false;
                  });
                },
              ),
            const SizedBox(height: 8),
            Text(
              l10n.farmersPackageRecord,
              style: AppText.listSubtitle.copyWith(fontSize: 13, height: 1.35),
            ),
            const SizedBox(height: 16),
            Text(l10n.beneficiariesFarmer, style: AppText.listTitle),
            const SizedBox(height: 10),
            for (final RegistryFarmer farmer in widget.farmers) ...<Widget>[
              Row(
                children: <Widget>[
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.creditFill,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 36,
                      child: Center(
                        child: Text(
                          farmer.initials,
                          style: AppText.listTitle.copyWith(
                            color: AppColors.primary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      farmer.name,
                      style: AppText.listTitle.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _farmerPlace(farmer),
                style: AppText.listSubtitle.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 10),
            ],
            if (_error.isNotEmpty) ...<Widget>[
              Text(
                _error,
                style: AppText.listSubtitle.copyWith(
                  color: AppColors.priceDown,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _segment.isEmpty || _saving ? null : _add,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onFilled,
                      disabledBackgroundColor: AppColors.disabledFill,
                      disabledForegroundColor: AppColors.textPrimary,
                    ),
                    child: Text(l10n.beneficiariesAddAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _farmerPlace(RegistryFarmer farmer) {
  String part(String value) => value.isEmpty ? '—' : value;
  return '${part(farmer.kebele)} · ${part(farmer.zone)} · ${part(farmer.woreda)}';
}
