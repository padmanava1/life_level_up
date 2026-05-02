import 'package:isar/isar.dart';

part 'workout_log.g.dart';

@collection
class WorkoutLog {
  Id id = Isar.autoIncrement;

  @Index()
  late String dateKey; // 'YYYY-MM-DD'

  late String exerciseName;
  late bool isCardio;
  late int sets;            // 0 for cardio
  late int reps;            // 0 for cardio
  late int durationMinutes; // 0 for sets-based
  late int loggedAtMs;      // milliseconds since epoch
}
