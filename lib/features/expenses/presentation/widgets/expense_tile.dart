import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/widgets/category_icon_badge.dart';
import '../../domain/entities/expense.dart';

/// Swipe-to-delete expense list item with category badge and formatted amount.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.category,
    required this.currencySymbol,
    required this.onTap,
    required this.onDismissed,
  });

  final Expense expense;
  final Category? category;
  final String currencySymbol;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final catName = category == null
        ? l10n.categoryLabel
        : l10n.localizeCategoryName(
            category!.name,
            isDefault: category!.isDefault,
          );
    final iconKey = category?.iconKey ?? 'more_horiz';
    final colorValue = category?.colorValue ?? 0xFF546E7A;

    return Dismissible(
      key: ValueKey(
        'expense_${expense.id}_${expense.updatedAt.microsecondsSinceEpoch}',
      ),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: theme.colorScheme.error,
        child: Icon(Icons.delete_outline, color: theme.colorScheme.onError),
      ),
      onDismissed: (_) => onDismissed(),
      child: ListTile(
        onTap: onTap,
        leading: CategoryIconBadge(iconKey: iconKey, colorValue: colorValue),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          expense.note != null && expense.note!.isNotEmpty
              ? '$catName • ${expense.note}'
              : catName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          MoneyFormatter.format(expense.amount, currencySymbol: currencySymbol),
          textDirection: TextDirection.ltr,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
