import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator.compute', () {
    test('returns 1 when no prior activity (empty lastActiveDateKey)', () {
      final result = StreakCalculator.compute(
        currentStreak: 0,
        lastActiveDateKey: '',
        todayKey: '2026-05-01',
      );
      expect(result, 1);
    });

    test('returns same streak when called again on same day', () {
      final result = StreakCalculator.compute(
        currentStreak: 5,
        lastActiveDateKey: '2026-05-01',
        todayKey: '2026-05-01',
      );
      expect(result, 5);
    });

    test('increments streak for consecutive day', () {
      final result = StreakCalculator.compute(
        currentStreak: 5,
        lastActiveDateKey: '2026-04-30',
        todayKey: '2026-05-01',
      );
      expect(result, 6);
    });

    test('resets streak to 1 after gap of 2+ days', () {
      final result = StreakCalculator.compute(
        currentStreak: 10,
        lastActiveDateKey: '2026-04-28',
        todayKey: '2026-05-01',
      );
      expect(result, 1);
    });

    test('resets streak to 1 after gap of 1 month', () {
      final result = StreakCalculator.compute(
        currentStreak: 30,
        lastActiveDateKey: '2026-04-01',
        todayKey: '2026-05-01',
      );
      expect(result, 1);
    });
  });
}
