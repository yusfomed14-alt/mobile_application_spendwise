import '../../../../core/errors/result.dart';
import '../entities/app_settings.dart';

/// Contract for persisting user preferences.
abstract class SettingsRepository {
  Future<Result<AppSettings>> getSettings();

  Future<Result<void>> setCurrencySymbol(String symbol);

  Future<Result<void>> setThemeMode(String mode);

  Future<Result<void>> setLanguageCode(String languageCode);

  Future<Result<void>> setLastCategoryId(int categoryId);

  Future<Result<void>> setGeminiApiKey(String apiKey);
}
