import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';

void main() {
  test('ai.dart exports the agent package', () {
    final surface = <Type>[ZuraffaAgentPackageModule, CommerceBrowserAgentPort];

    expect(surface, hasLength(2));
  });
}
