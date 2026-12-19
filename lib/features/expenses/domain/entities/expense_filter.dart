/// Search and filter criteria for querying expenses.
class ExpenseFilter {
  const ExpenseFilter({
    this.query,
    this.categoryId,
    this.startDate,
    this.endDate,
  });

  final String? query;
  final int? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;

  bool get isEmpty =>
      (query == null || query!.trim().isEmpty) &&
      categoryId == null &&
      startDate == null &&
      endDate == null;
}
