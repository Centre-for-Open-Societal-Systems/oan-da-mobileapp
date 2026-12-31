import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Adds a row to the list section that is open; lists start empty as on web.
Future<void> addRow(WidgetTester tester) async {
  final Finder add = find.ancestor(
    of: find.byIcon(Icons.add),
    matching: find.byWidgetPredicate((Widget w) => w is OutlinedButton),
  );
  await tester.ensureVisible(add);
  await tester.tap(add);
  await tester.pumpAndSettle();
}

/// Goes through the steps left, then submits and confirms on the fake server.
Future<void> submitIntake(
  WidgetTester tester, {
  VoidCallback? onConfirm,
}) async {
  final Finder next = find.textContaining('Next Step');
  for (int step = 0; step < 8 && next.evaluate().isNotEmpty; step++) {
    await tester.tap(next);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Submit Crop Sown Survey').last);
  await tester.pumpAndSettle();
  onConfirm?.call();
  await confirmIntake(tester);
}

/// Submit button of the confirmation screen.
final Finder intakeConfirmButton = find.byKey(
  const Key('intake-confirm-submit'),
);

/// Confirms on the screen that reviews the survey.
Future<void> confirmIntake(WidgetTester tester) async {
  await tester.ensureVisible(intakeConfirmButton);
  await tester.pumpAndSettle();
  await tester.tap(intakeConfirmButton);
  await tester.pumpAndSettle();
}

/// Rows of the request that saved [section].
List<Map<String, dynamic>> sentRows(
  List<Map<String, dynamic>> saved,
  String section,
) =>
    (saved.lastWhere(
              (Map<String, dynamic> request) =>
                  request['section_id'] == section,
            )['section_payload']
            as List<dynamic>)
        .cast<Map<String, dynamic>>();
