import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/add_to_cart_intent/add_to_cart_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/apply_promo_intent/apply_promo_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/begin_checkout_intent/begin_checkout_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/browse_collection_intent/browse_collection_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/complete_order_intent/complete_order_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/scan_barcode_intent/scan_barcode_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/search_catalog_intent/search_catalog_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/submit_return_claim_intent/submit_return_claim_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/switch_market_intent/switch_market_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/switch_profile_intent/switch_profile_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/toggle_wishlist_intent/toggle_wishlist_intent.dart';

void main() {
  test('every command intent declares replaySafe', () {
    final intents = <dynamic>[
      BrowseCollectionIntent(collectionId: 'col-1'),
      SearchCatalogIntent(term: 'shoe'),
      AddToCartIntent(cartId: 'cart-1', variantKey: 'v1', quantity: 1),
      ApplyPromoIntent(cartId: 'cart-1', promoCode: 'PROMO'),
      BeginCheckoutIntent(cartId: 'cart-1'),
      CompleteOrderIntent(checkoutId: 'co-1', idempotencyKey: 'k1'),
      ScanBarcodeIntent(sku: 'SKU-1', scanResultId: 'scan-1'),
      ToggleWishlistIntent(productKey: 'p1'),
      SubmitReturnClaimIntent(orderId: 'o1', reason: 'size'),
      SwitchMarketIntent(marketCode: 'TR'),
      SwitchProfileIntent(tenantId: 't1', customerId: 'c1'),
    ];

    expect(intents, hasLength(11));
    for (final intent in intents) {
      expect(
        intent.replaySafe,
        isTrue,
        reason: '${intent.runtimeType} must be replay-safe',
      );
    }
  });
}
