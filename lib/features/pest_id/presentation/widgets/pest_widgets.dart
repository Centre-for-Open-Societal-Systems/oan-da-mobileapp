import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/screen_app_bar.dart';

class PestPhotoView extends StatelessWidget {
  const PestPhotoView({super.key, this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final String label = AppLocalizations.of(context).pestId;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: SizedBox(
        width: double.infinity,
        height: 210,
        child: bytes == null
            ? const ColoredBox(
                color: AppColors.greenBackground,
                child: Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.toggleOnEnd,
                  size: 36,
                ),
              )
            : Image.memory(
                bytes!,
                fit: BoxFit.cover,
                semanticLabel: label,
                cacheWidth: 480,
                cacheHeight: 420,
                filterQuality: FilterQuality.low,
              ),
      ),
    );
  }
}

/// Light green strip used at the bottom of Pest ID screens.
class PestOfflineBar extends StatelessWidget {
  const PestOfflineBar({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.greenBackground,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.cloud_outlined,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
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

/// Capture, identifying, and results use a light bar. Home stays green.
ScreenAppBar pestLightBar({
  required String title,
  required String spoken,
}) {
  return ScreenAppBar(
    title: title,
    spoken: spoken,
    backgroundColor: AppTone.page,
    foregroundColor: AppTone.ink,
    readScreenColor: AppColors.primary,
  );
}

class PestIconBadge extends StatelessWidget {
  const PestIconBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 72,
        child: Icon(icon, color: AppColors.toggleOnEnd, size: 30),
      ),
    );
  }
}
