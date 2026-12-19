/// Plain domain entity for user preferences stored in SQLite settings table.
class AppSettings {
  const AppSettings({
    required this.currencySymbol,
    required this.themeMode,
    this.lastCategoryId,
  });

  final String currencySymbol;
  final String themeMode; // 'system' | 'light' | 'dark'
  final int? lastCategoryId;

  AppSettings copyWith({
    String? currencySymbol,
    String? themeMode,
    int? lastCategoryId,
    bool clearLastCategoryId = false,
  }) {
    return AppSettings(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      themeMode: themeMode ?? this.themeMode,
      lastCategoryId: clearLastCategoryId
          ? null
          : (lastCategoryId ?? this.lastCategoryId),
    );
  }
}
