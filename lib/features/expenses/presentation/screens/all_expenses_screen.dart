import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../../settings/presentation/widgets/pdf_export_options_dialog.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_filter.dart';
import '../providers/expense_provider.dart';
import '../widgets/empty_expenses_view.dart';
import '../widgets/expense_filter_bar.dart';
import '../widgets/expense_tile.dart';

/// Search and filter expenses across all dates by text, category, and date range.
class AllExpensesScreen extends StatefulWidget {
  const AllExpensesScreen({super.key});

  @override
  State<AllExpensesScreen> createState() => _AllExpensesScreenState();
}

class _AllExpensesScreenState extends State<AllExpensesScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  int? _categoryId;
  DateTimeRange? _dateRange;
  ExpenseSortType _sortType = ExpenseSortType.dateDesc;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runSearch();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (mounted) _runSearch();
    });
  }

  Future<void> _runSearch() async {
    await context.read<ExpenseProvider>().search(
      ExpenseFilter(
        query: _searchController.text,
        categoryId: _categoryId,
        startDate: _dateRange?.start,
        endDate: _dateRange?.end,
        sortType: _sortType,
      ),
    );
  }

  Future<void> _exportFilteredPdf() async {
    final expenseProvider = context.read<ExpenseProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    final currency = context.read<SettingsProvider>().currencySymbol;

    await PdfExportOptionsDialog.showAndExport(
      context: context,
      allExpenses: expenseProvider.searchResults,
      categories: categoryProvider.categories,
      currencySymbol: currency,
      initialCategoryId: _categoryId,
      initialDateRange: _dateRange,
      initialSortType: _sortType,
      onLoadingChanged: (loading) => setState(() => _isExporting = loading),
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
      _sortType = ExpenseSortType.dateDesc;
    });
    await _runSearch();
  }

  Future<void> _deleteWithUndo(Expense expense) async {
    if (expense.id == null) return;
    final provider = context.read<ExpenseProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final err = await provider.deleteExpense(expense.id!);
    if (!mounted) return;
    if (err != null) {
      messenger.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.deletedItem(expense.title)),
        action: SnackBarAction(
          label: l10n.undo,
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
    final l10n = context.l10n;
    final expenseProvider = context.watch<ExpenseProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final currency = context.watch<SettingsProvider>().currencySymbol;
    final results = expenseProvider.searchResults;
    final total = results.fold<double>(0.0, (sum, e) => sum + e.amount);
    final hasFilters =
        _searchController.text.isNotEmpty ||
        _categoryId != null ||
        _dateRange != null ||
        _sortType != ExpenseSortType.dateDesc;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.allExpenses),
        actions: [
          if (hasFilters)
            TextButton(onPressed: _clearFilters, child: Text(l10n.clear)),
          IconButton(
            tooltip: l10n.sharePdfAction,
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _isExporting ? null : _exportFilteredPdf,
          ),
        ],
      ),
      body: Column(
        children: [
          ExpenseFilterBar(
            searchController: _searchController,
            categories: categoryProvider.categories,
            selectedCategoryId: _categoryId,
            dateRange: _dateRange,
            sortType: _sortType,
            onQueryChanged: _onQueryChanged,
            onCategoryChanged: (val) {
              setState(() => _categoryId = val);
              _runSearch();
            },
            onPickDateRange: _pickDateRange,
            onSortChanged: (val) {
              setState(() => _sortType = val);
              _runSearch();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.matchingCount(results.length)),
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
                ? EmptyExpensesView(
                    title: l10n.noMatchingExpenses,
                    subtitle: l10n.tryAdjustingFilters,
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
                          if (mounted) await _runSearch();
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
