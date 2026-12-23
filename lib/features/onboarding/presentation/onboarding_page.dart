import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/accessible_tap_target.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/application/farmer_session.dart';
import '../../auth/presentation/farmer_auth_page.dart';
import '../../home/presentation/dashboard_page.dart';
import '../application/onboarding_status.dart';

/// First screen of the app. Home replaces it after the intro is finished.
class AppStart extends ConsumerWidget {
  const AppStart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool? completed = ref.watch(onboardingCompletedProvider);
    if (completed == null) {
      return Scaffold(backgroundColor: pageBackground(context));
    }
    if (!completed) {
      return const OnboardingPage();
    }
    if (!ref.watch(farmerSessionProvider)) {
      return const FarmerAuthPage();
    }
    return const DashboardPage();
  }
}

/// Four intro pages: icon, title, subtitle, pager, then Next or Get Started.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  static const Key iconKey = Key('onboarding-icon');
  static const Key pagerKey = Key('onboarding-pager');

  static const double iconSize = 84;
  static const double afterIcon = 14;
  static const double afterTitle = 14;
  static const double afterBody = 32;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    _pages.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _finish() {
    ref.read(farmerSessionProvider.notifier).signOut();
    ref.read(onboardingCompletedProvider.notifier).complete();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<_Slide> slides = _slides(l10n);
    final bool last = _page == slides.length - 1;

    return Scaffold(
      backgroundColor: pageBackground(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Column(
            children: <Widget>[
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: slides.length,
                  onPageChanged: (int page) => setState(() => _page = page),
                  itemBuilder: (BuildContext context, int index) {
                    return _SlideView(
                      slide: slides[index],
                      page: index,
                      count: slides.length,
                      pageLabel: l10n.onboardingPageLabel(
                        index + 1,
                        slides.length,
                      ),
                    );
                  },
                ),
              ),
              AppButton(
                label: last ? l10n.onboardingGetStarted : l10n.onboardingNext,
                trailing: last ? null : Icons.arrow_forward,
                onPressed: last ? _finish : _next,
              ),
              AccessibleTapTarget(
                semanticLabel: l10n.onboardingSkip,
                onTap: _finish,
                child: Text(
                  l10n.onboardingSkip,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontFamilyFallback: AppTheme.fontFamilyFallback,
                    color: AppTone.muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_Slide> _slides(AppLocalizations l10n) {
    return <_Slide>[
      _Slide(
        icon: Icons.spa_outlined,
        title: l10n.onboardingWelcomeTitle,
        message: l10n.onboardingWelcomeBody,
      ),
      _Slide(
        icon: Icons.light_mode_outlined,
        title: l10n.onboardingWeatherTitle,
        message: l10n.onboardingWeatherBody,
      ),
      _Slide(
        icon: Icons.account_balance_outlined,
        title: l10n.onboardingCreditTitle,
        message: l10n.onboardingCreditBody,
      ),
      _Slide(
        icon: Icons.verified_user_outlined,
        title: l10n.onboardingDataTitle,
        message: l10n.onboardingDataBody,
      ),
    ];
  }
}

class _Slide {
  const _Slide({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;
}

class _SlideView extends StatelessWidget {
  const _SlideView({
    required this.slide,
    required this.page,
    required this.count,
    required this.pageLabel,
  });

  final _Slide slide;
  final int page;
  final int count;
  final String pageLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AppColors.greenBackground,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          key: OnboardingPage.iconKey,
                          dimension: OnboardingPage.iconSize,
                          child: Icon(
                            slide.icon,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: OnboardingPage.afterIcon),
                    Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontFamilyFallback: AppTheme.fontFamilyFallback,
                        color: AppTone.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: OnboardingPage.afterTitle),
                    Text(
                      slide.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontFamilyFallback: AppTheme.fontFamilyFallback,
                        color: AppTone.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: OnboardingPage.afterBody),
                    _Pager(page: page, count: count, label: pageLabel),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({required this.page, required this.count, required this.label});

  final int page;
  final int count;
  final String label;

  static const double _dot = 6;
  static const double _activeWidth = 18;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Row(
        key: OnboardingPage.pagerKey,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int index = 0; index < count; index++) ...<Widget>[
            if (index > 0) const SizedBox(width: _gap),
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: index == page
                      ? AppColors.buttonFill
                      : AppColors.toggleOff,
                  borderRadius: BorderRadius.circular(_dot),
                ),
                child: SizedBox(
                  width: index == page ? _activeWidth : _dot,
                  height: _dot,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
