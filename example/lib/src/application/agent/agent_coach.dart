import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';
import 'package:zuraffa_commerce_example/src/application/agent/agent_coach_port.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/application/agent/concierge_service.dart';
import 'package:zuraffa_commerce_example/src/application/failures.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_store_product_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/search_catalog.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// The `zuraffa_agent`-backed implementation behind [CoachPort].
///
/// Wires, per the ZC-005 scope:
/// * [GovernanceExtension] over a pi `Agent` with four tools — allow-list
///   gating plus [SecretScrubber.commerceSafe] redaction of tool results and
///   the final answer (EAN/UPC/SKU/order ids survive; PII does not).
/// * A [ZfaCostLedger] spend cap, enforced per tool call and per turn.
/// * [ZfaMarketContext] currency/locale propagation onto the turn context and
///   the system prompt.
/// * The `ext.zuraffa.agent.*` X-Ray inspector ([AgentXray] +
///   [registerAgentXrayExtensions]), debug/profile only.
/// * A deterministic replay: the model provider is injectable, so example/
///   drives the whole loop with a [MockPiProvider] cassette.
///
/// The coach runs the pure-Dart agent core in-process; it imports no
/// `dart:io`/`dart:ffi` (guarded by a test), so nothing native leaks onto the
/// UI isolate. The agent's opt-in `dart:io` surfaces (daemon, session lock,
/// skills) are not on this path.
class AgentCoach implements CoachPort {
  AgentCoach({
    required this.providerFactory,
    required this.catalog,
    required this.priceOf,
    required this.stockOf,
    required this.approvals,
    required this.fetchPromotion,
    required this.ledger,
    this.telemetry,
    this.autoApprove = false,
    this.sessionId = 'coach',
  });

  final MockPiProvider Function() providerFactory;
  final List<StoreProduct> catalog;
  final int Function(String sku) priceOf;
  final int Function(String sku) stockOf;
  final ToolApprovalService approvals;
  final Future<Result<PromotionRule, AppFailure>> Function(
    String promoCode,
    ZfaContext context,
  )
  fetchPromotion;
  final ZfaCostLedger ledger;
  final Telemetry? telemetry;
  final bool autoApprove;
  final String sessionId;

  late final ConciergeService _concierge = ConciergeService(
    approvals: approvals,
    priceOf: priceOf,
    stockOf: stockOf,
    telemetry: telemetry,
  );

  /// The product lookup use case (zfa-generated) over an in-memory store seeded
  /// with the catalog; the repo and the use case share one store so seeding is
  /// visible to lookups.
  late final StoreStoreProductDataSource _getProductRepo = _buildRepo();
  late final SearchCatalogUseCase _getProduct = SearchCatalogUseCase(
    _getProductRepo,
  );
  Future<void>? _seeded;

  StoreStoreProductDataSource _buildRepo() {
    final store = ZfaStore(
      registry: ZfaTypeRegistry([StoreProduct.descriptor]),
    );
    final adapter = InMemoryZfaStore<StoreProduct>(
      store: store,
      descriptor: StoreProduct.descriptor,
    );
    return StoreStoreProductDataSource(adapter);
  }

  Future<void> _ensureSeeded() => _seeded ??= _seed();

  Future<void> _seed() async {
    final ctx = ZfaContext.root();
    for (final product in catalog) {
      await _getProductRepo.save(product, ctx);
    }
  }

  static const List<String> toolNames = <String>[
    'search_products',
    'get_product',
    'get_promotion',
    'add_to_cart',
  ];

  static const int _toolSpend = 1;
  static const int _turnSpend = 25;

  @override
  Future<Result<CoachReply, AppFailure>> shopperQuestion(
    String question, {
    required ZfaMarketContext market,
    ZfaContext? context,
  }) => _run(
    prompt: question,
    systemPrompt: _shopperPrompt(market),
    market: market,
    context: context,
  );

  @override
  Future<Result<CoachReply, AppFailure>> draftPromoCopy(
    List<StoreProduct> products, {
    required ZfaMarketContext market,
    ZfaContext? context,
  }) async {
    if (products.isEmpty) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'no products selected for a promo draft',
          violations: const [],
        ),
      );
    }
    final brief = products.map((p) => '${p.title} (${p.sku})').join('; ');
    return _run(
      prompt: 'Draft short promo copy for: $brief',
      systemPrompt: _merchantPrompt(market, 'Draft product copy for: $brief'),
      market: market,
      context: context,
    );
  }

  @override
  Future<Result<CoachReply, AppFailure>> explainPromo(
    String promoCode, {
    List<StoreProduct>? products,
    required ZfaMarketContext market,
    ZfaContext? context,
  }) {
    final brief = products == null || products.isEmpty
        ? 'no specific items'
        : products.map((p) => p.title).join(', ');
    return _run(
      prompt: 'Explain promo $promoCode and how it performs for: $brief',
      systemPrompt: _merchantPrompt(
        market,
        'Explain promo $promoCode for: $brief',
      ),
      market: market,
      context: context,
    );
  }

  Future<Result<CoachReply, AppFailure>> _run({
    required String prompt,
    required String systemPrompt,
    required ZfaMarketContext market,
    ZfaContext? context,
  }) async {
    if (ledger.isExhausted) {
      return Err(
        AppFailure.policyDenied(
          message: 'agent spend cap exhausted before the turn',
          code: 'agent.cost_cap',
        ),
      );
    }
    await _ensureSeeded();
    AgentXray.attach(
      sessionId: sessionId,
      scrubber: SecretScrubber.commerceSafe(),
    );
    registerAgentXrayExtensions();
    final cap = _TextCap();
    final agent = _buildAgent(systemPrompt, market, cap);
    try {
      await agent.prompt(prompt);
      await agent.waitForIdle();
    } catch (error) {
      AgentXray.detach();
      return Err(agentFailed('coach run failed: $error'));
    }
    final raw = cap.text;
    AgentXray.detach();
    if (raw.trim().isEmpty) {
      return Err(agentFailed('coach returned an empty answer'));
    }
    // Defense in depth: the governance extension scrubs tool results; the
    // final answer is scrubbed once more so nothing unredacted reaches the UI.
    final text = SecretScrubber.commerceSafe().scrub(raw);
    _recordSpend(_turnSpend);
    return Ok(CoachReply(text: text, costMinor: _turnSpend));
  }

  Agent _buildAgent(
    String systemPrompt,
    ZfaMarketContext market,
    _TextCap cap,
  ) {
    final context = ZfaContext.root().withMarket(market);
    final governance = GovernanceExtension.create(
      _policy(),
      scrubber: SecretScrubber.commerceSafe(),
    );
    return Agent(
      systemPrompt: systemPrompt,
      tools: [
        _searchProductsTool(context),
        _getProductTool(context),
        _getPromotionTool(context),
        _addToCartTool(context),
      ],
      streamFn: (agentContext, config) => _capture(
        turnLoop(agentContext, config, streamFn: providerFactory().call),
        cap,
      ),
      beforeToolCall: governance.beforeToolCall,
      afterToolCall: governance.afterToolCall,
    );
  }

  /// Turns the tool loop's events into a stream that also remembers the last
  /// assistant text, so the coach can return the answer the agent produced.
  Stream<AgentEvent> _capture(Stream<AgentEvent> source, _TextCap cap) =>
      source.map((event) {
        if (event is MessageEnd && event.message is AssistantMessage) {
          final text = (event.message as AssistantMessage).text;
          if (text.isNotEmpty) cap.text = text;
        }
        return event;
      });

  AgentTool<dynamic, dynamic> _searchProductsTool(ZfaContext context) =>
      AgentTool<dynamic, dynamic>(
        name: 'search_products',
        description:
            'Find in-stock products matching a query at or under a price '
            '(amount in minor units). Omit maxPriceMinor for no price limit.',
        parameters: {
          'type': 'object',
          'properties': {
            'query': {'type': 'string'},
            'maxPriceMinor': {'type': 'integer'},
          },
          'required': ['query'],
        },
        execute: (toolCallId, params, {onUpdate, isAborted}) async {
          if (ledger.isExhausted) {
            return _toolError('agent.cost_cap', 'spend cap exhausted');
          }
          final query = (params['query'] as String?) ?? '';
          final max = params['maxPriceMinor'] as int?;
          final result = _concierge.search(
            catalog: catalog,
            query: query,
            maxPriceMinor: max,
            context: context,
          );
          final products = result.valueOrNull ?? const <StoreProduct>[];
          _recordSpend(_toolSpend);
          return AgentToolResult(
            content: [TextBlock(_formatProducts(products))],
            details: {'count': products.length},
          );
        },
      );

  AgentTool<dynamic, dynamic> _getProductTool(ZfaContext context) =>
      AgentTool<dynamic, dynamic>(
        name: 'get_product',
        description: 'Fetch one product by SKU.',
        parameters: {
          'type': 'object',
          'properties': {
            'sku': {'type': 'string'},
          },
          'required': ['sku'],
        },
        execute: (toolCallId, params, {onUpdate, isAborted}) async {
          if (ledger.isExhausted) {
            return _toolError('agent.cost_cap', 'spend cap exhausted');
          }
          final sku = (params['sku'] as String?) ?? '';
          try {
            final product = await _getProduct.execute(
              SearchCatalogIntent(term: sku),
              context,
            );
            _recordSpend(_toolSpend);
            return AgentToolResult(
              content: [
                TextBlock(_formatProducts([product])),
              ],
              details: {'sku': product.sku},
            );
          } on AppFailure catch (failure) {
            _recordSpend(_toolSpend);
            return _toolError('product_not_found', '$failure');
          }
        },
      );

  AgentTool<dynamic, dynamic> _getPromotionTool(ZfaContext context) =>
      AgentTool<dynamic, dynamic>(
        name: 'get_promotion',
        description: 'Fetch a promotion by promo code.',
        parameters: {
          'type': 'object',
          'properties': {
            'promoCode': {'type': 'string'},
          },
          'required': ['promoCode'],
        },
        execute: (toolCallId, params, {onUpdate, isAborted}) async {
          if (ledger.isExhausted) {
            return _toolError('agent.cost_cap', 'spend cap exhausted');
          }
          final code = (params['promoCode'] as String?) ?? '';
          final result = await fetchPromotion(code, context);
          _recordSpend(_toolSpend);
          return switch (result) {
            Ok(:final value) => AgentToolResult(
              content: [
                TextBlock(
                  '${value.promoCode}: ${value.percentOff}% off, '
                  'min subtotal ${value.minSubtotal.amountMinor} '
                  '${value.minSubtotal.currencyCode}',
                ),
              ],
              details: {'promoCode': value.promoCode},
            ),
            Err(:final failure) => _toolError(
              'promotion_not_found',
              failure.message,
            ),
          };
        },
      );

  AgentTool<dynamic, dynamic> _addToCartTool(ZfaContext context) =>
      AgentTool<dynamic, dynamic>(
        name: 'add_to_cart',
        description:
            'Propose adding a product to the cart. Requires approval before '
            'it executes.',
        parameters: {
          'type': 'object',
          'properties': {
            'sku': {'type': 'string'},
          },
          'required': ['sku'],
        },
        execute: (toolCallId, params, {onUpdate, isAborted}) async {
          if (ledger.isExhausted) {
            return _toolError('agent.cost_cap', 'spend cap exhausted');
          }
          final sku = (params['sku'] as String?) ?? '';
          final product = catalog.where((p) => p.sku == sku).firstOrNull;
          if (product == null) {
            return _toolError('product_not_found', 'no product with sku $sku');
          }
          final proposed = await _concierge.proposeAdd(product, context);
          ToolCall? proposedCall;
          AppFailure? proposeFailure;
          switch (proposed) {
            case Ok(:final value):
              proposedCall = value;
            case Err(:final failure):
              proposeFailure = failure;
          }
          if (proposedCall == null) {
            return _toolError('propose_failed', proposeFailure!.message);
          }
          if (!autoApprove) {
            // The call stays `proposed` for the approval surface; the agent
            // reports that a human decision is required.
            _recordSpend(_toolSpend);
            return AgentToolResult(
              content: [
                TextBlock(
                  'proposed add of ${product.sku} awaiting approval '
                  '(${proposedCall.toolCallId})',
                ),
              ],
              details: {
                'toolCallId': proposedCall.toolCallId,
                'state': proposedCall.state,
              },
            );
          }
          final approved = await approvals.approve(
            proposedCall.toolCallId,
            context,
          );
          _recordSpend(_toolSpend);
          return switch (approved) {
            Ok(:final value) => AgentToolResult(
              content: [TextBlock('added ${product.sku} to cart')],
              details: {'sku': product.sku, 'state': value.state},
            ),
            Err(:final failure) => _toolError(
              'approval_failed',
              failure.message,
            ),
          };
        },
      );

  void _recordSpend(int units) {
    if (ledger.isExhausted) return;
    ledger.recordCost(tokens: units);
  }

  AgentToolResult<dynamic> _toolError(String code, String message) =>
      AgentToolResult(
        content: [TextBlock('[$code] $message')],
        details: {'error': code},
      );

  String _formatProducts(List<StoreProduct> products) {
    if (products.isEmpty) return 'No products matched.';
    return products
        .map((p) => '${p.title} (${p.sku}) ${priceOf(p.sku)} cents')
        .join('\n');
  }

  String _shopperPrompt(ZfaMarketContext market) =>
      'You are a personal shopper. Answer the shopper using the tools. '
      'Prices are in ${market.currencyCode} and the answer is written for '
      '${market.languageTag}/${market.countryCode}. Keep answers short and factual.';

  String _merchantPrompt(ZfaMarketContext market, String task) =>
      'You are the merchant assistant. $task. Use the tools for facts '
      '(product data, promotions). Prices and limits are in '
      '${market.currencyCode} for ${market.languageTag}/${market.countryCode}. '
      'Draft copy is short and on-brand.';

  GovernancePolicy _policy() => GovernancePolicy.fromTrusted(
    id: 'commerce_coach',
    toolAllowList: toolNames,
    toolDenyList: const <String>[],
    riskTiers: const <String, RiskTier>{},
    redactionRules: const <RedactionRule>[],
    requireApprovalForTiers: const <RiskTier>[],
    oversizedResultThreshold: null,
  );
}

class _TextCap {
  String text = '';
}
