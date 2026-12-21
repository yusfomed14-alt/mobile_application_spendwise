import 'package:intl/intl.dart';

/// Date formatting and calendar calculation utilities.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateKeyFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _monthKeyFormat = DateFormat('yyyy-MM');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _shortDateFormat = DateFormat('EEE, MMM d');
  static final DateFormat _fullDateFormat = DateFormat('MMM d, yyyy');

  /// Converts a [DateTime] to ISO date key `yyyy-MM-dd`.
  static String dateKey(DateTime date) {
    return _dateKeyFormat.format(DateTime(date.year, date.month, date.day));
  }

  /// Converts a [DateTime] to ISO month key `yyyy-MM`.
  static String monthKey(DateTime date) {
    return _monthKeyFormat.format(DateTime(date.year, date.month));
  }

  /// Parses `yyyy-MM-dd` into a local [DateTime].
  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date key: $key');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Parses `yyyy-MM` into the first day of that month.
  static DateTime parseMonthKey(String key) {
    final parts = key.split('-');
    if (parts.length != 2) {
      throw FormatException('Invalid month key: $key');
    }
    return DateTime(int.parse(parts[0]), int.parse(parts[1]), 1);
  }

  /// Returns number of days in the specified [year] and [month].
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Returns the previous month's `yyyy-MM` key.
  static String previousMonthKey(String key) {
    final dt = parseMonthKey(key);
    return monthKey(DateTime(dt.year, dt.month - 1, 1));
  }

  /// Returns the next month's `yyyy-MM` key.
  static String nextMonthKey(String key) {
    final dt = parseMonthKey(key);
    return monthKey(DateTime(dt.year, dt.month + 1, 1));
  }

  static const Map<String, List<String>> _monthNames = {
    'en': [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    'ckb': [
      'کانوونی دووەم',
      'شوبات',
      'ئازار',
      'نیسان',
      'ئایار',
      'حوزەیران',
      'تەمموز',
      'ئاب',
      'ئەیلوول',
      'تشرینی یەکەم',
      'تشرینی دووەم',
      'کانوونی یەکەم',
    ],
    'ar': [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ],
  };

  static const Map<String, List<String>> _shortMonthNames = {
    'en': [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ],
    'ckb': [
      'ک.دووەم',
      'شوبات',
      'ئازار',
      'نیسان',
      'ئایار',
      'حوزەیران',
      'تەمموز',
      'ئاب',
      'ئەیلوول',
      'ت.یەکەم',
      'ت.دووەم',
      'ک.یەکەم',
    ],
    'ar': [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ],
  };

  static const Map<String, List<String>> _shortWeekdays = {
    // DateTime.weekday is 1 (Mon) .. 7 (Sun)
    'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'ckb': [
      'دووشەممە',
      'سێشەممە',
      'چوارشەممە',
      'پێنجشەممە',
      'هەینی',
      'شەممە',
      'یەکشەممە',
    ],
    'ar': [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ],
  };

  /// Formats `yyyy-MM` as `December 2026` (or localized month + year).
  static String formatMonthYear(
    String monthKeyValue, {
    String languageCode = 'en',
  }) {
    final dt = parseMonthKey(monthKeyValue);
    if (languageCode == 'en') {
      return _monthYearFormat.format(dt);
    }
    final names = _monthNames[languageCode] ?? _monthNames['en']!;
    return '${names[dt.month - 1]} ${dt.year}';
  }

  /// Formats a date relative to [reference] (`Today`, `Yesterday`, or `EEE, MMM d`).
  static String formatGroupHeader(
    String dateKeyValue, {
    DateTime? reference,
    String languageCode = 'en',
  }) {
    final target = parseDateKey(dateKeyValue);
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (target == today) {
      return switch (languageCode) {
        'ckb' => 'ئەمڕۆ',
        'ar' => 'اليوم',
        _ => 'Today',
      };
    }
    if (target == yesterday) {
      return switch (languageCode) {
        'ckb' => 'دوێنێ',
        'ar' => 'أمس',
        _ => 'Yesterday',
      };
    }
    if (target.year == today.year) {
      if (languageCode == 'en') {
        return _shortDateFormat.format(target);
      }
      final weekday =
          (_shortWeekdays[languageCode] ??
          _shortWeekdays['en']!)[target.weekday - 1];
      final month =
          (_shortMonthNames[languageCode] ??
          _shortMonthNames['en']!)[target.month - 1];
      return '$weekday، ${target.day} $month';
    }
    return formatFullDate(target, languageCode: languageCode);
  }

  /// Formats `yyyy-MM-dd` as `MMM d, yyyy` (or localized day month year).
  static String formatFullDate(DateTime date, {String languageCode = 'en'}) {
    if (languageCode == 'en') {
      return _fullDateFormat.format(date);
    }
    final month =
        (_shortMonthNames[languageCode] ?? _shortMonthNames['en']!)[date.month -
            1];
    return '${date.day} $month ${date.year}';
  }

  /// Returns first and last `yyyy-MM-dd` keys for a `yyyy-MM` month.
  static ({String start, String end}) monthBounds(String monthKeyValue) {
    final dt = parseMonthKey(monthKeyValue);
    final totalDays = daysInMonth(dt.year, dt.month);
    return (
      start: dateKey(DateTime(dt.year, dt.month, 1)),
      end: dateKey(DateTime(dt.year, dt.month, totalDays)),
    );
  }
}
