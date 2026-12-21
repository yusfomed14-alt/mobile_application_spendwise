import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/category_icons.dart';
import '../../../categories/domain/entities/category.dart';

/// Horizontal wrapping chip selector for choosing an expense category.
class CategoryChipSelector extends StatelessWidget {
  const CategoryChipSelector({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.categoryLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.categories),
              child: Text(l10n.manage),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final cat in categories)
              ChoiceChip(
                selected: cat.id == selectedCategoryId,
                avatar: Icon(
                  CategoryIcons.fromKey(cat.iconKey),
                  size: 18,
                  color: Color(cat.colorValue),
                ),
                label: Text(
                  l10n.localizeCategoryName(cat.name, isDefault: cat.isDefault),
                ),
                onSelected: (_) => onSelected(cat.id),
              ),
          ],
        ),
      ],
    );
  }
}
