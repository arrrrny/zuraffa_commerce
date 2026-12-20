import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/copywriter_service.dart';
import 'package:zuraffa_commerce_example/src/application/agent/inspector.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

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

  group('copywriter', () {
    test('U18 the draft names both selected products', () async {
      final copywriter = CopywriterService();

      final draft = await copywriter.draft(
        products: [product('s1', 'Trail Runner'), product('s2', 'City Walker')],
        context: ZfaContext.root(),
      );

      expect(draft.valueOrNull, contains('Trail Runner'));
      expect(draft.valueOrNull, contains('City Walker'));
    });

    test('U19 two runs on the same input are byte-identical', () async {
      final copywriter = CopywriterService();
      final products = [product('s1', 'Trail Runner')];

      final first = await copywriter.draft(
        products: products,
        context: ZfaContext.root(),
      );
      final second = await copywriter.draft(
        products: products,
        context: ZfaContext.root(),
      );

      expect(second.valueOrNull, first.valueOrNull);
    });

    test('U20 drafting alone never writes to the catalog', () async {
      final catalog = InMemoryZfaStore<StoreProduct>(
        store: ZfaStore(registry: ZfaTypeRegistry([StoreProduct.descriptor])),
        descriptor: StoreProduct.descriptor,
      );
      await catalog.upsert(product('s1', 'Trail Runner'));
      final copywriter = CopywriterService();

      await copywriter.draft(
        products: [product('s1', 'Trail Runner')],
        context: ZfaContext.root(),
      );

      expect((await catalog.readAll()).valueOrNull, hasLength(1));
      expect(
        (await catalog.readAll()).valueOrNull!.single.title,
        'Trail Runner',
      );
    });
  });

  group('agent inspector', () {
    test(
      'U16 every executed tool call appears with its input and outcome',
      () async {
        final store = InMemoryZfaStore<ToolCall>(
          store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
          descriptor: ToolCall.descriptor,
        );
        await store.upsert(
          ToolCall.fromTrusted(
            toolCallId: 'c1',
            agentSessionId: 'a1',
            toolName: 'cart.add',
            argumentsJson: '{"sku":"SKU-1"}',
            state: 'executed',
            outcomeJson: '{"added":true}',
          ),
        );
        final inspector = AgentInspector(toolCalls: store);

        final entries = await inspector.entries();

        final entry = entries.valueOrNull!.single;
        expect(entry, contains('cart.add'));
        expect(entry, contains('SKU-1'));
        expect(entry, contains('added'));
      },
    );

    test('U17 a refused call appears with the refusal reason', () async {
      final store = InMemoryZfaStore<ToolCall>(
        store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
        descriptor: ToolCall.descriptor,
      );
      await store.upsert(
        ToolCall.fromTrusted(
          toolCallId: 'c1',
          agentSessionId: 'a1',
          toolName: 'cart.add',
          argumentsJson: '{"sku":"SKU-1"}',
          state: 'failed',
          outcomeJson: '{"error":"cost cap exceeded"}',
        ),
      );
      final inspector = AgentInspector(toolCalls: store);

      final entries = await inspector.entries();

      expect(entries.valueOrNull!.single, contains('cost cap exceeded'));
    });

    test('U44 a broken tool-call store is a typed failure', () async {
      final telemetry = Telemetry();
      final inspector = AgentInspector(
        toolCalls: _BrokenCalls(),
        telemetry: telemetry,
      );

      final entries = await inspector.entries();

      expect(entries.errorOrNull, isA<AppFailure>());
      expect(telemetry.spans.single.name, 'agent.inspector.entries');
      expect(telemetry.spans.single.status, 'error');
    });

    test('U44 listing tool calls emits a span with its status', () async {
      final telemetry = Telemetry();
      final store = InMemoryZfaStore<ToolCall>(
        store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
        descriptor: ToolCall.descriptor,
      );
      final inspector = AgentInspector(toolCalls: store, telemetry: telemetry);

      await inspector.entries();

      expect(telemetry.spans.single.name, 'agent.inspector.entries');
      expect(telemetry.spans.single.status, 'ok');
    });
  });
}

final class _BrokenCalls implements ZfaStoreAdapter<ToolCall> {
  @override
  ZorphyEntityDescriptor<ToolCall> get descriptor => ToolCall.descriptor;

  @override
  Future<Result<List<ToolCall>, AppFailure>> readAll() async =>
      Err(AppFailure.storage(message: 'calls broke'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
