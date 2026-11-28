import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../viewmodels/health_viewmodel.dart';
import '../widgets/summary_card.dart';
import 'add_record_screen.dart';

/// Main Dashboard screen displaying today's health summary totals and quick actions.
class DashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToHistory;

  const DashboardScreen({super.key, required this.onNavigateToHistory});

  @override
  Widget build(BuildContext context) {
    final todayLabel = DateFormatter.formatTodayHeader(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthMate'),
        actions: [
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.dataset_outlined),
              tooltip: 'Load sample data (Debug)',
              onPressed: () async {
                final vm = context.read<HealthViewModel>();
                final count = await vm.loadSampleData();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      count > 0
                          ? 'Loaded $count sample health records (demo data).'
                          : 'Sample data not loaded: records already exist.',
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: Consumer<HealthViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Today\'s Summary',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  todayLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                ),
                if (vm.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  MaterialBanner(
                    content: Text(vm.errorMessage!),
                    actions: [
                      TextButton(
                        onPressed: vm.clearError,
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                SummaryCard(
                  title: 'Steps Walked',
                  value: vm.todaySteps,
                  unit: 'steps',
                  icon: Icons.directions_walk,
                  accentColor: AppTheme.stepsColor,
                ),
                const SizedBox(height: 12),
                SummaryCard(
                  title: 'Calories Burned',
                  value: vm.todayCalories,
                  unit: 'kcal',
                  icon: Icons.local_fire_department,
                  accentColor: AppTheme.caloriesColor,
                ),
                const SizedBox(height: 12),
                SummaryCard(
                  title: 'Water Intake',
                  value: vm.todayWater,
                  unit: 'ml',
                  icon: Icons.water_drop,
                  accentColor: AppTheme.waterColor,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddRecordScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Health Record'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onNavigateToHistory,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.history),
                  label: const Text('View History'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
