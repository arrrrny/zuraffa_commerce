import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/application/agent/concierge_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

void main() {
  final ctx = ZfaContext.root();
  late InMemoryZfaStore<ToolCall> calls;

  setUp(() {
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

  ConciergeService concierge(Telemetry telemetry) => ConciergeService(
    approvals: ToolApprovalService(
      toolCalls: calls,
      addToCart: (_) async => const Ok<void, AppFailure>(null),
      stockOf: (_) => 5,
      transcript: (_) {},
    ),
    priceOf: (_) => 100,
    stockOf: (_) => 5,
    telemetry: telemetry,
  );

  group('concierge service spans', () {
    test('U44 a search emits a span with its status', () {
      final telemetry = Telemetry();

      concierge(telemetry).search(
        catalog: [product('s1', 'Trail Shoe')],
        query: 'trail',
        maxPriceMinor: 14000,
        context: ctx,
      );

      expect(telemetry.spans.single.name, 'agent.concierge.search');
      expect(telemetry.spans.single.status, 'ok');
    });

    test('U44 a negative price limit ends the search span error', () {
      final telemetry = Telemetry();

      concierge(telemetry).search(
        catalog: const <StoreProduct>[],
        query: 'trail',
        maxPriceMinor: -1,
        context: ctx,
      );

      expect(telemetry.spans.single.status, 'error');
    });

    test(
      'U44 a null max price means no price limit: priced products are returned',
      () {
        final telemetry = Telemetry();
        final result = concierge(telemetry).search(
          catalog: [product('s1', 'Trail Shoe'), product('s2', 'Paid Shoe')],
          query: 'shoe',
          maxPriceMinor: null,
          context: ctx,
        );
        expect(result.isOk, isTrue);
        expect(result.valueOrNull, hasLength(2));
      },
    );

    test('U44 a proposal emits a span with its status', () async {
      final telemetry = Telemetry();

      await concierge(telemetry)
          .proposeAdd(product('s1', 'Trail Shoe'), ZfaContext.root());

      expect(telemetry.spans.single.name, 'agent.concierge.propose_add');
      expect(telemetry.spans.single.status, 'ok');
    });
  });
}
