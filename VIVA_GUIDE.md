# HealthMate – Viva Preparation Guide

This guide explains the key concepts and actual implementation of **HealthMate** in clear, beginner-friendly language to help you prepare for your coursework viva.

---

### 1. What is Flutter?
Flutter is an open-source UI toolkit created by Google for building natively compiled mobile, web, and desktop applications from a single codebase. In HealthMate, Flutter provides all the Material Design 3 widgets (`Scaffold`, `Card`, `TextFormField`, `NavigationBar`, `AlertDialog`, `SnackBar`).

### 2. Why was Dart selected?
Dart is the programming language used by Flutter. It is strongly typed (which catches bugs early), supports `async`/`await` for asynchronous database operations without freezing the UI, and compiles to fast native ARM machine code for Android.

### 3. What is SQLite?
SQLite is a lightweight, serverless, self-contained relational database engine that stores data in a single file on the device. It requires no internet connection or external server, making it ideal for offline mobile apps like HealthMate.

### 4. What is `sqflite`?
`sqflite` is the standard Flutter plugin for accessing SQLite on Android and iOS. In `lib/core/database/database_helper.dart`, we use `sqflite` to open `healthmate.db`, create the `health_records` table, and run parameterised queries.

### 5. What are CRUD operations?
CRUD stands for **Create, Read, Update, Delete**:
- **Create**: `insertRecord(record)` in `DatabaseHelper` inserts a new row into `health_records`.
- **Read**: `getAllRecords()` and `getRecordsByDate(date)` retrieve rows from `health_records`.
- **Update**: `updateRecord(record)` modifies an existing row matching `id = ?`.
- **Delete**: `deleteRecord(id)` removes the row matching `id = ?`.

### 6. What is Provider?
`provider` is a Flutter state management package. We wrap the app in `ChangeNotifierProvider<HealthViewModel>` in `lib/app.dart`. Whenever `HealthViewModel` calls `notifyListeners()`, widgets wrapped in `Consumer<HealthViewModel>` (on `DashboardScreen` and `HistoryScreen`) automatically rebuild with the latest data.

### 7. What is MVVM?
**Model–View–ViewModel (MVVM)** separates the app into clear layers:
- **Model** (`HealthRecord`): Plain Dart class representing a database row (`id`, `date`, `steps`, `calories`, `water`).
- **View** (`DashboardScreen`, `AddRecordScreen`, `HistoryScreen`): Displays the UI and forwards user actions to the ViewModel.
- **ViewModel** (`HealthViewModel`): Holds UI state (`records`, `todaySteps`, `isLoading`, `errorMessage`) and calls the Repository.
- **Repository** (`HealthRepository`): Bridges the ViewModel and `DatabaseHelper` so UI/state logic stays separate from SQL.

### 8. How does the application save records?
1. The user fills out `AddRecordScreen` and taps **Save Record**.
2. `_formKey.currentState!.validate()` runs `Validators.validateNonNegativeInt` on each numeric field.
3. `_saveRecord()` creates a `HealthRecord` and calls `vm.addRecord(record)` (or `vm.updateRecord(record)` when editing).
4. `HealthViewModel` calls `HealthRepository`, which calls `DatabaseHelper.insertRecord`.
5. `HealthViewModel` reloads the records and daily totals, then calls `notifyListeners()`.

### 9. How does date filtering work?
On `HistoryScreen`, tapping **Select Date** opens Flutter's `showDatePicker`. When a date is chosen, `vm.filterByDate(picked)` formats it as `YYYY-MM-DD` using `DateFormatter.formatForDb` and queries `DatabaseHelper.getRecordsByDate(date)` (`WHERE date = ?`). Tapping **Clear Filter** resets `_selectedDateFilter` to `null` and reloads all records.

### 10. How are daily totals calculated?
In `DatabaseHelper.getDailyTotals(date)`, we run a parameterised SQL query:
```sql
SELECT
  COALESCE(SUM(steps), 0) AS totalSteps,
  COALESCE(SUM(calories), 0) AS totalCalories,
  COALESCE(SUM(water), 0) AS totalWater
FROM health_records
WHERE date = ?
```
Using `SUM(...)` in SQL handles multiple entries on the same date automatically, and `COALESCE(..., 0)` ensures `0` is returned when no records exist for today.

### 11. How does form validation work?
`Validators.validateNonNegativeInt(value, fieldName)` in `lib/core/utils/validators.dart` checks:
1. If the input is empty or whitespace -> returns `'Please enter <fieldName>'`.
2. If `int.tryParse(trimmed)` is `null` (decimals or letters) -> returns `'Please enter a valid whole number for <fieldName>'`.
3. If the integer is `< 0` -> returns `'<fieldName> cannot be negative'`.
4. `0` and positive integers return `null` (valid).

### 12. How does the application persist data?
Data is written to `healthmate.db` inside Android's private app database directory (`getDatabasesPath()`). Because SQLite writes directly to disk, records remain intact when the user closes and reopens the app.

### 13. How was the application tested?
We wrote automated unit and widget tests in `test/`:
- `test/validators_test.dart`: Tests numeric validation and date formatting.
- `test/database_and_viewmodel_test.dart`: Tests add, update, delete, date filtering, and multi-entry daily totals.
- `test/widget_test.dart`: Tests the Dashboard, Add/Edit form validation, and History edit/delete UI flows.
We also ran `flutter analyze` and tested on an Android emulator/device.

### 14. How was the release APK generated?
By running `flutter build apk --release` in the `healthmate` project folder, which compiles the Dart code and Android resources into `build/app/outputs/flutter-apk/app-release.apk`.

