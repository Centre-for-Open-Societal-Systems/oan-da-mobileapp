import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/application/app_preferences.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'accessible_tap_target.dart';
import 'read_screen_button.dart';

/// Green title bar for every screen except home.
///
/// Back sits on the left, the screen title in the middle, and Read Screen
/// on the right. Read Screen speaks [spoken], or the title when that is empty.
class ScreenAppBar extends ConsumerWidget {
  const ScreenAppBar({
    super.key,
    required this.title,
    this.spoken,
    this.onBack,
    this.backgroundColor = AppColors.primary,
    this.foregroundColor = AppColors.onFilled,
    this.readScreenColor = AppColors.onFilled,
    this.showReadScreen = true,
  });

  final String title;
  final String? spoken;
  final VoidCallback? onBack;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color readScreenColor;
  final bool showReadScreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool readScreen = ref.watch(appPreferencesProvider).readScreen;
    final String announcement = (spoken == null || spoken!.trim().isEmpty)
        ? title
        : spoken!.trim();

    return ColoredBox(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
          child: Row(
            children: <Widget>[
              AccessibleTapTarget(
                semanticLabel: MaterialLocalizations.of(context)
                    .backButtonTooltip,
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                child: Icon(Icons.arrow_back, color: foregroundColor),
              ),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: foregroundColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
              if (showReadScreen && readScreen)
                ReadScreenButton(
                  label: l10n.readScreen,
                  spoken: announcement,
                  color: readScreenColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
