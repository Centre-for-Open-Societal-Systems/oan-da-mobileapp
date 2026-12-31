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
import '../../visits/presentation/plan_visit_page.dart';
import 'farmer_detail_page.dart';
import 'farmer_profile_avatar.dart';
import 'farmer_services_page.dart';

export 'farmer_detail_page.dart';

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
  FarmerLandDetails? _land;
  List<FarmerPlot> _plots = const <FarmerPlot>[];
  int _visitTotal = 0;
  int _pending = 0;
  String _photoUrl = '';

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
    final String detailsId = widget.farmer.farmerId.isNotEmpty
        ? widget.farmer.farmerId
        : registryId;
    if (detailsId.isEmpty) {
      return;
    }
    try {
      final DaServicesApi api = DaServicesApi(ref.read(apiClientProvider));
      final List<ApiResult> results = await Future.wait(<Future<ApiResult>>[
        api.farmerDetails(detailsId),
        api.farmerLandDetails(detailsId),
        api.visits(farmerId: registryId, limit: 50, start: 0),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        if (results[0].ok) {
          final FarmerRegistryProfile? details = farmerDetailsFromResponse(
            results[0].json,
          );
          if (details != null) {
            _profile = details;
            if (details.photoUrl.isNotEmpty) {
              _photoUrl = details.photoUrl;
            }
          }
        }
        if (results[1].ok) {
          _land = farmerLandDetailsFromResponse(results[1].json);
          _plots = farmerPlotsFromLandDetails(results[1].json);
        }
        if (results[2].ok) {
          final FarmerVisitPage page = farmerVisitsFromResponse(
            results[2].json,
          );
          _visitTotal = page.total;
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
    final int plotCount = profile != null && profile.totalPlots > 0
        ? profile.totalPlots
        : _plots.length;
    final RegistryFarmer actionFarmer = RegistryFarmer(
      farmerId: profile != null && profile.farmerId.isNotEmpty
          ? profile.farmerId
          : widget.farmer.farmerId,
      name: name,
      regId: regId,
      kebele: kebele,
      woreda: woreda,
      region: region,
      phone: phone,
      landHectares: profile?.totalLandArea ?? widget.farmer.landHectares,
      plotCount: plotCount,
      photoUrl: _photoUrl.isNotEmpty ? _photoUrl : widget.farmer.photoUrl,
    );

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
                          FarmerProfileAvatar(
                            initials: widget.farmer.initials,
                            photoUrl: actionFarmer.photoUrl,
                            farmerIds: <String>[
                              actionFarmer.regId,
                              actionFarmer.farmerId,
                            ],
                            size: 52,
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
                      onTap: () => _open(
                        PlanVisitPage(
                          selectedFarmers: <RegistryFarmer>[actionFarmer],
                          lockFarmer: true,
                          kebeleCode: _land?.kebeleCode ?? '',
                        ),
                      ),
                    ),
                    _Action(
                      icon: Icons.work_outline,
                      title: l10n.farmerProfileServices,
                      body: l10n.farmerServicesCredit,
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
                          photoUrl: actionFarmer.photoUrl,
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
                      onTap: () =>
                          _open(DaRaiseGrievancePage(farmer: actionFarmer)),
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
                  value: '$plotCount',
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
                    for (final (FarmerProfileSection section, String label)
                        in <(FarmerProfileSection, String)>[
                          (
                            FarmerProfileSection.holdings,
                            l10n.farmerProfileHoldings,
                          ),
                          (
                            FarmerProfileSection.crops,
                            l10n.farmerProfileCropSown,
                          ),
                          (
                            FarmerProfileSection.livestock,
                            l10n.farmerProfileLivestock,
                          ),
                          (
                            FarmerProfileSection.visits,
                            l10n.farmerProfileVisitHistory,
                          ),
                          (
                            FarmerProfileSection.documents,
                            l10n.farmerProfileDocuments,
                          ),
                          (
                            FarmerProfileSection.advisory,
                            l10n.farmerProfileAdvisory,
                          ),
                        ])
                      _SectionLink(
                        label: label,
                        selected: false,
                        onTap: () => _open(
                          FarmerProfileSectionPage(
                            section: section,
                            farmer: widget.farmer,
                            name: name,
                            regId: regId,
                            region: region,
                            woreda: woreda,
                            kebele: kebele,
                            internalId: actionFarmer.farmerId,
                            registryStatus: profile?.verificationState ?? '',
                          ),
                        ),
                      ),
                  ],
                ),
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
