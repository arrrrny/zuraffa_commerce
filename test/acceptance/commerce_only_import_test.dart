@Tags(['acceptance'])
library;

import 'package:flutter_test/flutter_test.dart';
// ONLY the commerce sub-barrel: a commerce-domain file must compile without
// UI, plugin, AI or native imports.
import 'package:zuraffa_commerce/commerce.dart';

import '../support/acceptance.dart';

void main() {
  acceptanceTest(
    'a commerce-only file compiles with the commerce sub-barrel alone',
    () {
      final surface = <Type>[
        ZfaModule,
        GraphqlPort,
        ZuraffaCommerceBundle,
        ZuraffaCommerceConfig,
      ];

      expect(surface, hasLength(4));
    },
  );
}
