/// Aggregated spending summary for a single category in a month.
class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.categoryName,
    required this.iconKey,
    required this.colorValue,
    required this.totalAmount,
    required this.expenseCount,
    required this.percentage,
  });

  final int categoryId;
  final String categoryName;
  final String iconKey;
  final int colorValue;
  final double totalAmount;
  final int expenseCount;
  final double percentage;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategoryTotal &&
        other.categoryId == categoryId &&
        other.categoryName == categoryName &&
        other.iconKey == iconKey &&
        other.colorValue == colorValue &&
        other.totalAmount == totalAmount &&
        other.expenseCount == expenseCount &&
        other.percentage == percentage;
  }

  @override
  int get hashCode => Object.hash(
    categoryId,
    categoryName,
    iconKey,
    colorValue,
    totalAmount,
    expenseCount,
    percentage,
  );
}
