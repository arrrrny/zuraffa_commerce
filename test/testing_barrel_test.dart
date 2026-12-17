import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test('testing.dart exports the testing library', () {
    final surface = <Type>[ZfaWorldDifferentialGate];

    expect(surface, hasLength(1));
  });
}
