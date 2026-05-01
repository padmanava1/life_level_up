import '../constants/xp_constants.dart';

abstract final class XpEngine {
  static int xpForHabit(String habitType) =>
      XpConstants.xpMap[habitType] ?? 0;

  static int levelForXp(int totalXp) {
    if (totalXp >= XpConstants.levelElite) return 5;
    if (totalXp >= XpConstants.level4) return 4;
    if (totalXp >= XpConstants.level3) return 3;
    if (totalXp >= XpConstants.level2) return 2;
    return 1;
  }

  static int? streakBonusXp(int newStreak) {
    if (newStreak == 7) return XpConstants.streak7Bonus;
    if (newStreak == 30) return XpConstants.streak30Bonus;
    return null;
  }

  static String levelName(int level) {
    const names = {
      1: 'Beginner',
      2: 'Rising',
      3: 'Focused',
      4: 'Champion',
      5: 'Elite',
    };
    return names[level] ?? 'Beginner';
  }

  static int xpNeededForLevel(int level) {
    const thresholds = {1: 0, 2: 100, 3: 250, 4: 500, 5: 1000};
    return thresholds[level] ?? 0;
  }

  static int? xpNeededForNextLevel(int level) {
    const thresholds = {1: 100, 2: 250, 3: 500, 4: 1000};
    return thresholds[level];
  }
}
