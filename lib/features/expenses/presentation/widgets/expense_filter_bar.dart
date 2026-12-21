import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../categories/domain/entities/category.dart';
import '../../domain/entities/expense_filter.dart';

/// Search bar, category dropdown, date range picker, and sort selector.
class ExpenseFilterBar extends StatelessWidget {
  const ExpenseFilterBar({
    super.key,
    required this.searchController,
    required this.categories,
    required this.selectedCategoryId,
    required this.dateRange,
    required this.sortType,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onPickDateRange,
    required this.onSortChanged,
  });

  final TextEditingController searchController;
  final List<Category> categories;
  final int? selectedCategoryId;
  final DateTimeRange? dateRange;
  final ExpenseSortType sortType;
  final VoidCallback onQueryChanged;
  final ValueChanged<int?> onCategoryChanged;
  final VoidCallback onPickDateRange;
  final ValueChanged<ExpenseSortType> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        searchController.clear();
                        onQueryChanged();
                      },
                    ),
            ),
            onChanged: (_) => onQueryChanged(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int?>(
                  initialValue: selectedCategoryId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.categoryLabel,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(
                        l10n.allCategories,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final cat in categories)
                      DropdownMenuItem<int?>(
                        value: cat.id,
                        child: Text(
                          l10n.localizeCategoryName(
                            cat.name,
                            isDefault: cat.isDefault,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: onCategoryChanged,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<ExpenseSortType>(
                  initialValue: sortType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.sortByLabel,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    for (final type in ExpenseSortType.values)
                      DropdownMenuItem<ExpenseSortType>(
                        value: type,
                        child: Text(
                          l10n.sortTypeLabel(type.name),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (val) {
                    if (val != null) onSortChanged(val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: onPickDateRange,
              icon: const Icon(Icons.date_range, size: 18),
              label: Text(
                dateRange == null
                    ? l10n.datesButton
                    : '${AppDateUtils.dateKey(dateRange!.start).substring(5)} - ${AppDateUtils.dateKey(dateRange!.end).substring(5)}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
