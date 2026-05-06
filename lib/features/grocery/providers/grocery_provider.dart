import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/grocery_constants.dart';
import '../../../core/services/isar_provider.dart';
import '../../../shared/models/grocery_item.dart';

part 'grocery_provider.g.dart';

class GroceryState {
  final List<GroceryItem> items;

  const GroceryState({required this.items});

  int get totalCount   => items.length;
  int get checkedCount => items.where((i) => i.isDone).length;
  bool get hasChecked  => items.any((i) => i.isDone);
}

@riverpod
class GroceryNotifier extends _$GroceryNotifier {
  late final String _listType;

  @override
  Future<GroceryState> build(String listType) async {
    _listType = listType;
    final isar = await ref.watch(isarDbProvider.future);

    final sub = isar.groceryItems.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    await _seedOnce(isar, listType);
    return _load(isar, listType);
  }

  Future<void> _seedOnce(Isar isar, String listType) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'grocery_seeded_$listType';
    if (prefs.getBool(key) == true) return;

    final seeds = listType == 'weekly'
        ? GroceryConstants.weeklyItems
        : GroceryConstants.monthlyItems;

    await isar.writeTxn(() async {
      for (final seed in seeds) {
        final item = GroceryItem()
          ..name = seed['name']!
          ..quantity = seed['qty']!.isEmpty ? null : seed['qty']
          ..category = seed['cat']
          ..listType = listType
          ..isDone = false
          ..createdAtMs = DateTime.now().millisecondsSinceEpoch;
        await isar.groceryItems.put(item);
      }
    });
    await prefs.setBool(key, true);
  }

  Future<GroceryState> _load(Isar isar, String listType) async {
    final all = await isar.groceryItems.where().findAll();
    final filtered = all
        .where((i) => (i.listType ?? 'weekly') == listType)
        .toList()
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        return a.createdAtMs.compareTo(b.createdAtMs);
      });
    return GroceryState(items: filtered);
  }

  Future<void> addItem(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final isar = await ref.read(isarDbProvider.future);
    final item = GroceryItem()
      ..name = trimmed
      ..listType = _listType
      ..isDone = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;
    await isar.writeTxn(() async => isar.groceryItems.put(item));
  }

  Future<void> toggleItem(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      final item = await isar.groceryItems.get(id);
      if (item == null) return;
      item.isDone = !item.isDone;
      await isar.groceryItems.put(item);
    });
  }

  Future<void> deleteItem(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async => isar.groceryItems.delete(id));
  }

  Future<void> clearChecked() async {
    final isar = await ref.read(isarDbProvider.future);
    final all = await isar.groceryItems.where().findAll();
    final doneIds = all
        .where((i) => i.isDone && (i.listType ?? 'weekly') == _listType)
        .map((i) => i.id)
        .toList();
    if (doneIds.isEmpty) return;
    await isar.writeTxn(() async => isar.groceryItems.deleteAll(doneIds));
  }
}
