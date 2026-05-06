import 'package:flutter/material.dart';

class HealthChip {
  final String emoji;
  final String label;
  const HealthChip({required this.emoji, required this.label});
}

class HealthGoal {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String tip;
  final String detail;
  final List<HealthChip> chips;

  const HealthGoal({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.tip,
    required this.detail,
    required this.chips,
  });
}

abstract final class HealthConstants {
  static const List<HealthGoal> goals = [
    HealthGoal(
      id: 'bone',
      icon: Icons.accessibility_new_rounded,
      color: Color(0xFF64B5F6),
      title: 'Bone Density',
      tip: 'Strength train + daily dairy + 15 min sunlight',
      detail: 'Bones need mechanical load (exercise) + calcium + vitamin D.\n\n'
          '• Milk or curd daily\n'
          '• 2 eggs + nuts + seeds every day\n'
          '• 15 min morning sunlight (Vitamin D)\n'
          '• Strength training 3×/week loads the skeleton\n'
          '• Sesame seeds (til) are a great calcium source',
      chips: [
        HealthChip(emoji: '🥛', label: 'Milk'),
        HealthChip(emoji: '🍶', label: 'Curd'),
        HealthChip(emoji: '🥚', label: 'Eggs'),
        HealthChip(emoji: '🌰', label: 'Almonds'),
        HealthChip(emoji: '🌱', label: 'Sesame'),
        HealthChip(emoji: '☀️', label: 'Sunlight'),
      ],
    ),
    HealthGoal(
      id: 'hair',
      icon: Icons.spa_rounded,
      color: Color(0xFF81C784),
      title: 'Hair Health',
      tip: 'Protein + iron + stress control = less shedding',
      detail: 'Hair is made of protein (keratin). Deficiency = shedding.\n\n'
          '• Hit 95–105g protein/day consistently\n'
          '• Flaxseed + sesame seeds daily (omega-3 + zinc)\n'
          '• Eggs: biotin + protein + iron combo\n'
          '• Manage stress — cortisol triggers hair loss\n'
          '• Get labs (iron, B12, thyroid) if shedding is heavy',
      chips: [
        HealthChip(emoji: '🥚', label: 'Eggs'),
        HealthChip(emoji: '🥜', label: 'Nuts'),
        HealthChip(emoji: '🌱', label: 'Flaxseed'),
        HealthChip(emoji: '🌱', label: 'Seeds'),
        HealthChip(emoji: '🍶', label: 'Curd'),
        HealthChip(emoji: '🧀', label: 'Paneer'),
      ],
    ),
    HealthGoal(
      id: 'sleep',
      icon: Icons.bedtime_rounded,
      color: Color(0xFF7986CB),
      title: 'Sleep Quality',
      tip: 'No phone 20 min before bed, eat light after 9 PM',
      detail: 'Sleep is when muscle grows and fat burns. 7–8 hrs is the target.\n\n'
          '• Stop screens 20 min before bed (blue light kills melatonin)\n'
          '• No heavy carbs or fried food after 9 PM\n'
          '• Warm milk before bed helps\n'
          '• Consistent sleep/wake time > any supplement\n'
          '• After-dinner walk aids sleep quality',
      chips: [
        HealthChip(emoji: '🥛', label: 'Warm Milk'),
        HealthChip(emoji: '🍌', label: 'Banana'),
        HealthChip(emoji: '🍶', label: 'Curd'),
        HealthChip(emoji: '🌿', label: 'Chamomile'),
      ],
    ),
    HealthGoal(
      id: 'fat_loss',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF9500),
      title: 'Fat Loss',
      tip: 'Small deficit + protein first at every meal',
      detail: 'Target: lose 3–5 kg fat, not muscle.\n\n'
          '• Calories: 1800–2000 kcal/day\n'
          '• Protein: 95–105g/day (hit this before anything else)\n'
          '• Walk 8–10k steps — alone moves the needle\n'
          '• Light dinner: protein + veg, avoid heavy carbs at night\n'
          '• Oil max 3 tsp/day; added sugar < 20g/day',
      chips: [
        HealthChip(emoji: '🍗', label: 'Chicken'),
        HealthChip(emoji: '🐟', label: 'Fish'),
        HealthChip(emoji: '🫘', label: 'Dal'),
        HealthChip(emoji: '🌾', label: 'Oats'),
        HealthChip(emoji: '🥗', label: 'Salad'),
        HealthChip(emoji: '🥚', label: 'Eggs'),
      ],
    ),
    HealthGoal(
      id: 'posture',
      icon: Icons.self_improvement_rounded,
      color: Color(0xFFBA68C8),
      title: 'Posture',
      tip: 'Stand every 45 min, core 3×/week, stretch at night',
      detail: 'Desk job = tight hip flexors + weak glutes = forward belly posture.\n\n'
          '• Every 45 min: stand, shoulder rolls, 10 squats (2 min)\n'
          '• Desk setup: screen at eye level, feet flat, hips back\n'
          '• Nightly: cobra stretch + child pose + glute bridge (2 min)\n'
          '• Core circuit 3×/week fixes pelvic tilt over 8–12 weeks',
      chips: [
        HealthChip(emoji: '🧘', label: 'Glute Bridge'),
        HealthChip(emoji: '🪲', label: 'Dead Bug'),
        HealthChip(emoji: '⏱️', label: 'Plank'),
        HealthChip(emoji: '🙆', label: 'Hip Stretch'),
        HealthChip(emoji: '🐍', label: 'Cobra Stretch'),
      ],
    ),
  ];
}
