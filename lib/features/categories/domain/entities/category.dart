/// Plain domain entity representing an expense category.
class Category {
  const Category({
    this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    this.isDefault = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String iconKey;
  final int colorValue;
  final bool isDefault;
  final DateTime createdAt;

  Category copyWith({
    int? id,
    String? name,
    String? iconKey,
    int? colorValue,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category &&
        other.id == id &&
        other.name == name &&
        other.iconKey == iconKey &&
        other.colorValue == colorValue &&
        other.isDefault == isDefault &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, iconKey, colorValue, isDefault, createdAt);
}
