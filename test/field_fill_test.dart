import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/widgets/app_text_field.dart';
import 'package:open_agri_net/core/widgets/picker_field.dart';

void main() {
  testWidgets('filled fields are light green and empty fields stay white', (
    WidgetTester tester,
  ) async {
    final TextEditingController empty = TextEditingController();
    final TextEditingController filled = TextEditingController(text: 'Damota');
    addTearDown(empty.dispose);
    addTearDown(filled.dispose);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: <Widget>[
              AppTextField(label: 'Empty', controller: empty),
              AppTextField(label: 'Filled', controller: filled),
              const PickerField(
                label: 'Kebele',
                hint: 'Select kebele',
                value: 'Damota',
              ),
              const PickerField(label: 'Woreda', hint: 'Select woreda'),
            ],
          ),
        ),
      ),
    );

    Color fillOf(Finder field) {
      final InputDecorator decorator = tester.widget<InputDecorator>(
        find.descendant(of: field, matching: find.byType(InputDecorator)),
      );
      return decorator.decoration.fillColor!;
    }

    expect(fillOf(find.byType(AppTextField).at(0)), AppColors.surface);
    expect(fillOf(find.byType(AppTextField).at(1)), AppColors.greenBackground);

    final List<DecoratedBox> boxes = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .toList();
    final List<Color?> pickerFills = <Color?>[
      for (final DecoratedBox box in boxes)
        if (box.decoration is BoxDecoration)
          (box.decoration as BoxDecoration).color,
    ];
    expect(pickerFills, contains(AppColors.greenBackground));
    expect(pickerFills, contains(AppColors.surface));
  });
}
