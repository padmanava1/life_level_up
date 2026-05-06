import 'package:isar/isar.dart';

part 'grocery_item.g.dart';

@collection
class GroceryItem {
  Id id = Isar.autoIncrement;

  late String name;
  late bool isDone;
  late int createdAtMs; // milliseconds since epoch — used for sort order

  String? listType; // 'weekly' | 'monthly' — null treated as 'weekly'
  String? category; // 'protein' | 'staples' | 'vegetables' | 'fruits' | 'nuts'
  String? quantity; // e.g. "30", "1.5 kg", "500g"
}
