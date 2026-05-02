import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/daily_score.dart';

class HabitsState {
  final List<HabitEntry> entries;
  final String selectedDateKey;
  final DailyScore? dailyScore;

  const HabitsState({
    required this.entries,
    required this.selectedDateKey,
    this.dailyScore,
  });

  bool get isToday => selectedDateKey == AppDateUtils.todayKey();

  int get completedCount => entries.where((e) => e.isDone).length;

  double get completionPercent =>
      entries.isEmpty ? 0.0 : completedCount / entries.length;

  HabitsState copyWith({
    List<HabitEntry>? entries,
    String? selectedDateKey,
    DailyScore? dailyScore,
  }) {
    return HabitsState(
      entries: entries ?? this.entries,
      selectedDateKey: selectedDateKey ?? this.selectedDateKey,
      dailyScore: dailyScore ?? this.dailyScore,
    );
  }
}
