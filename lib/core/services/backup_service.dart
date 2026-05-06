import 'dart:convert';
import 'dart:io';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/habit_constants.dart';
import '../../features/more/providers/routine_notification_provider.dart';
import '../../shared/models/user_profile.dart';
import '../../shared/models/habit_entry.dart';
import '../../shared/models/daily_score.dart';
import '../../shared/models/workout_log.dart';
import '../../shared/models/planner_task.dart';
import '../../shared/models/meal_entry.dart';
import '../../shared/models/grocery_item.dart';
import '../../shared/models/reward_item.dart';
import 'isar_service.dart';

class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  static const _prefKeyLastExported = 'backup_last_exported';

  // ── Prefs keys to backup ───────────────────────────────────────
  static List<String> _prefKeys(SharedPreferences prefs) {
    final keys = <String>[];
    for (final def in HabitConstants.habits) {
      keys.add('notif_enabled_${def.type}');
      keys.add('notif_time_${def.type}');
    }
    for (final def in RoutineNotifConstants.reminders) {
      keys.add('routine_enabled_${def.key}');
      keys.add('routine_time_${def.key}');
    }
    keys.addAll([
      'target_calories', 'target_protein', 'target_water',
      'grocery_seeded_weekly', 'grocery_seeded_monthly',
    ]);
    return keys.where((k) => prefs.containsKey(k)).toList();
  }

  // ── Export ─────────────────────────────────────────────────────
  Future<void> export() async {
    final isar   = await IsarService.instance.db;
    final prefs  = await SharedPreferences.getInstance();

    final profiles    = await isar.userProfiles.where().findAll();
    final habits      = await isar.habitEntrys.where().findAll();
    final scores      = await isar.dailyScores.where().findAll();
    final workouts    = await isar.workoutLogs.where().findAll();
    final tasks       = await isar.plannerTasks.where().findAll();
    final meals       = await isar.mealEntrys.where().findAll();
    final groceries   = await isar.groceryItems.where().findAll();
    final rewardItems = await isar.rewardItems.where().findAll();

    final prefsMap = <String, dynamic>{};
    for (final key in _prefKeys(prefs)) {
      final val = prefs.get(key);
      if (val != null) prefsMap[key] = val;
    }

    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'isar': {
        'userProfiles':  profiles.map(_profileToJson).toList(),
        'habitEntries':  habits.map(_habitToJson).toList(),
        'dailyScores':   scores.map(_scoreToJson).toList(),
        'workoutLogs':   workouts.map(_workoutToJson).toList(),
        'plannerTasks':  tasks.map(_taskToJson).toList(),
        'mealEntries':   meals.map(_mealToJson).toList(),
        'groceryItems':  groceries.map(_groceryToJson).toList(),
        'rewardItems':   rewardItems.map(_rewardToJson).toList(),
      },
      'prefs': prefsMap,
    };

    final json = const JsonEncoder.withIndent('  ').convert(payload);
    final dir  = await getTemporaryDirectory();
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final file = File('${dir.path}/lifelevelup_backup_$date.json');
    await file.writeAsString(json);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'LifeLevelUp Backup $date',
    );

    await prefs.setString(
        _prefKeyLastExported, DateTime.now().toIso8601String());
  }

  // ── Import ─────────────────────────────────────────────────────
  /// Returns false if user cancelled, throws on parse/write error.
  Future<bool> importFromPicker() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;

    final raw = await File(result.files.single.path!).readAsString();
    final Map<String, dynamic> payload = jsonDecode(raw) as Map<String, dynamic>;

    if ((payload['version'] as int?) != 1) {
      throw const FormatException('Unsupported backup version');
    }

    final isar  = await IsarService.instance.db;
    final prefs = await SharedPreferences.getInstance();
    final isarData  = payload['isar']  as Map<String, dynamic>;
    final prefsData = payload['prefs'] as Map<String, dynamic>;

    await isar.writeTxn(() async {
      await isar.userProfiles.clear();
      await isar.habitEntrys.clear();
      await isar.dailyScores.clear();
      await isar.workoutLogs.clear();
      await isar.plannerTasks.clear();
      await isar.mealEntrys.clear();
      await isar.groceryItems.clear();
      await isar.rewardItems.clear();

      for (final j in isarData['userProfiles']  as List) await isar.userProfiles.put(_profileFromJson(j as Map<String, dynamic>));
      for (final j in isarData['habitEntries']  as List) await isar.habitEntrys.put(_habitFromJson(j as Map<String, dynamic>));
      for (final j in isarData['dailyScores']   as List) await isar.dailyScores.put(_scoreFromJson(j as Map<String, dynamic>));
      for (final j in isarData['workoutLogs']   as List) await isar.workoutLogs.put(_workoutFromJson(j as Map<String, dynamic>));
      for (final j in isarData['plannerTasks']  as List) await isar.plannerTasks.put(_taskFromJson(j as Map<String, dynamic>));
      for (final j in isarData['mealEntries']   as List) await isar.mealEntrys.put(_mealFromJson(j as Map<String, dynamic>));
      for (final j in isarData['groceryItems']  as List) await isar.groceryItems.put(_groceryFromJson(j as Map<String, dynamic>));
      for (final j in isarData['rewardItems']   as List) await isar.rewardItems.put(_rewardFromJson(j as Map<String, dynamic>));
    });

    for (final entry in prefsData.entries) {
      final v = entry.value;
      if (v is bool)   await prefs.setBool(entry.key, v);
      if (v is int)    await prefs.setInt(entry.key, v);
      if (v is double) await prefs.setDouble(entry.key, v);
      if (v is String) await prefs.setString(entry.key, v);
    }

    return true;
  }

  Future<String?> lastExportedLabel() async {
    final prefs = await SharedPreferences.getInstance();
    final iso = prefs.getString(_prefKeyLastExported);
    if (iso == null) return null;
    final dt = DateTime.parse(iso);
    return '${dt.day} ${_month(dt.month)} ${dt.year}, ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
  }

  String _month(int m) => const ['','Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m];

  // ── Serialisers ────────────────────────────────────────────────
  Map<String,dynamic> _profileToJson(UserProfile p) => {
    'id': p.id, 'name': p.name, 'totalXp': p.totalXp,
    'currentLevel': p.currentLevel, 'currentStreak': p.currentStreak,
    'longestStreak': p.longestStreak, 'lastActiveDateKey': p.lastActiveDateKey,
  };
  UserProfile _profileFromJson(Map<String,dynamic> j) => UserProfile()
    ..id = j['id'] as int ..name = j['name'] as String
    ..totalXp = j['totalXp'] as int ..currentLevel = j['currentLevel'] as int
    ..currentStreak = j['currentStreak'] as int ..longestStreak = j['longestStreak'] as int
    ..lastActiveDateKey = j['lastActiveDateKey'] as String;

  Map<String,dynamic> _habitToJson(HabitEntry h) => {
    'id': h.id, 'dateKey': h.dateKey, 'habitType': h.habitType,
    'isDone': h.isDone, 'xpEarned': h.xpEarned, 'completedAtMs': h.completedAtMs,
  };
  HabitEntry _habitFromJson(Map<String,dynamic> j) => HabitEntry()
    ..id = j['id'] as int ..dateKey = j['dateKey'] as String
    ..habitType = j['habitType'] as String ..isDone = j['isDone'] as bool
    ..xpEarned = j['xpEarned'] as int ..completedAtMs = j['completedAtMs'] as int?;

  Map<String,dynamic> _scoreToJson(DailyScore s) => {
    'id': s.id, 'dateKey': s.dateKey, 'completedCount': s.completedCount,
    'totalCount': s.totalCount, 'scorePercent': s.scorePercent,
    'totalXpEarned': s.totalXpEarned,
  };
  DailyScore _scoreFromJson(Map<String,dynamic> j) => DailyScore()
    ..id = j['id'] as int ..dateKey = j['dateKey'] as String
    ..completedCount = j['completedCount'] as int ..totalCount = j['totalCount'] as int
    ..scorePercent = (j['scorePercent'] as num).toDouble()
    ..totalXpEarned = j['totalXpEarned'] as int;

  Map<String,dynamic> _workoutToJson(WorkoutLog w) => {
    'id': w.id, 'dateKey': w.dateKey, 'exerciseName': w.exerciseName,
    'isCardio': w.isCardio, 'sets': w.sets, 'reps': w.reps,
    'durationMinutes': w.durationMinutes, 'loggedAtMs': w.loggedAtMs,
  };
  WorkoutLog _workoutFromJson(Map<String,dynamic> j) => WorkoutLog()
    ..id = j['id'] as int ..dateKey = j['dateKey'] as String
    ..exerciseName = j['exerciseName'] as String ..isCardio = j['isCardio'] as bool
    ..sets = j['sets'] as int ..reps = j['reps'] as int
    ..durationMinutes = j['durationMinutes'] as int ..loggedAtMs = j['loggedAtMs'] as int;

  Map<String,dynamic> _taskToJson(PlannerTask t) => {
    'id': t.id, 'dateKey': t.dateKey, 'title': t.title,
    'timeBlock': t.timeBlock, 'isDone': t.isDone, 'createdAtMs': t.createdAtMs,
  };
  PlannerTask _taskFromJson(Map<String,dynamic> j) => PlannerTask()
    ..id = j['id'] as int ..dateKey = j['dateKey'] as String
    ..title = j['title'] as String ..timeBlock = j['timeBlock'] as String
    ..isDone = j['isDone'] as bool ..createdAtMs = j['createdAtMs'] as int;

  Map<String,dynamic> _mealToJson(MealEntry m) => {
    'id': m.id, 'dateKey': m.dateKey, 'mealType': m.mealType, 'name': m.name,
    'proteinG': m.proteinG, 'carbsG': m.carbsG, 'fatG': m.fatG,
    'calories': m.calories, 'isHomemade': m.isHomemade, 'isJunk': m.isJunk,
    'createdAtMs': m.createdAtMs,
  };
  MealEntry _mealFromJson(Map<String,dynamic> j) => MealEntry()
    ..id = j['id'] as int ..dateKey = j['dateKey'] as String
    ..mealType = j['mealType'] as String ..name = j['name'] as String
    ..proteinG = j['proteinG'] as int ..carbsG = j['carbsG'] as int
    ..fatG = j['fatG'] as int ..calories = j['calories'] as int
    ..isHomemade = j['isHomemade'] as bool ..isJunk = j['isJunk'] as bool
    ..createdAtMs = j['createdAtMs'] as int;

  Map<String,dynamic> _groceryToJson(GroceryItem g) => {
    'id': g.id, 'name': g.name, 'isDone': g.isDone,
    'createdAtMs': g.createdAtMs, 'listType': g.listType,
    'category': g.category, 'quantity': g.quantity,
  };
  GroceryItem _groceryFromJson(Map<String,dynamic> j) => GroceryItem()
    ..id = j['id'] as int ..name = j['name'] as String
    ..isDone = j['isDone'] as bool ..createdAtMs = j['createdAtMs'] as int
    ..listType = j['listType'] as String? ..category = j['category'] as String?
    ..quantity = j['quantity'] as String?;

  Map<String,dynamic> _rewardToJson(RewardItem r) => {
    'id': r.id, 'name': r.name, 'costXp': r.costXp, 'isRedeemed': r.isRedeemed,
  };
  RewardItem _rewardFromJson(Map<String,dynamic> j) => RewardItem()
    ..id = j['id'] as int ..name = j['name'] as String
    ..costXp = j['costXp'] as int ..isRedeemed = j['isRedeemed'] as bool;
}
