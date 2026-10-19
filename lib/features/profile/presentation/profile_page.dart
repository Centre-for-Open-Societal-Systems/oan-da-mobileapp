import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/prompts/app_prompts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/screen_app_bar.dart';
import 'edit_profile_page.dart';
import '../application/farmer_profile.dart';

class FarmerProfilePage extends ConsumerWidget {
  const FarmerProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FarmerProfile profile =
        ref.watch(farmerProfileProvider).value ?? FarmerProfile.defaults;
    final FarmerProfile shown = profile.resolved(l10n);
    final String crops = joinOptionLabels(
      l10n,
      cropCatalog,
      shown.cropIds,
      cropLabel,
    );
    final String livestock = joinOptionLabels(
      l10n,
      livestockCatalog,
      shown.livestockIds,
      livestockLabel,
    );

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: Column(
        children: <Widget>[
          ScreenAppBar(
            title: l10n.myProfile,
            spoken: <String>[
              l10n.myProfile,
              shown.name,
              shown.faydaId,
              shown.location,
              l10n.landSize,
              l10n.cropsGrown,
              crops,
              l10n.livestockOwned,
              livestock,
            ].join('. '),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: <Widget>[
                const Center(child: _Avatar()),
                const SizedBox(height: 16),
                Text(
                  shown.name,
                  textAlign: TextAlign.center,
                  style: AppText.welcome,
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.faydaId}: ${shown.faydaId}',
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle,
                ),
                const SizedBox(height: 2),
                Text(
                  shown.location,
                  textAlign: TextAlign.center,
                  style: AppText.listSubtitle,
                ),
                const SizedBox(height: 20),
                _DetailCard(
                  rows: <(String, String)>[
                    (
                      l10n.landSize,
                      '${shown.landHectares} ${l10n.hectareUnit}',
                    ),
                    (l10n.cropsGrown, crops),
                    (l10n.livestockOwned, livestock),
                  ],
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: l10n.editProfile,
                  trailing: Icons.edit_outlined,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EditProfilePage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppButton.gap),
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
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  static const double size = 80;

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(Icons.person, color: AppColors.onFilled, size: 36),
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
