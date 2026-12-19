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

class UpdateLastCategory {
  const UpdateLastCategory(this._repository);

  final SettingsRepository _repository;

  Future<Result<void>> call(int categoryId) =>
      _repository.setLastCategoryId(categoryId);
}
