import 'package:sqflite/sqflite.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._datasource);

  final SettingsLocalDatasource _datasource;

  @override
  Future<Result<AppSettings>> getSettings() async {
    try {
      final settings = await _datasource.getSettings();
      return Success(settings);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to load settings: $e'));
    }
  }

  @override
  Future<Result<void>> setCurrencySymbol(String symbol) async {
    try {
      await _datasource.putSetting('currency_symbol', symbol);
      return const Success(null);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to update currency: $e'));
    }
  }

  @override
  Future<Result<void>> setThemeMode(String mode) async {
    try {
      await _datasource.putSetting('theme_mode', mode);
      return const Success(null);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to update theme: $e'));
    }
  }

  @override
  Future<Result<void>> setLastCategoryId(int categoryId) async {
    try {
      await _datasource.putSetting('last_category_id', categoryId.toString());
      return const Success(null);
    } on DatabaseException catch (e) {
      return Failure(DatabaseFailure('Failed to save last category: $e'));
    }
  }
}
