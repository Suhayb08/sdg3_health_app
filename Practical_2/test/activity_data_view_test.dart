import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdg3_health_app/data/activity_store.dart';
import 'package:sdg3_health_app/models/activity.dart';
import 'package:sdg3_health_app/widgets/activity_data_view.dart';

class ControlledStore extends ActivityStore {
  Completer<List<Activity>> pending = Completer<List<Activity>>();
  @override
  Future<List<Activity>> get activitiesFuture => pending.future;
  @override
  Future<void> refresh() {
    pending = Completer<List<Activity>>();
    notifyListeners();
    return pending.future.then((_) {});
  }
}

void main() {
  Widget view(ControlledStore store) => MaterialApp(
    home: Scaffold(
      body: ActivityDataView(
        store: store,
        emptyBuilder: (_) => const Text('No activities yet'),
        dataBuilder: (_, records) => Text(records.single.name),
      ),
    ),
  );

  testWidgets(
    'pending read shows loading, then empty without fabricated data',
    (tester) async {
      final store = ControlledStore();
      addTearDown(store.dispose);
      await tester.pumpWidget(view(store));
      expect(find.text('Loading activities...'), findsOneWidget);
      store.pending.complete([]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('activities-empty')), findsOneWidget);
      expect(find.text('No activities yet'), findsOneWidget);
    },
  );

  testWidgets('failed read shows Retry and recovers to real records', (
    tester,
  ) async {
    final store = ControlledStore();
    addTearDown(store.dispose);
    await tester.pumpWidget(view(store));
    store.pending.completeError(StateError('Database unavailable'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('activities-error')), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Loading activities...'), findsOneWidget);
    store.pending.complete([
      Activity(
        id: 1,
        name: 'Saved walk',
        category: 'Walking',
        durationMinutes: 20,
        date: DateTime(2026, 12, 15),
        estimatedCalories: 80,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Saved walk'), findsOneWidget);
    expect(find.byKey(const ValueKey('activities-data')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
