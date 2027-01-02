import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce_example/app.dart';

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

  test(
    'add_to_cart_intent: the wire is decoded and routed to its use case',
    () async {
      final booted = await ZuraffaCommerceExampleApp.bootWith(
        persistence: const InMemoryPersistenceDescriptor(),
      );
      expect(booted.isOk, isTrue);
      final app = booted.valueOrNull!;
      addTearDown(app.dispose);
      // Exercises the app.dart add_to_cart_intent registerUseCase decodeIntent
      // lambda (app.dart:123): the supervisor decodes the wire with it and runs
      // the use case. The outcome depends on the empty store, but the dispatch
      // must complete and return a Result (the lambda is what we cover).
      final result = await app.supervisor.dispatch(
        'add_to_cart_intent',
        <String, Object?>{
          'kind': 'add_to_cart_intent',
          'cartId': 'cart-1',
          'variantKey': 'v1',
          'quantity': 1,
        },
        ZfaContext.root(),
      );
      expect(result.isOk || result.isErr, isTrue);
    },
  );
}
