import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final Color selectedColor;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.surfaceAlt, width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: selectedColor,
        onTap: onTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded),           label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline_rounded), label: 'Habits'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center_rounded),       label: 'Fitness'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu_rounded),      label: 'Meals'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz_rounded),           label: 'More'),
        ],
      ),
    );
  }
}
