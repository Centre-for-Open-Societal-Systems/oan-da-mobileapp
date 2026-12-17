import 'package:flutter/material.dart';

import '../theme/app_text.dart';

class NoticeBannerData {
  const NoticeBannerData({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    this.iconColor,
    this.borderColor,
    this.id,
  });

  final String? id;
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color? iconColor;
  final Color? borderColor;
}

/// Full-width notice. The row is at least 48 px tall so the whole banner taps.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, required this.data, this.onTap});

  final NoticeBannerData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: data.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: data.background,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: data.borderColor == null
                ? null
                : Border.all(color: data.borderColor!),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: <Widget>[
                  Icon(data.icon, color: data.iconColor ?? data.foreground),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      data.label,
                      style: AppText.listTitle.copyWith(color: data.foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
