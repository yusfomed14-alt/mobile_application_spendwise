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

  /// Formats `yyyy-MM` as `December 2026`.
  static String formatMonthYear(String monthKeyValue) {
    return _monthYearFormat.format(parseMonthKey(monthKeyValue));
  }

  /// Formats a date relative to [reference] (`Today`, `Yesterday`, or `EEE, MMM d`).
  static String formatGroupHeader(String dateKeyValue, {DateTime? reference}) {
    final target = parseDateKey(dateKeyValue);
    final now = reference ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (target == today) return 'Today';
    if (target == yesterday) return 'Yesterday';
    if (target.year == today.year) {
      return _shortDateFormat.format(target);
    }
    return _fullDateFormat.format(target);
  }

  /// Formats `yyyy-MM-dd` as `MMM d, yyyy`.
  static String formatFullDate(DateTime date) {
    return _fullDateFormat.format(date);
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
