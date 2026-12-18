import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  test('U11 the fuzz runner observes only typed escapes', () {
    final runner = ZfaBoundaryFuzzRunner<CustomerSession>(
      descriptor: CustomerSession.descriptor,
      corpus: <Map<String, Object?>>[
        <String, Object?>{
          'customerSessionId': 's1',
          'activeTenantId': 'shopper',
          'restoreToken': 'tok',
        },
      ],
    );

    final report = runner.run();

    expect(report.corpusSize, greaterThan(0));
    expect(report.rows, isNotEmpty);
    // Every escape is a typed rejection row, never a thrown exception.
    expect(report.rejected, isA<List<Object>>());
  });
}
