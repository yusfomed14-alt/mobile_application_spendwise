/// Application-wide constants for SpendWise.
class AppConstants {
  AppConstants._();

  static const String appName = 'SpendWise';
  static const String databaseName = 'spendwise.db';
  static const int databaseVersion = 3;

  static const String defaultCurrencySymbol = 'IQD ';
  static const String defaultThemeMode = 'system';
  static const String defaultLanguageCode = 'en';

  static const List<String> supportedLanguageCodes = ['en', 'ckb', 'ar'];

  static const double maxExpenseAmount = 100000000.0;
  static const int maxTitleLength = 80;
  static const int maxNoteLength = 200;
  static const int maxCategoryNameLength = 30;

  static const double warningThresholdPercent = 80.0;
  static const double exceededThresholdPercent = 100.0;

  static const List<String> supportedCurrencies = [
    'IQD ',
    '€',
    '£',
    '¥',
    '₹',
    r'$',
  ];
}
