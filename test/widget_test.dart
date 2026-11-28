import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/app.dart';
import 'package:healthmate/features/health_records/viewmodels/health_viewmodel.dart';

import 'database_and_viewmodel_test.dart';

void main() {
  late HealthViewModel viewModel;

  setUp(() async {
    viewModel = HealthViewModel(repository: InMemoryHealthRepository());
    await viewModel.loadRecords();
  });

  testWidgets('TC01 & TC02: Add valid record and reject invalid inputs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(HealthMateApp(viewModel: viewModel));
    await tester.pumpAndSettle();

    // Dashboard starts with zero values
    expect(find.text('HealthMate'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));

    // Open Add Health Record screen
    await tester.tap(find.text('Add Health Record'));
    await tester.pumpAndSettle();

    // TC02: Empty submission triggers validation messages
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter steps'), findsOneWidget);
    expect(find.text('Please enter calories'), findsOneWidget);
    expect(find.text('Please enter water intake'), findsOneWidget);

    // TC02: Negative input triggers validation message
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '-10');
    await tester.enterText(fields.at(1), '250');
    await tester.enterText(fields.at(2), '1500');
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();
    expect(find.text('Steps cannot be negative'), findsOneWidget);
    expect(viewModel.records, isEmpty);

    // TC01: Valid submission saves record and updates Dashboard
    await tester.enterText(fields.at(0), '5000');
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();

    expect(find.text('Health record saved successfully.'), findsOneWidget);
    expect(find.text('5000'), findsOneWidget);
    expect(find.text('250'), findsOneWidget);
    expect(find.text('1500'), findsOneWidget);
  });

  testWidgets('TC03 & TC04: Edit and Delete record from History screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(HealthMateApp(viewModel: viewModel));
    await tester.pumpAndSettle();

    // Add a record first
    await tester.tap(find.text('Add Health Record'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '5000');
    await tester.enterText(fields.at(1), '250');
    await tester.enterText(fields.at(2), '1500');
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();

    // Navigate to History tab
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('5000 steps'), findsOneWidget);

    // TC03: Edit record steps from 5000 to 7000
    await tester.tap(find.byTooltip('Edit record'));
    await tester.pumpAndSettle();
    final editFields = find.byType(TextFormField);
    await tester.enterText(editFields.at(0), '7000');
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();

    expect(find.text('Health record updated successfully.'), findsOneWidget);
    expect(find.text('7000 steps'), findsOneWidget);

    // TC04: Cancel delete keeps record, confirm delete removes record
    await tester.tap(find.byTooltip('Delete record'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Record'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('7000 steps'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete record'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Health record deleted.'), findsOneWidget);
    expect(find.text('7000 steps'), findsNothing);
  });
}
