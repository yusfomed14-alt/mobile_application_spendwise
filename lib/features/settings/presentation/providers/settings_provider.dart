import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/settings_usecases.dart';

/// Manages persisted currency symbol, theme mode, and last-used category.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({
    required this._getSettings,
    required this._updateCurrency,
    required this._updateThemeMode,
    required this._updateLanguage,
    required this._updateLastCategory,
    required this._updateGeminiApiKey,
  });

  final GetSettings _getSettings;
  final UpdateCurrency _updateCurrency;
  final UpdateThemeMode _updateThemeMode;
  final UpdateLanguage _updateLanguage;
  final UpdateLastCategory _updateLastCategory;
  final UpdateGeminiApiKey _updateGeminiApiKey;

  AppSettings _settings = const AppSettings(
    currencySymbol: AppConstants.defaultCurrencySymbol,
    themeMode: AppConstants.defaultThemeMode,
    languageCode: AppConstants.defaultLanguageCode,
  );
  bool _isLoading = false;
  String? _errorMessage;

  AppSettings get settings => _settings;
  String get currencySymbol => _settings.currencySymbol;
  String get themeModeString => _settings.themeMode;
  String get languageCode => _settings.languageCode;
  Locale get locale => Locale(_settings.languageCode);
  int? get lastCategoryId => _settings.lastCategoryId;
  String get geminiApiKey => _settings.geminiApiKey;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ThemeMode get flutterThemeMode => switch (_settings.themeMode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    final result = await _getSettings();
    result.fold(
      onSuccess: (data) {
        _settings = data;
        _errorMessage = null;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> setCurrencySymbol(String symbol) async {
    final result = await _updateCurrency(symbol);
    return result.fold(
      onSuccess: (_) {
        _settings = _settings.copyWith(currencySymbol: symbol);
        _errorMessage = null;
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> setThemeMode(String mode) async {
    final result = await _updateThemeMode(mode);
    return result.fold(
      onSuccess: (_) {
        _settings = _settings.copyWith(themeMode: mode);
        _errorMessage = null;
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<bool> setLanguageCode(String code) async {
    final previousCode = _settings.languageCode;
    final normalized = AppConstants.supportedLanguageCodes.contains(code)
        ? code
        : AppConstants.defaultLanguageCode;
    if (previousCode == normalized) return true;

    _settings = _settings.copyWith(languageCode: normalized);
    _errorMessage = null;
    notifyListeners();

    final result = await _updateLanguage(normalized);
    return result.fold(
      onSuccess: (_) => true,
      onFailure: (failure) {
        _settings = _settings.copyWith(languageCode: previousCode);
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<void> setLastCategoryId(int categoryId) async {
    final result = await _updateLastCategory(categoryId);
    result.fold(
      onSuccess: (_) {
        _settings = _settings.copyWith(lastCategoryId: categoryId);
        notifyListeners();
      },
      onFailure: (_) {},
    );
  }

  Future<bool> setGeminiApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    final result = await _updateGeminiApiKey(trimmed);
    return result.fold(
      onSuccess: (_) {
        _settings = _settings.copyWith(geminiApiKey: trimmed);
        _errorMessage = null;
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }
}
