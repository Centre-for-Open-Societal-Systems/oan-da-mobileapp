import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';

/// Continuous rule beside the visit times. [child] is the stacked cards.
class VisitTimeRail extends StatelessWidget {
  const VisitTimeRail({super.key, required this.child});

  final Widget child;

  static const double timeWidth = 48;
  static const double gap = 28;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        child,
        const Positioned(
          left: timeWidth + (gap / 2),
          top: 0,
          bottom: 0,
          width: 1,
          child: ColoredBox(color: AppColors.visitRail),
        ),
      ],
    );
  }
}

BoxDecoration visitCardDecoration() {
  return BoxDecoration(
    color: AppTone.card,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    border: Border.all(color: AppColors.homeCardBorder),
  );
}

/// Summary count for Planned, Overdue, Completed, or Missed / rescheduled.
class VisitSummaryCard extends StatelessWidget {
  const VisitSummaryCard({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String value;
  final String caption;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: visitCardDecoration(),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: accent, child: const SizedBox(width: 4)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SizedBox(
                              height: 32,
                              width: double.infinity,
                              child: Text(
                                label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.listSubtitle.copyWith(
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              value,
                              style: AppText.pageTitle.copyWith(
                                fontSize: 26,
                                color: accent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              caption,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(10),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(icon, color: accent, size: 20),
                        ),
                      ),
                    ],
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

/// Side-by-side action. [AppButton] asks for infinite width, which a row
/// cannot give, so visit screens use this sized button instead.
class VisitActionButton extends StatelessWidget {
  const VisitActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.enabled = true,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;
  final bool enabled;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color background = !enabled
        ? AppColors.disabledFill
        : (filled ? AppColors.confirmFill : AppColors.surface);
    final Color foreground = !enabled
        ? AppColors.body
        : (filled ? AppColors.onFilled : AppColors.outlinedLabel);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            border: Border.all(
              color: enabled ? AppColors.confirmFill : AppColors.disabledFill,
            ),
          ),
          child: SizedBox(
            height: 48,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, color: foreground, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontFamilyFallback: AppTheme.fontFamilyFallback,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ).copyWith(color: foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact green outline used for Schedule and Open in maps.
class VisitPill extends StatelessWidget {
  const VisitPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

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
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            border: Border.all(color: AppColors.confirmFill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, color: AppColors.outlinedLabel, size: 16),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppText.listTitle.copyWith(
                    color: AppColors.outlinedLabel,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class VisitLink extends StatelessWidget {
  const VisitLink({super.key, required this.label, required this.onTap});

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
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            label,
            style: AppText.listTitle.copyWith(
              color: AppColors.outlinedLabel,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
