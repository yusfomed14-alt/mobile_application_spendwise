import '../../../../core/utils/date_utils.dart';
import '../../domain/entities/expense.dart';

/// SQLite persistence model for [Expense].
class ExpenseModel extends Expense {
  const ExpenseModel({
    super.id,
    required super.title,
    required super.amount,
    required super.categoryId,
    required super.date,
    super.note,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ExpenseModel.fromEntity(Expense entity) {
    return ExpenseModel(
      id: entity.id,
      title: entity.title,
      amount: entity.amount,
      categoryId: entity.categoryId,
      date: entity.date,
      note: entity.note,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory ExpenseModel.fromMap(Map<String, Object?> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      categoryId: map['category_id'] as int,
      date: AppDateUtils.parseDateKey(map['date'] as String),
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'category_id': categoryId,
      'date': AppDateUtils.dateKey(date),
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
