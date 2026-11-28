import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/app.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('End-to-end SQLite CRUD flow on Android device', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HealthMateApp());
    await tester.pumpAndSettle();

    // Open Add Health Record screen
    await tester.tap(find.text('Add Health Record'));
    await tester.pumpAndSettle();

    // Enter valid health record
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '5000');
    await tester.enterText(fields.at(1), '250');
    await tester.enterText(fields.at(2), '1500');
    await tester.tap(find.text('Save Record'));
    await tester.pumpAndSettle();

    expect(find.text('Health record saved successfully.'), findsOneWidget);

    // Verify in History
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('5000 steps'), findsOneWidget);
  });
}
