# HealthMate – Test Cases and Actual Results

## Automated Test Execution Summary

- **Command**: `flutter test`
- **Date**: 2026-11-28
- **Result**: 12 tests passed, 0 failed (`validators_test.dart`, `database_and_viewmodel_test.dart`, `widget_test.dart`).
- **Note on SQLite testing**: Unit and widget tests use `InMemoryHealthRepository` because `sqflite_common_ffi` (`sqlite3` native assets) failed to compile on Windows due to a space in the user profile path. On-device SQLite integration (`integration_test/app_test.dart`) was later run on the `Pixel_9` emulator and passed (see below).

---

## Test Case Table

| Test ID | Test Scenario | Input | Expected Result | Actual Result | Status |
| --- | --- | --- | --- | --- | --- |
| TC01 | Add Valid Record | Steps = `5000`, Calories = `250`, Water = `1500` | Record is saved, appears in History, and Dashboard totals update | Passed in `database_and_viewmodel_test.dart` and `widget_test.dart`; SnackBar `'Health record saved successfully.'` displayed and totals updated to `5000`, `250`, `1500` | Passed (Unit & Widget) |
| TC02 | Invalid Input Validation | Empty fields; negative value `-10`; decimal `12.5`; letters `abc` | Validation messages appear and no record is saved | Passed in `validators_test.dart` and `widget_test.dart`; displayed `'Please enter steps'` and `'steps cannot be negative'`; `records` stayed empty | Passed (Unit & Widget) |
| TC03 | Update Existing Record | Change existing steps from `5000` to `7000` | Updated value is stored and displayed in History and Dashboard | Passed in `database_and_viewmodel_test.dart` and `widget_test.dart`; `'Health record updated successfully.'` and `'7000 steps'` verified | Passed (Unit & Widget) |
| TC04 | Delete Record (and Cancel) | Tap Delete -> Cancel; then Tap Delete -> Confirm Delete | Cancel keeps record; Confirm removes record and updates UI | Passed in `database_and_viewmodel_test.dart` and `widget_test.dart`; Cancel preserved `'7000 steps'`; Confirm removed it and showed `'Health record deleted.'` | Passed (Unit & Widget) |
| TC05 | Date Filtering & Clear Filter | Filter by `2026-11-28` when records exist for `2026-11-28` and `2026-11-27`, then Clear Filter | Only matching date records shown; Clear Filter restores all | Passed in `database_and_viewmodel_test.dart`; filtered list returned 1 record (`2026-11-28`), `clearFilter()` restored 2 records | Passed (Unit) |
| TC06 | Multiple Entries Daily Totals | Two records on today's date (`3000` + `2000` steps) | Dashboard sums all entries for today (`5000` steps) | Passed in `database_and_viewmodel_test.dart`; `todaySteps == 5000`, `todayCalories == 250`, `todayWater == 1500` | Passed (Unit) |
| TC07 | On-Device SQLite Persistence | Save record, close app, reopen app on Android | Record persists in `healthmate.db` after restart | Executed 28 Nov 2026 on the `Pixel_9` emulator with the release APK: after `adb shell am force-stop` and relaunch, both records and today's totals were still shown (`docs/screenshots/08a`, `08b`) | Passed (Manual, emulator) |


---

## Release APK Manual Tests on Android Emulator (28 November 2026)

- **Build**: `flutter build apk --release` (47.3 MB), clean install with `adb install`
- **Device**: Android Emulator `Pixel_9`, Android 16 (no physical phone was used)
- **Integration test**: `flutter test integration_test/app_test.dart -d emulator-5554` -> 1/1 passed (real `sqflite` database)

| Test ID | Scenario | Actual Result | Status | Screenshot(s) |
| --- | --- | --- | --- | --- |
| TC01 | Add valid record (5000 / 250 / 1500, today) | Saved; "Health record saved successfully."; dashboard 5000 / 250 / 1500 | Pass | 04a, 04b |
| TC02 | Empty fields; -10, abc, 12.5 | Field errors shown ("Steps cannot be negative", "Please enter a valid whole number for ..."); nothing saved | Pass | 03a, 03b |
| TC03 | Edit steps 5000 -> 7000 | Form pre-filled; "Health record updated successfully."; card and dashboard show 7000 | Pass | 06a, 06b |
| TC04 | Delete -> Cancel, then Delete -> Delete | Cancel kept record; Delete removed it; "Health record deleted." | Pass | 09a-09c |
| TC05 | Filter 25 Nov; filter 20 Nov; Clear Filter | Only matching record; "No health records found for Fri, 20 Nov 2026."; all records restored | Pass | 07a-07c |
| TC06 | Record on a past date | Dashboard (today only) unchanged | Pass | - |
| TC07 | Force-stop and relaunch | Records and totals persisted | Pass | 08a, 08b |
| TC08 | Date picker future dates | 29-30 Nov disabled | Pass | 02b |
| TC09 | Delete today's record | Dashboard back to 0; empty history message | Pass | 10a, 10b |
