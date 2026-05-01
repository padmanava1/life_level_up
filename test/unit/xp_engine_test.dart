import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/utils/xp_engine.dart';

void main() {
  group('XpEngine.xpForHabit', () {
    test('returns correct XP for known habit types', () {
      expect(XpEngine.xpForHabit('wake'),    10);
      expect(XpEngine.xpForHabit('workout'), 20);
      expect(XpEngine.xpForHabit('walk'),    15);
      expect(XpEngine.xpForHabit('protein'), 15);
      expect(XpEngine.xpForHabit('water'),   10);
      expect(XpEngine.xpForHabit('study'),   30);
      expect(XpEngine.xpForHabit('sleep'),   15);
      expect(XpEngine.xpForHabit('no_junk'), 10);
      expect(XpEngine.xpForHabit('cooking'), 10);
      expect(XpEngine.xpForHabit('kitchen'), 10);
    });

    test('returns 0 for unknown habit type', () {
      expect(XpEngine.xpForHabit('unknown'), 0);
    });
  });

  group('XpEngine.levelForXp', () {
    test('0 XP = Level 1', () => expect(XpEngine.levelForXp(0), 1));
    test('99 XP = Level 1', () => expect(XpEngine.levelForXp(99), 1));
    test('100 XP = Level 2', () => expect(XpEngine.levelForXp(100), 2));
    test('249 XP = Level 2', () => expect(XpEngine.levelForXp(249), 2));
    test('250 XP = Level 3', () => expect(XpEngine.levelForXp(250), 3));
    test('499 XP = Level 3', () => expect(XpEngine.levelForXp(499), 3));
    test('500 XP = Level 4', () => expect(XpEngine.levelForXp(500), 4));
    test('999 XP = Level 4', () => expect(XpEngine.levelForXp(999), 4));
    test('1000 XP = Level 5 (Elite)', () => expect(XpEngine.levelForXp(1000), 5));
    test('9999 XP = Level 5 (Elite)', () => expect(XpEngine.levelForXp(9999), 5));
  });

  group('XpEngine.streakBonusXp', () {
    test('returns 50 for 7-day streak', () => expect(XpEngine.streakBonusXp(7), 50));
    test('returns 200 for 30-day streak', () => expect(XpEngine.streakBonusXp(30), 200));
    test('returns null for other streaks', () {
      expect(XpEngine.streakBonusXp(1), isNull);
      expect(XpEngine.streakBonusXp(6), isNull);
      expect(XpEngine.streakBonusXp(8), isNull);
      expect(XpEngine.streakBonusXp(29), isNull);
      expect(XpEngine.streakBonusXp(31), isNull);
    });
  });

  group('XpEngine.levelName', () {
    test('maps level numbers to names', () {
      expect(XpEngine.levelName(1), 'Beginner');
      expect(XpEngine.levelName(2), 'Rising');
      expect(XpEngine.levelName(3), 'Focused');
      expect(XpEngine.levelName(4), 'Champion');
      expect(XpEngine.levelName(5), 'Elite');
    });
  });

  group('XpEngine.xpNeededForLevel', () {
    test('returns 0 for level 1', () => expect(XpEngine.xpNeededForLevel(1), 0));
    test('returns 100 for level 2', () => expect(XpEngine.xpNeededForLevel(2), 100));
    test('returns 250 for level 3', () => expect(XpEngine.xpNeededForLevel(3), 250));
    test('returns 500 for level 4', () => expect(XpEngine.xpNeededForLevel(4), 500));
    test('returns 1000 for level 5 (Elite)', () => expect(XpEngine.xpNeededForLevel(5), 1000));
    test('returns 0 for unknown level', () => expect(XpEngine.xpNeededForLevel(99), 0));
  });

  group('XpEngine.xpNeededForNextLevel', () {
    test('returns 100 for level 1', () => expect(XpEngine.xpNeededForNextLevel(1), 100));
    test('returns 250 for level 2', () => expect(XpEngine.xpNeededForNextLevel(2), 250));
    test('returns 500 for level 3', () => expect(XpEngine.xpNeededForNextLevel(3), 500));
    test('returns 1000 for level 4', () => expect(XpEngine.xpNeededForNextLevel(4), 1000));
    test('returns null for level 5 (max level)', () => expect(XpEngine.xpNeededForNextLevel(5), isNull));
  });
}
