import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';

void main() {
  test('ai.dart exports the agent package', () {
    final surface = <Type>[ZuraffaAgentPackageModule];

    expect(surface, hasLength(1));
  });
}
