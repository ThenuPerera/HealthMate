# HealthMate – Personal Health & Wellness Tracker

A beginner-friendly, completely offline Android mobile application built with **Flutter**, **Dart**, **Provider**, and **SQLite (`sqflite`)** using a simple **MVVM** architecture.

---

## Application Features

- **Dashboard**: Displays today's date and total Steps Walked (green), Calories Burned in kcal (orange), and Water Intake in ml (blue). Shows `0` when no records exist for today and refreshes automatically after every change.
- **Add / Edit Health Record**: Reusable form with a DatePicker (defaults to today, blocks future dates), numeric input validation (rejects empty, negative, decimal, and non-numeric inputs; allows `0`), duplicate-submit protection, and SnackBar feedback.
- **Health Record History**: Scrollable list sorted newest-first, with DatePicker filtering (`Select Date` / `Clear Filter`), Edit action, and Delete action with confirmation dialog.
- **Offline SQLite Persistence**: Stores all records locally in `healthmate.db` (`health_records` table) with parameterised queries.
- **Debug Sample Data Loader**: In debug mode (`kDebugMode`), a toolbar button on the Dashboard loads 5 clearly labelled dummy records when the database is empty.

---

## Technology Stack

- **Framework**: Flutter 3.44.3
- **Language**: Dart 3.12.2
- **State Management**: `provider` (`^6.1.5+1`)
- **Local Database**: `sqflite` (`^2.4.6`) + `path` (`^1.9.1`)
- **Date Formatting**: `intl` (`^0.20.3`)
- **Target Platform**: Android (offline)

---

## Project Structure

```text
healthmate/
  lib/
    main.dart
    app.dart
    core/
      database/database_helper.dart
      theme/app_theme.dart
      utils/date_formatter.dart
      utils/validators.dart
    features/
      health_records/
        models/health_record.dart
        repositories/health_repository.dart
        viewmodels/health_viewmodel.dart
        views/dashboard_screen.dart
        views/add_record_screen.dart
        views/history_screen.dart
        widgets/summary_card.dart
        widgets/record_card.dart
        widgets/health_input_field.dart
  test/
    validators_test.dart
    database_and_viewmodel_test.dart
    widget_test.dart
  integration_test/
    app_test.dart
  docs/
    diagrams/architecture_and_database.md
    wireframes/wireframes.md
    screenshots/        (20 emulator screenshots)
    diagrams/png/       (architecture, database, navigation, wireframes)
    testing/TEST_RESULTS.md
    technical_notes/TECHNICAL_NOTES.md
  DEMONSTRATION_SCRIPT.md
  VIVA_GUIDE.md
  REQUIREMENTS_CHECKLIST.md
  pubspec.yaml
```

---

## Installation & Run Instructions

1. Ensure Flutter (`3.44.3` or compatible) and the Android SDK are installed.
2. Navigate to the project folder and install dependencies:
   ```bash
   cd healthmate
   flutter pub get
   ```
3. Connect an Android device (USB debugging enabled) or start an Android emulator, then run:
   ```bash
   flutter run
   ```

---

## Database Structure

Database file: `healthmate.db`

```sql
CREATE TABLE health_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT NOT NULL,
    steps INTEGER NOT NULL,
    calories INTEGER NOT NULL,
    water INTEGER NOT NULL
);
```

---

## Architecture Explanation

Data flows cleanly through four layers:

```text
View (Screens & Widgets) -> ViewModel (HealthViewModel / ChangeNotifier) -> Repository (HealthRepository) -> SQLite (DatabaseHelper)
```

---

## Testing Instructions

Run code formatting, static analysis, and unit/widget tests:

```bash
dart format .
flutter analyze
flutter test
```

To run the on-device SQLite integration test on a connected Android device/emulator:

```bash
flutter test integration_test/app_test.dart
```

---

## APK Build Instructions

Build the release APK:

```bash
flutter build apk --release
```

Output location:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Known Limitations

- The `Medium_Phone_API_36.0` emulator exited on launch in the original build environment. The app was later tested on the `Pixel_9` emulator (Android 16): the integration test and nine manual tests on the release APK passed (see `docs/testing/TEST_RESULTS.md` and `docs/screenshots/`). It has not been tested on a physical phone.
- The release APK is signed with Flutter's default debug key (`signingConfig = signingConfigs.getByName("debug")`), which is acceptable for coursework but not for Play Store publishing.
- `sqflite_common_ffi` could not be used for host-side SQLite tests on Windows because the `sqlite3` native-assets hook fails when the Windows user profile path contains spaces.

---

## GitHub Upload Instructions

1. Create a new empty repository on GitHub (do **not** initialise it with a README or `.gitignore`).
2. Set your own Git identity, then run the following commands inside the extracted project folder (full steps: CLIENT_GITHUB_SETUP_GUIDE.pdf):
   ```bash
   git remote add origin https://github.com/<your-username>/healthmate.git
   git branch -M main
   git push -u origin main
   ```
