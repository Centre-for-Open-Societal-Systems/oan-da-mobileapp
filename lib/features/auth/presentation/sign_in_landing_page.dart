import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_images.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Full-bleed welcome screen shown before the sign-in form.
class SignInLandingPage extends StatelessWidget {
  const SignInLandingPage({super.key, required this.onSignIn});

  static const Key signInButtonKey = Key('sign-in-landing-cta');

  final VoidCallback onSignIn;

  static const Color _gold = Color(0xFFE8B84B);
  static const Color _cream = Color(0xFFF2EFE4);
  static const Color _ctaInk = Color(0xFF2F5D3A);

  /// Height over width of [AppImages.siginBgImage2] (858 x 1832).
  static const double _bgAspect = 1832 / 858;

  /// Where the text under the dashed curve starts, as a share of the image.
  static const double _belowCurve = 0.525;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final Size screen = MediaQuery.sizeOf(context);

    final double top = math.max(safe.top + 12, 32);
    final double bottom = math.max(safe.bottom + 12, 28);
    final double footerGap = ((screen.height - 560) * 0.3).clamp(24, 88);
    final double headingGap = (screen.height * 0.035).clamp(16, 32);
    final double headingSize =
        (math.min(screen.width, screen.height * 0.6) * 0.115).clamp(34, 48);

    // The image is drawn with BoxFit.cover, centered.
    final double bgHeight = math.max(screen.height, screen.width * _bgAspect);
    final double belowCurve =
        (screen.height - bgHeight) / 2 + bgHeight * _belowCurve - top;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            AppImages.siginBgImage2,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (BuildContext context, Object error, StackTrace? _) {
              return const ColoredBox(color: Color(0xFF12301F));
            },
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, top, 20, bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    // Leave room for the text below on short
                                    // screens.
                                    minHeight: math.max(
                                      0,
                                      math.min(
                                        belowCurve,
                                        constraints.maxHeight - 140,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      _MinistryHeader(l10n: l10n),
                                      SizedBox(height: headingGap),
                                      Text(
                                        l10n.signInHeroTitle,
                                        style: TextStyle(
                                          fontFamily: AppTheme.fontFamily,
                                          fontFamilyFallback:
                                              AppTheme.fontFamilyFallback,
                                          color: AppColors.onFilled,
                                          fontSize: headingSize,
                                          fontWeight: FontWeight.w700,
                                          height: 1.15,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                    ],
                                  ),
                                ),
                                Text(
                                  l10n.signInPortalName,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontFamilyFallback:
                                        AppTheme.fontFamilyFallback,
                                    color: _gold,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.signInHeroBody,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontFamilyFallback:
                                        AppTheme.fontFamilyFallback,
                                    color: Color(0xFFBFDDCD),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    height: 1.55,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.signInCta,
                  child: GestureDetector(
                    key: signInButtonKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: onSignIn,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: const BoxDecoration(
                        color: _cream,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              l10n.signInCta,
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontFamilyFallback: AppTheme.fontFamilyFallback,
                                color: _ctaInk,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          const Icon(
                            Icons.arrow_forward,
                            size: 20,
                            color: _ctaInk,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: footerGap),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    SvgPicture.asset(
                      AppImages.shieldCheck,
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        l10n.officialSecurePortal,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontFamilyFallback: AppTheme.fontFamilyFallback,
                          color: Color(0x99FFFFFF),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MinistryHeader extends StatelessWidget {
  const _MinistryHeader({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SvgPicture.asset(AppImages.siginCrop, width: 48, height: 48),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.ministryOfAgriculture,
                style: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  color: SignInLandingPage._gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.federalDemocraticRepublic,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  color: AppColors.onFilled.withValues(alpha: 0.95),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
