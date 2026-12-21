import '../../../../core/constants/app_constants.dart';

/// Plain domain entity for user preferences stored in SQLite settings table.
class AppSettings {
  const AppSettings({
    required this.currencySymbol,
    required this.themeMode,
    this.languageCode = AppConstants.defaultLanguageCode,
    this.lastCategoryId,
    this.geminiApiKey = '',
  });

  final String currencySymbol;
  final String themeMode; // 'system' | 'light' | 'dark'
  final String languageCode; // 'en' | 'ckb' | 'ar'
  final int? lastCategoryId;
  final String geminiApiKey;

  AppSettings copyWith({
    String? currencySymbol,
    String? themeMode,
    String? languageCode,
    int? lastCategoryId,
    bool clearLastCategoryId = false,
    String? geminiApiKey,
  }) {
    return AppSettings(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      lastCategoryId: clearLastCategoryId
          ? null
          : (lastCategoryId ?? this.lastCategoryId),
      geminiApiKey: geminiApiKey ?? this.geminiApiKey,
    );
  }
}
