import 'package:flutter/material.dart';

import '../common/app_images.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'accessible_tap_target.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.mark,
    required this.title,
    required this.notificationsLabel,
    required this.profileLabel,
    this.onNotifications,
    this.onProfile,
    this.onBack,
  });

  final String mark;
  final String title;
  final String notificationsLabel;
  final String profileLabel;
  final VoidCallback? onNotifications;
  final VoidCallback? onProfile;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(onBack == null ? 16 : 4, 8, 8, 12),
          child: Row(
            children: <Widget>[
              if (onBack != null)
                AccessibleTapTarget(
                  semanticLabel: MaterialLocalizations.of(context)
                      .backButtonTooltip,
                  onTap: onBack,
                  child: const Icon(
                    Icons.arrow_back,
                    color: AppColors.onFilled,
                  ),
                ),
              Semantics(
                label: mark,
                image: true,
                child: Image.asset(
                  AppImages.logo,
                  height: 28,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppText.section.copyWith(color: AppColors.onFilled),
                ),
              ),
              AccessibleTapTarget(
                semanticLabel: notificationsLabel,
                onTap: onNotifications,
                child: const Icon(
                  Icons.notifications_none,
                  color: AppColors.onFilled,
                ),
              ),
              AccessibleTapTarget(
                semanticLabel: profileLabel,
                onTap: onProfile,
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.onFilled,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
