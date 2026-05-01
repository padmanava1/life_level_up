import 'package:isar/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = Isar.autoIncrement;

  late String name;
  late int totalXp;
  late int currentLevel;
  late int currentStreak;
  late int longestStreak;

  // 'YYYY-MM-DD' format. Empty string means never active.
  late String lastActiveDateKey;
}
