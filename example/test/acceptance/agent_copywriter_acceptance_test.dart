import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/copywriter_service.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

final class _FlakyStudio implements StudioPort {
  bool valid = true;

  @override
  Future<Result<String, AppFailure>> validate(String documentJson) async {
    if (valid) return Ok(documentJson);
    return Err(
      AppFailure.boundaryViolation(
        message: 'invalid at /root/children/1/text',
        violations: const [],
      ),
    );
  }
}

void main() {
  StoreProduct product(String sku, String title) => StoreProduct.fromTrusted(
    sellerId: 'merchant-1',
    sku: sku,
    handle: sku.toLowerCase(),
    title: title,
    brand: 'Acme',
    category: 'shoes',
    isWishlisted: false,
  );

  test(
    'A5-A7 the copywriter drafts deterministically and publishes nothing',
    () async {
      final catalog = InMemoryZfaStore<StoreProduct>(
        store: ZfaStore(registry: ZfaTypeRegistry([StoreProduct.descriptor])),
        descriptor: StoreProduct.descriptor,
      );
      await catalog.upsert(product('s1', 'Trail Runner'));
      final copywriter = CopywriterService();
      final selected = [
        product('s1', 'Trail Runner'),
        product('s2', 'City Walker'),
      ];

      final first = await copywriter.draft(
        products: selected,
        context: ZfaContext.root(),
      );
      final second = await copywriter.draft(
        products: selected,
        context: ZfaContext.root(),
      );

      expect(first.valueOrNull, contains('Trail Runner'));
      expect(first.valueOrNull, contains('City Walker'));
      expect(second.valueOrNull, first.valueOrNull);
      expect((await catalog.readAll()).valueOrNull, hasLength(1));
    },
  );

  test(
    'A17 an invalid studio edit reports the path and keeps the last tree',
    () async {
      final port = _FlakyStudio();
      final studio = StudioService(port: port);
      const tree = '{"id":"root","children":[{"id":"n1","text":"A"}]}';
      await studio.edit(
        draftId: 'd1',
        documentJson: tree,
        ruleSnippet: 'tier:10',
      );
      port.valid = false;

      final edited = await studio.edit(
        draftId: 'd1',
        documentJson: '{"id":"root","children":[',
        ruleSnippet: 'tier:10',
      );

      expect(edited.valueOrNull?.valid, isFalse);
      expect(edited.valueOrNull?.validationPath, contains('/root/children/1'));
      expect(edited.valueOrNull?.lastValidTreeJson, tree);
    },
  );
}
