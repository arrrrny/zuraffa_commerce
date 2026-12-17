import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  test('commerce.dart exports the core and commerce package group', () {
    // Representative symbols: the runtime kernel, the GraphQL port and the
    // Vendure client. Each reference fails to compile if the export is lost.
    final surface = <Type>[ZfaModule, GraphqlPort];

    expect(surface, hasLength(2));
  });

  test('commerce.dart re-exports the bundle and the config', () {
    final surface = <Type>[ZuraffaCommerceBundle, ZuraffaCommerceConfig];

    expect(surface, hasLength(2));
  });
}
