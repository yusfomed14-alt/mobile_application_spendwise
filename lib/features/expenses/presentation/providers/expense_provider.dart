import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/category_total.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_filter.dart';
import '../../domain/usecases/add_expense.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/get_all_expenses.dart';
import '../../domain/usecases/get_category_totals.dart';
import '../../domain/usecases/get_expenses_by_month.dart';
import '../../domain/usecases/get_month_total.dart';
import '../../domain/usecases/search_expenses.dart';
import '../../domain/usecases/update_expense.dart';

/// Manages monthly expense lists, totals, category breakdowns, and search.
class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider({
    required this._addExpense,
    required this._updateExpense,
    required this._deleteExpense,
    required this._getExpensesByMonth,
    required this._getMonthTotal,
    required this._getCategoryTotals,
    required this._searchExpenses,
    required this._getAllExpenses,
  }) : _selectedMonthKey = AppDateUtils.monthKey(DateTime.now());

  final AddExpense _addExpense;
  final UpdateExpense _updateExpense;
  final DeleteExpense _deleteExpense;
  final GetExpensesByMonth _getExpensesByMonth;
  final GetMonthTotal _getMonthTotal;
  final GetCategoryTotals _getCategoryTotals;
  final SearchExpenses _searchExpenses;
  final GetAllExpenses _getAllExpenses;

  String _selectedMonthKey;
  List<Expense> _monthExpenses = [];
  double _monthTotal = 0.0;
  double _previousMonthTotal = 0.0;
  List<CategoryTotal> _categoryTotals = [];
  List<Expense> _searchResults = [];
  ExpenseFilter _activeFilter = const ExpenseFilter();
  bool _isLoading = false;
  bool _isSearching = false;
  int _searchGeneration = 0;
  String? _errorMessage;

  String get selectedMonthKey => _selectedMonthKey;
  List<Expense> get monthExpenses => List.unmodifiable(_monthExpenses);
  double get monthTotal => _monthTotal;
  double get previousMonthTotal => _previousMonthTotal;
  List<CategoryTotal> get categoryTotals => List.unmodifiable(_categoryTotals);
  List<Expense> get searchResults => List.unmodifiable(_searchResults);
  ExpenseFilter get activeFilter => _activeFilter;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;

  /// Groups current month's expenses by `yyyy-MM-dd` date key (already descending).
  Map<String, List<Expense>> get groupedMonthExpenses {
    final grouped = <String, List<Expense>>{};
    for (final expense in _monthExpenses) {
      final key = AppDateUtils.dateKey(expense.date);
      grouped.putIfAbsent(key, () => []).add(expense);
    }
    return grouped;
  }

  Future<void> loadMonthData([String? monthKey]) async {
    if (monthKey != null) {
      _selectedMonthKey = monthKey;
    }
    if (_monthExpenses.isEmpty && !_isLoading) {
      _isLoading = true;
      notifyListeners();
    }

    final prevKey = AppDateUtils.previousMonthKey(_selectedMonthKey);
    final results = await Future.wait([
      _getExpensesByMonth(_selectedMonthKey),
      _getMonthTotal(_selectedMonthKey),
      _getMonthTotal(prevKey),
      _getCategoryTotals(_selectedMonthKey),
    ]);

    String? firstError;
    results[0].fold(
      onSuccess: (data) => _monthExpenses = data as List<Expense>,
      onFailure: (f) => firstError ??= f.message,
    );
    results[1].fold(
      onSuccess: (data) => _monthTotal = data as double,
      onFailure: (f) => firstError ??= f.message,
    );
    results[2].fold(
      onSuccess: (data) => _previousMonthTotal = data as double,
      onFailure: (f) => firstError ??= f.message,
    );
    results[3].fold(
      onSuccess: (data) => _categoryTotals = data as List<CategoryTotal>,
      onFailure: (f) => firstError ??= f.message,
    );

    _errorMessage = firstError;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> goToPreviousMonth() async {
    await loadMonthData(AppDateUtils.previousMonthKey(_selectedMonthKey));
  }

  Future<void> goToNextMonth() async {
    await loadMonthData(AppDateUtils.nextMonthKey(_selectedMonthKey));
  }

  Future<String?> addExpense(Expense expense) async {
    final result = await _addExpense(expense);
    return result.fold(
      onSuccess: (_) async {
        final expenseMonth = AppDateUtils.monthKey(expense.date);
        await loadMonthData(expenseMonth);
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  Future<String?> updateExpense(Expense expense) async {
    final result = await _updateExpense(expense);
    return result.fold(
      onSuccess: (_) async {
        await loadMonthData(_selectedMonthKey);
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  Future<String?> deleteExpense(int id) async {
    final result = await _deleteExpense(id);
    return result.fold(
      onSuccess: (_) async {
        await loadMonthData(_selectedMonthKey);
        if (!_activeFilter.isEmpty || _searchResults.isNotEmpty) {
          await search(_activeFilter);
        }
        return null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return failure.message;
      },
    );
  }

  Future<String?> undoDelete(Expense deleted) async {
    final restored = Expense(
      title: deleted.title,
      amount: deleted.amount,
      categoryId: deleted.categoryId,
      date: deleted.date,
      note: deleted.note,
      createdAt: deleted.createdAt,
      updatedAt: DateTime.now(),
    );
    return addExpense(restored);
  }

  Future<void> search(ExpenseFilter filter) async {
    final gen = ++_searchGeneration;
    _activeFilter = filter;
    if (_searchResults.isEmpty && !_isSearching) {
      _isSearching = true;
      notifyListeners();
    }

    final result = await _searchExpenses(filter);
    if (gen != _searchGeneration) return;
    result.fold(
      onSuccess: (items) {
        _searchResults = items;
        _errorMessage = null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isSearching = false;
    notifyListeners();
  }

  Future<List<Expense>> fetchAllExpenses() async {
    final result = await _getAllExpenses();
    return result.fold(
      onSuccess: (items) => items,
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return <Expense>[];
      },
    );
  }
}
