import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../features/settings/data/services/currency_conversion_service.dart';
import '../constants/app_constants.dart';
import '../utils/money_formatter.dart';

/// Default category seed definitions (icon keys map to const IconData in UI).
class DefaultCategorySeed {
  const DefaultCategorySeed({
    required this.name,
    required this.iconKey,
    required this.colorValue,
  });

  final String name;
  final String iconKey;
  final int colorValue;
}

/// Manages SQLite schema creation, foreign keys, indexes, and initial seeding.
class SpendWiseDatabase {
  SpendWiseDatabase({this.factoryOverride, this.customPath});

  final DatabaseFactory? factoryOverride;
  final String? customPath;
  Database? _db;

  static const List<DefaultCategorySeed> defaultCategories = [
    DefaultCategorySeed(
      name: 'Food',
      iconKey: 'restaurant',
      colorValue: 0xFFE65100,
    ),
    DefaultCategorySeed(
      name: 'Transport',
      iconKey: 'directions_car',
      colorValue: 0xFF1E88E5,
    ),
    DefaultCategorySeed(
      name: 'Bills',
      iconKey: 'receipt_long',
      colorValue: 0xFFD81B60,
    ),
    DefaultCategorySeed(
      name: 'Shopping',
      iconKey: 'shopping_bag',
      colorValue: 0xFF8E24AA,
    ),
    DefaultCategorySeed(
      name: 'Entertainment',
      iconKey: 'movie',
      colorValue: 0xFFF4511E,
    ),
    DefaultCategorySeed(
      name: 'Health',
      iconKey: 'favorite',
      colorValue: 0xFF43A047,
    ),
    DefaultCategorySeed(
      name: 'Education',
      iconKey: 'school',
      colorValue: 0xFF3949AB,
    ),
    DefaultCategorySeed(
      name: 'Other',
      iconKey: 'more_horiz',
      colorValue: 0xFF546E7A,
    ),
  ];

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path =
        customPath ??
        (kIsWeb
            ? AppConstants.databaseName
            : p.join(await getDatabasesPath(), AppConstants.databaseName));
    final options = OpenDatabaseOptions(
      version: AppConstants.databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    if (factoryOverride != null) {
      return factoryOverride!.openDatabase(path, options: options);
    }
    return openDatabase(
      path,
      version: options.version,
      onConfigure: options.onConfigure,
      onCreate: options.onCreate,
      onUpgrade: options.onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL CHECK (amount > 0),
        category_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('CREATE INDEX idx_expenses_date ON expenses(date)');
    await db.execute(
      'CREATE INDEX idx_expenses_category_id ON expenses(category_id)',
    );

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month TEXT NOT NULL,
        category_id INTEGER,
        amount REAL NOT NULL CHECK (amount >= 0),
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX idx_budgets_month_overall
      ON budgets(month) WHERE category_id IS NULL
    ''');
    await db.execute('''
      CREATE UNIQUE INDEX idx_budgets_month_category
      ON budgets(month, category_id) WHERE category_id IS NOT NULL
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    final nowIso = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final cat in defaultCategories) {
      batch.insert('categories', {
        'name': cat.name,
        'icon_key': cat.iconKey,
        'color_value': cat.colorValue,
        'is_default': 1,
        'created_at': nowIso,
      });
    }
    batch.insert('settings', {
      'key': 'currency_symbol',
      'value': AppConstants.defaultCurrencySymbol,
    });
    batch.insert('settings', {
      'key': 'theme_mode',
      'value': AppConstants.defaultThemeMode,
    });
    batch.insert('settings', {
      'key': 'language_code',
      'value': AppConstants.defaultLanguageCode,
    });
    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.update(
        'settings',
        {'value': AppConstants.defaultCurrencySymbol},
        where: 'key = ? AND value = ?',
        whereArgs: ['currency_symbol', r'$'],
      );
    }
    if (oldVersion < 3) {
      await db.insert('settings', {
        'key': 'language_code',
        'value': AppConstants.defaultLanguageCode,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  /// Returns true if any expense or budget rows currently exist.
  Future<bool> hasAnyFinancialData() async {
    final db = await database;
    final expCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM expenses'),
        ) ??
        0;
    if (expCount > 0) return true;
    final budCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM budgets'),
        ) ??
        0;
    return budCount > 0;
  }

  /// Atomically converts all stored expense and budget amounts by [rate]
  /// and updates the persisted `currency_symbol` to [targetCurrencySymbol].
  Future<void> convertAllAmounts({
    required double rate,
    required String targetCurrencySymbol,
  }) async {
    if (rate <= 0 || !rate.isFinite) {
      throw ArgumentError.value(rate, 'rate', 'Exchange rate must be > 0');
    }
    final db = await database;
    final decimals = MoneyFormatter.defaultDecimalDigits(targetCurrencySymbol);
    final nowIso = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      final expenses = await txn.query('expenses', columns: ['id', 'amount']);
      final batch = txn.batch();

      for (final row in expenses) {
        final id = row['id'] as int;
        final amount = (row['amount'] as num).toDouble();
        final converted = CurrencyConversionService.convertAmount(
          amount,
          rate,
          decimalDigits: decimals,
          enforcePositive: true,
        );
        batch.update(
          'expenses',
          {'amount': converted, 'updated_at': nowIso},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      final budgets = await txn.query('budgets', columns: ['id', 'amount']);
      for (final row in budgets) {
        final id = row['id'] as int;
        final amount = (row['amount'] as num).toDouble();
        final converted = CurrencyConversionService.convertAmount(
          amount,
          rate,
          decimalDigits: decimals,
          enforcePositive: false,
        );
        batch.update(
          'budgets',
          {'amount': converted, 'updated_at': nowIso},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      batch.insert('settings', {
        'key': 'currency_symbol',
        'value': targetCurrencySymbol,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      await batch.commit(noResult: true);
    });
  }

  /// Removes all user data (expenses, budgets, custom categories) while
  /// keeping the 8 default categories and user preferences intact.
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('expenses');
      await txn.delete('budgets');
      await txn.delete('categories', where: 'is_default = ?', whereArgs: [0]);
      await txn.delete(
        'settings',
        where: 'key = ?',
        whereArgs: ['last_category_id'],
      );
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
