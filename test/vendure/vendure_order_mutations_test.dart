import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vendure/testing.dart' show VendureFixtures;
import 'package:zuraffa_commerce/commerce.dart';

import '../support/fake_vendure_server.dart';

/// The cart/order mutations of the commerce facade, driven through the real
/// HTTP transport against the fake Shop API (issue #22).
void main() {
  late FakeVendureServer server;
  late HttpGraphqlTransport transport;
  late VendureCommerce commerce;

  Future<void> startWith(List<VendureReply> replies) async {
    server = await FakeVendureServer.start(replies: replies);
    transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    commerce = VendureCommerce.create(
      port: GraphqlClient(transport: transport),
    );
  }

  Future<void> stop() async {
    await transport.close();
    await server.close();
  }

  VendureReply dataReply(String rootField, Object? payload) => VendureReply(
    body: jsonEncode(<String, Object?>{
      'data': <String, Object?>{rootField: payload},
    }),
  );

  VendureReply errorReply(
    String rootField, {
    required String typename,
    required String errorCode,
    required String message,
  }) => VendureReply(
    body: jsonEncode(<String, Object?>{
      'data': <String, Object?>{
        rootField: <String, Object?>{
          '__typename': typename,
          'errorCode': errorCode,
          'message': message,
        },
      },
    }),
  );

  group('cart mutations', () {
    test('addItemToOrder sends the mutation and decodes the order', () async {
      await startWith(<VendureReply>[
        dataReply('addItemToOrder', VendureFixtures.orderWire(seed: 1)),
      ]);
      addTearDown(stop);

      final outcome = await commerce.order.addVariant(
        'variant-1',
        2,
        context: ZfaContext.root(),
      );

      expect(outcome, isA<VendureApplied<Order>>());
      expect((outcome as VendureApplied<Order>).value.id, 'order-1');
      final request = server.requests.single;
      expect(request.document, contains('addItemToOrder'));
      expect(request.json['variables'], <String, Object?>{
        'productVariantId': 'variant-1',
        'quantity': 2,
      });
    });

    test('addItemToOrder maps InsufficientStockError to a rejection', () async {
      await startWith(<VendureReply>[
        errorReply(
          'addItemToOrder',
          typename: 'InsufficientStockError',
          errorCode: 'INSUFFICIENT_STOCK_ERROR',
          message: 'Only 2 in stock',
        ),
      ]);
      addTearDown(stop);

      final outcome = await commerce.order.addVariant(
        'variant-1',
        99,
        context: ZfaContext.root(),
      );

      expect(outcome, isA<VendureRejected<Order>>());
      expect(
        (outcome as VendureRejected<Order>).failure.code,
        'INSUFFICIENT_STOCK_ERROR',
      );
    });

    test('adjustOrderLine answers Result<Order, AppFailure>', () async {
      await startWith(<VendureReply>[
        dataReply('adjustOrderLine', VendureFixtures.orderWire(seed: 2)),
      ]);
      addTearDown(stop);

      final result = await commerce.order.adjustOrderLine(
        const VendureCommerceIntent(
          VendureCommerceOperation.adjustOrderLine,
          variables: <String, Object?>{'orderLineId': 'line-1', 'quantity': 3},
        ),
        ZfaContext.root(),
      );

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.id, 'order-2');
      final request = server.requests.single;
      expect(request.document, contains('adjustOrderLine'));
      expect(request.json['variables'], <String, Object?>{
        'orderLineId': 'line-1',
        'quantity': 3,
      });
    });

    test('removeOrderLine answers Result<Order, AppFailure>', () async {
      await startWith(<VendureReply>[
        dataReply('removeOrderLine', VendureFixtures.orderWire(seed: 3)),
      ]);
      addTearDown(stop);

      final result = await commerce.order.removeOrderLine(
        const VendureCommerceIntent(
          VendureCommerceOperation.removeOrderLine,
          variables: <String, Object?>{'orderLineId': 'line-1'},
        ),
        ZfaContext.root(),
      );

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.id, 'order-3');
      expect(server.requests.single.document, contains('removeOrderLine'));
    });

    test('applyCouponCode sends the promotion mutation', () async {
      await startWith(<VendureReply>[
        dataReply('applyCouponCode', VendureFixtures.orderWire(seed: 4)),
      ]);
      addTearDown(stop);

      final outcome = await commerce.order.applyCouponCode(
        'SPRING-10',
        context: ZfaContext.root(),
      );

      expect(outcome, isA<VendureApplied<Order>>());
      expect((outcome as VendureApplied<Order>).value.id, 'order-4');
      final request = server.requests.single;
      expect(request.document, contains('applyCouponCode'));
      expect(request.json['variables'], <String, Object?>{
        'couponCode': 'SPRING-10',
      });
    });

    test('applyCouponCode maps CouponCodeInvalidError to a failure', () async {
      await startWith(<VendureReply>[
        errorReply(
          'applyCouponCode',
          typename: 'CouponCodeInvalidError',
          errorCode: 'COUPON_CODE_INVALID_ERROR',
          message: 'Coupon code is not valid',
        ),
      ]);
      addTearDown(stop);

      final outcome = await commerce.order.applyCouponCode(
        'NOPE',
        context: ZfaContext.root(),
      );

      expect(outcome, isA<VendureRejected<Order>>());
      expect(
        (outcome as VendureRejected<Order>).failure.code,
        'COUPON_CODE_INVALID_ERROR',
      );
    });

    test('addPaymentToOrder answers Result<Order, AppFailure>', () async {
      await startWith(<VendureReply>[
        dataReply('addPaymentToOrder', VendureFixtures.orderWire(seed: 5)),
      ]);
      addTearDown(stop);

      final result = await commerce.order.addPayment(
        const VendureCommerceIntent(
          VendureCommerceOperation.addPayment,
          variables: <String, Object?>{
            'input': <String, Object?>{
              'method': 'standard-payment',
              'metadata': <String, Object?>{},
            },
          },
        ),
        ZfaContext.root(),
      );

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull?.id, 'order-5');
      expect(server.requests.single.document, contains('addPaymentToOrder'));
    });

    test('addPaymentToOrder maps OrderModificationError to conflict', () async {
      await startWith(<VendureReply>[
        errorReply(
          'addPaymentToOrder',
          typename: 'OrderModificationError',
          errorCode: 'ORDER_MODIFICATION_ERROR',
          message: 'The order cannot be modified',
        ),
      ]);
      addTearDown(stop);

      final result = await commerce.order.addPayment(
        const VendureCommerceIntent(
          VendureCommerceOperation.addPayment,
          variables: <String, Object?>{
            'input': <String, Object?>{'method': 'standard-payment'},
          },
        ),
        ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<ConflictFailure>());
      expect(result.errorOrNull?.code, 'ORDER_MODIFICATION_ERROR');
    });

    test('a successful cart edit is written to the order store', () async {
      await startWith(<VendureReply>[
        dataReply('addItemToOrder', VendureFixtures.orderWire(seed: 6)),
      ]);
      addTearDown(stop);

      await commerce.order.addVariant(
        'variant-1',
        1,
        context: ZfaContext.root(),
      );

      expect(
        commerce.order.orderStore.cachedAll().map((order) => order.id),
        contains('order-6'),
      );
      expect(server.requests, hasLength(1));
    });
  });

  group('order decode round-trip', () {
    test('a Vendure order payload round-trips through the entity', () {
      final wire = VendureFixtures.orderWire(seed: 7);

      final decoded = Order.fromWire(wire);
      final order = decoded.fold(
        (value) => value,
        (violations) => fail('the order payload did not decode: $violations'),
      );
      expect(order.id, 'order-7');

      final reencoded = order.toWire();
      final again = Order.fromWire(reencoded).fold(
        (value) => value,
        (violations) =>
            fail('the re-encoded order did not decode: $violations'),
      );

      expect(again.toWire(), equals(wire));
    });
  });
}
