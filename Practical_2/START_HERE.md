# HealthTrack — Practical 2 update

This project completes Question 3 and changes the Chrome development launch setup to keep the same database between runs. Open **this folder**, which contains `pubspec.yaml`, in VS Code. Alternatively open `HealthTrack.code-workspace`.

## First run on Windows

1. Extract the complete ZIP to a normal folder. Do not run inside the ZIP.
2. Open this project folder in VS Code.
3. In Terminal > New Terminal run `flutter pub get`.
4. The required SQLite browser files are already included in `web/`. Keep both `sqflite_sw.js` and `sqlite3.wasm` in that folder.
5. Open Run and Debug and select **HealthTrack - Chrome (saved data)**, then press F5.
6. Register a test account once, then log in. Record the test credentials privately.

You can instead double-click `run_healthtrack.bat`; it fetches the project dependencies and launches Chrome with the same storage settings. Flutter must already be installed and on PATH.

## Check the exact restart problem

1. Register once in this updated project and log in.
2. Add an activity and confirm it appears in My Activities.
3. Stop debugging using the red Stop button. Close the dedicated app Chrome window if it remains open.
4. Start the **same launch configuration** again from the same extracted folder.
5. Log in with the same credentials, without registering again. The record should still appear.
6. Edit its name/duration, repeat the restart, and verify the edit.
7. Delete it, repeat the restart, and verify it stays deleted.

The configured address is `http://localhost:7357`. The dedicated browser profile is `.healthtrack-chrome` in this project folder. Keep both consistent. Do not delete that folder, clear site data, use Incognito, or switch to `127.0.0.1` for this test. Moving the project folder changes the dedicated profile location. No password is hard-coded or automatically entered by the app.

Accounts created by an earlier random-port or temporary-profile debug run may not be available here. This update does not recover data from an unknown old browser profile. Register once in the corrected environment, then reuse that account.

## Fallback if Chrome debugging cannot launch

Choose **HealthTrack - existing browser (fallback)**, then manually open `http://localhost:7357` in your normal Chrome window. Always use the same normal browser profile with that fallback. Its data is separate from the dedicated debug profile. Debugging support in web-server mode is limited.

If port 7357 is occupied, stop the other HealthTrack run first. Changing to another port also changes browser storage access. The dedicated-profile option requires Flutter 3.38 or later; the supplied project's Dart requirement is newer than that baseline.

## Question 3 implementation

- `lib/widgets/activity_data_view.dart`: FutureBuilder and loading/error/empty/data handling, including Retry.
- `lib/data/activity_store.dart`: stable future, per-user reads, reload after mutations and protection against stale reads.
- `lib/home_shell.dart`: database-backed activity list, daily summary, saved profile values and logout.
- `lib/database/database_helper.dart`: all SQL and parameterised filters, with a test-only factory constructor.
- `.vscode/launch.json`: fixed hostname/port and a persistent dedicated Chrome profile.
- `lib/login_screen.dart`, `lib/register_screen.dart`: accurate confirmation/error messages and authenticated loading.

No sample activity rows are inserted. Onboarding text, category choices, labels and illustrative calorie rates are configuration, not fabricated personal activity records. Calories remain estimates based on category and duration.

## Checks

Run `flutter analyze` and `flutter test`. See `VALIDATION.md` for checks actually completed for this delivery and any remaining limits. Original Practical 1 tests expecting sample records are kept in `legacy_practical1_tests` for reference and excluded from current analysis.

The report section explains Souheb's Question 3 work and can be merged into the group report. The assignment's cover sheet, GitHub URL, other members' sections, and CRUD evidence remain part of the group submission.

If you later upgrade the database packages, regenerate the browser files with `dart run sqflite_common_ffi_web:setup` before testing the upgraded version.
