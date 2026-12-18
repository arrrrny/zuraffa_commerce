import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';

void main() {
  const parser = ZfaRouteInformationParser();

  test('a location parses into its route state', () async {
    final state = await parser.parseRouteInformation(
      RouteInformation(uri: Uri.parse('/cart?step=payment')),
    );

    expect(state.location, '/cart?step=payment');
    expect(state.path, '/cart');
    expect(state.queryParameters, <String, String>{'step': 'payment'});
  });

  test('restore(parse(x)) round-trips the location', () async {
    final information = RouteInformation(
      uri: Uri.parse('zuraffacommerce://product/trail-shoe?ref=share'),
    );

    final restored = parser.restoreRouteInformation(
      await parser.parseRouteInformation(information),
    );

    expect(restored.uri, information.uri);
  });
}
