import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';

class FarmerAvatar extends StatelessWidget {
  const FarmerAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.greenBackground,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 42,
        child: Center(
          child: Text(
            initials,
            style: AppText.listTitle.copyWith(
              color: AppColors.primary,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class OutlineAction extends StatelessWidget {
  const OutlineAction({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: AppText.listTitle.copyWith(
                color: AppColors.primary,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration reportCardDecoration() {
  return BoxDecoration(
    color: AppTone.card,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    border: Border.all(color: AppColors.buttonBorder),
  );
}

/// Numbered crop or livestock stages. [current] is the filled green row.
class ReportStageList extends StatelessWidget {
  const ReportStageList({
    super.key,
    required this.titles,
    required this.current,
    required this.onTap,
  });

  final List<String> titles;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        if (titles.length > 1)
          const Positioned(
            left: 29,
            top: 30,
            bottom: 30,
            child: SizedBox(
              width: 2,
              child: ColoredBox(color: AppColors.primary),
            ),
          ),
        Column(
          children: <Widget>[
            for (int index = 0; index < titles.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(height: 10),
              _StageTile(
                index: index,
                title: titles[index],
                active: index == current,
                onTap: () => onTap(index),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.index,
    required this.title,
    required this.active,
    required this.onTap,
  });

  final int index;
  final String title;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = active ? AppColors.onFilled : AppColors.textPrimary;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.buttonBorder,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.surface,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    border: Border.all(
                      color: active
                          ? AppColors.primary
                          : AppColors.buttonBorder,
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: AppText.listTitle.copyWith(
                          color: active
                              ? AppColors.onFilled
                              : AppColors.primary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.listTitle.copyWith(color: ink, fontSize: 16),
                  ),
                ),
                Icon(Icons.chevron_right, color: ink, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
