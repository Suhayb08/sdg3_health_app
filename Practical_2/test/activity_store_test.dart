import 'package:flutter_test/flutter_test.dart';
import 'package:sdg3_health_app/data/activity_store.dart';

void main() {
  test('new store has no fabricated activities', () {
    final store = ActivityStore();
    addTearDown(store.dispose);
    expect(store.activities, isEmpty);
    expect(store.estimateCalories('Walking', 30), 120);
  });
}
