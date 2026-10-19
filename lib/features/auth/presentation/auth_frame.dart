import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../settings/presentation/select_language_page.dart';

/// Shared top of the sign-in and create-account screens.
class AuthFrame extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool amharic = ref.watch(appLocaleProvider).languageCode == 'am';
    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerRight,
                child: _LanguageChip(
                  label: amharic ? l10n.amharic : l10n.english,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SelectLanguagePage(),
                      ),
                    );
                  },
                ),
              ),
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

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.label, required this.onTap});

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
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTone.card,
            borderRadius: const BorderRadius.all(Radius.circular(100)),
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              label,
              style: AppText.listSubtitle.copyWith(
                color: AppTone.ink,
                fontWeight: FontWeight.w600,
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

