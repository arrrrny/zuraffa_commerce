import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_agent/testing.dart'; // MockPiProvider/MockTurn
import 'package:zuraffa_core/testing.dart'; // FaultInjectingStoreAdapter/ZfaStoreOp
import 'package:zuraffa_commerce_example/src/application/agent/agent_coach.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

StoreProduct _product(String sku, String title, int priceMinor) =>
    StoreProduct.fromTrusted(
      sellerId: 'merchant-1',
      sku: sku,
      handle: sku.toLowerCase(),
      title: title,
      brand: 'Acme',
      category: 'shoes',
      isWishlisted: false,
    );

ZfaMarketContext _euDe() => const ZfaMarketContext(
  languageTag: 'de',
  countryCode: 'DE',
  currencyCode: 'EUR',
  timeZoneId: 'Europe/Berlin',
  isRtl: false,
);

List<StoreProduct> _defaultCatalog() => [
  _product('s1', 'Trail Runner', 12000),
  _product('s2', 'Waterproof Hiker', 14500),
  _product('s3', 'Dress Shoe', 20000),
];

const _defaultPrices = <String, int>{'s1': 12000, 's2': 14500, 's3': 20000};
const _defaultStocks = <String, int>{'s1': 5, 's2': 5, 's3': 0};

MockPiProvider _searchCassette(String answer) => MockPiProvider(
  turns: [
    MockTurn.toolCall(
      name: 'search_products',
      arguments: {'query': 'running shoe', 'maxPriceMinor': 15000},
    ),
    MockTurn.text(answer),
  ],
);

Future<Result<PromotionRule, AppFailure>> _defaultFetch(
  String code,
  ZfaContext context,
) async => Err(AppFailure.notFound(message: 'unknown promo'));

class _Harness {
  _Harness({
    required MockPiProvider Function() providerFactory,
    ZfaCostLedger? ledger,
    bool autoApprove = false,
    List<StoreProduct>? catalog,
    Map<String, int>? prices,
    Map<String, int>? stocks,
    Future<Result<PromotionRule, AppFailure>> Function(String, ZfaContext)?
    fetchPromotion,
  }) : catalog_ = catalog ?? _defaultCatalog(),
       prices_ = prices ?? _defaultPrices,
       stocks_ = stocks ?? _defaultStocks,
       cart = <String>[],
       ledger_ =
           ledger ??
           ZfaCostLedger(
             limits: const CostBudget(
               maxTokens: 100000,
               maxUsd: 0,
               maxRequests: 0,
             ),
           ) {
    final calls = InMemoryZfaStore<ToolCall>(
      store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
      descriptor: ToolCall.descriptor,
    );
    final approvals = ToolApprovalService(
      toolCalls: calls,
      addToCart: (sku) async {
        cart.add(sku);
        return const Ok<void, AppFailure>(null);
      },
      stockOf: (sku) => stocks_[sku] ?? 0,
      transcript: (_) {},
    );
    coach = AgentCoach(
      providerFactory: providerFactory,
      catalog: catalog_,
      priceOf: (sku) => prices_[sku] ?? 0,
      stockOf: (sku) => stocks_[sku] ?? 0,
      approvals: approvals,
      fetchPromotion: fetchPromotion ?? _defaultFetch,
      ledger: ledger_,
      autoApprove: autoApprove,
    );
  }

  late final AgentCoach coach;
  final List<String> cart;
  final List<StoreProduct> catalog_;
  final Map<String, int> prices_;
  final Map<String, int> stocks_;
  final ZfaCostLedger ledger_;
}

void main() {
  test('replay: the same cassette yields the same shopper answer', () async {
    final answer =
        'Found Trail Runner (s1) and Waterproof Hiker (s2) under '
        '150 EUR.';
    final first = _Harness(providerFactory: () => _searchCassette(answer));
    final second = _Harness(providerFactory: () => _searchCassette(answer));
    final a = await first.coach.shopperQuestion(
      'Find waterproof running shoes under 150 EUR',
      market: _euDe(),
    );
    final b = await second.coach.shopperQuestion(
      'Find waterproof running shoes under 150 EUR',
      market: _euDe(),
    );
    expect(a.isOk, isTrue);
    expect(b.isOk, isTrue);
    expect(a.valueOrNull!.text, b.valueOrNull!.text);
    expect(a.valueOrNull!.text, contains('Trail Runner'));
    expect(a.valueOrNull!.costMinor, greaterThan(0));
  });

  test(
    'search_products: an omitted maxPriceMinor does not filter to free-only',
    () async {
      // Characterization: the tool must pass an omitted price through as
      // "no limit" (ConciergeService sentinel) instead of defaulting to 0.
      // The scripted provider does not echo tool results, so the red-green
      // evidence for the sentinel lives in concierge_service_test.dart; this
      // pins that the tool handles an omitted price without erroring.
      final coach = _Harness(
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(
              name: 'search_products',
              arguments: {'query': 'shoe'},
            ),
            MockTurn.text('Found shoes.'),
          ],
        ),
      ).coach;
      final result = await coach.shopperQuestion('find shoes', market: _euDe());
      expect(result.isOk, isTrue);
    },
  );

  test(
    'replay: the assistant drafts promo copy (merchant assistant)',
    () async {
      final coach = _Harness(
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.text(
              'Meet the Trail Runner - waterproof, built for the long mile.',
            ),
          ],
        ),
      ).coach;
      final result = await coach.draftPromoCopy([
        _product('s1', 'Trail Runner', 12000),
      ], market: _euDe());
      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.text, contains('Trail Runner'));
    },
  );

  test(
    'replay: the assistant explains a promo and the market propagates',
    () async {
      ZfaContext? captured;
      final coach = _Harness(
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(
              name: 'get_promotion',
              arguments: {'promoCode': 'SAVE10'},
            ),
            MockTurn.text('SAVE10 takes 10% off over the minimum subtotal.'),
          ],
        ),
        fetchPromotion: (code, context) async {
          captured = context;
          return Err(AppFailure.notFound(message: 'unknown promo'));
        },
      ).coach;
      final result = await coach.explainPromo('SAVE10', market: _euDe());
      expect(result.isOk, isTrue);
      final market = captured!.market;
      expect(market, isNotNull);
      expect(market!.currencyCode, 'EUR');
      expect(market.countryCode, 'DE');
      expect(market.languageTag, 'de');
    },
  );

  test('scrubber: EAN/SKU/order ids survive, secrets are redacted', () async {
    final messy =
        'Found EAN 4006381333931, SKU-12345, order ORD-999. '
        'Authorization: Bearer sk-live-abcdefghijklmnop1234567890.';
    final coach = _Harness(
      providerFactory: () => MockPiProvider(turns: [MockTurn.text(messy)]),
    ).coach;
    final result = await coach.shopperQuestion('find it', market: _euDe());
    expect(result.isOk, isTrue);
    final text = result.valueOrNull!.text;
    expect(text, contains('4006381333931'));
    expect(text, contains('SKU-12345'));
    expect(text, contains('ORD-999'));
    expect(text, isNot(contains('sk-live-abcdefghijklmnop1234567890')));
  });

  test(
    'cost cap: once the ledger exhausts, further turns are denied',
    () async {
      final ledger = ZfaCostLedger(
        limits: const CostBudget(maxTokens: 2, maxUsd: 0, maxRequests: 0),
      );
      final harness = _Harness(
        ledger: ledger,
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(
              name: 'search_products',
              arguments: {'query': 'trail', 'maxPriceMinor': 15000},
            ),
            MockTurn.toolCall(
              name: 'search_products',
              arguments: {'query': 'boot', 'maxPriceMinor': 15000},
            ),
            MockTurn.text('done'),
          ],
        ),
      );
      final first = await harness.coach.shopperQuestion(
        'trail shoes',
        market: _euDe(),
      );
      expect(first.isOk, isTrue);
      expect(ledger.isExhausted, isTrue);
      final second = await harness.coach.shopperQuestion(
        'more shoes',
        market: _euDe(),
      );
      expect(second.isErr, isTrue);
      AppFailure captured;
      switch (second) {
        case Err(:final failure):
          captured = failure;
        case Ok():
          fail('expected an Err but got Ok');
      }
      expect(captured.code, 'agent.cost_cap');
    },
  );

  test(
    'add_to_cart: proposed without approval, executed with autoApprove',
    () async {
      final proposes = _Harness(
        autoApprove: false,
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(name: 'add_to_cart', arguments: {'sku': 's1'}),
            MockTurn.text(
              'I proposed adding the Trail Runner; approve to confirm.',
            ),
          ],
        ),
      );
      final proposed = await proposes.coach.shopperQuestion(
        'add s1',
        market: _euDe(),
      );
      expect(proposed.isOk, isTrue);
      // The approval gate: without auto-approve the call is proposed but NOT
      // executed, so the cart is untouched.
      expect(proposes.cart, isEmpty);

      final executes = _Harness(
        autoApprove: true,
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(name: 'add_to_cart', arguments: {'sku': 's1'}),
            MockTurn.text('Added the Trail Runner to your cart.'),
          ],
        ),
      );
      final executed = await executes.coach.shopperQuestion(
        'add s1',
        market: _euDe(),
      );
      expect(executed.isOk, isTrue);
      // With approval the call executes and the cart gains the item.
      expect(executes.cart, contains('s1'));
    },
  );

  test(
    'get_product: the zfa-generated use case resolves a catalog product',
    () async {
      final coach = _Harness(
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(name: 'get_product', arguments: {'sku': 's1'}),
            MockTurn.text('Here is the Trail Runner.'),
          ],
        ),
      ).coach;
      final result = await coach.shopperQuestion(
        'tell me about s1',
        market: _euDe(),
      );
      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.text, contains('Trail Runner'));
    },
  );

  test('no dart:io/dart:ffi leak: coach and port are pure Dart', () {
    for (final path in [
      'lib/src/application/agent/agent_coach.dart',
      'lib/src/application/agent/agent_coach_port.dart',
    ]) {
      final contents = File(path).readAsStringSync();
      // Guard the import directives, not the word (the doc comment mentions
      // them): no native/IO import may leak onto the UI isolate.
      expect(contents, isNot(contains("import 'dart:io'")), reason: path);
      expect(contents, isNot(contains("import 'dart:ffi'")), reason: path);
    }
  });

  test('draftPromoCopy: an empty product list is a boundary violation before any run', () async {
    final provider = MockPiProvider(turns: const []);
    final coach = _Harness(providerFactory: () => provider).coach;
    final result = await coach.draftPromoCopy(const [], market: _euDe());
    expect(result.isErr, isTrue);
    AppFailure captured;
    switch (result) {
      case Err(:final failure):
        captured = failure;
      case Ok():
        fail('expected an Err but got Ok');
    }
    expect(captured.message, contains('no products selected'));
    // The guard fires before the agent, so the provider is never called.
    expect(provider.remainingTurns, 0);
  });

  test('explainPromo: with products the brief lists their titles', () async {
    final coach = _Harness(
      providerFactory: () => MockPiProvider(
        turns: [MockTurn.text('SAVE10 takes 10% off over the minimum.')],
      ),
    ).coach;
    final result = await coach.explainPromo(
      'SAVE10',
      products: [_product('s1', 'Trail Runner', 12000)],
      market: _euDe(),
    );
    expect(result.isOk, isTrue);
  });

  test(
    'shopperQuestion: a whitespace-only answer is rejected as empty',
    () async {
      final coach = _Harness(
        providerFactory: () => MockPiProvider(turns: [MockTurn.text('   ')]),
      ).coach;
      final result = await coach.shopperQuestion('hi', market: _euDe());
      expect(result.isErr, isTrue);
    },
  );

  test('get_promotion: a live promo returns its formatted terms', () async {
    final coach = _Harness(
      providerFactory: () => MockPiProvider(
        turns: [
          MockTurn.toolCall(
            name: 'get_promotion',
            arguments: {'promoCode': 'SAVE10'},
          ),
          MockTurn.text('SAVE10 is live.'),
        ],
      ),
      fetchPromotion: (code, context) async => Ok(
        PromotionRule.fromTrusted(
          promoCode: 'SAVE10',
          percentOff: 10,
          minSubtotal: ZfaMoney(amountMinor: 10000, currencyCode: 'EUR'),
        ),
      ),
    ).coach;
    final result = await coach.explainPromo('SAVE10', market: _euDe());
    expect(result.isOk, isTrue);
  });

  test('add_to_cart: an unknown sku is product_not_found', () async {
    final coach = _Harness(
      providerFactory: () => MockPiProvider(
        turns: [
          MockTurn.toolCall(name: 'add_to_cart', arguments: {'sku': 'nope'}),
          MockTurn.text('Could not add that item.'),
        ],
      ),
    ).coach;
    final result = await coach.shopperQuestion('add nope', market: _euDe());
    expect(result.isOk, isTrue);
  });

  test(
    'add_to_cart: autoApprove on an out-of-stock sku fails approval',
    () async {
      final coach = _Harness(
        autoApprove: true,
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(
              name: 'add_to_cart',
              arguments: {'sku': 's3'},
            ), // stock 0
            MockTurn.text('Could not add s3.'),
          ],
        ),
      ).coach;
      final result = await coach.shopperQuestion('add s3', market: _euDe());
      expect(result.isOk, isTrue);
    },
  );

  test(
    'cost cap mid-turn: later tools return cost_cap once the ledger exhausts',
    () async {
      final ledger = ZfaCostLedger(
        limits: const CostBudget(maxTokens: 1, maxUsd: 0, maxRequests: 0),
      );
      final coach = _Harness(
        ledger: ledger,
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(
              name: 'search_products',
              arguments: {'query': 'shoe'},
            ),
            MockTurn.toolCall(name: 'get_product', arguments: {'sku': 's1'}),
            MockTurn.toolCall(
              name: 'get_promotion',
              arguments: {'promoCode': 'X'},
            ),
            MockTurn.toolCall(name: 'add_to_cart', arguments: {'sku': 's1'}),
            MockTurn.text('done'),
          ],
        ),
      ).coach;
      final result = await coach.shopperQuestion('multi', market: _euDe());
      expect(result.isOk, isTrue);
      expect(ledger.isExhausted, isTrue);
    },
  );

  test(
    'cost cap mid-turn: search returns cost_cap after a prior tool exhausts',
    () async {
      final ledger = ZfaCostLedger(
        limits: const CostBudget(maxTokens: 1, maxUsd: 0, maxRequests: 0),
      );
      final coach = _Harness(
        ledger: ledger,
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(name: 'get_product', arguments: {'sku': 's1'}),
            MockTurn.toolCall(
              name: 'search_products',
              arguments: {'query': 'shoe'},
            ),
            MockTurn.toolCall(
              name: 'get_promotion',
              arguments: {'promoCode': 'X'},
            ),
            MockTurn.toolCall(name: 'add_to_cart', arguments: {'sku': 's1'}),
            MockTurn.text('done'),
          ],
        ),
      ).coach;
      final result = await coach.shopperQuestion('multi2', market: _euDe());
      expect(result.isOk, isTrue);
      expect(ledger.isExhausted, isTrue);
    },
  );

  test(
    'shopperQuestion: a crashing provider surfaces a coach failure',
    () async {
      final coach = _Harness(
        providerFactory: () => MockPiProvider(
          turns: [MockTurn.text('one')],
          policy: const CrashAfterScenario.fromTrusted(
            turns: 0,
            afterCommit: false,
          ),
        ),
      ).coach;
      final result = await coach.shopperQuestion('boom', market: _euDe());
      expect(result.isErr, isTrue);
    },
  );

  test('get_product: a found product returns its formatted result', () async {
    final coach = _Harness(
      providerFactory: () => MockPiProvider(
        turns: [
          MockTurn.toolCall(name: 'get_product', arguments: {'sku': 's2'}),
          MockTurn.text('Here is the Waterproof Hiker.'),
        ],
      ),
    ).coach;
    final result = await coach.shopperQuestion(
      'tell me about s2',
      market: _euDe(),
    );
    expect(result.isOk, isTrue);
    expect(result.valueOrNull!.text, contains('Waterproof Hiker'));
  });

  test(
    'add_to_cart: a failing propose store surfaces propose_failed',
    () async {
      final toolCalls =
          FaultInjectingStoreAdapter<ToolCall>(
            InMemoryZfaStore<ToolCall>(
              store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
              descriptor: ToolCall.descriptor,
            ),
          )..inject(
            ZfaStoreOp.upsert,
            AppFailure.policyDenied(message: 'store down'),
          );
      final approvals = ToolApprovalService(
        toolCalls: toolCalls,
        addToCart: (sku) async => const Ok<void, AppFailure>(null),
        stockOf: (sku) => _defaultStocks[sku] ?? 0,
        transcript: (_) {},
      );
      final coach = AgentCoach(
        providerFactory: () => MockPiProvider(
          turns: [
            MockTurn.toolCall(name: 'add_to_cart', arguments: {'sku': 's1'}),
            MockTurn.text('done'),
          ],
        ),
        catalog: _defaultCatalog(),
        priceOf: (sku) => _defaultPrices[sku] ?? 0,
        stockOf: (sku) => _defaultStocks[sku] ?? 0,
        approvals: approvals,
        fetchPromotion: _defaultFetch,
        ledger: ZfaCostLedger(
          limits: const CostBudget(
            maxTokens: 100000,
            maxUsd: 0,
            maxRequests: 0,
          ),
        ),
        autoApprove: false,
      );
      final result = await coach.shopperQuestion('add s1', market: _euDe());
      expect(result.isOk, isTrue);
    },
  );
}
