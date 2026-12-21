import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import 'expense_tile.dart';

/// Renders expenses grouped under formatted day headers with daily totals.
class GroupedExpenseList extends StatelessWidget {
  const GroupedExpenseList({
    super.key,
    required this.groupedExpenses,
    required this.findCategory,
    required this.currencySymbol,
    required this.onTapExpense,
    required this.onDismissExpense,
  });

  final Map<String, List<Expense>> groupedExpenses;
  final Category? Function(int categoryId) findCategory;
  final String currencySymbol;
  final ValueChanged<Expense> onTapExpense;
  final ValueChanged<Expense> onDismissExpense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dateKeys = groupedExpenses.keys.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final dayKey in dateKeys) ...[
          Builder(
            builder: (context) {
              final dayExpenses = groupedExpenses[dayKey]!;
              final dayTotal = dayExpenses.fold<double>(
                0.0,
                (sum, e) => sum + e.amount,
              );
              return Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppDateUtils.formatGroupHeader(
                        dayKey,
                        languageCode: l10n.languageCode,
                      ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      MoneyFormatter.format(
                        dayTotal,
                        currencySymbol: currencySymbol,
                      ),
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Card(
            child: Column(
              children: [
                for (final expense in groupedExpenses[dayKey]!)
                  ExpenseTile(
                    expense: expense,
                    category: findCategory(expense.categoryId),
                    currencySymbol: currencySymbol,
                    onTap: () => onTapExpense(expense),
                    onDismissed: () => onDismissExpense(expense),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
