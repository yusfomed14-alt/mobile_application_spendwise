import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/features/categories/data/models/category_model.dart';
import 'package:spendwise/features/expenses/data/models/expense_model.dart';

void main() {
  group('ExpenseModel', () {
    test('toMap and fromMap round-trip accurately', () {
      final createdAt = DateTime(2026, 12, 12, 10, 30);
      final updatedAt = DateTime(2026, 12, 12, 11, 0);
      final model = ExpenseModel(
        id: 7,
        title: 'Lunch',
        amount: 23.70,
        categoryId: 1,
        date: DateTime(2026, 12, 12),
        note: 'Team lunch',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      final map = model.toMap();
      expect(map['id'], 7);
      expect(map['title'], 'Lunch');
      expect(map['amount'], 23.70);
      expect(map['category_id'], 1);
      expect(map['date'], '2026-12-12');
      expect(map['note'], 'Team lunch');

      final restored = ExpenseModel.fromMap(map);
      expect(restored, model);
    });
  });

  group('CategoryModel', () {
    test('toMap and fromMap round-trip accurately', () {
      final createdAt = DateTime(2026, 12, 1, 8, 0);
      final model = CategoryModel(
        id: 2,
        name: 'Transport',
        iconKey: 'directions_car',
        colorValue: 0xFF1E88E5,
        isDefault: true,
        createdAt: createdAt,
      );

      final map = model.toMap();
      expect(map['is_default'], 1);
      expect(map['icon_key'], 'directions_car');

      final restored = CategoryModel.fromMap(map);
      expect(restored, model);
    });
  });
}
