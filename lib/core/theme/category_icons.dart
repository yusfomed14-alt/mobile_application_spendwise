import 'package:material_ui/material_ui.dart';

/// Maps database icon string keys to constant Material [IconData].
/// Kept in theme/presentation so domain and data remain pure Dart.
class CategoryIcons {
  CategoryIcons._();

  static const Map<String, IconData> iconMap = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'receipt_long': Icons.receipt_long,
    'shopping_bag': Icons.shopping_bag,
    'movie': Icons.movie,
    'favorite': Icons.favorite,
    'school': Icons.school,
    'more_horiz': Icons.more_horiz,
    'coffee': Icons.coffee,
    'flight': Icons.flight,
    'home': Icons.home,
    'pets': Icons.pets,
    'sports_esports': Icons.sports_esports,
    'fitness_center': Icons.fitness_center,
    'card_giftcard': Icons.card_giftcard,
    'work': Icons.work,
  };

  static const List<int> paletteColorValues = [
    0xFF00897B, // Teal
    0xFFE65100, // Deep Orange
    0xFF1E88E5, // Blue
    0xFFD81B60, // Pink
    0xFF8E24AA, // Purple
    0xFF43A047, // Green
    0xFF3949AB, // Indigo
    0xFF546E7A, // Blue Grey
    0xFFF4511E, // Coral
    0xFF6D4C41, // Brown
  ];

  static IconData fromKey(String key) {
    return iconMap[key] ?? Icons.category;
  }
}
