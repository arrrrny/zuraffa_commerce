import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';

void main() {
  // Framework contract pin: the commerce deep-link scheme must survive the
  // fleet's Navigator 2.0 parser until ZC-003 generates the routed delegate.
  test('a deep-link path parses to a route state and round-trips', () async {
    const parser = ZfaRouteInformationParser();
    final information = RouteInformation(
      uri: Uri.parse('zuraffacommerce://product/trail-shoe?ref=share'),
    );

    final state = await parser.parseRouteInformation(information);

    expect(state.location, information.uri.toString());
    // dev.58 folds a custom-scheme authority into the path
    // (`zuraffacommerce://product/trail-shoe` -> `/product/trail-shoe`), the
    // shape the generated route table matches (`/product/:slug`). dev.51
    // dropped the host and pinned `/trail-shoe`.
    expect(state.path, '/product/trail-shoe');
    expect(state.queryParameters, <String, String>{'ref': 'share'});
    expect(parser.restoreRouteInformation(state).uri, information.uri);
  });
}
