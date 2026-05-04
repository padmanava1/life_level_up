import 'package:isar/isar.dart';

part 'reward_item.g.dart';

@collection
class RewardItem {
  Id id = Isar.autoIncrement;

  late String name;
  late int costXp;
  late bool isRedeemed;
  late int createdAtMs; // milliseconds since epoch — default sort order
}
