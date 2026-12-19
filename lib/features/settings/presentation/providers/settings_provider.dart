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
    required this._updateLastCategory,
  });

  final GetSettings _getSettings;
  final UpdateCurrency _updateCurrency;
  final UpdateThemeMode _updateThemeMode;
  final UpdateLastCategory _updateLastCategory;

  AppSettings _settings = const AppSettings(
    currencySymbol: AppConstants.defaultCurrencySymbol,
    themeMode: AppConstants.defaultThemeMode,
  );
  bool _isLoading = false;
  String? _errorMessage;

  AppSettings get settings => _settings;
  String get currencySymbol => _settings.currencySymbol;
  String get themeModeString => _settings.themeMode;
  int? get lastCategoryId => _settings.lastCategoryId;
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
}
