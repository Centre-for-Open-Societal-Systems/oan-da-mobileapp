import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/accessible_tap_target.dart';

/// Shared top of the sign-in and create-account screens.
class AuthFrame extends StatelessWidget {
  const AuthFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            children: <Widget>[
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: AppText.pageTitle,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: AppText.listSubtitle.copyWith(
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const _LanguageSwitch(),
                            const SizedBox(height: 24),
                            child,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageChoice {
  const _LanguageChoice(this.code, this.label);

  final String code;
  final String label;
}

/// Pill switch used on sign-in and create account. Names stay in each language.
class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  static const List<_LanguageChoice> _choices = <_LanguageChoice>[
    _LanguageChoice('en', 'English'),
    _LanguageChoice('am', 'አማርኛ'),
    _LanguageChoice('om', 'Afaan Oromo'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String code = ref.watch(appLocaleProvider).languageCode;
    final bool dark = AppTone.isDark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? AppColors.darkCard : AppColors.serviceBackground,
        borderRadius: const BorderRadius.all(Radius.circular(100)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: <Widget>[
            for (final _LanguageChoice choice in _choices)
              Expanded(
                child: _LanguageSegment(
                  label: choice.label,
                  selected: code == choice.code,
                  onTap: () {
                    ref
                        .read(appLocaleProvider.notifier)
                        .setLocale(Locale(choice.code));
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageSegment extends StatelessWidget {
  const _LanguageSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = AppTone.isDark;
    final Color fill = dark ? AppColors.darkPositive : AppColors.primary;
    final Color selectedText = dark ? AppColors.darkPage : AppColors.onFilled;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? fill : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(100)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.listSubtitle.copyWith(
                color: selected ? selectedText : AppTone.ink,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthLinkLine extends StatelessWidget {
  const AuthLinkLine({
    super.key,
    required this.lead,
    required this.action,
    required this.onTap,
  });

  final String lead;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(lead, style: AppText.listSubtitle.copyWith(fontSize: 14)),
        const SizedBox(width: 4),
        AccessibleTapTarget(
          semanticLabel: action,
          onTap: onTap,
          child: Text(
            action,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              color: AppTone.link,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.2,
              decoration: TextDecoration.underline,
              decorationColor: AppTone.link,
            ),
          ),
        ),
      ],
    );
  }
}

