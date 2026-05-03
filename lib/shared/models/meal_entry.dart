import 'package:isar/isar.dart';

part 'meal_entry.g.dart';

@collection
class MealEntry {
  Id id = Isar.autoIncrement;

  @Index()
  late String dateKey; // 'YYYY-MM-DD'

  late String mealType;   // 'breakfast' | 'lunch' | 'dinner' | 'snack'
  late String name;
  late int proteinG;      // 0 if not tracked
  late int carbsG;        // 0 if not tracked
  late int fatG;          // 0 if not tracked
  late int calories;      // 0 if not tracked
  late bool isHomemade;
  late bool isJunk;
  late int createdAtMs;   // milliseconds since epoch
}
