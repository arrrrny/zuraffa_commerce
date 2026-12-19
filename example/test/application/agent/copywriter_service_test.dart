import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/copywriter_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

void main() {
  final ctx = ZfaContext.root();
  StoreProduct product(String sku, String title) => StoreProduct.fromTrusted(
    sellerId: 'merchant-1',
    sku: sku,
    handle: sku.toLowerCase(),
    title: title,
    brand: 'Acme',
    category: 'shoes',
    isWishlisted: false,
  );

  group('copywriter service spans', () {
    test(
      'U44 a draft emits a span with the product count and status',
      () async {
        final telemetry = Telemetry();
        final copywriter = CopywriterService(telemetry: telemetry);

        await copywriter.draft(
          products: [product('s1', 'Trail Runner')],
          context: ctx,
        );

        final span = telemetry.spans.single;
        expect(span.name, 'agent.copywriter.draft');
        expect(span.status, 'ok');
        expect(span.attributes['agent.product_count'], '1');
      },
    );

    test('U44 an empty draft ends the span error', () async {
      final telemetry = Telemetry();
      final copywriter = CopywriterService(telemetry: telemetry);

      await copywriter.draft(products: const <StoreProduct>[], context: ctx);

      expect(telemetry.spans.single.status, 'error');
    });
  });
}
