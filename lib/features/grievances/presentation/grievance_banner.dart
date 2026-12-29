import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';

enum GrievanceBannerTone { success, warning, error }

/// Coloured notice on the grievance pages.
class GrievanceBanner extends StatelessWidget {
  const GrievanceBanner({
    super.key,
    required this.tone,
    required this.title,
    this.message = '',
    this.child,
  });

  final GrievanceBannerTone tone;
  final String title;
  final String message;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color accent, IconData icon) = switch (tone) {
      GrievanceBannerTone.success => (
        AppColors.greenBackground,
        AppColors.visitGreen,
        Icons.check_circle_outline,
      ),
      GrievanceBannerTone.warning => (
        AppColors.warningFill,
        AppColors.warningText,
        Icons.error_outline,
      ),
      GrievanceBannerTone.error => (
        const Color(0xFFFEE2E2),
        AppColors.error,
        Icons.error_outline,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppText.listTitle.copyWith(
                        fontSize: 14,
                        color: accent,
                      ),
                    ),
                    if (message.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: AppText.listSubtitle.copyWith(
                          fontSize: 13,
                          height: 1.35,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                    if (child != null) ...<Widget>[
                      const SizedBox(height: 8),
                      child!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
