import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Icon, title, and short line for a list that has nothing to show.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  static const double iconCircle = 80;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.statusFill,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: iconCircle,
            child: Icon(icon, color: AppColors.body, size: 32),
          ),
        ),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: AppText.welcome),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppText.listSubtitle.copyWith(fontSize: 14, height: 1.4),
        ),
      ],
    );
  }
}
