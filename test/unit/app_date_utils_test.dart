import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/utils/app_date_utils.dart';

void main() {
  group('AppDateUtils', () {
    test('toDateKey formats date as YYYY-MM-DD', () {
      final date = DateTime(2026, 5, 1);
      expect(AppDateUtils.toDateKey(date), '2026-05-01');
    });

    test('toDateKey pads single-digit month and day', () {
      final date = DateTime(2026, 1, 9);
      expect(AppDateUtils.toDateKey(date), '2026-01-09');
    });

    test('today() returns date with time zeroed', () {
      final today = AppDateUtils.today();
      expect(today.hour, 0);
      expect(today.minute, 0);
      expect(today.second, 0);
      expect(today.millisecond, 0);
    });

    test('todayKey() matches toDateKey(today())', () {
      expect(AppDateUtils.todayKey(), AppDateUtils.toDateKey(AppDateUtils.today()));
    });
  });
}
