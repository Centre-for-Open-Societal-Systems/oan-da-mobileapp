import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../constants/app_images.dart';
import '../speech/read_aloud.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Speaks [spoken] when the farmer taps Read Screen.
///
/// [spoken] is the text of the screen that is open. A second tap stops it,
/// and leaving the screen stops it too.
class ReadScreenButton extends StatefulWidget {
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
  State<ReadScreenButton> createState() => _ReadScreenButtonState();
}

class _ReadScreenButtonState extends State<ReadScreenButton> {
  final String _id = UniqueKey().toString();

  @override
  void dispose() {
    ReadAloud.instance.stop(_id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final String spoken = widget.spoken.trim();
          if (spoken.isEmpty) {
            return;
          }
          SemanticsService.sendAnnouncement(
            View.of(context),
            spoken,
            Directionality.of(context),
          );
          ReadAloud.instance.toggle(
            id: _id,
            text: spoken,
            languageCode: Localizations.localeOf(context).languageCode,
          );
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _ReadScreenMark(color: widget.color),
                const SizedBox(height: 2),
                SizedBox(
                  width: 72,
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontFamilyFallback: AppTheme.fontFamilyFallback,
                      color: widget.color,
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
