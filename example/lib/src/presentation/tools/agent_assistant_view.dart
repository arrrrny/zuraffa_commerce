import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/agent/approval_service.dart';
import '../../application/agent/concierge_service.dart';
import '../../domain/domain.dart';
import '../../infrastructure/vendure/fake_catalog.dart';

/// The shopper assistant: searches the catalog and proposes cart adds that only
/// execute through the [ToolApprovalService] gate. The assistant brain is the
/// real [ConciergeService]; proposals stay pending until the shopper approves
/// them, which runs the guarded add-to-cart.
class AgentAssistantView extends StatefulWidget {
  const AgentAssistantView({
    super.key,
    this.concierge,
    this.maxPriceMinor,
    this.proposeOverride,
  });

  /// The concierge brain; defaults to one over the fake catalog and the
  /// approval gate.
  final ConciergeService? concierge;

  /// The price ceiling used by search; a negative value makes search fail
  /// with a typed boundary violation.
  final int? maxPriceMinor;

  /// Overrides the propose step; an error pins the propose-error arm.
  final Result<ToolCall, AppFailure> Function(StoreProduct)? proposeOverride;

  @override
  State<AgentAssistantView> createState() => _AgentAssistantViewState();
}

class _AgentAssistantViewState extends State<AgentAssistantView> {
  late final ConciergeService _concierge =
      widget.concierge ??
      ConciergeService(
        approvals: ToolApprovalService(
          toolCalls: InMemoryZfaStore<ToolCall>(
            store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
            descriptor: ToolCall.descriptor,
          ),
          addToCart: (sku) async {
            setState(() => _cart.add(sku));
            return const Ok<void, AppFailure>(null);
          },
          stockOf: _stockOf,
          transcript: (entry) =>
              setState(() => _messages.add(_Msg.assistant(entry))),
        ),
        priceOf: _priceOf,
        stockOf: _stockOf,
      );

  final List<String> _cart = <String>[];
  final List<_Msg> _messages = <_Msg>[
    _Msg.assistant('Hi! Ask me for a product and I will find it.'),
  ];
  final List<ToolCall> _pending = <ToolCall>[];
  List<StoreProduct> _results = <StoreProduct>[];
  final TextEditingController _input = TextEditingController();
  String? _error;

  static Map<String, int> _priceBySku() => <String, int>{
    for (final variant in FakeCatalog.variants())
      variant.sku: variant.price.amountMinor,
  };

  static Map<String, int> _stockBySku() => <String, int>{
    for (final variant in FakeCatalog.variants()) variant.sku: variant.stock,
  };

  static final Map<String, int> _prices = _priceBySku();
  static final Map<String, int> _stocks = _stockBySku();

  static int _priceOf(String sku) => _prices[sku] ?? 0;
  static int _stockOf(String sku) => _stocks[sku] ?? 0;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final query = _input.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _messages.add(_Msg.user(query));
      _input.clear();
      _error = null;
    });
    final result = _concierge.search(
      catalog: FakeCatalog.products(),
      query: query,
      maxPriceMinor: widget.maxPriceMinor ?? 10000000,
      context: ZfaContext.root(),
    );
    switch (result) {
      case Err(:final failure):
        setState(() => _error = failure.message);
      case Ok(:final value):
        setState(() {
          _results = value;
          if (value.isEmpty) {
            _messages.add(_Msg.assistant('No products match "$query".'));
          } else {
            _messages.add(
              _Msg.assistant(
                'Found ${value.length}: '
                '${value.map((product) => product.title).join(', ')}',
              ),
            );
          }
        });
    }
  }

  Future<void> _propose(StoreProduct product) async {
    final result = widget.proposeOverride != null
        ? widget.proposeOverride!(product)
        : await _concierge.proposeAdd(product, ZfaContext.root());
    if (!mounted) return;
    switch (result) {
      case Err(:final failure):
        setState(() => _error = failure.message);
      case Ok(:final value):
        setState(() => _pending.add(value));
    }
  }

  Future<void> _decide(ToolCall call, bool approve) async {
    final approvals = _concierge.approvals;
    final result = approve
        ? await approvals.approve(call.toolCallId, ZfaContext.root())
        : await approvals.reject(call.toolCallId, ZfaContext.root());
    if (!mounted) return;
    late final String note;
    switch (result) {
      case Ok():
        note = approve ? 'Added to the cart.' : 'Rejected ${call.toolCallId}.';
      case Err(:final failure):
        note = 'Could not ${approve ? 'add' : 'reject'}: ${failure.message}';
    }
    setState(() {
      _pending.removeWhere(
        (candidate) => candidate.toolCallId == call.toolCallId,
      );
      _messages.add(_Msg.assistant(note));
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('Assistant', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        ..._messages.map((message) => message.build(context)),
        for (final product in _results)
          ListTile(
            title: Text(product.title),
            subtitle: Text('${_priceOf(product.sku)} minor'),
            trailing: FilledButton(
              onPressed: () => _propose(product),
              child: const Text('Propose'),
            ),
          ),
        for (final call in _pending)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Proposed: ${call.toolName} ${call.argumentsJson}'),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      FilledButton(
                        onPressed: () => _decide(call, true),
                        child: const Text('Approve'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => _decide(call, false),
                        child: const Text('Reject'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        if (_cart.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Text('Cart: ${_cart.join(', ')}'),
        ],
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _input,
                decoration: const InputDecoration(
                  labelText: 'Ask the assistant…',
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: _send, child: const Text('Send')),
          ],
        ),
      ],
    );
  }
}

class _Msg {
  _Msg.user(this.text) : _isUser = true;
  _Msg.assistant(this.text) : _isUser = false;

  final String text;
  final bool _isUser;

  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      '${_isUser ? 'You' : 'Assistant'}: $text',
      style: TextStyle(
        fontWeight: _isUser ? FontWeight.bold : FontWeight.normal,
      ),
    ),
  );
}
