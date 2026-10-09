import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Tappable city field. Opens the city list.
class CitySelector extends StatelessWidget {
  const CitySelector({super.key, required this.cityName, required this.onTap});

  final String cityName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: cityName,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.toggleOnEnd,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(cityName, style: AppText.listTitle)),
                  const Icon(Icons.chevron_right, color: AppColors.body),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
