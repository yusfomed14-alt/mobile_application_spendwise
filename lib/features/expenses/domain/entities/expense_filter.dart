import 'expense.dart';

/// Supported sort orders for searching and exporting expenses.
enum ExpenseSortType { dateDesc, dateAsc, amountDesc, amountAsc, titleAsc }

/// Search, filter, and sort criteria for querying expenses.
class ExpenseFilter {
  const ExpenseFilter({
    this.query,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.sortType = ExpenseSortType.dateDesc,
  });

  final String? query;
  final int? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;
  final ExpenseSortType sortType;

  bool get isEmpty =>
      (query == null || query!.trim().isEmpty) &&
      categoryId == null &&
      startDate == null &&
      endDate == null;

  /// Sorts a copy of [items] in-memory according to [sortType].
  static List<Expense> sortList(List<Expense> items, ExpenseSortType sortType) {
    final copy = List<Expense>.from(items);
    copy.sort((a, b) {
      return switch (sortType) {
        ExpenseSortType.dateDesc => _compareDatesDesc(a, b),
        ExpenseSortType.dateAsc => _compareDatesAsc(a, b),
        ExpenseSortType.amountDesc =>
          b.amount.compareTo(a.amount) != 0
              ? b.amount.compareTo(a.amount)
              : _compareDatesDesc(a, b),
        ExpenseSortType.amountAsc =>
          a.amount.compareTo(b.amount) != 0
              ? a.amount.compareTo(b.amount)
              : _compareDatesDesc(a, b),
        ExpenseSortType.titleAsc =>
          a.title.toLowerCase().compareTo(b.title.toLowerCase()) != 0
              ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
              : _compareDatesDesc(a, b),
      };
    });
    return copy;
  }

  static int _compareDatesDesc(Expense a, Expense b) {
    final dateCmp = b.date.compareTo(a.date);
    if (dateCmp != 0) return dateCmp;
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }

  static int _compareDatesAsc(Expense a, Expense b) {
    final dateCmp = a.date.compareTo(b.date);
    if (dateCmp != 0) return dateCmp;
    return (a.id ?? 0).compareTo(b.id ?? 0);
  }
}
