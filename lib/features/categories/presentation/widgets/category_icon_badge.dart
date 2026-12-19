import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/category_icons.dart';

/// Circular colored icon badge for a category.
class CategoryIconBadge extends StatelessWidget {
  const CategoryIconBadge({
    super.key,
    required this.iconKey,
    required this.colorValue,
    this.size = 40,
  });

  final String iconKey;
  final int colorValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(
        CategoryIcons.fromKey(iconKey),
        color: color,
        size: size * 0.52,
      ),
    );
  }
}
