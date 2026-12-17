import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_images.dart';
import 'accessible_tap_target.dart';

/// Screen back control. [color] tints the chevron on a filled bar so it
/// stays visible; a light page keeps the green stroke from the asset.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed, this.color});

  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AccessibleTapTarget(
      semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
      onTap: onPressed ?? () => Navigator.of(context).maybePop(),
      child: SvgPicture.asset(
        AppImages.btnBack,
        width: 48,
        height: 48,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
      ),
    );
  }
}
