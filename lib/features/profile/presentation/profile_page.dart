import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/busy_overlay.dart';
import '../../../core/widgets/menu_row.dart';
import '../../../core/widgets/screen_app_bar.dart';
import '../application/farmer_profile.dart';
import '../application/remote_profile.dart';
import '../data/profile_api.dart';
import 'profile_info_pages.dart';

class FarmerProfilePage extends ConsumerStatefulWidget {
  const FarmerProfilePage({super.key});

  @override
  ConsumerState<FarmerProfilePage> createState() => _FarmerProfilePageState();
}

class _FarmerProfilePageState extends ConsumerState<FarmerProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(remoteProfileProvider.notifier).reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FarmerProfile profile =
        ref.watch(farmerProfileProvider).value ?? FarmerProfile.defaults;
    final FarmerProfile shown = profile.resolved(l10n);
    final AsyncValue<ProfileSnapshot> remote = ref.watch(remoteProfileProvider);
    final RemoteProfile? account = remote.value?.profile;
    final FarmerDashboard? dashboard = remote.value?.dashboard;
    final String dashName = dashboard?.name ?? '';
    final String name = dashName.isNotEmpty
        ? dashName
        : account != null && account.fullName.isNotEmpty
        ? account.fullName
        : shown.name;
    final String fayda = dashboard != null && dashboard.farmerId.isNotEmpty
        ? dashboard.farmerId
        : shown.faydaId;
    final String place = dashboard != null && dashboard.place.isNotEmpty
        ? dashboard.place
        : shown.location;
    final String land = _landSize(l10n, dashboard?.landSize ?? '', shown);

    return BusyOverlay(
      busy: remote.isLoading,
      child: Scaffold(
        backgroundColor: pageBackground(context),
        body: Column(
          children: <Widget>[
            ScreenAppBar(
              title: l10n.myProfile,
              spoken: <String>[
                l10n.myProfile,
                name,
                fayda,
                place,
                l10n.landSize,
              ].join('. '),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                children: <Widget>[
                  Center(child: _Avatar(initial: _initial(name))),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: AppText.welcome,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${l10n.faydaId}: $fayda',
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle,
                  ),
                  const SizedBox(height: 20),
                  _DetailCard(
                    rows: <(String, String)>[
                      (l10n.landSize, land),
                      if (dashboard != null && dashboard.income.isNotEmpty)
                        (l10n.sourceOfIncome, dashboard.income),
                    ],
                  ),
                  const SizedBox(height: 16),
                  MenuRow(
                    icon: Icons.person_outline,
                    label: l10n.personalInformation,
                    subtitle: _summary(<String>[
                      account?.fullName ?? '',
                      account?.phone ?? '',
                    ]),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PersonalInfoPage(profile: account),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  MenuRow(
                    icon: Icons.person_outline,
                    label: l10n.accountInformation,
                    subtitle: _summary(<String>[
                      account?.role ?? '',
                      account?.organization ?? '',
                    ]),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AccountInfoPage(profile: account),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  AppButton.warning(
                    label: l10n.deleteAccount,
                    trailing: Icons.delete_outline,
                    onPressed: () => AppPrompts.deleteAccount(context, ref),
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

String _landSize(AppLocalizations l10n, String hectares, FarmerProfile shown) {
  final String value = hectares.trim();
  if (value.isEmpty) {
    return '${shown.landHectares} ${l10n.hectareUnit}';
  }
  final String lower = value.toLowerCase();
  if (lower.contains('ha') || lower.contains('ሄክ')) {
    return value;
  }
  return '$value ${l10n.hectareUnit}';
}

String _initial(String name) {
  final String trimmed = name.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  return trimmed.substring(0, 1).toUpperCase();
}

String? _summary(List<String> parts) {
  final String text = parts
      .map((String part) => part.trim())
      .where((String part) => part.isNotEmpty)
      .join(', ');
  if (text.isEmpty) {
    return null;
  }
  return text;
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial});

  final String initial;

  static const double size = 80;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            initial,
            style: AppText.welcome.copyWith(
              color: AppColors.onFilled,
              fontSize: 32,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTone.card,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: <Widget>[
            for (final (String label, String value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: Text(label, style: AppText.listSubtitle)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: AppText.listTitle,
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
