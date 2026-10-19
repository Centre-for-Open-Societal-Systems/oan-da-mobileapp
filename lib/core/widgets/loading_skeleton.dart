import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Gray bars and a loading line, used while a page is still reading data.
class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        children: <Widget>[
          const _Bar(height: 28, widthFactor: 0.46),
          const SizedBox(height: 16),
          const _Bar(height: 92),
          const SizedBox(height: 12),
          const _Bar(height: 64),
          const SizedBox(height: 12),
          const _Bar(height: 64),
          const SizedBox(height: 12),
          const _Bar(height: 36, widthFactor: 0.72),
          const SizedBox(height: 28),
          Text(label, style: AppText.listSubtitle),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, this.widthFactor = 1});

  final double height;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.statusFill,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: SizedBox(height: height, width: double.infinity),
        ),
      ),
    );
  }
}
