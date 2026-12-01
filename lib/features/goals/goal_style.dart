import 'package:material_ui/material_ui.dart';

class GoalStyle {
  const GoalStyle({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;

  static const options = [
    GoalStyle(
      id: 'savings',
      label: 'Savings',
      icon: Icons.savings_outlined,
      color: Color(0xFFA8E6CF),
    ),
    GoalStyle(
      id: 'emergency',
      label: 'Emergency',
      icon: Icons.shield_outlined,
      color: Color(0xFF6DD6A0),
    ),
    GoalStyle(
      id: 'technology',
      label: 'Technology',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFFB8A9E8),
    ),
    GoalStyle(
      id: 'travel',
      label: 'Travel',
      icon: Icons.flight_takeoff_rounded,
      color: Color(0xFF8BB8FF),
    ),
    GoalStyle(
      id: 'education',
      label: 'Education',
      icon: Icons.school_outlined,
      color: Color(0xFFF2C879),
    ),
    GoalStyle(
      id: 'vehicle',
      label: 'Vehicle',
      icon: Icons.directions_car_outlined,
      color: Color(0xFFFFAB91),
    ),
    GoalStyle(
      id: 'home',
      label: 'Home',
      icon: Icons.home_outlined,
      color: Color(0xFFF48FB1),
    ),
    GoalStyle(
      id: 'shopping',
      label: 'Shopping',
      icon: Icons.shopping_bag_outlined,
      color: Color(0xFFCE93D8),
    ),
  ];

  static GoalStyle fromId(String id) {
    for (final style in options) {
      if (style.id == id) return style;
    }

    return options.first;
  }
}
