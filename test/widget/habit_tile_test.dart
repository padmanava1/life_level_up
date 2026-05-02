import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/constants/habit_constants.dart';
import 'package:life_level_up/core/theme/app_theme.dart';
import 'package:life_level_up/features/habits/widgets/habit_tile.dart';
import 'package:life_level_up/shared/models/habit_entry.dart';

HabitEntry _makeEntry({bool isDone = false}) {
  return HabitEntry()
    ..dateKey = '2026-05-01'
    ..habitType = 'workout'
    ..isDone = isDone
    ..xpEarned = isDone ? 20 : 0;
}

void main() {
  final def = HabitConstants.habits.firstWhere((h) => h.type == 'workout');

  testWidgets('HabitTile shows label and XP', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HabitTile(entry: _makeEntry(), definition: def),
        ),
      ),
    );

    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('+20 XP'), findsOneWidget);
  });

  testWidgets('HabitTile calls onToggle when tapped', (tester) async {
    bool toggled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HabitTile(
            entry: _makeEntry(),
            definition: def,
            onToggle: () => toggled = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump(const Duration(milliseconds: 1000)); // flush XP badge timer
    expect(toggled, isTrue);
  });

  testWidgets('HabitTile does not call onToggle when read-only (onToggle null)', (tester) async {
    bool toggled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HabitTile(
            entry: _makeEntry(),
            definition: def,
            // onToggle not passed = read-only
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GestureDetector).first);
    expect(toggled, isFalse);
  });
}
