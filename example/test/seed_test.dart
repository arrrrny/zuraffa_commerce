import 'package:test/test.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/workout/workout.dart';

/// Proves the seeded feature is real: the generated Workout entity (zorphy
/// archetype) carries its principal key and round-trips through toWire.
void main() {
  test('the seeded Workout entity carries its principal key', () {
    final workout = Workout.fromTrusted(id: 'w-1');
    expect(workout.principalKey, 'w-1');
    expect(workout.toWire()['id'], 'w-1');
  });
}
