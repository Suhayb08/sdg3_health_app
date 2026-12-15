> Historical handoff notes from before this Question 3 update. For current run instructions and actual verification results, use START_HERE.md and VALIDATION.md.

# HealthTrack - Practical 2 extension (Student 1: Database foundation)

This extension is based on the supplied Practical 1 Flutter project. It adds the database foundation only, so it does not replace the existing screens or the other students' UI/CRUD integration work.

## Files added/updated

- `lib/database/database_helper.dart` - central SQLite database agent. Table creation and all SQL/database queries are kept here.
- `lib/models/user.dart` - user model with `toMap()` and `fromMap()`.
- `lib/models/activity.dart` - existing activity model extended with `toMap()` and `fromMap()`.
- `pubspec.yaml` - adds `sqflite` and `path` dependencies.

## Database design

### `users`

| Column | Type | Rule |
|---|---|---|
| id | INTEGER | Primary key, auto-increment |
| first_name | TEXT | NOT NULL |
| last_name | TEXT | NOT NULL |
| email | TEXT | NOT NULL, UNIQUE |
| password_hash | TEXT | NOT NULL; store a secure hash, never a plain-text password |

### `activities`

| Column | Type | Rule |
|---|---|---|
| id | INTEGER | Primary key, auto-increment |
| user_id | INTEGER | Foreign key to `users.id` |
| activity_name | TEXT | NOT NULL |
| category | TEXT | NOT NULL |
| duration_minutes | INTEGER | NOT NULL, greater than zero |
| activity_date | TEXT | NOT NULL, ISO-8601 date |
| estimated_calories | INTEGER | NOT NULL, default 0 |
| notes | TEXT | Optional |

Relationship: one user can have many activity records (one-to-many). Deleting a user cascades to that user's activities.

## How to install dependencies

Open a terminal in the `sdg3_health_app` folder and run:

```bash
flutter pub get
```

This implementation uses `sqflite`, which targets Android/iOS (and supported desktop platforms with the relevant setup). It does not run in the original project's Chrome web target. Test this practical on an Android emulator or Android device unless the group chooses Firebase for web support.

## How other team members should call the database

```dart
final db = DatabaseHelper.instance;
final userId = await db.insertUser(user); // user.passwordHash must already be securely hashed
final user = await db.getUserByEmail(email);
final records = await db.getActivitiesByUser(userId);
```

For activity operations:

```dart
await DatabaseHelper.instance.insertActivity(activity, userId: userId);
await DatabaseHelper.instance.updateActivity(activity, userId: userId);
await DatabaseHelper.instance.deleteActivity(activityId, userId: userId);
```

The existing `ActivityStore` and screens are deliberately left unchanged in this Student 1 database-foundation extension. The team member assigned to connect the interface should replace the in-memory calls with these database methods and use `FutureBuilder` for the list states (loading, error, empty, data), as required by Practical 2.

## Important integration note

The `Activity` model's existing `id` is a non-null integer for compatibility with Practical 1. When inserting a new record, `DatabaseHelper` removes the temporary model ID and lets SQLite generate the persistent primary key. After insertion, the caller should reload the records from `getActivitiesByUser()` so the UI receives the database-generated IDs.

The supplied project has not been connected to the new database at the screen level in this extension. Do not claim that login or the activity CRUD interface is fully database-backed until that integration and the marker's create/read/update/delete tests have been completed.
