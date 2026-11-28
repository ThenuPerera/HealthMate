# HealthMate – Coursework Technical Notes

## 1. Project Overview
**HealthMate – Personal Health & Wellness Tracker** is an offline Android mobile application built with Flutter and Dart. It enables users to record, view, edit, delete, and filter daily health metrics (steps walked, calories burned, and water intake in millilitres) using persistent local SQLite storage.

## 2. Application Features
- **Dashboard (`DashboardScreen`)**: Shows today's date, three colour-coded summary cards (Steps in green, Calories in orange, Water in blue), zero defaults when no records exist for today, and quick navigation to Add Record and History.
- **Add / Edit Form (`AddRecordScreen`)**: Reusable form supporting both creating new records and updating existing ones, with a DatePicker (no future dates), integer validation, duplicate-submission prevention (`_isSaving`), and SnackBar feedback.
- **History (`HistoryScreen`)**: Displays all records sorted newest-first, supports date filtering (`Select Date` and `Clear Filter`), editing, and deletion with an `AlertDialog` confirmation prompt.

## 3. Application Architecture & Diagram
HealthMate uses a simple **MVVM** pattern:
- **Model**: `HealthRecord` (`lib/features/health_records/models/health_record.dart`)
- **View**: `DashboardScreen`, `AddRecordScreen`, `HistoryScreen`, and reusable widgets (`SummaryCard`, `RecordCard`, `HealthInputField`)
- **ViewModel**: `HealthViewModel` (`ChangeNotifier`)
- **Repository**: `HealthRepository`
- **Database**: `DatabaseHelper` (`sqflite`)

See [architecture_and_database.md](../diagrams/architecture_and_database.md) for the Mermaid architecture diagram.

## 4. State Management
`HealthViewModel` extends `ChangeNotifier` and is provided at the root of the widget tree via `ChangeNotifierProvider` in `lib/app.dart`. It manages `records`, `selectedDateFilter`, `todaySteps`, `todayCalories`, `todayWater`, `isLoading`, and `errorMessage`. Every CRUD operation refreshes both the filtered/full record list and today's totals before calling `notifyListeners()`.

## 5. Database Design & CRUD Implementation
`DatabaseHelper` manages `healthmate.db` (table `health_records` with `id`, `date`, `steps`, `calories`, `water`). All queries use parameterised arguments (`where: 'id = ?'`, `whereArgs: [id]`) to prevent SQL injection. Daily totals use `COALESCE(SUM(...), 0)` so multiple entries on the same date are summed accurately.

See [architecture_and_database.md](../diagrams/architecture_and_database.md) for the ER table diagram.

## 6. Selected Code Snippets

### Calculating Daily Totals (`lib/core/database/database_helper.dart`)
```dart
Future<Map<String, int>> getDailyTotals(String date) async {
  final db = await database;
  final result = await db.rawQuery(
    '''
    SELECT
      COALESCE(SUM(steps), 0) AS totalSteps,
      COALESCE(SUM(calories), 0) AS totalCalories,
      COALESCE(SUM(water), 0) AS totalWater
    FROM $tableHealthRecords
    WHERE date = ?
    ''',
    [date],
  );
  final row = result.first;
  return {
    'steps': (row['totalSteps'] as num?)?.toInt() ?? 0,
    'calories': (row['totalCalories'] as num?)?.toInt() ?? 0,
    'water': (row['totalWater'] as num?)?.toInt() ?? 0,
  };
}
```
*Explanation*: Parameterised SQL safely sums all records matching `date`, returning `0` via `COALESCE` when no entries exist.

### Integer Validation (`lib/core/utils/validators.dart`)
```dart
static String? validateNonNegativeInt(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter $fieldName';
  }
  final parsed = int.tryParse(value.trim());
  if (parsed == null) {
    return 'Please enter a valid whole number for $fieldName';
  }
  if (parsed < 0) {
    return '$fieldName cannot be negative';
  }
  return null;
}
```
*Explanation*: Ensures empty strings, decimals, letters, and negative numbers are rejected with clear user-facing messages while allowing `0`.

## 7. Third-Party Libraries
| Package | Version | Purpose |
| --- | --- | --- |
| `provider` | `^6.1.5+1` | State management (`ChangeNotifierProvider`, `Consumer`) |
| `sqflite` | `^2.4.6` | Local SQLite database persistence on Android |
| `path` | `^1.9.1` | Cross-platform database file path construction |
| `intl` | `^0.20.3` | Date formatting (`YYYY-MM-DD` and display dates) |

## 8. UI/UX Design Decisions
- **Material Design 3** light theme with high-contrast green primary colour (`#2E7D32`), orange for calories (`#E65100`), and blue for water (`#1565C0`).
- **Scrollable forms & flexible rows** prevent keyboard and text overflow on smaller screens.
- **Confirmation dialog** on delete prevents accidental data loss.

## 9. Wireframes & Screenshots
- Wireframes: [wireframes.md](../wireframes/wireframes.md)
- Screenshots: [docs/screenshots/README.md](../screenshots/README.md) (20 screenshots from the release APK on the Pixel_9 emulator)

## 10. Test Cases and Actual Results
See [TEST_RESULTS.md](../testing/TEST_RESULTS.md).

## 11. Genuine Development Issues and Fixes
1. **Relative import depth in `HealthRepository`**: `health_repository.dart` initially used `../../core/...` instead of `../../../core/...`, caught by `flutter analyze` and fixed immediately.
2. **Windows `sqlite3` native-assets hook failure**: Adding `sqflite_common_ffi` for desktop unit testing failed during `flutter test` because the Windows user profile path (it contained a space) contains a space, causing Flutter's native-assets hook runner to fail (`'C:\Users\<first part of user name>' is not recognized`). **Fix**: Removed `sqflite_common_ffi`, used `InMemoryHealthRepository` for fast host-side unit/widget tests, and added `integration_test/app_test.dart` for on-device `sqflite` testing.
3. **Queued SnackBars in widget tests**: When adding and immediately editing a record in `widget_test.dart`, the second SnackBar was queued behind the first 4-second SnackBar. **Fix**: Called `ScaffoldMessenger.of(context).clearSnackBars()` before showing new SnackBars in `AddRecordScreen` and `HistoryScreen`.

## 12. Version Control
The application was developed in a separate Git repository maintained by the original developer. That history is **not** included in this source package. The coursework owner must create their own public GitHub repository (see the client GitHub setup guide); genuine progressive version-control evidence is an outstanding requirement.

## 13. Conclusion
HealthMate satisfies the core functional, architectural, and offline persistence requirements of the coursework brief in a clean, beginner-friendly codebase.

## 14. Suggested Harvard-Style References
- Google LLC (2026) *Flutter documentation*. Available at: https://docs.flutter.dev/ (Accessed: 28 November 2026).
- Dart Team (2026) *Dart language tour*. Available at: https://dart.dev/language (Accessed: 28 November 2026).
- Rousselet, R. (n.d.) *provider | Flutter package*. Available at: https://pub.dev/packages/provider (Accessed: 28 November 2026).
- Tekartik (n.d.) *sqflite | Flutter package*. Available at: https://pub.dev/packages/sqflite (Accessed: 28 November 2026).

## 15. AI Contribution Acknowledgement
AI assistance was used to structure the MVVM project layout, implement the `DatabaseHelper`, `HealthRepository`, `HealthViewModel`, Material 3 UI screens, unit/widget tests, and supporting coursework documentation (`README.md`, `VIVA_GUIDE.md`, `DEMONSTRATION_SCRIPT.md`, and technical notes). All generated code was formatted, statically analysed (`flutter analyze`), unit/widget tested (`flutter test`), and compiled into a release APK (`flutter build apk --release`). The student is responsible for reviewing, testing on a physical Android device, capturing genuine screenshots, recording the demonstration video in their own voice, and preparing for the viva.

