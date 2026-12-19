import '../../domain/entities/budget.dart';

/// SQLite persistence model for [Budget].
class BudgetModel extends Budget {
  const BudgetModel({
    super.id,
    required super.month,
    super.categoryId,
    required super.amount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory BudgetModel.fromEntity(Budget entity) {
    return BudgetModel(
      id: entity.id,
      month: entity.month,
      categoryId: entity.categoryId,
      amount: entity.amount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory BudgetModel.fromMap(Map<String, Object?> map) {
    return BudgetModel(
      id: map['id'] as int?,
      month: map['month'] as String,
      categoryId: map['category_id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'month': month,
      'category_id': categoryId,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
