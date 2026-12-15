import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/activity.dart';
import '../models/user.dart';

class ActivityStore extends ChangeNotifier {
  ActivityStore({DatabaseHelper? database})
    : _db = database ?? DatabaseHelper.instance;

  final DatabaseHelper _db;
  List<Activity> _activities = [];
  int? _userId;
  AppUser? _user;
  Future<List<Activity>>? _activitiesFuture;
  int _request = 0;
  bool _disposed = false;

  int get userId => _userId ?? (throw StateError('Please log in first.'));
  AppUser? get user => _user;
  List<Activity> get activities => List.unmodifiable(_activities);
  Future<List<Activity>>? get activitiesFuture => _activitiesFuture;

  List<Activity> activitiesForDay(DateTime day) =>
      _activities.where((a) => isSameCalendarDay(a.date, day)).toList();

  /// Authenticate first, then let FutureBuilder display the database read states.
  void signIn(AppUser user) {
    if (user.id == null) throw StateError('The account has no database ID.');
    _user = user;
    _userId = user.id;
    _activities = [];
    _startLoad();
  }

  Future<void> loadForUser(int id) {
    if (_userId != id) {
      _user = null;
      _activities = [];
    }
    _userId = id;
    return _startLoad().then((_) {});
  }

  Future<List<Activity>> _startLoad() {
    final id = userId;
    final request = ++_request;
    final future = _db.getActivitiesByUser(id).then((records) {
      // An older read must never overwrite a newer read or another user's data.
      if (!_disposed && request == _request && id == _userId) {
        _activities = records;
        notifyListeners();
      }
      return records;
    });
    _activitiesFuture = future;
    // FutureBuilder still receives errors; this listener also covers the short
    // interval before the authenticated route mounts or while it is disposed.
    future.then<void>((_) {}, onError: (Object error, StackTrace trace) {});
    if (!_disposed) notifyListeners();
    return future;
  }

  Future<void> refresh() => _startLoad().then((_) {});

  void signOut() {
    ++_request;
    _user = null;
    _userId = null;
    _activities = [];
    _activitiesFuture = null;
    notifyListeners();
  }

  Future<void> addActivity({
    required String name,
    required String category,
    required int durationMinutes,
    required DateTime date,
    String notes = '',
  }) async {
    await _db.insertActivity(
      Activity(
        id: 0,
        name: name.trim(),
        category: category,
        durationMinutes: durationMinutes,
        date: DateTime(date.year, date.month, date.day),
        estimatedCalories: estimateCalories(category, durationMinutes),
        notes: notes.trim(),
      ),
      userId: userId,
    );
    await refresh();
  }

  Future<void> updateActivity(Activity activity) async {
    final count = await _db.updateActivity(
      activity.copyWith(
        name: activity.name.trim(),
        date: DateTime(
          activity.date.year,
          activity.date.month,
          activity.date.day,
        ),
        estimatedCalories: estimateCalories(
          activity.category,
          activity.durationMinutes,
        ),
        notes: activity.notes.trim(),
      ),
      userId: userId,
    );
    if (count != 1) throw StateError('Activity not found.');
    await refresh();
  }

  Future<void> deleteActivity(int id) async {
    final count = await _db.deleteActivity(id, userId: userId);
    if (count != 1) throw StateError('Activity not found.');
    await refresh();
  }

  /// Illustrative estimates, not measured calories or medical advice.
  int estimateCalories(String category, int minutes) {
    const rates = <String, double>{
      'Walking': 4.0,
      'Cycling': 6.22,
      'Yoga': 4.5,
      'Running': 8.4,
      'Cardio': 7.0,
      'Strength': 5.0,
      'Swimming': 7.0,
      'Stretching': 3.3,
      'Other': 4.0,
    };
    return (minutes * (rates[category] ?? 4.0)).round();
  }

  @override
  void dispose() {
    _disposed = true;
    ++_request;
    super.dispose();
  }
}
