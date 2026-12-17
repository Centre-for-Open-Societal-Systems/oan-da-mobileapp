import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/core/widgets/accessible_tap_target.dart';
import 'package:open_agri_net/core/widgets/app_button.dart';
import 'package:open_agri_net/core/widgets/app_toggle.dart';

void main() {
  test('English and Amharic catalogs resolve offline', () {
    final AppLocalizations am = lookupAppLocalizations(const Locale('am'));
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    expect(am.homeTitle, 'የእርሻ መዝገቦች');
    expect(am.pendingCount(2), '2 ለማመሳሰል በመጠበቅ ላይ');
    expect(en.save, 'Save');
  });

  test('every theme pair meets WCAG 2.1 AA contrast', () {
    for (final (Color foreground, Color background)
        in AppColors.contrastPairs) {
      expect(contrastRatio(foreground, background), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('padding around a small icon still receives the tap', (
    WidgetTester tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AccessibleTapTarget(
            semanticLabel: 'Delete',
            onTap: () => taps += 1,
            child: const Icon(Icons.delete_outline),
          ),
        ),
      ),
    );

    final Size size = tester.getSize(find.byType(AccessibleTapTarget));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    final Rect rect = tester.getRect(find.byType(AccessibleTapTarget));
    await tester.tapAt(rect.topLeft + const Offset(1, 1));
    expect(taps, 1);
  });

  testWidgets('filled buttons keep a 48 px minimum box', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: FilledButton(onPressed: () {}, child: const Text('Save')),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('primary and secondary buttons share one full-width style', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Column(
            children: <Widget>[
              AppButton(label: 'Revoke access', onPressed: () {}),
              const SizedBox(height: AppButton.gap),
              AppButton.secondary(label: 'Cancel', onPressed: () {}),
            ],
          ),
        ),
      ),
    );

    final Finder buttons = find.byType(FilledButton);
    expect(buttons, findsNWidgets(2));
    expect(tester.getSize(buttons.at(0)).height, AppButton.height);
    expect(tester.getSize(buttons.at(1)).height, AppButton.height);
    expect(
      tester.getSize(buttons.at(0)).width,
      tester.getSize(buttons.at(1)).width,
    );

    final ButtonStyle primary = tester
        .widget<FilledButton>(buttons.at(0))
        .style!;
    final ButtonStyle secondary = tester
        .widget<FilledButton>(buttons.at(1))
        .style!;
    expect(
      primary.backgroundColor!.resolve(<WidgetState>{}),
      AppColors.buttonFill,
    );
    expect(
      primary.foregroundColor!.resolve(<WidgetState>{}),
      AppColors.onFilled,
    );
    expect(
      secondary.backgroundColor!.resolve(<WidgetState>{}),
      AppColors.screenBackground,
    );
    expect(
      secondary.foregroundColor!.resolve(<WidgetState>{}),
      AppColors.outlinedLabel,
    );
    expect(
      secondary.foregroundColor!.resolve(<WidgetState>{WidgetState.disabled}),
      AppColors.textPrimary,
    );
  });

  testWidgets('toggle keeps a 44 by 26 track and a 48 px hit target', (
    WidgetTester tester,
  ) async {
    var on = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return AppToggle(
                value: on,
                semanticLabel: 'Share data',
                onChanged: (bool value) => setState(() => on = value),
              );
            },
          ),
        ),
      ),
    );

    final Size hit = tester.getSize(find.byType(AppToggle));
    expect(hit.width, greaterThanOrEqualTo(48));
    expect(hit.height, greaterThanOrEqualTo(48));

    final Finder track = find.byType(AnimatedContainer);
    expect(tester.getSize(track), const Size(44, 26));

    BoxDecoration decoration() {
      return tester.widget<AnimatedContainer>(track).decoration!
          as BoxDecoration;
    }

    expect(decoration().color, AppColors.toggleOff);
    expect(decoration().gradient, isNull);
    expect(
      decoration().borderRadius,
      const BorderRadius.all(Radius.circular(20)),
    );

    final Rect rect = tester.getRect(find.byType(AppToggle));
    await tester.tapAt(rect.topLeft + const Offset(1, 1));
    await tester.pump();
    expect(on, isTrue);
    expect(decoration().color, isNull);
    expect(decoration().gradient, AppColors.toggleOnGradient);

    await tester.tap(find.byType(AppToggle));
    await tester.pump();
    expect(on, isFalse);
    expect(decoration().color, AppColors.toggleOff);
  });
}
