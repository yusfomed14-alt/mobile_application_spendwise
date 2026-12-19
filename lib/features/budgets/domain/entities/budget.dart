/// Plain domain entity representing an overall monthly or category budget.
class Budget {
  const Budget({
    this.id,
    required this.month,
    this.categoryId,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String month; // yyyy-MM
  final int? categoryId; // null => overall monthly budget
  final double amount;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isMonthlyOverall => categoryId == null;

  Budget copyWith({
    int? id,
    String? month,
    int? categoryId,
    bool clearCategoryId = false,
    double? amount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Budget(
      id: id ?? this.id,
      month: month ?? this.month,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Budget &&
        other.id == id &&
        other.month == month &&
        other.categoryId == categoryId &&
        other.amount == amount &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, month, categoryId, amount, createdAt, updatedAt);
}
