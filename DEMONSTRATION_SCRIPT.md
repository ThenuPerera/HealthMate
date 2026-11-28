# HealthMate – Student Demonstration Script (2–3 Minutes)

> **Note:** Record this demonstration using your own voice while screen-recording the HealthMate application running on an Android emulator or physical Android device.

---

## 1. Introduction (0:00 – 0:20)
"Hello, my name is [Your Name], and this is **HealthMate**, a Personal Health and Wellness Tracker mobile application built with Flutter and Dart for Android. It operates completely offline using a local SQLite database through the `sqflite` package, with `Provider` for state management and a simple MVVM architecture."

## 2. Dashboard Functionality (0:20 – 0:40)
"When the app opens, we see the **Dashboard** screen. It displays today's date and three summary cards: Steps Walked in green, Calories Burned in orange, and Water Intake in blue. When there are no entries for today, all three cards show zero. Below the cards, we have quick buttons to add a new record or view history, as well as a bottom navigation bar."

## 3. Input Validation (0:40 – 1:05)
"Let's tap **Add Health Record**. Here we have a Date picker that defaults to today and blocks future dates, along with numeric fields for Steps, Calories, and Water Intake. If I tap **Save Record** with empty fields, clear validation messages appear. If I enter a negative number like `-10`, the validator rejects it and prevents saving invalid data."

## 4. Adding a Record (1:05 – 1:30)
"Now I will enter valid values: `5000` steps, `250` kcal calories, and `1500` ml of water, and tap **Save Record**. A confirmation SnackBar appears, and the Dashboard immediately refreshes to show the updated totals for today."

## 5. Viewing and Filtering History (1:30 – 1:55)
"Next, let's switch to the **History** tab. All saved records are listed from newest to oldest. At the top, I can tap **Select Date** to filter records for a specific day, and tap **Clear Filter** to show all records again."

## 6. Editing a Record (1:55 – 2:15)
"To update an entry, I tap the **Edit** icon on a record card. The existing values load into the form. I will change Steps from `5000` to `7000` and tap **Save Record**. Both the History list and the Dashboard totals update automatically."

## 7. Deleting a Record & Persistence (2:15 – 2:40)
"To delete a record, I tap the **Delete** icon. A confirmation dialog appears so the user doesn't delete data by accident. After confirming **Delete**, the record is removed from SQLite and the UI refreshes. Because all data is stored in `healthmate.db`, any remaining records persist even after closing and reopening the app."

## 8. Conclusion (2:40 – 2:55)
"That completes the demonstration of HealthMate, covering offline SQLite CRUD operations, input validation, date filtering, and reactive UI updates with Provider. Thank you for watching."

---

## Compressing the Video Below 25 MB

If your screen recording is larger than 25 MB, compress it using **FFmpeg** (free command-line tool) or **HandBrake**:

### Option A: FFmpeg Command
```bash
ffmpeg -i raw_demo.mp4 -vcodec libx264 -crf 28 -preset medium -acodec aac -b:a 96k -vf "scale='min(1280,iw)':-2" healthmate_demo_compressed.mp4
```
- If it is still slightly over 25 MB, increase `-crf 28` to `-crf 30` or `-crf 32`.

### Option B: HandBrake (GUI)
1. Open your video in HandBrake.
2. Select the **Fast 720p30** preset.
3. Under the **Video** tab, set Quality (RF) to **26–28**.
4. Under the **Audio** tab, set Bitrate to **96 kbps**.
5. Click **Start Encode** and verify the output file size is under 25 MB.

