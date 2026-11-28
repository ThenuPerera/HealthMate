import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../models/health_record.dart';
import '../viewmodels/health_viewmodel.dart';
import '../widgets/record_card.dart';
import 'add_record_screen.dart';

/// Screen displaying all saved health records with date filtering, edit, and delete.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _selectFilterDate(
    BuildContext context,
    HealthViewModel vm,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = vm.selectedDateFilter != null
        ? (DateFormatter.parseDbDate(vm.selectedDateFilter!) ?? today)
        : today;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(2000),
      lastDate: today,
    );

    if (picked != null) {
      await vm.filterByDate(picked);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HealthViewModel vm,
    HealthRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Record'),
        content: Text(
          'Are you sure you want to delete the record for '
          '${DateFormatter.formatForDisplay(record.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red[700]),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && record.id != null) {
      final deleted = await vm.deleteRecord(record.id!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              deleted
                  ? 'Health record deleted.'
                  : (vm.errorMessage ?? 'Could not delete health record.'),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Health Record History')),
      body: Consumer<HealthViewModel>(
        builder: (context, vm, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectFilterDate(context, vm),
                        icon: const Icon(Icons.calendar_today, size: 18),
                        label: Text(
                          vm.hasFilter
                              ? DateFormatter.formatForDisplay(
                                  vm.selectedDateFilter!,
                                )
                              : 'Select Date',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (vm.hasFilter) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: vm.clearFilter,
                        child: const Text('Clear Filter'),
                      ),
                    ],
                  ],
                ),
              ),
              if (vm.isLoading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (vm.records.isEmpty)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            vm.hasFilter
                                ? 'No health records found for '
                                      '${DateFormatter.formatForDisplay(vm.selectedDateFilter!)}.'
                                : 'No health records yet.\nTap + to add your first record!',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: vm.records.length,
                    itemBuilder: (context, index) {
                      final record = vm.records[index];
                      return RecordCard(
                        record: record,
                        onEdit: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AddRecordScreen(record: record),
                            ),
                          );
                        },
                        onDelete: () => _confirmDelete(context, vm, record),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
