import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/constants/quotes_constants.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/daily_score.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/user_profile.dart';

part 'dashboard_provider.g.dart';

class DashboardState {
  final UserProfile? profile;
  final DailyScore? todayScore;
  final List<HabitEntry> todayHabits;
  final String quote;

  const DashboardState({
    this.profile,
    this.todayScore,
    required this.todayHabits,
    required this.quote,
  });

  double get scorePercent => todayScore?.scorePercent ?? 0.0;
  int get completedCount => todayScore?.completedCount ?? 0;
  int get totalXp => profile?.totalXp ?? 0;
  int get currentLevel => profile?.currentLevel ?? 1;
  int get currentStreak => profile?.currentStreak ?? 0;
  int get longestStreak => profile?.longestStreak ?? 0;
}

@riverpod
class DashboardNotifier extends _$DashboardNotifier {
  @override
  Future<DashboardState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final today = DateTime.now();
    final todayKey = AppDateUtils.toDateKey(today);

    final profile = await isar.userProfiles.where().findFirst();
    final todayScore = await isar.dailyScores.filter().dateKeyEqualTo(todayKey).findFirst();
    final todayHabits = await isar.habitEntrys.filter().dateKeyEqualTo(todayKey).findAll();

    // Subscribe after reads so watchers capture changes AFTER the snapshot
    final habitSub = isar.habitEntrys.watchLazy().listen((_) => ref.invalidateSelf());
    final profileSub = isar.userProfiles.watchLazy().listen((_) => ref.invalidateSelf());
    final scoreSub = isar.dailyScores.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(() {
      habitSub.cancel();
      profileSub.cancel();
      scoreSub.cancel();
    });

    return DashboardState(
      profile: profile,
      todayScore: todayScore,
      todayHabits: todayHabits,
      quote: QuotesConstants.quoteForDay(today),
    );
  }
}
