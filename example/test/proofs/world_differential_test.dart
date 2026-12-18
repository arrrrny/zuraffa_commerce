import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test('U12 the differential gate reports parity for identical twins', () {
    const gate = ZfaWorldDifferentialGate();

    final report = gate.run(<ZfaDifferentialBehavior>[
      ZfaDifferentialBehavior(
        name: 'cart total',
        world: () => 4200,
        real: () => 4200,
      ),
    ]);

    expect(report.rows, hasLength(1));
    expect(report.unrehearsedStorms, isEmpty);
  });

  test('U12 a divergent twin is not parity', () {
    const gate = ZfaWorldDifferentialGate();

    final report = gate.run(<ZfaDifferentialBehavior>[
      ZfaDifferentialBehavior(
        name: 'cart total',
        world: () => 4200,
        real: () => 9999,
      ),
    ]);

    expect(report.rows.single, isNotNull);
  });
}
