import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'accessible_tap_target.dart';

/// Pill switch used across the app.
///
/// The painted track is 44×26. The hit target stays 48×48 so the padding
/// around the track still receives the tap.
class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;

  static const double trackWidth = 44;
  static const double trackHeight = 26;
  static const double radius = 20;
  static const double inset = 3;
  static const double thumbSize = trackHeight - (inset * 2);

  static const Duration _motion = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final bool enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          width: AccessibleTapTarget.minExtent,
          height: AccessibleTapTarget.minExtent,
          child: Center(child: _Track(on: value)),
        ),
      ),
    );
  }
}

class _Track extends StatelessWidget {
  const _Track({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppToggle._motion,
      curve: Curves.easeOut,
      width: AppToggle.trackWidth,
      height: AppToggle.trackHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppToggle.inset),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(AppToggle.radius)),
        color: on ? null : AppColors.toggleOff,
        gradient: on ? AppColors.toggleOnGradient : null,
      ),
      child: AnimatedAlign(
        duration: AppToggle._motion,
        curve: Curves.easeOut,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(dimension: AppToggle.thumbSize),
        ),
      ),
    );
  }
}
