import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/planner_task.dart';

part 'planner_provider.g.dart';

class PlannerState {
  final List<PlannerTask> morning;
  final List<PlannerTask> afternoon;
  final List<PlannerTask> evening;

  const PlannerState({
    required this.morning,
    required this.afternoon,
    required this.evening,
  });

  int get totalCount => morning.length + afternoon.length + evening.length;
  int get doneCount =>
      [...morning, ...afternoon, ...evening].where((t) => t.isDone).length;
}

@riverpod
class PlannerNotifier extends _$PlannerNotifier {
  @override
  Future<PlannerState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    final sub =
        isar.plannerTasks.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final tasks = await isar.plannerTasks
        .filter()
        .dateKeyEqualTo(todayKey)
        .findAll();

    return PlannerState(
      morning: tasks.where((t) => t.timeBlock == 'morning').toList(),
      afternoon: tasks.where((t) => t.timeBlock == 'afternoon').toList(),
      evening: tasks.where((t) => t.timeBlock == 'evening').toList(),
    );
  }

  Future<void> addTask(String title, String timeBlock) async {
    final isar = await ref.read(isarDbProvider.future);
    final task = PlannerTask()
      ..dateKey = AppDateUtils.todayKey()
      ..title = title
      ..timeBlock = timeBlock
      ..isDone = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;

    await isar.writeTxn(() async {
      await isar.plannerTasks.put(task);
    });
  }

  Future<void> toggleTask(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      final task = await isar.plannerTasks.get(id);
      if (task == null) return;
      task.isDone = !task.isDone;
      await isar.plannerTasks.put(task);
    });
  }

  Future<void> deleteTask(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      await isar.plannerTasks.delete(id);
    });
  }
}
