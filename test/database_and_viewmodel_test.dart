import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/core/utils/date_formatter.dart';
import 'package:healthmate/features/health_records/models/health_record.dart';
import 'package:healthmate/features/health_records/repositories/health_repository.dart';
import 'package:healthmate/features/health_records/viewmodels/health_viewmodel.dart';

/// In-memory repository used for unit and widget tests on host machines
/// where SQLite native assets cannot be compiled due to spaces in user paths.
class InMemoryHealthRepository extends HealthRepository {
  final List<HealthRecord> _store = [];
  int _nextId = 1;

  @override
  Future<List<HealthRecord>> fetchAllRecords() async {
    final copy = List<HealthRecord>.from(_store);
    copy.sort((a, b) {
      final dateCmp = b.date.compareTo(a.date);
      if (dateCmp != 0) return dateCmp;
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return copy;
  }

  @override
  Future<List<HealthRecord>> fetchRecordsByDate(String date) async {
    return _store.where((r) => r.date == date).toList().reversed.toList();
  }

  @override
  Future<int> addRecord(HealthRecord record) async {
    final id = _nextId++;
    _store.add(record.copyWith(id: id));
    return id;
  }

  @override
  Future<int> updateRecord(HealthRecord record) async {
    final index = _store.indexWhere((r) => r.id == record.id);
    if (index == -1) return 0;
    _store[index] = record;
    return 1;
  }

  @override
  Future<int> deleteRecord(int id) async {
    _store.removeWhere((r) => r.id == id);
    return 1;
  }

  @override
  Future<Map<String, int>> getDailyTotals(String date) async {
    var steps = 0;
    var calories = 0;
    var water = 0;
    for (final r in _store.where((r) => r.date == date)) {
      steps += r.steps;
      calories += r.calories;
      water += r.water;
    }
    return {'steps': steps, 'calories': calories, 'water': water};
  }
}

void main() {
  late InMemoryHealthRepository repository;
  late HealthViewModel viewModel;

  setUp(() async {
    repository = InMemoryHealthRepository();
    viewModel = HealthViewModel(repository: repository);
    await viewModel.loadRecords();
  });

  test(
    'TC01: Add valid record updates records list and today totals',
    () async {
      final today = DateFormatter.formatForDb(DateTime.now());
      final saved = await viewModel.addRecord(
        HealthRecord(date: today, steps: 5000, calories: 250, water: 1500),
      );

      expect(saved, isTrue);
      expect(viewModel.records.length, 1);
      expect(viewModel.records.first.steps, 5000);
      expect(viewModel.todaySteps, 5000);
      expect(viewModel.todayCalories, 250);
      expect(viewModel.todayWater, 1500);
    },
  );

  test(
    'TC03: Update existing record updates record and daily totals',
    () async {
      final today = DateFormatter.formatForDb(DateTime.now());
      await viewModel.addRecord(
        HealthRecord(date: today, steps: 5000, calories: 250, water: 1500),
      );

      final existing = viewModel.records.first;
      final updated = await viewModel.updateRecord(
        existing.copyWith(steps: 7000),
      );

      expect(updated, isTrue);
      expect(viewModel.records.first.steps, 7000);
      expect(viewModel.todaySteps, 7000);
    },
  );

  test('TC04: Delete record removes it and resets daily totals', () async {
    final today = DateFormatter.formatForDb(DateTime.now());
    await viewModel.addRecord(
      HealthRecord(date: today, steps: 5000, calories: 250, water: 1500),
    );

    final id = viewModel.records.first.id!;
    final deleted = await viewModel.deleteRecord(id);

    expect(deleted, isTrue);
    expect(viewModel.records, isEmpty);
    expect(viewModel.todaySteps, 0);
    expect(viewModel.todayCalories, 0);
    expect(viewModel.todayWater, 0);
  });

  test(
    'TC05: Date filtering shows matching records and clearFilter restores all',
    () async {
      await viewModel.addRecord(
        const HealthRecord(
          date: '2026-11-28',
          steps: 7850,
          calories: 420,
          water: 2000,
        ),
      );
      await viewModel.addRecord(
        const HealthRecord(
          date: '2026-11-27',
          steps: 6200,
          calories: 310,
          water: 1500,
        ),
      );

      await viewModel.filterByDate(DateTime(2026, 11, 28));
      expect(viewModel.hasFilter, isTrue);
      expect(viewModel.records.length, 1);
      expect(viewModel.records.first.date, '2026-11-28');

      await viewModel.clearFilter();
      expect(viewModel.hasFilter, isFalse);
      expect(viewModel.records.length, 2);
    },
  );

  test(
    'Multiple entries on the same date sum accurately for daily totals',
    () async {
      final today = DateFormatter.formatForDb(DateTime.now());
      await viewModel.addRecord(
        HealthRecord(date: today, steps: 3000, calories: 150, water: 1000),
      );
      await viewModel.addRecord(
        HealthRecord(date: today, steps: 2000, calories: 100, water: 500),
      );

      expect(viewModel.records.length, 2);
      expect(viewModel.todaySteps, 5000);
      expect(viewModel.todayCalories, 250);
      expect(viewModel.todayWater, 1500);
    },
  );
}
