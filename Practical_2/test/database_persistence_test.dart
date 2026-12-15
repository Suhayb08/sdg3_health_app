import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sdg3_health_app/database/database_helper.dart';
import 'package:sdg3_health_app/models/activity.dart';
import 'package:sdg3_health_app/models/user.dart';
import 'package:sdg3_health_app/utils/password.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  test(
    'account and CRUD survive database close/reopen and isolate users',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'healthtrack_test_',
      );
      final path = '${directory.path}/healthtrack.db';
      var helper = DatabaseHelper.forTesting(databaseFactoryFfi, path);
      addTearDown(() async {
        await helper.close();
        await directory.delete(recursive: true);
      });
      final hash = await hashPassword('TestPassword42');
      final id = await helper.insertUser(
        AppUser(
          firstName: 'Test',
          lastName: 'User',
          email: 'test@example.com',
          passwordHash: hash,
        ),
      );
      final other = await helper.insertUser(
        AppUser(
          firstName: 'Other',
          lastName: 'User',
          email: 'other@example.com',
          passwordHash: hash,
        ),
      );
      const name = "Walk's activity'; DROP TABLE users; --";
      final activityId = await helper.insertActivity(
        Activity(
          id: 0,
          name: name,
          category: 'Walking',
          durationMinutes: 20,
          date: DateTime(2026, 12, 15),
          estimatedCalories: 80,
        ),
        userId: id,
      );

      await helper.close();
      helper = DatabaseHelper.forTesting(databaseFactoryFfi, path);
      final account = await helper.getUserByEmail(' TEST@EXAMPLE.COM ');
      expect(account?.id, id);
      expect(
        await verifyPassword('TestPassword42', account!.passwordHash),
        isTrue,
      );
      expect(
        await verifyPassword('WrongPassword', account.passwordHash),
        isFalse,
      );
      var records = await helper.getActivitiesByUser(id);
      expect(records.single.name, name);
      expect(records.single.id, activityId);
      expect(await helper.getActivitiesByUser(other), isEmpty);
      expect(
        await helper.updateActivity(
          records.single.copyWith(name: 'Intrusion'),
          userId: other,
        ),
        0,
      );
      expect(await helper.deleteActivity(activityId, userId: other), 0);
      await helper.updateActivity(
        records.single.copyWith(name: 'Updated walk', durationMinutes: 35),
        userId: id,
      );

      await helper.close();
      helper = DatabaseHelper.forTesting(databaseFactoryFfi, path);
      records = await helper.getActivitiesByUser(id);
      expect(records.single.name, 'Updated walk');
      expect(records.single.durationMinutes, 35);
      await helper.deleteActivity(activityId, userId: id);
      await helper.close();
      helper = DatabaseHelper.forTesting(databaseFactoryFfi, path);
      expect(await helper.getActivitiesByUser(id), isEmpty);
      expect(await helper.getUserByEmail('test@example.com'), isNotNull);
      expect(
        () => helper.insertUser(
          AppUser(
            firstName: 'Duplicate',
            lastName: 'User',
            email: 'test@example.com',
            passwordHash: hash,
          ),
        ),
        throwsA(isA<DatabaseException>()),
      );
    },
  );
}
