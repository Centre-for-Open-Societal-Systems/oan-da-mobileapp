import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/utils/ethiopia_time.dart';

void main() {
  test('clock is three hours ahead of UTC', () {
    expect(
      formatEthiopiaClock(DateTime.utc(2026, 10, 8, 6, 20)),
      '09:20 AM',
    );
    expect(
      formatEthiopiaClock(DateTime.utc(2026, 10, 8, 18, 20)),
      '09:20 PM',
    );
    expect(
      formatEthiopiaClock(DateTime.utc(2026, 10, 8, 9, 0)),
      '12:00 PM',
    );
    expect(
      formatEthiopiaClock(DateTime.utc(2026, 10, 8, 21, 0)),
      '12:00 AM',
    );
  });
}
