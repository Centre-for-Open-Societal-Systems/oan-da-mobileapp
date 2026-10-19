import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/prompt_screen.dart';
import '../data/pest_camera_access.dart';
import 'capture_screen.dart';

/// Asks for the camera until the farmer chooses Allow.
class PestCameraPrompt extends ConsumerWidget {
  const PestCameraPrompt({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PromptScreen(
      icon: Icons.photo_camera_outlined,
      iconColor: AppColors.toggleOnEnd,
      iconBackground: AppColors.greenBackground,
      title: l10n.allowCameraTitle,
      message: l10n.allowCameraMessage,
      primaryLabel: l10n.allow,
      secondaryLabel: l10n.notNow,
      onPrimary: () async {
        await PestCameraAccess.grant(ref.read(appDatabaseProvider));
        if (!context.mounted) {
          return;
        }
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const PestIdentifyPage()),
        );
      },
      onSecondary: () => Navigator.of(context).maybePop(),
    );
  }
}
