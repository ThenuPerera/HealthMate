import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/validators.dart';
import '../models/health_record.dart';
import '../viewmodels/health_viewmodel.dart';
import '../widgets/health_input_field.dart';

/// Reusable form screen for adding a new [HealthRecord] or editing an existing one.
class AddRecordScreen extends StatefulWidget {
  final HealthRecord? record;

  const AddRecordScreen({super.key, this.record});

  bool get isEditing => record != null;

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _selectedDate;
  late final TextEditingController _stepsController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _waterController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.record;
    if (existing != null) {
      _selectedDate =
          DateFormatter.parseDbDate(existing.date) ?? DateTime.now();
      _stepsController = TextEditingController(text: '${existing.steps}');
      _caloriesController = TextEditingController(text: '${existing.calories}');
      _waterController = TextEditingController(text: '${existing.water}');
    } else {
      _selectedDate = DateTime.now();
      _stepsController = TextEditingController();
      _caloriesController = TextEditingController();
      _waterController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _selectedDate.isAfter(today) ? today : _selectedDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: today,
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveRecord() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final vm = context.read<HealthViewModel>();
    final record = HealthRecord(
      id: widget.record?.id,
      date: DateFormatter.formatForDb(_selectedDate),
      steps: int.parse(_stepsController.text.trim()),
      calories: int.parse(_caloriesController.text.trim()),
      water: int.parse(_waterController.text.trim()),
    );

    final bool success;
    if (widget.isEditing) {
      success = await vm.updateRecord(record);
    } else {
      success = await vm.addRecord(record);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'Health record updated successfully.'
                  : 'Health record saved successfully.',
            ),
          ),
        );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(vm.errorMessage ?? 'Could not save health record.'),
            backgroundColor: Colors.red[700],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormatter.formatForDisplay(
      DateFormatter.formatForDb(_selectedDate),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Health Record' : 'Add Health Record',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          // Re-check a field as soon as the user edits it, so old error
          // messages disappear once the value has been corrected.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: _isSaving ? null : _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(
                      Icons.calendar_today,
                      color: AppTheme.primaryGreen,
                    ),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  child: Text(
                    formattedDate,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              HealthInputField(
                controller: _stepsController,
                label: 'Steps Walked',
                unit: 'steps',
                icon: Icons.directions_walk,
                iconColor: AppTheme.stepsColor,
                validator: (value) =>
                    Validators.validateNonNegativeInt(value, 'steps'),
              ),
              const SizedBox(height: 16),
              HealthInputField(
                controller: _caloriesController,
                label: 'Calories Burned',
                unit: 'kcal',
                icon: Icons.local_fire_department,
                iconColor: AppTheme.caloriesColor,
                validator: (value) =>
                    Validators.validateNonNegativeInt(value, 'calories'),
              ),
              const SizedBox(height: 16),
              HealthInputField(
                controller: _waterController,
                label: 'Water Intake (ml)',
                unit: 'ml',
                icon: Icons.water_drop,
                iconColor: AppTheme.waterColor,
                validator: (value) =>
                    Validators.validateNonNegativeInt(value, 'water intake'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveRecord,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save Record'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
