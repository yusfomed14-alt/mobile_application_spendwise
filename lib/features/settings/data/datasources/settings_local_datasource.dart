import 'package:sqflite/sqflite.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/spendwise_database.dart';
import '../../domain/entities/app_settings.dart';

/// Local SQLite datasource for application settings.
class SettingsLocalDatasource {
  const SettingsLocalDatasource(this._database);

  final SpendWiseDatabase _database;

  static const String _currencyKey = 'currency_symbol';
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language_code';
  static const String _lastCategoryKey = 'last_category_id';
  static const String _geminiApiKey = 'gemini_api_key';

  Future<AppSettings> getSettings() async {
    final db = await _database.database;
    final rows = await db.query('settings');
    final map = {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };

    return AppSettings(
      currencySymbol: map[_currencyKey] ?? AppConstants.defaultCurrencySymbol,
      themeMode: map[_themeKey] ?? AppConstants.defaultThemeMode,
      languageCode: map[_languageKey] ?? AppConstants.defaultLanguageCode,
      lastCategoryId: int.tryParse(map[_lastCategoryKey] ?? ''),
      geminiApiKey: map[_geminiApiKey] ?? '',
    );
  }

  Future<void> putSetting(String key, String value) async {
    final db = await _database.database;
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
