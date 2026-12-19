import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import 'expense_tile.dart';

/// Renders expenses grouped under formatted day headers.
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
    final dateKeys = groupedExpenses.keys.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final dayKey in dateKeys) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              AppDateUtils.formatGroupHeader(dayKey),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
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
