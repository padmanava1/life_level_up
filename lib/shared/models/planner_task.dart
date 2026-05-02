import 'package:isar/isar.dart';

part 'planner_task.g.dart';

@collection
class PlannerTask {
  Id id = Isar.autoIncrement;

  @Index()
  late String dateKey; // 'YYYY-MM-DD'

  late String title;
  late String timeBlock; // 'morning' | 'afternoon' | 'evening'
  late bool isDone;
  late int createdAtMs; // milliseconds since epoch
}
