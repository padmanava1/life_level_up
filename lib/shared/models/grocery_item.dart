import 'package:isar/isar.dart';

part 'grocery_item.g.dart';

@collection
class GroceryItem {
  Id id = Isar.autoIncrement;

  late String name;
  late bool isDone;
  late int createdAtMs; // milliseconds since epoch — used for sort order
}
