# HealthMate – Requirements Checklist

| Requirement | Status | Notes / Evidence |
| --- | --- | --- |
| Offline Flutter + Dart Android app | Completed and Verified | Built with Flutter 3.44.3 / Dart 3.12.2; no internet or cloud dependencies |
| Simple MVVM + Provider (`ChangeNotifier`) | Completed and Verified | `HealthRecord` -> `DatabaseHelper` -> `HealthRepository` -> `HealthViewModel` -> Views |
| SQLite database (`healthmate.db`, `health_records`) | Completed and Verified | `integration_test/app_test.dart` passed on the `Pixel_9` emulator; persistence after force-stop verified manually (TC07) |
| CRUD operations & daily totals SQL | Completed and Verified | Unit tests plus manual tests TC01-TC09 on the release APK (emulator) |
| Screen 1 – Dashboard | Completed and Verified | `DashboardScreen` with title, date, 3 colour-coded cards, zero defaults, Add & History buttons (verified in `widget_test.dart`) |
| Screen 2 – Add / Edit Health Record | Completed and Verified | `AddRecordScreen` with DatePicker (no future dates), integer validation, duplicate-submit guard, SnackBar (verified in `widget_test.dart`) |
| Screen 3 – Health Record History | Completed and Verified | `HistoryScreen` sorted newest-first, DatePicker filter + Clear Filter, Edit, Delete with confirmation dialog (verified in `widget_test.dart`) |
| Navigation (Bottom nav + FAB + Back) | Completed and Verified | `MainNavigationScreen` with `NavigationBar`, `FloatingActionButton`, and `PopScope` |
| Debug-only sample data (5 records) | Completed and Verified | `HealthRepository.seedSampleDataIfEmpty()` triggered via debug-only AppBar button |
| Automated tests (`flutter analyze` & `flutter test`) | Completed and Verified | `flutter analyze`: 0 issues; `flutter test`: 12/12 passed |
| Release APK (`app-release.apk`) | Completed and Verified | Rebuilt 28 Nov 2026 after the validation fix (47.3 MB); installed and tested on the emulator |
| Git version control | Pending (Client Action) | Original development history is not included in this package; create your own public GitHub repository |
| Genuine screenshots (`docs/screenshots/`) | Completed and Verified | 20 screenshots from the release APK on the `Pixel_9` emulator |
| Student demonstration video (< 25 MB) | Pending (Manual Action) | Script provided in `DEMONSTRATION_SCRIPT.md`; student must record in their own voice |
| GitHub repository upload | Pending (Client Action) | See CLIENT_GITHUB_SETUP_GUIDE.pdf |

