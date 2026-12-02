import 'package:material_ui/material_ui.dart';

/// Maps icon string identifiers exchanged with the backend to Material icons.
class CategoryVisuals {
  const CategoryVisuals._();

  static const List<String> availableIconKeys = [
    'restaurant',
    'home',
    'directions_car',
    'favorite',
    'school',
    'celebration',
    'shopping_bag',
    'autorenew',
    'savings',
    'category',
    'pets',
    'fitness_center',
    'flight',
    'local_cafe',
  ];

  static const List<String> availableColorHexes = [
    '#20B486',
    '#3B82F6',
    '#0EA5E9',
    '#E85D5D',
    '#8B5CF6',
    '#F59E0B',
    '#EC4899',
    '#6366F1',
    '#10B981',
    '#64748B',
    '#142B4A',
  ];

  static IconData iconFromKey(String key) {
    return switch (key) {
      'restaurant' => Icons.restaurant_outlined,
      'home' => Icons.home_outlined,
      'directions_car' => Icons.directions_car_outlined,
      'favorite' => Icons.favorite_outline,
      'school' => Icons.school_outlined,
      'celebration' => Icons.celebration_outlined,
      'shopping_bag' => Icons.shopping_bag_outlined,
      'autorenew' => Icons.autorenew_outlined,
      'savings' => Icons.savings_outlined,
      'pets' => Icons.pets_outlined,
      'fitness_center' => Icons.fitness_center_outlined,
      'flight' => Icons.flight_outlined,
      'local_cafe' => Icons.local_cafe_outlined,
      _ => Icons.category_outlined,
    };
  }

  static Color colorFromHex(String hex) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length != 6) {
      return const Color(0xFF64748B);
    }
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed == null) {
      return const Color(0xFF64748B);
    }
    return Color(parsed);
  }
}
