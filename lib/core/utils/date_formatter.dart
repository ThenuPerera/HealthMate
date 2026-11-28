import 'package:intl/intl.dart';

/// Utility methods for formatting and parsing dates consistently across HealthMate.
class DateFormatter {
  static final DateFormat _dbFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('EEE, d MMM yyyy');
  static final DateFormat _headerFormat = DateFormat('EEEE, d MMMM yyyy');

  /// Formats a [DateTime] into `YYYY-MM-DD` for SQLite storage.
  static String formatForDb(DateTime date) {
    return _dbFormat.format(date);
  }

  /// Formats a `YYYY-MM-DD` database string into a readable date (e.g. `Sat, 28 Nov 2026`).
  static String formatForDisplay(String dbDate) {
    final parsed = parseDbDate(dbDate);
    if (parsed == null) return dbDate;
    return _displayFormat.format(parsed);
  }

  /// Formats a [DateTime] for the Dashboard header (e.g. `Saturday, 28 November 2026`).
  static String formatTodayHeader(DateTime date) {
    return _headerFormat.format(date);
  }

  /// Parses a `YYYY-MM-DD` string into a [DateTime], or returns null if invalid.
  static DateTime? parseDbDate(String dbDate) {
    try {
      return _dbFormat.parseStrict(dbDate);
    } catch (_) {
      return null;
    }
  }
}
