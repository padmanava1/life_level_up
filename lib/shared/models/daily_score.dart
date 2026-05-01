import 'package:isar/isar.dart';

part 'daily_score.g.dart';

@collection
class DailyScore {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String dateKey; // 'YYYY-MM-DD'

  late int completedCount;
  late int totalCount;        // always 10
  late double scorePercent;   // completedCount / totalCount * 100
  late int totalXpEarned;
}
