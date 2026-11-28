import 'package:flutter/foundation.dart';

import '../../../core/utils/date_formatter.dart';
import '../models/health_record.dart';
import '../repositories/health_repository.dart';

/// ViewModel managing health records, daily totals, filtering, and UI state.
class HealthViewModel extends ChangeNotifier {
  final HealthRepository _repository;

  HealthViewModel({HealthRepository? repository})
    : _repository = repository ?? HealthRepository();

  List<HealthRecord> _records = [];
  String? _selectedDateFilter;
  int _todaySteps = 0;
  int _todayCalories = 0;
  int _todayWater = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<HealthRecord> get records => List.unmodifiable(_records);
  String? get selectedDateFilter => _selectedDateFilter;
  bool get hasFilter => _selectedDateFilter != null;
  int get todaySteps => _todaySteps;
  int get todayCalories => _todayCalories;
  int get todayWater => _todayWater;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get _todayDbDate => DateFormatter.formatForDb(DateTime.now());

  /// Loads records (applying the active date filter if set) and today's totals.
  Future<void> loadRecords() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _fetchFilteredOrAllRecords();
      await _loadDailyTotals();
    } catch (_) {
      _errorMessage = 'Unable to load health records. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adds a new [HealthRecord] and refreshes the list and daily totals.
  Future<bool> addRecord(HealthRecord record) async {
    _errorMessage = null;
    try {
      await _repository.addRecord(record);
      await _fetchFilteredOrAllRecords();
      await _loadDailyTotals();
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not save the health record. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Updates an existing [HealthRecord] and refreshes the list and daily totals.
  Future<bool> updateRecord(HealthRecord record) async {
    _errorMessage = null;
    try {
      await _repository.updateRecord(record);
      await _fetchFilteredOrAllRecords();
      await _loadDailyTotals();
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not update the health record. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Deletes the record with [id] and refreshes the list and daily totals.
  Future<bool> deleteRecord(int id) async {
    _errorMessage = null;
    try {
      await _repository.deleteRecord(id);
      await _fetchFilteredOrAllRecords();
      await _loadDailyTotals();
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Could not delete the health record. Please try again.';
      notifyListeners();
      return false;
    }
  }

  /// Filters the history list to show only records matching [date].
  Future<void> filterByDate(DateTime date) async {
    _selectedDateFilter = DateFormatter.formatForDb(date);
    await loadRecords();
  }

  /// Clears any active date filter and restores all records.
  Future<void> clearFilter() async {
    if (_selectedDateFilter == null) return;
    _selectedDateFilter = null;
    await loadRecords();
  }

  /// Refreshes today's summary totals from the database.
  Future<void> refreshDailyTotals() async {
    try {
      await _loadDailyTotals();
      notifyListeners();
    } catch (_) {
      _errorMessage = 'Unable to refresh daily totals.';
      notifyListeners();
    }
  }

  /// Seeds 5 sample records in debug mode if the database is empty.
  Future<int> loadSampleData() async {
    try {
      final inserted = await _repository.seedSampleDataIfEmpty();
      if (inserted > 0) {
        await loadRecords();
      }
      return inserted;
    } catch (_) {
      _errorMessage = 'Could not load sample data.';
      notifyListeners();
      return 0;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _fetchFilteredOrAllRecords() async {
    if (_selectedDateFilter != null) {
      _records = await _repository.fetchRecordsByDate(_selectedDateFilter!);
    } else {
      _records = await _repository.fetchAllRecords();
    }
  }

  Future<void> _loadDailyTotals() async {
    final totals = await _repository.getDailyTotals(_todayDbDate);
    _todaySteps = totals['steps'] ?? 0;
    _todayCalories = totals['calories'] ?? 0;
    _todayWater = totals['water'] ?? 0;
  }
}
