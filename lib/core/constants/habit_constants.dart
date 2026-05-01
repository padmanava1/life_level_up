import 'package:flutter/material.dart';

class HabitDefinition {
  final String type;
  final String label;
  final IconData icon;
  final int xp;

  const HabitDefinition({
    required this.type,
    required this.label,
    required this.icon,
    required this.xp,
  });
}

abstract final class HabitConstants {
  static const List<HabitDefinition> habits = [
    HabitDefinition(type: 'wake',    label: 'Wake on time',    icon: Icons.alarm,                xp: 10),
    HabitDefinition(type: 'workout', label: 'Workout',          icon: Icons.fitness_center,       xp: 20),
    HabitDefinition(type: 'walk',    label: 'Walk 8k steps',    icon: Icons.directions_walk,      xp: 15),
    HabitDefinition(type: 'protein', label: 'Protein goal',     icon: Icons.restaurant,           xp: 15),
    HabitDefinition(type: 'water',   label: 'Water 3L',         icon: Icons.water_drop,           xp: 10),
    HabitDefinition(type: 'study',   label: 'Study 4h',         icon: Icons.menu_book,            xp: 30),
    HabitDefinition(type: 'sleep',   label: 'Sleep on time',    icon: Icons.bedtime,              xp: 15),
    HabitDefinition(type: 'no_junk', label: 'No junk food',     icon: Icons.no_food,              xp: 10),
    HabitDefinition(type: 'cooking', label: 'Cooking done',     icon: Icons.kitchen,              xp: 10),
    HabitDefinition(type: 'kitchen', label: 'Kitchen cleanup',  icon: Icons.cleaning_services,    xp: 10),
  ];

  static HabitDefinition? byType(String type) {
    try {
      return habits.firstWhere((h) => h.type == type);
    } catch (_) {
      return null;
    }
  }
}
