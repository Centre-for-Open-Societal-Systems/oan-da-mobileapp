import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/light_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import 'add_beneficiary_page.dart';
import 'farmers_widgets.dart';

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
  bool _loading = true;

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
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.beneficiarySegments(),
        api.farmerBeneficiaries(),
        api.farmers(searchText: 'FR-', page: 1, pageSize: 500),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        if (results[0].ok) {
          _segments = beneficiarySegmentsFromResponse(results[0].json);
        }
        if (results[1].ok) {
          _remote = farmerBeneficiariesFromResponse(results[1].json);
        }
        if (results[2].ok) {
          _farmers = farmersFromResponse(results[2].json);
        }
      });
    } on Object {
      _stopLoading();
    }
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

  String _segmentTitle(AppLocalizations l10n, String value) {
    for (final BeneficiarySegment segment in _segments ?? const []) {
      if (segment.name == value || segment.title == value) {
        return segment.title;
      }
    }
    return beneficiaryPackageName(l10n, value);
  }

  String _farmerKey(AddedBeneficiary item) {
    final String id = item.farmer.farmerId;
    return id.isNotEmpty ? id : item.farmer.regId;
  }

  List<AddedBeneficiary> get _listed {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<AddedBeneficiary> remote = <AddedBeneficiary>[
      for (final FarmerBeneficiary item in _remote)
        AddedBeneficiary(
          farmer: _knownFarmer(item.toFarmer()),
          segment: _segmentTitle(l10n, item.segment),
        ),
    ];
    final Set<String> keys = remote.map(_farmerKey).toSet();
    return <AddedBeneficiary>[
      ...remote,
      for (final AddedBeneficiary item in _added)
        if (!keys.contains(_farmerKey(item))) item,
    ];
  }

  List<AddedBeneficiary> get _visible {
    final String query = _search.text.trim().toLowerCase();
    final List<AddedBeneficiary> source = _listed;
    if (query.isEmpty) {
      return source;
    }
    return source.where((AddedBeneficiary item) {
      final String haystack = <String>[
        item.farmer.name,
        item.farmer.regId,
        item.farmer.phone,
        item.farmer.kebele,
        item.segment,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          LightAppBar(title: l10n.beneficiaries, showReadScreen: false),
          Expanded(
            child: ListView(
              key: const Key('beneficiaries-list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                AppButton(
                  label: l10n.beneficiariesAdd,
                  onPressed: () async {
                    final List<AddedBeneficiary>? added =
                        await Navigator.of(context)
                            .push<List<AddedBeneficiary>>(
                              MaterialPageRoute<List<AddedBeneficiary>>(
                                builder: (_) => const AddBeneficiaryPage(),
                              ),
                            );
                    if (!mounted || added == null || added.isEmpty) {
                      return;
                    }
                    setState(() {
                      for (final AddedBeneficiary item in added) {
                        final bool listed = _listed.any(
                          (AddedBeneficiary existing) =>
                              _farmerKey(existing) == _farmerKey(item),
                        );
                        _added.removeWhere(
                          (AddedBeneficiary existing) =>
                              _farmerKey(existing) == _farmerKey(item),
                        );
                        _added.add(item);
                        if (!listed) {
                          _segments = _incrementSegment(
                            _segments,
                            item.segment,
                          );
                        }
                      }
                    });
                    await _refreshPackageCounts();
                  },
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const _ModelFarmerShimmer(key: Key('model-farmer-shimmer'))
                else ...<Widget>[
                  if (_segments != null)
                    _PackageGrid(
                      segments: <_Segment>[
                        for (final BeneficiarySegment segment in _segments!)
                          if (segment.farmerCount > 0) _packageLook(segment),
                      ],
                    )
                  else ...<Widget>[
                    _SegmentRow(
                      left: _Segment(
                        title: l10n.beneficiariesSubsidyTitle,
                        rule: l10n.beneficiariesSubsidyRule(
                          '{${l10n.beneficiariesPackageCrops}}',
                        ),
                        count: l10n.beneficiariesSubsidyCount,
                        fill: AppColors.greenBackground,
                        accent: AppColors.primary,
                        icon: Icons.eco_outlined,
                      ),
                      right: _Segment(
                        title: l10n.beneficiariesCreditTitle,
                        rule: l10n.beneficiariesCreditRule,
                        count: l10n.beneficiariesCreditCount,
                        fill: const Color(0xFFEFF6FF),
                        accent: const Color(0xFF1D4ED8),
                        icon: Icons.credit_card_outlined,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SegmentRow(
                      left: _Segment(
                        title: l10n.beneficiariesDroughtTitle,
                        rule: l10n.beneficiariesDroughtRule(
                          '{${l10n.beneficiariesPackageKebeles}}',
                        ),
                        count: l10n.beneficiariesDroughtCount,
                        fill: const Color(0xFFFFF7ED),
                        accent: const Color(0xFFC2410C),
                        icon: Icons.water_drop_outlined,
                      ),
                      right: _Segment(
                        title: l10n.beneficiariesWomenTitle,
                        rule: l10n.beneficiariesWomenRule,
                        count: l10n.beneficiariesWomenCount,
                        fill: const Color(0xFFF5F3FF),
                        accent: const Color(0xFF7C3AED),
                        icon: Icons.groups_outlined,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FarmerSearchBar(
                    controller: _search,
                    hint: l10n.farmersSearchHint,
                    filterAsset: AppImages.modelFarmerFilter,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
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
                                  : '',
                            ),
                        ],
                      ),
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
      child: const Column(
        children: <Widget>[
          _ShimmerCard(),
          SizedBox(height: 12),
          _ShimmerBar(height: 48, radius: 12),
          SizedBox(height: 12),
          _ShimmerCard(rows: 2),
        ],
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
                      _DetailLine(label: l10n.beneficiariesAddedBy, value: '—'),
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
        children: <Widget>[
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: AppText.listSubtitle.copyWith(fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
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

int _packageIndex(BeneficiarySegment segment) {
  final String key = '${segment.name} ${segment.title}'.toLowerCase();
  if (key.contains('00004') || key.contains('package 4')) {
    return 3;
  }
  if (key.contains('00003') || key.contains('package 3')) {
    return 2;
  }
  if (key.contains('00002') || key.contains('package 2')) {
    return 1;
  }
  return 0;
}

_Segment _packageLook(BeneficiarySegment segment) {
  final _PackageLook look = _packageLooks[_packageIndex(segment)];
  return _Segment(
    title: segment.title,
    rule: segment.shortDesc,
    count: '${segment.farmerCount}',
    fill: look.fill,
    accent: look.accent,
    icon: look.icon,
  );
}

class _PackageGrid extends StatelessWidget {
  const _PackageGrid({required this.segments});

  final List<_Segment> segments;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      children: <Widget>[
        for (var index = 0; index < segments.length; index += 2) ...<Widget>[
          if (index > 0) const SizedBox(height: 10),
          _SegmentRow(
            left: segments[index],
            right: index + 1 < segments.length ? segments[index + 1] : null,
          ),
        ],
      ],
    );
  }
}

class _SegmentRow extends StatelessWidget {
  const _SegmentRow({required this.left, required this.right});

  final _Segment left;
  final _Segment? right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: _SegmentCard(segment: left)),
          const SizedBox(width: 10),
          Expanded(
            child: right == null
                ? const SizedBox.shrink()
                : _SegmentCard(segment: right!),
          ),
        ],
      ),
    );
  }
}

class _Segment {
  const _Segment({
    required this.title,
    required this.rule,
    required this.count,
    required this.fill,
    required this.accent,
    required this.icon,
  });

  final String title;
  final String rule;
  final String count;
  final Color fill;
  final Color accent;
  final IconData icon;
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({required this.segment});

  final _Segment segment;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: segment.fill,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: segment.accent, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(segment.icon, color: segment.accent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    segment.title,
                    style: AppText.listTitle.copyWith(
                      fontSize: 15,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            if (segment.rule.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(8),
                        ),
                        border: Border.all(color: AppColors.buttonBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Text(
                          segment.rule,
                          style: AppText.listSubtitle.copyWith(
                            color: AppTone.ink,
                            fontSize: 11,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    segment.count,
                    style: AppText.listTitle.copyWith(
                      fontSize: 22,
                      color: segment.accent,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
