abstract final class StreakCalculator {
  static int compute({
    required int currentStreak,
    required String lastActiveDateKey,
    required String todayKey,
  }) {
    if (lastActiveDateKey.isEmpty) return 1;
    if (lastActiveDateKey == todayKey) return currentStreak;

    final last = DateTime.parse(lastActiveDateKey);
    final today = DateTime.parse(todayKey);
    final diff = today.difference(last).inDays;

    if (diff == 1) return currentStreak + 1;
    return 1;
  }
}
