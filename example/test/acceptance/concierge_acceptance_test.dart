import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/application/agent/concierge_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  final ctx = ZfaContext.root();
  late List<String> cart;
  late List<String> transcript;
  late InMemoryZfaStore<ToolCall> calls;

  setUp(() {
    cart = <String>[];
    transcript = <String>[];
    calls = InMemoryZfaStore<ToolCall>(
      store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
      descriptor: ToolCall.descriptor,
    );
  });

  StoreProduct product(String sku, String title) => StoreProduct.fromTrusted(
    sellerId: 'merchant-1',
    sku: sku,
    handle: sku.toLowerCase(),
    title: title,
    brand: 'Acme',
    category: 'shoes',
    isWishlisted: false,
  );

  ConciergeService concierge() => ConciergeService(
    approvals: ToolApprovalService(
      toolCalls: calls,
      addToCart: (sku) async {
        cart.add(sku);
        return const Ok<void, AppFailure>(null);
      },
      stockOf: (_) => 5,
      transcript: transcript.add,
    ),
    priceOf: (sku) => sku == 's1' ? 12000 : (sku == 's2' ? 13999 : 20000),
    stockOf: (sku) => sku == 's3' ? 0 : 5,
  );

  group('concierge acceptance', () {
    test('A1 the concierge proposes only in-stock matches under the limit', () {
      final matches = concierge().search(
        catalog: [
          product('s1', 'Trail Shoe'),
          product('s2', 'Trail Boot'),
          product('s3', 'Trail Runner'),
          product('s4', 'Dress Shoe'),
        ],
        query: 'trail',
        maxPriceMinor: 14000,
        context: ctx,
      );

      expect(matches.valueOrNull?.map((p) => p.sku), ['s1', 's2']);

      // At a price that admits every trail product, the out-of-stock s3 must
      // still be excluded: the stock filter, not the price cap, is what pins
      // this behavior.
      final affordable = concierge().search(
        catalog: [
          product('s1', 'Trail Shoe'),
          product('s2', 'Trail Boot'),
          product('s3', 'Trail Runner'),
          product('s4', 'Dress Shoe'),
        ],
        query: 'trail',
        maxPriceMinor: 25000,
        context: ctx,
      );

      expect(affordable.valueOrNull?.map((p) => p.sku), ['s1', 's2']);
    });

    test('A2 an approved proposal adds exactly that product once', () async {
      final service = concierge();
      final proposed = await service.proposeAdd(
        product('s1', 'Trail Shoe'),
        ZfaContext.root(),
      );

      await service.approvals.approve(
        proposed.valueOrNull!.toolCallId,
        ZfaContext.root(),
      );

      expect(cart, ['s1']);
    });

    test(
      'A3 a rejected proposal leaves the cart unchanged and is recorded',
      () async {
        final service = concierge();
        final proposed = await service.proposeAdd(
          product('s1', 'Trail Shoe'),
          ZfaContext.root(),
        );

        await service.approvals.reject(
          proposed.valueOrNull!.toolCallId,
          ZfaContext.root(),
        );

        expect(cart, isEmpty);
        expect(transcript.last, contains('rejected'));
      },
    );
  });
}
