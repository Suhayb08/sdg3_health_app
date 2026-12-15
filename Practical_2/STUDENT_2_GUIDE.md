> Historical handoff notes from before this Question 3 update. For current run instructions and actual verification results, use START_HERE.md and VALIDATION.md.

# Student 2 - CRUD and persistence
Run from this directory on Android: `flutter pub get`, `flutter analyze`, `flutter devices`, `flutter run -d <device-id>`.
Register a new account, log in, open My Activities, add a record, edit it, delete it using the trash icon. Restart the app and log in with the same account after each operation. Do not uninstall or clear app data. Capture screenshots of each result. No runtime tests were performed in the preparation environment.

## Report draft (sections 5.0-5.5)
### 5.0 CRUD Implementation
The ActivityStore connects the existing Flutter forms to Student 1's DatabaseHelper. SQL remains in the helper and records are scoped to the authenticated user. The store reloads records after each successful mutation and notifies listeners.
### 5.1 Create Operation
The form validates the activity name and duration, then calls addActivity. The helper inserts a row with the user's ID and SQLite assigns the primary key. The list is refreshed. Evidence: capture the filled form and resulting list.
### 5.2 Read Operation
Login retrieves the account and loads its activities through getActivitiesByUser. The query uses a parameterised user ID and orders by date and ID. Evidence: capture the list after reopening and logging in.
### 5.3 Update Operation
The edit button opens the existing record. The form passes the revised values to updateActivity. The helper filters by activity ID and user ID, preserving the primary key. Evidence: capture before and after editing.
### 5.4 Delete Operation
The trash button opens a confirmation dialog. After confirmation, deleteActivity removes the selected row using its ID and user ID. Evidence: capture confirmation and the refreshed list.
### 5.5 Data Persistence
SQLite stores data in healthtrack.db rather than a temporary list. Verify create, update and delete independently by fully stopping and reopening the app and logging in to the same account. Insert actual screenshots and observed results here; verification is pending.

Student 3 still owns FutureBuilder, all interface states, full integration testing and final report compilation. Original Practical 1 sample-data tests are archived because their expectations no longer match persistent storage. Registration and login now use the existing users table and salted PBKDF2 password hashes; register a fresh account for testing.
