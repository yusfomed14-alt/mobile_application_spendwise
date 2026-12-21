import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../providers/category_provider.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_icon_badge.dart';

/// Screen to list, add, edit, and delete categories (blocked when in use).
class CategoryManagerScreen extends StatelessWidget {
  const CategoryManagerScreen({super.key});

  Future<void> _openForm(BuildContext context, [Category? existing]) async {
    final result =
        await showDialog<({String name, String iconKey, int colorValue})>(
          context: context,
          builder: (_) => CategoryFormDialog(existing: existing),
        );
    if (result == null || !context.mounted) return;

    final provider = context.read<CategoryProvider>();
    final error = existing == null
        ? await provider.addCategory(
            name: result.name,
            iconKey: result.iconKey,
            colorValue: result.colorValue,
          )
        : await provider.updateCategory(
            existing.copyWith(
              name: result.name,
              iconKey: result.iconKey,
              colorValue: result.colorValue,
            ),
          );
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _deleteCategory(BuildContext context, Category category) async {
    if (category.id == null) return;
    final l10n = context.l10n;
    final error = await context.read<CategoryProvider>().deleteCategory(
      category.id!,
    );
    if (!context.mounted) return;
    final displayError =
        error != null && error.contains('used by existing expenses')
        ? l10n.categoryInUseError
        : error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          displayError ??
              l10n.deletedItem(
                l10n.localizeCategoryName(
                  category.name,
                  isDefault: category.isDefault,
                ),
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: l10n.addCategoryTooltip,
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: provider.categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          final cat = provider.categories[index];
          return Card(
            child: ListTile(
              leading: CategoryIconBadge(
                iconKey: cat.iconKey,
                colorValue: cat.colorValue,
              ),
              title: Text(
                l10n.localizeCategoryName(cat.name, isDefault: cat.isDefault),
              ),
              subtitle: Text(
                cat.isDefault
                    ? l10n.defaultCategoryLabel
                    : l10n.customCategoryLabel,
              ),
              trailing: cat.isDefault
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.editCategoryTooltip,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openForm(context, cat),
                        ),
                        IconButton(
                          tooltip: l10n.deleteCategoryTooltip,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteCategory(context, cat),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}
