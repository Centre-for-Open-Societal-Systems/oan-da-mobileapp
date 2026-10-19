import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../constants/app_images.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Speaks [spoken] when the farmer taps Read Screen.
class ReadScreenButton extends StatelessWidget {
  const ReadScreenButton({
    super.key,
    required this.label,
    required this.spoken,
    this.color = AppColors.onFilled,
  });

  final String label;
  final String spoken;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          SemanticsService.sendAnnouncement(
            View.of(context),
            spoken,
            Directionality.of(context),
          );
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _ReadScreenMark(color: color),
                const SizedBox(height: 2),
                SizedBox(
                  width: 72,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: color,
                      fontSize: 10,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                    ),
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

class _ReadScreenMark extends StatelessWidget {
  const _ReadScreenMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppImages.readScreen,
      width: 22,
      height: 20,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
    );
  }
}
