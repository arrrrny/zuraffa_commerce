import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// The composition root registers every commerce use case, so each intent
/// reaches its generated use case and its store-backed repository instead of
/// the supervisor's "unregistered" answer.
void main() {
  test('the composition root registers the commerce use cases', () async {
    final booted = await ZuraffaCommerceExampleApp.bootWith(
      persistence: const InMemoryPersistenceDescriptor(),
    );
    final failure = booted.errorOrNull;
    expect(failure, isNull, reason: '$failure');
    final app = booted.valueOrNull!;
    addTearDown(app.dispose);

    // app.dart:123 - the add_to_cart_intent decode closure registered by the
    // composition root. Dispatched through the supervisor so the closure body
    // executes; the cart is absent from the empty store, so it reaches the
    // store-backed repository (store.missing) like the other intents.
    final addToCartWire = <String, Object?>{
      'kind': 'add_to_cart_intent',
      ...AddToCartIntent(
        cartId: 'cartid-0',
        variantKey: 'variantkey-0',
        quantity: 1,
      ).toWire(),
    };
    final addToCart = await app.supervisor.dispatch(
      'add_to_cart_intent',
      addToCartWire,
      ZfaContext.root(),
    );
    expect(
      addToCart.errorOrNull?.code,
      'store.missing',
      reason: 'add_to_cart_intent did not reach its store-backed repository',
    );

    const intents = <String, Map<String, Object?>>{
      'browse_collection_intent': <String, Object?>{'collectionId': 'missing'},
      'begin_checkout_intent': <String, Object?>{'cartId': 'missing'},
      'complete_order_intent': <String, Object?>{
        'checkoutId': 'missing',
        'idempotencyKey': 'key-1',
      },
      'apply_promo_intent': <String, Object?>{
        'cartId': 'cart-1',
        'promoCode': 'NOPE',
      },
    };
    final context = ZfaContext.root();
    for (final entry in intents.entries) {
      final dispatched = await app.supervisor.dispatch(
        entry.key,
        <String, Object?>{'kind': entry.key, ...entry.value},
        context,
      );
      final error = dispatched.errorOrNull;
      expect(
        error,
        isNotNull,
        reason: '${entry.key} ran against an empty store',
      );
      expect(
        error!.code,
        'store.missing',
        reason: '${entry.key} did not reach its store-backed repository',
      );
    }
  });
}
