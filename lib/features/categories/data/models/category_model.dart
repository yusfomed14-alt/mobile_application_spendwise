import '../../domain/entities/category.dart';

/// SQLite persistence model for [Category].
class CategoryModel extends Category {
  const CategoryModel({
    super.id,
    required super.name,
    required super.iconKey,
    required super.colorValue,
    super.isDefault = false,
    required super.createdAt,
  });

  factory CategoryModel.fromEntity(Category entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      iconKey: entity.iconKey,
      colorValue: entity.colorValue,
      isDefault: entity.isDefault,
      createdAt: entity.createdAt,
    );
  }

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      iconKey: map['icon_key'] as String,
      colorValue: map['color_value'] as int,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon_key': iconKey,
      'color_value': colorValue,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
