import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Checkbox used across the app: a filled green square with a white tick
/// when on, and a plain grey square when off.
///
/// Leave [onChanged] null when the surrounding row handles the tap.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.tapTarget = size,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Side of the tappable square around the box. Raise it for a checkbox
  /// that stands alone.
  final double tapTarget;

  static const double size = 22;

  @override
  Widget build(BuildContext context) {
    final Widget box = DecoratedBox(
      decoration: BoxDecoration(
        color: value ? AppColors.primary : AppColors.toggleOff,
        borderRadius: const BorderRadius.all(Radius.circular(6)),
      ),
      child: SizedBox.square(
        dimension: size,
        child: value
            ? const Icon(Icons.check, size: 16, color: AppColors.onFilled)
            : null,
      ),
    );
    final ValueChanged<bool>? changed = onChanged;
    final Widget target = tapTarget > size
        ? SizedBox.square(
            dimension: tapTarget,
            child: Center(child: box),
          )
        : box;
    if (changed == null) {
      return target;
    }
    return Semantics(
      checked: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => changed(!value),
        child: target,
      ),
    );
  }
}
