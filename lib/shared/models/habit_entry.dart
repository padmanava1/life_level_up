import 'package:isar/isar.dart';

part 'habit_entry.g.dart';

@collection
class HabitEntry {
  Id id = Isar.autoIncrement;

  // Composite unique index: one entry per (date, habitType)
  @Index(composite: [CompositeIndex('habitType')], unique: true)
  late String dateKey; // 'YYYY-MM-DD'

  @Index()
  late String habitType; // e.g. 'wake', 'workout'

  late bool isDone;
  late int xpEarned;

  int? completedAtMs; // milliseconds since epoch, null when not done
}
