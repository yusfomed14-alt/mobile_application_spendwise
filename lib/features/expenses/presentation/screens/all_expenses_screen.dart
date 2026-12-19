import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_filter.dart';
import '../providers/expense_provider.dart';
import '../widgets/empty_expenses_view.dart';
import '../widgets/expense_tile.dart';

/// Search and filter expenses across all dates by text, category, and date range.
class AllExpensesScreen extends StatefulWidget {
  const AllExpensesScreen({super.key});

  @override
  State<AllExpensesScreen> createState() => _AllExpensesScreenState();
}

class _AllExpensesScreenState extends State<AllExpensesScreen> {
  final _searchController = TextEditingController();
  int? _categoryId;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _runSearch();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    await context.read<ExpenseProvider>().search(
      ExpenseFilter(
        query: _searchController.text,
        categoryId: _categoryId,
        startDate: _dateRange?.start,
        endDate: _dateRange?.end,
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange:
          _dateRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
    );
    if (picked == null || !mounted) return;
    setState(() => _dateRange = picked);
    await _runSearch();
  }

  Future<void> _clearFilters() async {
    _searchController.clear();
    setState(() {
      _categoryId = null;
      _dateRange = null;
    });
    await _runSearch();
  }

  Future<void> _deleteWithUndo(Expense expense) async {
    if (expense.id == null) return;
    final provider = context.read<ExpenseProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final err = await provider.deleteExpense(expense.id!);
    if (!mounted) return;
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${expense.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await provider.undoDelete(expense);
            await _runSearch();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final currency = context.watch<SettingsProvider>().currencySymbol;
    final results = expenseProvider.searchResults;
    final total = results.fold<double>(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Expenses'),
        actions: [
          if (_searchController.text.isNotEmpty ||
              _categoryId != null ||
              _dateRange != null)
            TextButton(onPressed: _clearFilters, child: const Text('Clear')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search title or note...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              _runSearch();
                            },
                          ),
                  ),
                  onChanged: (_) => _runSearch(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        initialValue: _categoryId,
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
                          for (final cat in categoryProvider.categories)
                            DropdownMenuItem<int?>(
                              value: cat.id,
                              child: Text(cat.name),
                            ),
                        ],
                        onChanged: (value) {
                          setState(() => _categoryId = value);
                          _runSearch();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _pickDateRange,
                      icon: const Icon(Icons.date_range, size: 18),
                      label: Text(
                        _dateRange == null
                            ? 'Dates'
                            : '${AppDateUtils.dateKey(_dateRange!.start).substring(5)} - ${AppDateUtils.dateKey(_dateRange!.end).substring(5)}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${results.length} matching'),
                Text(
                  MoneyFormatter.format(total, currencySymbol: currency),
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: expenseProvider.isSearching
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                ? const EmptyExpensesView(
                    title: 'No matching expenses',
                    subtitle: 'Try adjusting your search or filter criteria.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final expense = results[index];
                      return ExpenseTile(
                        expense: expense,
                        category: categoryProvider.findById(expense.categoryId),
                        currencySymbol: currency,
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            AppRoutes.addEditExpense,
                            arguments: expense,
                          );
                          if (!context.mounted) return;
                          await _runSearch();
                        },
                        onDismissed: () => _deleteWithUndo(expense),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
