import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../shared/models/grocery_item.dart';

part 'grocery_provider.g.dart';

class GroceryState {
  final List<GroceryItem> items; // undone first (by createdAtMs), done at bottom

  const GroceryState({required this.items});

  int get totalCount   => items.length;
  int get checkedCount => items.where((i) => i.isDone).length;
  bool get hasChecked  => items.any((i) => i.isDone);
}

@riverpod
class GroceryNotifier extends _$GroceryNotifier {
  @override
  Future<GroceryState> build() async {
    final isar = await ref.watch(isarDbProvider.future);

    final sub = isar.groceryItems.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final all = await isar.groceryItems.where().findAll();
    all.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return a.createdAtMs.compareTo(b.createdAtMs);
    });

    return GroceryState(items: all);
  }

  Future<void> addItem(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final isar = await ref.read(isarDbProvider.future);
    final item = GroceryItem()
      ..name = trimmed
      ..isDone = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;

    await isar.writeTxn(() async {
      await isar.groceryItems.put(item);
    });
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
    await isar.writeTxn(() async {
      await isar.groceryItems.delete(id);
    });
  }

  Future<void> clearChecked() async {
    final isar = await ref.read(isarDbProvider.future);
    final doneIds = (await isar.groceryItems.where().findAll())
        .where((i) => i.isDone)
        .map((i) => i.id)
        .toList();
    if (doneIds.isEmpty) return;
    await isar.writeTxn(() async {
      await isar.groceryItems.deleteAll(doneIds);
    });
  }
}
