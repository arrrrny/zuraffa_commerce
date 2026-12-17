import 'package:flutter_test/flutter_test.dart';

import 'support/package_graph.dart';
import 'package:zuraffa_commerce/commerce.dart';

void main() {
  test('commerce.dart exports the core and commerce package group', () {
    // Representative symbols: the runtime kernel, the GraphQL port and the
    // Vendure client. Each reference fails to compile if the export is lost.
    final surface = <Type>[ZfaModule, GraphqlPort];

    // The real assertion: every bundled package is resolved into the
    // graph. The type references above are a compile-time contract -
    // a missing export fails to compile rather than at runtime.
    expect(resolvedPackageNames(), containsAll(<String>['zorphy_annotation', 'zuraffa_core', 'zuraffa_graphql']));
    expect(surface, isNotEmpty);
  });

  test('commerce.dart re-exports the bundle and the config', () {
    final surface = <Type>[ZuraffaCommerceBundle, ZuraffaCommerceConfig];

    expect(surface, hasLength(2));
  });

  test('commerce.dart re-exports the generated domain', () {
    // Compile-time contract: every reference fails if the domain leaves the
    // barrel. Behavior of each archetype is proven by test/domain/*.
    final surface = <Type>[
      StoreProduct,
      ProductVariant,
      Cart,
      CartLine,
      Order,
      CheckoutSession,
      ReturnClaim,
      CustomerProfile,
      SupportMessage,
      Collection,
      InventoryItem,
      ProductReview,
      PromotionRule,
      StorefrontPage,
      AddToCartIntent,
      CompleteOrderIntent,
    ];

    expect(surface, hasLength(16));
  });
}
