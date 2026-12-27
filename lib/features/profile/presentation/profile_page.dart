import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/network/api_result.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';
import '../../settings/presentation/settings_page.dart';
import '../application/farmer_profile.dart';
import '../application/remote_profile.dart';
import 'da_demographics_page.dart';
import 'da_family_page.dart';
import 'da_qualifications_page.dart';

class FarmerProfilePage extends ConsumerStatefulWidget {
  const FarmerProfilePage({super.key});

  @override
  ConsumerState<FarmerProfilePage> createState() => _FarmerProfilePageState();
}

class _FarmerProfilePageState extends ConsumerState<FarmerProfilePage> {
  DaOwnProfile? _agent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(remoteProfileProvider.notifier).reload();
      _loadAgent();
    });
  }

  Future<void> _loadAgent() async {
    final LocalAccount? account = await ref.read(accountStoreProvider).read();
    if (!mounted || account == null || account.token.isEmpty) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return;
    }
    try {
      final ApiResult result = await DaServicesApi(ref.read(apiClientProvider))
          .myProfile();
      if (!mounted || !result.ok) {
        return;
      }
      final DaOwnProfile? profile = daOwnProfileFromResponse(result.json);
      if (profile == null) {
        return;
      }
      setState(() => _agent = profile);
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FarmerProfile local =
        ref.watch(farmerProfileProvider).value ?? FarmerProfile.defaults;
    final DaOwnProfile? agent = _agent;
    final String name = agent != null && agent.fullName.isNotEmpty
        ? agent.fullName
        : local.resolved(l10n).name;
    final String role = agent != null && agent.position.isNotEmpty
        ? profileLabel(agent.position)
        : l10n.profileDevelopmentAgent;
    final ServiceTenure? tenure = agent == null
        ? null
        : serviceTenure(agent.joinedAt, DateTime.now());
    final String yearsLabel = tenure == null
        ? l10n.farmerProfileDash
        : tenure.years;
    final String sinceLabel = tenure == null
        ? ''
        : l10n.profileSince(tenure.since);
    final String kebeleLabel = agent == null ? '0' : '${agent.kebeleCount}';
    final String meta = <String>[
      role,
      if (agent != null && agent.daId.isNotEmpty) agent.daId,
      if (agent != null) l10n.profileOwnRecord,
      if (agent != null && agent.placeName.isNotEmpty) agent.placeName,
    ].join(' · ');

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: Column(
              children: <Widget>[
                ScreenAppBar(
                  title: l10n.profileMine,
                  backgroundColor: AppTone.card,
                  foregroundColor: AppTone.ink,
                  showReadScreen: false,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('my-profile-list'),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: <Widget>[
                Center(child: _PersonMark(photoUrl: agent?.photoUrl ?? '')),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: AppText.welcome.copyWith(fontSize: 20),
                      ),
                    ),
                    if (agent?.active ?? false) ...<Widget>[
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.greenBackground,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(20),
                          ),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: Text(
                            l10n.farmerProfileActive,
                            style: AppText.listSubtitle.copyWith(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile-stat-years'),
                          label: l10n.profileYears,
                          value: yearsLabel,
                          detail: sinceLabel,
                          color: const Color(0xFF1D4ED8),
                          fill: const Color(0xFFEFF6FF),
                          icon: Icons.calendar_month_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile-stat-kebele'),
                          label: l10n.profileKebeleAssigned,
                          value: kebeleLabel,
                          detail: agent?.placeName ?? '',
                          color: const Color(0xFFC2410C),
                          fill: const Color(0xFFFFF7ED),
                          icon: Icons.place_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile-stat-certification'),
                          label: l10n.profileCertification,
                          value: agent == null
                              ? l10n.farmerProfileDash
                              : '${agent.certificateCount}',
                          color: const Color(0xFF7C3AED),
                          fill: const Color(0xFFF5F3FF),
                          icon: Icons.description_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _ProfileLink(
                  icon: Icons.person_outline,
                  title: l10n.profileDemographics,
                  body: l10n.profileDemographicsBody,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DaDemographicsPage(profile: agent),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _ProfileLink(
                  icon: Icons.edit_outlined,
                  title: l10n.profileChangeRequests,
                  body: l10n.profileChangeRequestsBody,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DaChangeRequestsPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _ProfileLink(
                  icon: Icons.person_add_alt_1_outlined,
                  title: l10n.profileFamily,
                  body: l10n.profileFamilyBody,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DaFamilyPage(
                          members: agent?.family ?? const <DaFamilyMember>[],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _ProfileLink(
                  icon: Icons.school_outlined,
                  title: l10n.profileQualifications,
                  body: l10n.profileQualificationsBody,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DaQualificationsPage(profile: agent),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _ProfileLink(
                  icon: Icons.settings_outlined,
                  title: l10n.settings,
                  body: l10n.profileSettingsBody,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonMark extends StatelessWidget {
  const _PersonMark({required this.photoUrl});

  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: ClipOval(
        child: SizedBox.square(
          dimension: 72,
          child: photoUrl.isEmpty
              ? const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                  size: 36,
                )
              : Image.network(
                  photoUrl,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (BuildContext context, Object _, StackTrace? _) {
                        return const Icon(
                          Icons.person_outline,
                          color: AppColors.primary,
                          size: 36,
                        );
                      },
                ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.fill,
    required this.icon,
    this.detail = '',
  });

  final String label;
  final String value;
  final String detail;
  final Color color;
  final Color fill;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextStyle labelStyle = AppText.listTitle.copyWith(fontSize: 13);
    final TextStyle detailStyle = AppText.listSubtitle.copyWith(fontSize: 11);
    final double labelHeight =
        scaler.scale(labelStyle.fontSize!) * (labelStyle.height ?? 1) * 2;
    final double detailHeight =
        scaler.scale(detailStyle.fontSize!) * (detailStyle.height ?? 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: AppColors.buttonBorder),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ColoredBox(color: color, child: const SizedBox(width: 4)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
                child: Column(
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(icon, color: color, size: 20),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: labelHeight,
                      width: double.infinity,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: AppColors.buttonBorder),
                    const SizedBox(height: 8),
                    Text(
                      value,
                      textAlign: TextAlign.center,
                      style: AppText.listTitle.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: 2),
                    SizedBox(
                      height: detailHeight,
                      width: double.infinity,
                      child: detail.isEmpty
                          ? null
                          : Text(
                              detail,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: detailStyle,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileLink extends StatelessWidget {
  const _ProfileLink({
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
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          border: Border.all(color: AppColors.buttonBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.greenBackground,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: SizedBox.square(
                  dimension: 40,
                  child: Icon(icon, color: AppColors.primary, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppText.listTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.listSubtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.body, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
