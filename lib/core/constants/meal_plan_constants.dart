class DayMealPlan {
  final String dayName;
  final String breakfast;
  final String midSnack;
  final String lunch;
  final String eveningSnack;
  final String dinner;
  const DayMealPlan({
    required this.dayName,
    required this.breakfast,
    required this.midSnack,
    required this.lunch,
    required this.eveningSnack,
    required this.dinner,
  });
}

abstract final class MealPlanConstants {
  // index 0=Mon … 6=Sun  (DateTime.weekday - 1)
  static const List<DayMealPlan> weekly = [
    DayMealPlan(
      dayName:      'Monday',
      breakfast:    '3 eggs bhurji + brown toast + fruit',
      midSnack:     'Milk or chaas',
      lunch:        '2 roti + dal + sabzi + salad + curd',
      eveningSnack: 'Roasted chana',
      dinner:       'Grilled chicken + sautéed vegetables',
    ),
    DayMealPlan(
      dayName:      'Tuesday',
      breakfast:    'Oats + milk + banana + flaxseed',
      midSnack:     'Seasonal fruit',
      lunch:        'Rice (1 bowl) + rajma/chole + sabzi + salad',
      eveningSnack: 'Buttermilk (chaas)',
      dinner:       'Fish (light mustard/curry) + vegetables',
    ),
    DayMealPlan(
      dayName:      'Wednesday',
      breakfast:    'Paneer bhurji + brown toast',
      midSnack:     'Glass of milk',
      lunch:        '2 roti + mixed veg + dal + curd',
      eveningSnack: 'Sprouts chaat',
      dinner:       'Egg curry (3 eggs) + 1 roti',
    ),
    DayMealPlan(
      dayName:      'Thursday',
      breakfast:    'Moong chilla + curd',
      midSnack:     'Seasonal fruit',
      lunch:        'Khichdi + salad + curd',
      eveningSnack: 'Watermelon / peanuts (small handful)',
      dinner:       'Chicken + salad',
    ),
    DayMealPlan(
      dayName:      'Friday',
      breakfast:    '3 boiled eggs + banana',
      midSnack:     'Glass of milk',
      lunch:        '2 roti + paneer sabzi + dal',
      eveningSnack: 'Chaas + peanuts (small handful)',
      dinner:       'Fish + vegetables',
    ),
    DayMealPlan(
      dayName:      'Saturday',
      breakfast:    'Poha + curd + 2 eggs',
      midSnack:     'Seasonal fruit',
      lunch:        'Rice (small bowl) + dal + sabzi',
      eveningSnack: 'Protein shake or milk',
      dinner:       'Omelette (3 eggs) + stir-fry vegetables',
    ),
    DayMealPlan(
      dayName:      'Sunday',
      breakfast:    'Upma + curd',
      midSnack:     'Protein shake',
      lunch:        '2 roti + veg sabzi + chole',
      eveningSnack: 'Seasonal fruit',
      dinner:       'Chicken / paneer tikka (homemade)',
    ),
  ];

  /// Returns the plan for [date].  DateTime.weekday: 1=Mon … 7=Sun.
  static DayMealPlan forDate(DateTime date) => weekly[date.weekday - 1];

  // Default nutrition targets (from personal plan doc)
  static const int defaultCaloriesTarget = 1900;
  static const int defaultProteinG       = 100;
  static const int defaultWaterGlasses   = 12;   // 12 × 250 ml = 3 L
}
