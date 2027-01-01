// 6-plane runtime proofs for the commerce showcase (issue #6, ZC-006).
//
// Exercises the two proof harnesses the example did not previously run:
//   * ZfaBoundaryFuzzRunner  — generated wire boundary of a real commerce
//     entity: every derived malformed value (absent / null / wrong type) must
//     be refused, never accepted or raised as a raw TypeError.
//   * ZfaSignalLeakDetector  — watch/unwatch/verify semantics: a strongly
//     referenced node is reported retained; an unwatched node is not.
//
// Pure Dart: no Material, so this file compiles under `dart test` (the
// acceptance split routes the Material tests to `flutter test` per
// dart_test.yaml).
import 'package:test/test.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart'
    show SupportMessage, SupportMessageWireFixtures;
import 'package:zuraffa_core/runtime.dart'
    show ZfaCollectionPressure, ZfaSignalLeakDetector;
import 'package:zuraffa_core/testing.dart';

void main() {
  group('6-plane runtime proofs (ZC-006)', () {
    test('ZfaBoundaryFuzzRunner refuses every malformed boundary of SupportMessage', () {
      // The runner derives the absent / null / wrong-type cases for every
      // generated field mechanically (ZFC-016) from one valid seed; the seed
      // must round-trip through the wire codec (no rejection).
      final report = ZfaBoundaryFuzzRunner<SupportMessage>(
        descriptor: SupportMessage.descriptor,
        corpus: <Map<String, Object?>>[SupportMessageWireFixtures.validMap()],
      ).run();

      expect(
        report.passed,
        isTrue,
        reason:
            'rows=${report.rows.length} '
            'clean=${report.cleanCases} leaked=${report.leakedCases} '
            'rejected=${report.rejected.length}',
      );
      expect(report.rows, isNotEmpty);
      expect(
        report.cleanCases,
        greaterThan(0),
        reason: 'the boundary must derive refused cases, not an empty run',
      );
      expect(
        report.rejected,
        isEmpty,
        reason: 'the seed must round-trip through the wire codec',
      );
    });

    test(
      'ZfaSignalLeakDetector reports a strongly-referenced node retained and '
      'an unwatched node gone',
      () async {
        final detector = ZfaSignalLeakDetector();
        final ZfaCollectionPressure pressure = () async {};

        final kept = Object();
        detector.watch(kept);
        expect(detector.watchedCount, 1);

        // Still strongly referenced: the detector must report it retained.
        final withKept = await detector.verify(pressure);
        expect(
          withKept.retained,
          isNotEmpty,
          reason: 'a live strong reference must be reported retained',
        );
        expect(withKept.retained, contains(0));

        // Unwatch: the node leaves the watched set, so it is not retained.
        detector.unwatch(kept);
        expect(detector.watchedCount, 0);
        final afterUnwatch = await detector.verify(pressure);
        expect(
          afterUnwatch.retained,
          isEmpty,
          reason: 'an unwatched node must not be reported retained',
        );
      },
    );
  });
}
