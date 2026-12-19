import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_utils.dart';
import '../../../categories/domain/entities/category.dart';

/// Search bar, category dropdown, and date range picker for filtering expenses.
class ExpenseFilterBar extends StatelessWidget {
  const ExpenseFilterBar({
    super.key,
    required this.searchController,
    required this.categories,
    required this.selectedCategoryId,
    required this.dateRange,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onPickDateRange,
  });

  final TextEditingController searchController;
  final List<Category> categories;
  final int? selectedCategoryId;
  final DateTimeRange? dateRange;
  final VoidCallback onQueryChanged;
  final ValueChanged<int?> onCategoryChanged;
  final VoidCallback onPickDateRange;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search title or note...',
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
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All categories'),
                    ),
                    for (final cat in categories)
                      DropdownMenuItem<int?>(
                        value: cat.id,
                        child: Text(cat.name),
                      ),
                  ],
                  onChanged: onCategoryChanged,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onPickDateRange,
                icon: const Icon(Icons.date_range, size: 18),
                label: Text(
                  dateRange == null
                      ? 'Dates'
                      : '${AppDateUtils.dateKey(dateRange!.start).substring(5)} - ${AppDateUtils.dateKey(dateRange!.end).substring(5)}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
