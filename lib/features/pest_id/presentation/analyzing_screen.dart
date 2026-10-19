import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/notice_banner.dart';
import '../data/pest_classifier_service.dart';
import 'result_screen.dart';
import 'widgets/pest_widgets.dart';

/// Shows the on-device match while it is ready to open.
class PestAnalyzingPage extends StatelessWidget {
  const PestAnalyzingPage({super.key, required this.photo});

  final Uint8List photo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PestIdResult result = OnDevicePestModel.identify(photo);
    final String matching = l10n.matchingClasses(
      OnDevicePestModel.classes.length,
    );
    final String spoken = <String>[
      l10n.identifying,
      l10n.analyzingImage,
      matching,
      l10n.onDeviceModel,
      l10n.pestKeepOpen,
      l10n.viewResult,
    ].join('. ');

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            pestLightBar(title: l10n.identifying, spoken: spoken),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: <Widget>[
                  PestPhotoView(bytes: photo),
                  const SizedBox(height: 28),
                  const Center(child: PestIconBadge(icon: Icons.search)),
                  const SizedBox(height: 16),
                  Text(
                    l10n.analyzingImage,
                    textAlign: TextAlign.center,
                    style: AppText.welcome,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    matching,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.onDeviceModel,
                    textAlign: TextAlign.center,
                    style: AppText.listSubtitle.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  NoticeBanner(
                    data: NoticeBannerData(
                      icon: Icons.info_outline,
                      label: l10n.pestKeepOpen,
                      background: AppColors.greenBackground,
                      foreground: AppColors.toggleOnEnd,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: AppButton(
                label: l10n.viewResult,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PestResultPage(result: result, photo: photo),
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
