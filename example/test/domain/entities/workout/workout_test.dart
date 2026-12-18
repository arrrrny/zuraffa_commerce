import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/workout/workout.dart';

void main() {
  group('Workout', () {
    test('descriptor carries the principal key', () {
      final baseline = WorkoutMockData.single();
      expect(Workout.descriptor.principalKeyFields.single.name, 'id');
      expect(baseline.principalKey, baseline.id);
      expect(Workout.descriptor.encodeKey(baseline), {'id': baseline.id});
      expect(Workout.descriptor.validateKey(baseline).isOk, isTrue);
      expect(
        Workout.descriptor.keyDigest(baseline),
        Workout.descriptor.keyDigest(WorkoutMockData.single()),
      );
      expect(Workout.descriptor.keyComponent(baseline, 'id'), baseline.id);
    });
    test('a patch applies field by field', () {
      final baseline = WorkoutMockData.single();
      final patch = WorkoutMockData.samplePatch();
      final applied = patch.apply(baseline);
      expect(WorkoutPatch().isEmpty, isTrue);
      expect(WorkoutPatch.diff(baseline, applied).apply(baseline), applied);
      final decoded = WorkoutPatch.fromWire(
        patch.toEnvelope(principalKey: baseline.principalKey),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull!.apply(baseline), applied);
    });
    test('a lens gets and sets one field', () {
      final baseline = WorkoutMockData.single();
      final other = WorkoutMockData.single(seed: 1);
      final lens = Workout.lenses.id;
      expect(lens.path, '/id');
      expect(lens.get(baseline), baseline.id);
      final updated = lens.set(baseline, other.id);
      expect(updated, baseline.copyWith(id: other.id));
      expect(WorkoutFields.id.pointer, '/id');
      expect(Workout.resolvePath('/id'), isNotNull);
    });
    test('fromWire(toWire()) round-trips', () {
      final baseline = WorkoutMockData.single();
      final wire = baseline.toWire();
      final decoded = Workout.fromWire(wire);
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, baseline);
      expect(Workout.descriptor.fromWire(wire).valueOrNull, baseline);
    });
    test('fromWire rejects a corrupt map', () {
      final wire = WorkoutMockData.single().toWire();
      wire.remove('id');
      expect(Workout.fromWire(wire).isOk, isFalse);
    });
  });
}
