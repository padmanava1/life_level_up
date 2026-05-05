class WorkoutExercise {
  final String name;
  final String detail;
  const WorkoutExercise({required this.name, required this.detail});
}

class DayWorkoutPlan {
  final String type;       // 'strength' | 'cardio' | 'recovery'
  final String title;
  final String subtitle;
  final List<WorkoutExercise> exercises;
  const DayWorkoutPlan({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.exercises,
  });
}

abstract final class WorkoutPlanConstants {
  static const strength = DayWorkoutPlan(
    type: 'strength',
    title: 'Strength Training',
    subtitle: '3 rounds · ~25 min',
    exercises: [
      WorkoutExercise(name: 'Pushups',        detail: 'x 12 reps'),
      WorkoutExercise(name: 'Squats',         detail: 'x 20 reps'),
      WorkoutExercise(name: 'Glute Bridge',   detail: 'x 15 reps'),
      WorkoutExercise(name: 'Backpack Rows',  detail: 'x 15 reps'),
      WorkoutExercise(name: 'Plank',          detail: '30 sec'),
      WorkoutExercise(name: 'Lunges',         detail: 'x 12 each leg'),
    ],
  );

  static const cardio = DayWorkoutPlan(
    type: 'cardio',
    title: 'Walk + Mobility',
    subtitle: '~30 min',
    exercises: [
      WorkoutExercise(name: 'Brisk Walk',           detail: '30 min'),
      WorkoutExercise(name: 'Hip Flexor Stretch',   detail: '30 sec each side'),
      WorkoutExercise(name: 'Chest Opener Stretch', detail: '30 sec'),
      WorkoutExercise(name: 'Cat Cow',              detail: 'x 10 reps'),
      WorkoutExercise(name: 'Neck Mobility',        detail: 'x 10 each direction'),
    ],
  );

  static const recovery = DayWorkoutPlan(
    type: 'recovery',
    title: 'Recovery Day',
    subtitle: '~45 min easy',
    exercises: [
      WorkoutExercise(name: 'Easy Walk',         detail: '45 min'),
      WorkoutExercise(name: 'Full Body Stretch', detail: '10 min'),
      WorkoutExercise(name: 'Cobra Stretch',     detail: '30 sec × 3'),
      WorkoutExercise(name: 'Child Pose',        detail: '30 sec × 3'),
      WorkoutExercise(name: 'Deep Breathing',    detail: 'x 20 breaths'),
    ],
  );

  /// weekday: 1=Mon…7=Sun  (DateTime.weekday convention)
  static DayWorkoutPlan forWeekday(int weekday) {
    switch (weekday) {
      case 1: case 3: case 5: return strength;   // Mon Wed Fri
      case 7: return recovery;                    // Sun
      default: return cardio;                     // Tue Thu Sat
    }
  }
}
