import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_success_page.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import 'add_beneficiary_page.dart';
import 'farmers_widgets.dart';
import 'model_farmer_filters.dart';

/// Segment counts and the beneficiary list. Opened from the Beneficiaries service.
class BeneficiariesPage extends ConsumerStatefulWidget {
  const BeneficiariesPage({super.key});

  @override
  ConsumerState<BeneficiariesPage> createState() => _BeneficiariesPageState();
}

class _BeneficiariesPageState extends ConsumerState<BeneficiariesPage> {
  final TextEditingController _search = TextEditingController();
  final List<AddedBeneficiary> _added = <AddedBeneficiary>[];
  List<FarmerBeneficiary> _remote = const <FarmerBeneficiary>[];
  List<RegistryFarmer> _farmers = const <RegistryFarmer>[];
  List<BeneficiarySegment>? _segments;
  Map<String, String> _teamNames = const <String, String>{};
  String _kebeleCode = '';
  final Set<String> _selectedPackages = <String>{};
  String? _selectedFarmer;
  bool _loading = true;
  int _searchTicket = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      _stopLoading();
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      _stopLoading();
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final String kebeleCode = await api.signedInKebeleCode();
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.beneficiarySegments(),
        api.farmerBeneficiariesAll(),
        api.farmers(
          searchText: _search.text.trim(),
          page: 1,
          pageSize: 50,
          kebeleCode: kebeleCode,
        ),
        api.myTeamTree(),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _kebeleCode = kebeleCode;
        if (results[0].ok) {
          _segments = beneficiarySegmentsFromResponse(results[0].json);
        }
        if (results[1].ok) {
          _remote = farmerBeneficiariesFromResponse(results[1].json);
        }
        if (results[2].ok) {
          _farmers = farmersFromResponse(results[2].json);
        }
        if (results[3].ok) {
          _teamNames = _namesFromTree(teamTreeFromResponse(results[3].json));
        }
      });
    } on Object {
      _stopLoading();
    }
  }

  Map<String, String> _namesFromTree(DaTeamNode? node) {
    if (node == null) {
      return const <String, String>{};
    }
    final Map<String, String> names = <String, String>{};
    void walk(DaTeamNode current) {
      if (current.user.isNotEmpty && current.fullName.isNotEmpty) {
        names[current.user] = current.fullName;
      }
      for (final DaTeamNode child in current.reports) {
        walk(child);
      }
    }

    walk(node);
    return names;
  }

  void _stopLoading() {
    if (!mounted || !_loading) {
      return;
    }
    setState(() => _loading = false);
  }

  /// Reloads package counts after the model list changes and keeps the larger total.
  Future<void> _refreshPackageCounts() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .beneficiarySegments();
      if (!mounted || !result.ok) {
        return;
      }
      final List<BeneficiarySegment> fresh = beneficiarySegmentsFromResponse(
        result.json,
      );
      if (fresh.isEmpty) {
        return;
      }
      setState(() {
        _segments = _higherSegmentCounts(_segments, fresh);
      });
    } on Object {
      return;
    }
  }

  List<BeneficiarySegment>? _incrementSegment(
    List<BeneficiarySegment>? segments,
    String segment,
  ) {
    if (segments == null) {
      return null;
    }
    return <BeneficiarySegment>[
      for (final BeneficiarySegment item in segments)
        if (item.name == segment || item.title == segment)
          item.copyWith(farmerCount: item.farmerCount + 1)
        else
          item,
    ];
  }

  List<BeneficiarySegment> _higherSegmentCounts(
    List<BeneficiarySegment>? current,
    List<BeneficiarySegment> fresh,
  ) {
    final Map<String, int> counts = <String, int>{
      for (final BeneficiarySegment item
          in current ?? const <BeneficiarySegment>[])
        item.name: item.farmerCount,
    };
    return <BeneficiarySegment>[
      for (final BeneficiarySegment item in fresh)
        item.copyWith(
          farmerCount: _higher(item.farmerCount, counts[item.name] ?? 0),
        ),
    ];
  }

  int _higher(int left, int right) {
    return left > right ? left : right;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  RegistryFarmer _knownFarmer(RegistryFarmer farmer) {
    for (final RegistryFarmer known in _farmers) {
      final bool same =
          known.farmerId == farmer.farmerId ||
          known.regId == farmer.farmerId ||
          (farmer.regId.isNotEmpty && known.regId == farmer.regId);
      if (!same) {
        continue;
      }
      return RegistryFarmer(
        farmerId: known.farmerId,
        name: known.name.isEmpty ? farmer.name : known.name,
        regId: known.regId.isEmpty ? farmer.regId : known.regId,
        kebele: known.kebele.isEmpty ? farmer.kebele : known.kebele,
        woreda: known.woreda.isEmpty ? farmer.woreda : known.woreda,
        region: known.region.isEmpty ? farmer.region : known.region,
        zone: known.zone.isEmpty ? farmer.zone : known.zone,
        phone: known.phone.isEmpty ? farmer.phone : known.phone,
      );
    }
    return farmer;
  }

  BeneficiarySegment? _segmentFor(String value) {
    for (final BeneficiarySegment segment in _segments ?? const []) {
      if (segment.name == value || segment.title == value) {
        return segment;
      }
    }
    return null;
  }

  String _segmentTitle(AppLocalizations l10n, String value) {
    final BeneficiarySegment? segment = _segmentFor(value);
    if (segment == null) {
      return beneficiaryPackageName(l10n, value);
    }
    return segment.title.trim().isEmpty ? segment.name : segment.title;
  }

  String _segmentId(String value) {
    return _segmentFor(value)?.name ?? value;
  }

  String _addedBy(String user) {
    if (user.isEmpty) {
      return '';
    }
    return _teamNames[user] ?? user;
  }

  String _linkedOn(String created) {
    final String value = created.trim();
    if (value.isEmpty) {
      return '';
    }
    return value.split(' ').first;
  }

  String _farmerKey(AddedBeneficiary item) {
    final String id = item.farmer.farmerId;
    return id.isNotEmpty ? id : item.farmer.regId;
  }

  FarmerBeneficiary? _linkedBeneficiary(RegistryFarmer farmer) {
    for (final FarmerBeneficiary item in _remote) {
      final bool same =
          item.farmerId == farmer.farmerId ||
          item.farmerId == farmer.regId ||
          (farmer.regId.isNotEmpty && item.farmerId == farmer.regId);
      if (same) {
        return item;
      }
    }
    return null;
  }

  AddedBeneficiary? _localAdd(RegistryFarmer farmer) {
    for (final AddedBeneficiary item in _added) {
      if (_farmerKey(item) == farmer.farmerId ||
          _farmerKey(item) == farmer.regId ||
          item.farmer.regId == farmer.regId) {
        return item;
      }
    }
    return null;
  }

  List<AddedBeneficiary> get _listed {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<AddedBeneficiary> rows = <AddedBeneficiary>[
      for (final RegistryFarmer farmer in _farmers)
        AddedBeneficiary(
          farmer: farmer,
          segment: _segmentTitle(
            l10n,
            _localAdd(farmer)?.segment ??
                _linkedBeneficiary(farmer)?.segment ??
                '',
          ),
          segmentId: _segmentId(
            _localAdd(farmer)?.segmentId.isNotEmpty == true
                ? _localAdd(farmer)!.segmentId
                : (_localAdd(farmer)?.segment ??
                      _linkedBeneficiary(farmer)?.segment ??
                      ''),
          ),
          addedBy: _addedBy(
            _localAdd(farmer)?.addedBy ??
                _linkedBeneficiary(farmer)?.user ??
                '',
          ),
          linked:
              _localAdd(farmer)?.linked ??
              _linkedOn(_linkedBeneficiary(farmer)?.created ?? ''),
        ),
    ];
    final Set<String> keys = <String>{
      for (final AddedBeneficiary item in rows) _farmerKey(item),
      for (final RegistryFarmer farmer in _farmers) farmer.regId,
    };
    return <AddedBeneficiary>[
      ...rows,
      for (final AddedBeneficiary item in _added)
        if (_search.text.trim().isEmpty &&
            !keys.contains(_farmerKey(item)) &&
            !keys.contains(item.farmer.regId))
          AddedBeneficiary(
            farmer: item.farmer,
            segment: _segmentTitle(l10n, item.segment),
            segmentId: item.segmentId.isEmpty
                ? _segmentId(item.segment)
                : item.segmentId,
            addedBy: item.addedBy,
            linked: item.linked,
          ),
    ];
  }

  bool _matchesSegment(AddedBeneficiary item, String selected) {
    final BeneficiarySegment? segment = _segmentFor(selected);
    return item.segmentId == selected ||
        item.segment == selected ||
        (segment != null &&
            (item.segmentId == segment.name || item.segment == segment.title));
  }

  List<AddedBeneficiary> get _visible {
    final String? farmer = _selectedFarmer;
    Iterable<AddedBeneficiary> source = _listed;
    if (_selectedPackages.isNotEmpty) {
      source = source.where(
        (AddedBeneficiary item) => _selectedPackages.any(
          (String selected) => _matchesSegment(item, selected),
        ),
      );
    }
    if (farmer != null && farmer.isNotEmpty) {
      source = source.where((AddedBeneficiary item) {
        return _farmerKey(item) == farmer || item.farmer.regId == farmer;
      });
    }
    return source.toList();
  }

  Future<void> _searchFarmers(String value) async {
    final int ticket = ++_searchTicket;
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult listed = await DaServicesApi(ref.read(apiClientProvider))
          .farmers(
            searchText: value.trim(),
            page: 1,
            pageSize: 50,
            kebeleCode: _kebeleCode,
          );
      if (!mounted || ticket != _searchTicket || !listed.ok) {
        return;
      }
      setState(() {
        _farmers = farmersFromResponse(listed.json);
      });
    } on Object {
      return;
    }
  }

  void _toggleSegment(String name) {
    setState(() {
      if (!_selectedPackages.add(name)) {
        _selectedPackages.remove(name);
      }
    });
  }

  void _applyFilters(ModelFarmerFilters filters) {
    _selectedFarmer = filters.farmerKey;
    _selectedPackages
      ..clear()
      ..addAll(filters.packageIds);
  }

  Future<void> _openFilters() async {
    final ModelFarmerFilters? chosen = await showModelFarmerFilters(
      context,
      initial: ModelFarmerFilters(
        farmerKey: _selectedFarmer,
        packageIds: Set<String>.of(_selectedPackages),
      ),
      onReset: (ModelFarmerFilters cleared) {
        if (!mounted) {
          return;
        }
        setState(() => _applyFilters(cleared));
      },
      farmers: <ModelFarmerFilterOption>[
        for (final RegistryFarmer farmer in _farmers)
          ModelFarmerFilterOption(
            id: farmer.farmerId.isNotEmpty ? farmer.farmerId : farmer.regId,
            label: farmer.name,
          ),
      ],
      packages: <ModelFarmerFilterOption>[
        for (final BeneficiarySegment segment
            in _segments ?? const <BeneficiarySegment>[])
          ModelFarmerFilterOption(
            id: segment.name,
            label: segment.title.trim().isEmpty ? segment.name : segment.title,
          ),
      ],
    );
    if (!mounted || chosen == null) {
      return;
    }
    setState(() => _applyFilters(chosen));
  }

  Future<void> _showCriteria(BeneficiarySegment segment) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EligibilityCriteriaPage(criteria: segment.eligibility),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.beneficiaries, showReadScreen: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: AppButton(
              label: l10n.beneficiariesAdd,
              onPressed: () async {
                final List<AddedBeneficiary>? added =
                    await Navigator.of(context).push<List<AddedBeneficiary>>(
                      MaterialPageRoute<List<AddedBeneficiary>>(
                        builder: (_) => const AddBeneficiaryPage(),
                      ),
                    );
                if (!mounted || added == null || added.isEmpty) {
                  return;
                }
                await Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => AppSuccessPage(
                      title: l10n.beneficiariesAddedTitle,
                      message: l10n.beneficiariesAddedBody(added.length),
                    ),
                  ),
                );
                if (!mounted) {
                  return;
                }
                setState(() {
                  for (final AddedBeneficiary item in added) {
                    final bool listed = _listed.any(
                      (AddedBeneficiary existing) =>
                          (_farmerKey(existing) == _farmerKey(item) ||
                              existing.farmer.regId == item.farmer.regId) &&
                          _matchesSegment(
                            existing,
                            item.segmentId.isEmpty
                                ? item.segment
                                : item.segmentId,
                          ),
                    );
                    _added.removeWhere(
                      (AddedBeneficiary existing) =>
                          _farmerKey(existing) == _farmerKey(item),
                    );
                    _added.add(item);
                    if (!listed) {
                      _segments = _incrementSegment(_segments, item.segment);
                    }
                  }
                });
                await _refreshPackageCounts();
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: _ModelFarmerShimmer(key: Key('model-farmer-shimmer')),
              ),
            )
          else ...<Widget>[
            if (_segments != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _PackageList(
                  segments: _segments!,
                  selected: _selectedPackages,
                  onFilter: _toggleSegment,
                  onCriteria: _showCriteria,
                ),
              ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FarmerSearchBar(
                controller: _search,
                hint: l10n.farmersSearchHint,
                filterAsset: AppImages.modelFarmerFilter,
                onFilter: _openFilters,
                onChanged: (String value) {
                  setState(() {});
                  _searchFarmers(value);
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                key: const Key('beneficiaries-list'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: <Widget>[
                  if (_visible.isEmpty)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTone.card,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                        border: Border.all(color: AppColors.buttonBorder),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 280),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
                          child: Column(
                            children: <Widget>[
                              const Icon(
                                Icons.add_card_outlined,
                                color: AppColors.toggleOff,
                                size: 36,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.beneficiariesEmptyTitle,
                                textAlign: TextAlign.center,
                                style: AppText.listTitle.copyWith(fontSize: 16),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.beneficiariesEmptyBody,
                                textAlign: TextAlign.center,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTone.card,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                        border: Border.all(color: AppColors.buttonBorder),
                      ),
                      child: Column(
                        children: <Widget>[
                          for (var i = 0; i < _visible.length; i++)
                            _BeneficiaryRow(
                              index: i + 1,
                              item: _visible[i],
                              divider: i > 0,
                              linked:
                                  _added.any(
                                    (AddedBeneficiary added) =>
                                        _farmerKey(added) ==
                                        _farmerKey(_visible[i]),
                                  )
                                  ? l10n.beneficiariesLinkedJustNow
                                  : _visible[i].linked,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModelFarmerShimmer extends StatefulWidget {
  const _ModelFarmerShimmer({super.key});

  @override
  State<_ModelFarmerShimmer> createState() => _ModelFarmerShimmerState();
}

class _ModelFarmerShimmerState extends State<_ModelFarmerShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double slide = -1.4 + (_controller.value * 2.8);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(slide, 0),
              end: Alignment(slide + 0.9, 0),
              colors: const <Color>[
                AppColors.statusFill,
                AppColors.surface,
                AppColors.statusFill,
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: const SingleChildScrollView(
        child: Column(
          children: <Widget>[
            _ShimmerCard(),
            SizedBox(height: 12),
            _ShimmerCard(),
            SizedBox(height: 12),
            _ShimmerBar(height: 48, radius: 12),
            SizedBox(height: 12),
            _ShimmerCard(rows: 2),
          ],
        ),
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard({this.rows = 1});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: <Widget>[
            for (var index = 0; index < rows; index++) ...<Widget>[
              if (index > 0) const SizedBox(height: 16),
              const Row(
                children: <Widget>[
                  _ShimmerBar(width: 32, height: 32, radius: 16),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _ShimmerBar(width: 120, height: 14),
                        SizedBox(height: 8),
                        _ShimmerBar(width: 72, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _ShimmerBar(height: 40, radius: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShimmerBar extends StatelessWidget {
  const _ShimmerBar({this.width, this.height = 14, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.statusFill,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
        ),
      ),
    );
  }
}

class _BeneficiaryRow extends StatefulWidget {
  const _BeneficiaryRow({
    required this.index,
    required this.item,
    required this.divider,
    required this.linked,
  });

  final int index;
  final AddedBeneficiary item;
  final bool divider;
  final String linked;

  @override
  State<_BeneficiaryRow> createState() => _BeneficiaryRowState();
}

class _BeneficiaryRowState extends State<_BeneficiaryRow> {
  bool _open = false;

  String _value(String value) => value.trim().isEmpty ? '—' : value.trim();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddedBeneficiary item = widget.item;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: widget.divider
            ? const Border(top: BorderSide(color: AppColors.buttonBorder))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _open = !_open),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 18,
                    child: Text(
                      '${widget.index}',
                      style: AppText.listSubtitle.copyWith(fontSize: 13),
                    ),
                  ),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 40,
                      child: Center(
                        child: Text(
                          item.farmer.initials,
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
                          item.farmer.name,
                          style: AppText.listTitle.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _Chip(
                            label: item.segment,
                            color: AppColors.primary,
                            fill: AppColors.greenBackground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.body,
                  ),
                ],
              ),
            ),
            if (_open) ...<Widget>[
              const SizedBox(height: 10),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                  border: Border.all(color: AppColors.buttonBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Column(
                    children: <Widget>[
                      _DetailLine(
                        label: l10n.reportFieldKebele,
                        value: _value(item.farmer.kebele),
                      ),
                      _DetailLine(
                        label: l10n.farmersWoreda,
                        value: _value(item.farmer.woreda),
                      ),
                      _DetailLine(
                        label: l10n.beneficiariesLinked,
                        value: _value(widget.linked),
                      ),
                      _DetailLine(
                        label: l10n.beneficiariesAddedBy,
                        value: _value(item.addedBy),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: AppText.listSubtitle.copyWith(fontSize: 12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppText.listTitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color, required this.fill});

  final String label;
  final Color color;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: color),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: AppText.listSubtitle.copyWith(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PackageLook {
  const _PackageLook({
    required this.fill,
    required this.accent,
    required this.icon,
  });

  final Color fill;
  final Color accent;
  final IconData icon;
}

const List<_PackageLook> _packageLooks = <_PackageLook>[
  _PackageLook(
    fill: AppColors.greenBackground,
    accent: AppColors.primary,
    icon: Icons.eco_outlined,
  ),
  _PackageLook(
    fill: Color(0xFFEFF6FF),
    accent: Color(0xFF1D4ED8),
    icon: Icons.credit_card_outlined,
  ),
  _PackageLook(
    fill: Color(0xFFFFF7ED),
    accent: Color(0xFFC2410C),
    icon: Icons.water_drop_outlined,
  ),
  _PackageLook(
    fill: Color(0xFFF5F3FF),
    accent: Color(0xFF7C3AED),
    icon: Icons.groups_outlined,
  ),
];

class _PackageList extends StatelessWidget {
  const _PackageList({
    required this.segments,
    required this.selected,
    required this.onFilter,
    required this.onCriteria,
  });

  final List<BeneficiarySegment> segments;
  final Set<String> selected;
  final ValueChanged<String> onFilter;
  final ValueChanged<BeneficiarySegment> onCriteria;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      key: const Key('model-farmer-packages'),
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int index = 0; index < segments.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: 10),
              SizedBox(
                width: 236,
                child: _SegmentCard(
                  segment: segments[index],
                  look: _packageLooks[index % _packageLooks.length],
                  active: selected.contains(segments[index].name),
                  onFilter: () => onFilter(segments[index].name),
                  onCriteria: () => onCriteria(segments[index]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({
    required this.segment,
    required this.look,
    required this.active,
    required this.onFilter,
    required this.onCriteria,
  });

  final BeneficiarySegment segment;
  final _PackageLook look;
  final bool active;
  final VoidCallback onFilter;
  final VoidCallback onCriteria;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String description = segment.shortDesc.trim().isEmpty
        ? l10n.beneficiariesNoDescription
        : segment.shortDesc.trim();
    return Material(
      color: active ? AppColors.surface : look.fill,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: InkWell(
        onTap: onFilter,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(
              color: active ? AppColors.primary : look.accent,
              width: active ? 2 : 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(14.5)),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (!active)
                    ColoredBox(
                      color: look.accent,
                      child: const SizedBox(width: 5),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.greenBackground
                                      : AppColors.surface,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                child: SizedBox.square(
                                  dimension: 32,
                                  child: Icon(
                                    look.icon,
                                    color: look.accent,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      segment.title.trim().isEmpty
                                          ? segment.name
                                          : segment.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.listTitle.copyWith(
                                        fontSize: 15,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      segment.name,
                                      style: AppText.listSubtitle.copyWith(
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    '${segment.farmerCount}',
                                    style: AppText.listTitle.copyWith(
                                      fontSize: 20,
                                      color: look.accent,
                                    ),
                                  ),
                                  Text(
                                    l10n.beneficiariesFarmer.toUpperCase(),
                                    style: AppText.listSubtitle.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.listSubtitle.copyWith(
                              color: AppTone.ink,
                              fontSize: 12,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Divider(
                            height: 1,
                            color: AppColors.buttonBorder,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: <Widget>[
                              if (active) ...<Widget>[
                                Icon(Icons.check, size: 16, color: look.accent),
                                const SizedBox(width: 4),
                              ],
                              Expanded(
                                child: Text(
                                  active
                                      ? l10n.beneficiariesFilterActive
                                      : l10n.beneficiariesClickToFilter,
                                  style: AppText.listSubtitle.copyWith(
                                    fontSize: 12,
                                    color: active
                                        ? look.accent
                                        : AppColors.body,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                              if (active)
                                DecoratedBox(
                                  decoration: const BoxDecoration(
                                    color: AppColors.greenBackground,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(20),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    child: Text(
                                      l10n.beneficiariesSelected,
                                      style: AppText.listSubtitle.copyWith(
                                        fontSize: 11,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                GestureDetector(
                                  onTap: onCriteria,
                                  behavior: HitTestBehavior.opaque,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    child: Text(
                                      l10n.beneficiariesViewCriteria,
                                      style: AppText.listSubtitle.copyWith(
                                        fontSize: 12,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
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

/// Full-screen eligibility criteria opened from a package card.
class EligibilityCriteriaPage extends StatelessWidget {
  const EligibilityCriteriaPage({super.key, required this.criteria});

  final String criteria;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String body = criteria.trim().isEmpty
        ? l10n.beneficiariesNoCriteria
        : criteria.trim();
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
          child: Column(
            children: <Widget>[
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: 88,
                          child: Icon(
                            Icons.info_outline,
                            color: AppColors.body,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.beneficiariesCriteriaTitle,
                        textAlign: TextAlign.center,
                        style: AppText.welcome,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: AppText.listSubtitle.copyWith(
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: l10n.doneAction,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
