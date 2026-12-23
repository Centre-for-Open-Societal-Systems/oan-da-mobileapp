import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/core/widgets/search_clear_button.dart';

void main() {
  testWidgets('search clear is a small primary close icon', (
    WidgetTester tester,
  ) async {
    final TextEditingController controller = TextEditingController(text: 'he');
    addTearDown(controller.dispose);
    var cleared = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SearchClearButton(
            controller: controller,
            onCleared: () => cleared = true,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsOneWidget);
    final Icon icon = tester.widget<Icon>(find.byIcon(Icons.close));
    expect(icon.size, 18);
    expect(icon.color, AppColors.primary);

    final Size size = tester.getSize(find.byKey(const Key('search-clear')));
    expect(size.width, lessThan(40));
    expect(size.height, lessThan(40));

    final IconButton button = tester.widget<IconButton>(
      find.byKey(const Key('search-clear')),
    );
    expect(button.style?.side?.resolve(<WidgetState>{}), BorderSide.none);
    expect(
      button.style?.backgroundColor?.resolve(<WidgetState>{}),
      Colors.transparent,
    );

    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(cleared, isTrue);
    expect(find.byIcon(Icons.close), findsNothing);
  });
}
