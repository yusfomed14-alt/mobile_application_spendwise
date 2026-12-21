import '../../../../core/errors/result.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class GetSettings {
  const GetSettings(this._repository);

  final SettingsRepository _repository;

  Future<Result<AppSettings>> call() => _repository.getSettings();
}

class UpdateCurrency {
  const UpdateCurrency(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(String symbol) =>
      _repository.setCurrencySymbol(symbol);
}

class UpdateThemeMode {
  const UpdateThemeMode(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(String mode) => _repository.setThemeMode(mode);
}

class UpdateLanguage {
  const UpdateLanguage(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(String languageCode) =>
      _repository.setLanguageCode(languageCode);
}

class UpdateLastCategory {
  const UpdateLastCategory(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(int categoryId) =>
      _repository.setLastCategoryId(categoryId);
}

class UpdateGeminiApiKey {
  const UpdateGeminiApiKey(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(String apiKey) =>
      _repository.setGeminiApiKey(apiKey);
}
