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
    final String daId = agent?.daId ?? '';
    final String roleLine = daId.isEmpty ? role : '$role · $daId';
    final String place = agent == null ? '' : profilePlaceLine(agent);
    final String phone = agent == null ? '' : profileDisplayPhone(agent.mobile);
    final String email = agent?.email ?? '';
    final String kebeleLabel = agent == null ? '0' : '${agent.kebeleCount}';
    final String certificationLabel = agent == null
        ? l10n.farmerProfileDash
        : '${agent.certificateCount}';

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ColoredBox(
            color: AppTone.card,
            child: ScreenAppBar(
              title: l10n.profileMine,
              backgroundColor: AppTone.card,
              foregroundColor: AppTone.ink,
              showReadScreen: false,
            ),
          ),
          Expanded(
            child: ListView(
              key: const Key('my-profile-list'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                _IdentityCard(
                  name: name,
                  roleLine: roleLine,
                  active: agent?.active ?? false,
                  activeLabel: l10n.farmerProfileActive,
                  photoUrl: agent?.photoUrl ?? '',
                  place: place,
                  phone: phone,
                  email: email,
                ),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile-stat-kebele'),
                          icon: Icons.location_on,
                          value: kebeleLabel,
                          label: l10n.profileKebeleAssigned,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          key: const Key('profile-stat-certification'),
                          icon: Icons.assignment_outlined,
                          value: certificationLabel,
                          label: l10n.profileCertification,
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

/// `Adama woreda, Oromia` from the registry place names.
String profilePlaceLine(DaOwnProfile agent) {
  final String woreda = agent.woredaName.trim();
  final String region = agent.regionName.trim();
  final String kebele = agent.kebeleName.trim();
  final List<String> parts = <String>[];
  if (woreda.isNotEmpty) {
    parts.add(
      woreda.toLowerCase().contains('woreda') ? woreda : '$woreda woreda',
    );
  } else if (kebele.isNotEmpty) {
    parts.add(kebele);
  }
  if (region.isNotEmpty) {
    parts.add(region);
  }
  return parts.join(', ');
}

/// `+251 91 123 4411` for a stored Ethiopian mobile number.
String profileDisplayPhone(String raw) {
  final String compact = displayFarmerPhone(raw)
      .replaceAll(RegExp(r'[\s-]'), '');
  if (compact.startsWith('+251') && compact.length == 13) {
    final String national = compact.substring(4);
    return '+251 ${national.substring(0, 2)} ${national.substring(2, 5)} ${national.substring(5)}';
  }
  return displayFarmerPhone(raw);
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.roleLine,
    required this.active,
    required this.activeLabel,
    required this.photoUrl,
    required this.place,
    required this.phone,
    required this.email,
  });

  final String name;
  final String roleLine;
  final bool active;
  final String activeLabel;
  final String photoUrl;
  final String place;
  final String phone;
  final String email;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _ProfileMark(photoUrl: photoUrl),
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
                          style: AppText.welcome.copyWith(fontSize: 20),
                        ),
                      ),
                      if (active) ...<Widget>[
                        const SizedBox(width: 8),
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.greenBackground,
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            child: Text(
                              activeLabel,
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
                    roleLine,
                    style: AppText.listTitle.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (place.isNotEmpty ||
                      phone.isNotEmpty ||
                      email.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    if (place.isNotEmpty)
                      _ContactRow(
                        icon: Icons.location_on_outlined,
                        label: place,
                      ),
                    if (phone.isNotEmpty)
                      _ContactRow(icon: Icons.phone_outlined, label: phone),
                    if (email.isNotEmpty)
                      _ContactRow(icon: Icons.mail_outline, label: email),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: AppTone.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.listSubtitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMark extends StatelessWidget {
  const _ProfileMark({required this.photoUrl});

  final String photoUrl;

  static const double size = 92;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = ColoredBox(
      color: AppColors.greenBackground,
      child: const Center(
        child: Icon(Icons.person_outline, color: AppColors.primary, size: 36),
      ),
    );
    final String source = photoUrl.trim();
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: SizedBox.square(
        dimension: size,
        child: source.isEmpty
            ? fallback
            : Image.network(
                source,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext context, Object _, StackTrace? _) {
                  return fallback;
                },
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: AppColors.primary, size: 28),
                const Spacer(),
                Text(
                  value,
                  style: AppText.listTitle.copyWith(fontSize: 28, height: 1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.listTitle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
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
