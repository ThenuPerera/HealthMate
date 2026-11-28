import '../../../core/database/database_helper.dart';
import '../../../core/utils/date_formatter.dart';
import '../models/health_record.dart';

/// Repository that separates database operations from the ViewModel and UI.
class HealthRepository {
  final DatabaseHelper _databaseHelper;

  HealthRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  /// Fetches all health records ordered from newest to oldest.
  Future<List<HealthRecord>> fetchAllRecords() {
    return _databaseHelper.getAllRecords();
  }

  /// Fetches health records for a specific [date] (`YYYY-MM-DD`).
  Future<List<HealthRecord>> fetchRecordsByDate(String date) {
    return _databaseHelper.getRecordsByDate(date);
  }

  /// Saves a new [HealthRecord] and returns its database ID.
  Future<int> addRecord(HealthRecord record) {
    return _databaseHelper.insertRecord(record);
  }

  /// Updates an existing [HealthRecord].
  Future<int> updateRecord(HealthRecord record) {
    return _databaseHelper.updateRecord(record);
  }

  /// Deletes the health record with the given [id].
  Future<int> deleteRecord(int id) {
    return _databaseHelper.deleteRecord(id);
  }

  /// Returns daily totals (`steps`, `calories`, `water`) for [date] (`YYYY-MM-DD`).
  Future<Map<String, int>> getDailyTotals(String date) {
    return _databaseHelper.getDailyTotals(date);
  }

  /// Returns 5 clearly labelled dummy health records for development and testing.
  static List<HealthRecord> buildSampleRecords(DateTime referenceDate) {
    String daysAgo(int days) {
      return DateFormatter.formatForDb(
        referenceDate.subtract(Duration(days: days)),
      );
    }

    return [
      HealthRecord(date: daysAgo(0), steps: 7850, calories: 420, water: 2000),
      HealthRecord(date: daysAgo(1), steps: 6200, calories: 310, water: 1500),
      HealthRecord(date: daysAgo(2), steps: 9000, calories: 500, water: 2500),
      HealthRecord(date: daysAgo(3), steps: 4500, calories: 220, water: 1200),
      HealthRecord(date: daysAgo(4), steps: 10000, calories: 550, water: 2800),
    ];
  }

  /// Inserts sample development records only if the database is currently empty.
  ///
  /// Returns the number of records inserted (0 if records already exist).
  Future<int> seedSampleDataIfEmpty({DateTime? referenceDate}) async {
    final existingCount = await _databaseHelper.getRecordCount();
    if (existingCount > 0) {
      return 0;
    }

    final samples = buildSampleRecords(referenceDate ?? DateTime.now());
    for (final record in samples) {
      await _databaseHelper.insertRecord(record);
    }
    return samples.length;
  }
}
