import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/features/visits/presentation/plan_visit_page.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 24, 19, 52);

  test('today keeps the current minute and later times', () {
    expect(
      planVisitTimeIsPast(DateTime(2026, 12, 24), '07:51 PM', now: now),
      isTrue,
    );
    expect(
      planVisitTimeIsPast(DateTime(2026, 12, 24), '07:52 PM', now: now),
      isFalse,
    );
    expect(
      planVisitTimeIsPast(DateTime(2026, 12, 24), '08:00 PM', now: now),
      isFalse,
    );
  });

  test('a later day can use an earlier clock time', () {
    expect(
      planVisitTimeIsPast(DateTime(2026, 12, 25), '09:00 AM', now: now),
      isFalse,
    );
  });
}
