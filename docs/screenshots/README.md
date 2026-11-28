# Screenshots

Captured on 28 November 2026 from the **release APK** (`flutter build apk --release`) running on the Android emulator AVD `Pixel_9` (Android 16, 1080 x 2424), using `adb exec-out screencap`. The matching test cases are in `docs/testing/TEST_RESULTS.md`.

| File | Shows | Test |
|---|---|---|
| 01_dashboard_empty.png | Dashboard with no records (all totals 0) | - |
| 02_add_record_screen.png | Add Health Record form | - |
| 02b_date_picker_future_dates_disabled.png | Date picker; 29-30 Nov disabled | TC08 |
| 03a_validation_empty_fields.png | Errors for empty fields | TC02 |
| 03b_validation_invalid_values.png | Errors for -10, abc, 12.5 | TC02 |
| 04a_add_record_valid_input.png | Valid values entered | TC01 |
| 04b_record_saved_dashboard_updated.png | Save message; dashboard 5000 / 250 / 1500 | TC01 |
| 05_history_list.png | History with two records | - |
| 06a_edit_record_screen.png | Edit form pre-filled | TC03 |
| 06b_record_updated_history.png | Record updated to 7000 steps | TC03 |
| 07a_history_filtered_by_date.png | Filter: 25 Nov 2026 | TC05 |
| 07b_history_filter_no_results.png | Filter with no matching records | TC05 |
| 07c_history_filter_cleared.png | Filter cleared | TC05 |
| 08a_dashboard_after_restart.png | Dashboard after force-stop and relaunch | TC07 |
| 08b_history_after_restart_persisted.png | Records still present after restart | TC07 |
| 09a_delete_confirmation_dialog.png | Delete confirmation dialog | TC04 |
| 09b_delete_cancelled_record_kept.png | Cancel keeps the record | TC04 |
| 09c_record_deleted.png | Record deleted message | TC04 |
| 10a_history_empty_state.png | Empty history message | TC09 |
| 10b_dashboard_reset_after_delete.png | Dashboard back to 0 after deleting today's record | TC09 |
