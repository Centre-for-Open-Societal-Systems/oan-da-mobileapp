import 'dart:ui' show PathMetric;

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

  static const Color _gold = Color(0xFFD4AF37);
  static const Color _overlay = Color(0xCC12301F);
  static const Color _cream = Color(0xFFF2EFE4);
  static const Color _ctaInk = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            AppImages.signinHighland,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (BuildContext context, Object error, StackTrace? _) {
              return const ColoredBox(color: Color(0xFF12301F));
            },
          ),
          const ColoredBox(color: _overlay),
          CustomPaint(
            painter: _GoldContourPainter(color: _gold.withValues(alpha: 0.55)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              safe.top + 20,
              24,
              safe.bottom + 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _MinistryHeader(l10n: l10n),
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          return SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  SizedBox(
                                    height: constraints.maxHeight * 0.12,
                                  ),
                                  Text(
                                    l10n.signInHeroTitle,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontFamilyFallback:
                                          AppTheme.fontFamilyFallback,
                                      color: AppColors.onFilled,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.signInPortalName,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontFamilyFallback:
                                          AppTheme.fontFamilyFallback,
                                      color: _gold,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l10n.signInHeroBody,
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontFamilyFallback:
                                          AppTheme.fontFamilyFallback,
                                      color: AppColors.onFilled.withValues(
                                        alpha: 0.92,
                                      ),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      height: 1.45,
                                    ),
                                  ),
                                  SizedBox(
                                    height: constraints.maxHeight * 0.18,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 168,
                      maxWidth: 280,
                    ),
                    child: Semantics(
                      button: true,
                      label: l10n.signInCta,
                      child: GestureDetector(
                        key: signInButtonKey,
                        behavior: HitTestBehavior.opaque,
                        onTap: onSignIn,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: _cream,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  l10n.signInCta,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontFamilyFallback:
                                        AppTheme.fontFamilyFallback,
                                    color: _ctaInk,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '→',
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontFamily,
                                    fontFamilyFallback:
                                        AppTheme.fontFamilyFallback,
                                    color: _ctaInk,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: AppColors.onFilled.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.officialSecurePortal,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontFamilyFallback: AppTheme.fontFamilyFallback,
                          color: AppColors.onFilled.withValues(alpha: 0.85),
                          fontSize: 12,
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
        SvgPicture.asset(AppImages.ministryWheat, width: 44, height: 44),
        const SizedBox(width: 12),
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
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.federalDemocraticRepublic,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontFamilyFallback: AppTheme.fontFamilyFallback,
                  color: AppColors.onFilled.withValues(alpha: 0.95),
                  fontSize: 12,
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

/// Soft dashed gold contour across the landing photo.
class _GoldContourPainter extends CustomPainter {
  const _GoldContourPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final Path path = Path()
      ..moveTo(size.width * -0.05, size.height * 0.42)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.28,
        size.width * 0.55,
        size.height * 0.55,
        size.width * 1.05,
        size.height * 0.38,
      );

    _drawDashedPath(canvas, path, paint, dash: 3.5, gap: 5.5);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = distance + dash;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GoldContourPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
