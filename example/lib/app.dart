import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce/ui.dart';

import 'src/domain/domain.dart';
import 'src/presentation/money_format.dart';

import 'src/application/agent/inspector.dart';
import 'src/application/identity/profile_switch_service.dart';
import 'src/application/routing/guards.dart';
import 'src/application/identity/session_service.dart';
import 'src/application/operations/dashboard_service.dart';
import 'src/infrastructure/permissions/permission_gateway.dart';
import 'src/infrastructure/storage/tenant_store.dart';
import 'src/infrastructure/vendure/fake_catalog.dart';
import 'src/infrastructure/vendure/scenario_driver.dart';
import 'src/xray/zfa_xray.dart';

/// The application composition root.
class ZuraffaCommerceExampleApp extends StatefulWidget {
  const ZuraffaCommerceExampleApp({super.key});

  /// Boots the application root.
  static Future<Result<ZuraffaBootstrap, AppFailure>> boot() =>
      ZuraffaBootstrap.run(
        descriptors: const <ZorphyEntityDescriptor>[],
        modules: <ZfaModule>[
          ZuraffaCommerceBundle(config: ZuraffaCommerceConfig()),
        ],
        persistence: const ZfaPersistenceDescriptor.inMemory(),
      );

  @override
  State<ZuraffaCommerceExampleApp> createState() =>
      _ZuraffaCommerceExampleAppState();
}

class _ZuraffaCommerceExampleAppState extends State<ZuraffaCommerceExampleApp> {
  ZfaMarketContext _market = FakeCatalog.marketContexts().first;

  // One delegate for the app's lifetime: recreating it would replace the
  // Navigator's pages and reset the shell's state (cart, wishlist).
  late final ZfaRouterDelegate _router = ZfaRouterDelegate(
    context: ZfaContext.root(),
    homePath: '/',
    destinations: <ZfaDestination>[
      ZfaDestination(
        name: 'shell',
        path: '/',
        builder: (_) => CommerceTabShell(
          onMarketChanged: (market) => setState(() => _market = market),
        ),
      ),
      ZfaDestination(
        name: 'checkout',
        path: '/checkout',
        redirect: (state, context) {
          const guard = CheckoutGuard(GuardSession());
          return Future<String?>.value(
            guard.canActivate(state, context)
                ? null
                : guard.onRejected(state, context),
          );
        },
        builder: (_) => const Center(child: Text('Checkout')),
      ),
      ZfaDestination(
        name: 'login',
        path: '/login',
        builder: (_) => const Center(child: Text('Sign in')),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ZuraffaAppRunner(
    bootstrap: ZuraffaCommerceExampleApp.boot,
    builder: (context, bootstrap) => ZfaMarketScope(
      market: _market,
      child: MaterialApp(
        title: 'zuraffa_commerce_example',
        home: Router(
          routerDelegate: _router,
          routeInformationParser: const ZfaRouteInformationParser(),
          routeInformationProvider: PlatformRouteInformationProvider(
            initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
          ),
        ),
      ),
    ),
  );
}

/// The five-tab commerce shell: Home, Search, Cart, Dashboard, Account.
class CommerceTabShell extends StatefulWidget {
  const CommerceTabShell({super.key, this.onMarketChanged});

  /// Called from the Account tab when the shopper picks another market.
  final ValueChanged<ZfaMarketContext>? onMarketChanged;

  @override
  State<CommerceTabShell> createState() => _CommerceTabShellState();
}

class _CommerceTabShellState extends State<CommerceTabShell> {
  static const List<({String label, IconData icon})> _tabs =
      <({String label, IconData icon})>[
        (label: 'Home', icon: Icons.storefront),
        (label: 'Search', icon: Icons.search),
        (label: 'Cart', icon: Icons.shopping_cart),
        (label: 'Dashboard', icon: Icons.dashboard),
        (label: 'Account', icon: Icons.person),
      ];

  int _index = 0;
  String _query = '';
  final List<CartLine> _lines = <CartLine>[];
  final Set<String> _wishlist = <String>{};
  CheckoutSession? _checkout;
  final List<ReturnClaim> _claims = <ReturnClaim>[];
  late final Map<String, int> _stock = <String, int>{
    for (final variant in FakeCatalog.variants())
      variant.variantId: variant.stock,
  };
  final List<Order> _orders = <Order>[];
  CommerceScenarioState _scenario = CommerceScenarioState.happyPath;
  String? _collection;
  late Future<Result<List<StoreProduct>, AppFailure>> _catalogFuture =
      _loadCatalog();
  late final ZfaXray _probe;

  late final ZfaStore _tenantRoot = ZfaStore(
    registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
      CustomerSession.descriptor,
      CartMergeRecord.descriptor,
      NotificationItem.descriptor,
      SupportMessage.descriptor,
      DashboardSnapshot.descriptor,
      ToolCall.descriptor,
    ]),
  );
  late final TenantStore _tenants = TenantStore(_tenantRoot);
  late final ShopperSessionService _session = ShopperSessionService(
    sessions: InMemoryZfaStore<CustomerSession>(
      store: _tenantRoot,
      descriptor: CustomerSession.descriptor,
    ),
    tenants: _tenants,
  );
  late final ProfileSwitchService _profiles = ProfileSwitchService(
    tenants: _tenants,
    profiles: <ProfileTenant>[
      ProfileTenant.fromTrusted(
        tenantId: 'shopper',
        displayName: 'Shopper',
        storeNamespace: 'shopper',
        role: 'shopper',
      ),
      ProfileTenant.fromTrusted(
        tenantId: 'admin',
        displayName: 'Store Admin',
        storeNamespace: 'admin',
        role: 'storeAdmin',
      ),
    ],
  );
  late final PermissionGateway _permissions = PermissionGateway(
    dialogs: const _AlwaysGrantedDialogs(),
    profiles: _profiles,
  );
  final Map<String, bool> _flags = <String, bool>{'checkout_v2': false};
  final int _walPending = 0;
  final int _outboxPending = 0;
  late final DashboardService _dashboard = DashboardService(
    trackedFlags: _flags.keys.toList(),
    flagEnabled: (flag) => _flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      _flags[flag] = enabled;
      return Ok<bool, AppFailure>(enabled);
    },
    versionGate: () => 'allowed',
    breakerState: () => 'closed',
    connectivity: () => 'online',
    walPending: () => _walPending,
    outboxPending: () => _outboxPending,
  );
  DashboardSnapshot? _snapshot;
  late final InMemoryZfaStore<ToolCall> _toolCalls = InMemoryZfaStore<ToolCall>(
    store: _tenantRoot,
    descriptor: ToolCall.descriptor,
  );
  late final AgentInspector _inspector = AgentInspector(toolCalls: _toolCalls);

  @override
  void initState() {
    super.initState();
    _probe = ZfaXray()..attach(routeStack: _routes, tree: _tree, store: _store);
    _snapshot = _dashboard.snapshot();
    _seedInspector();
  }

  void _seedInspector() {
    _toolCalls.upsert(
      ToolCall.fromTrusted(
        toolCallId: 'demo-call-1',
        agentSessionId: 'concierge-demo',
        toolName: 'cart.add',
        argumentsJson: '{"sku":"SKU-1"}',
        state: 'executed',
        outcomeJson: '{"added":true}',
      ),
    );
  }

  List<String> get _routes => <String>['/${_tabs[_index].label.toLowerCase()}'];
  String get _tree => 'CommerceTabShell/${_tabs[_index].label}';
  Map<String, Object?> get _store => <String, Object?>{
    'StoreProduct': FakeCatalog.products().length,
  };

  @override
  void dispose() {
    _probe.dispose();
    super.dispose();
  }

  void _addToCart(StoreProduct product) {
    final code = ZfaMarketScope.maybeOf(context)?.currencyCode ?? 'USD';
    final variants = FakeCatalog.variants()
        .where((candidate) => candidate.sku == product.sku)
        .toList();
    final variant = variants.firstWhere(
      (candidate) => candidate.price.currencyCode == code,
      orElse: () => variants.first,
    );
    if (variant.stock <= 0) return;
    setState(() {
      final index = _lines.indexWhere(
        (line) => line.variantKey == variant.variantId,
      );
      if (index < 0) {
        _lines.add(
          CartLine.fromTrusted(
            cartId: 'cart-1',
            variantKey: variant.variantId,
            quantity: 1,
            unitPrice: variant.price,
          ),
        );
      } else {
        final line = _lines[index];
        _lines[index] = line.copyWith(quantity: line.quantity + 1);
      }
    });
  }

  Future<Result<List<StoreProduct>, AppFailure>> _loadCatalog() =>
      ScenarioDriver(state: _scenario, now: DateTime.now).catalog();

  void _selectScenario(CommerceScenarioState state) {
    setState(() {
      _scenario = state;
      _catalogFuture = _loadCatalog();
    });
  }

  String _marketPrice(StoreProduct product) {
    final code = ZfaMarketScope.maybeOf(context)?.currencyCode ?? 'USD';
    final minor = FakeCatalog.priceMinorByCurrency[code];
    if (minor == null) {
      final variant = FakeCatalog.variants().firstWhere(
        (candidate) => candidate.sku == product.sku,
      );
      return formatMoney(variant.price);
    }
    return formatMoney(ZfaMoney(amountMinor: minor, currencyCode: code));
  }

  void _decrement(String variantKey) {
    setState(() {
      final index = _lines.indexWhere((l) => l.variantKey == variantKey);
      if (index < 0) return;
      final line = _lines[index];
      if (line.quantity <= 1) {
        _lines.removeAt(index);
      } else {
        _lines[index] = line.copyWith(quantity: line.quantity - 1);
      }
    });
  }

  String get _currency =>
      ZfaMarketScope.maybeOf(context)?.currencyCode ?? 'USD';

  /// [line]'s subtotal in the market currency, or in the line's own currency
  /// when the market has no seeded price (e.g. ILS from the 176-row matrix).
  ZfaMoney _lineSubtotal(CartLine line) {
    final marketMinor = FakeCatalog.priceMinorByCurrency[_currency];
    return marketMinor == null
        ? ZfaMoney(
            amountMinor: line.unitPrice.amountMinor * line.quantity,
            currencyCode: line.unitPrice.currencyCode,
          )
        : ZfaMoney(
            amountMinor: marketMinor * line.quantity,
            currencyCode: _currency,
          );
  }

  String _lineLabel(CartLine line) {
    final subtotal = _lineSubtotal(line);
    return '${subtotal.amountMinor} ${subtotal.currencyCode}';
  }

  void _beginCheckout() {
    if (_lines.isEmpty || _checkout != null) return;
    setState(() {
      _checkout = CheckoutSession.fromTrusted(
        checkoutId: 'co-${_orders.length + 1}',
        cartId: 'cart-1',
        step: 'payment',
        idempotencyKey: 'idem-${_orders.length + 1}',
        paymentRef: null,
      );
    });
  }

  void _completeOrder() {
    final session = _checkout;
    if (session == null) return;
    setState(() {
      _orders.add(
        Order.fromTrusted(
          orderId: 'ord-${_orders.length + 1}',
          checkoutId: session.checkoutId,
          total: _total,
          status: 'placed',
          placedAt: DateTime.utc(2026, 12, 17, 12),
        ),
      );
      _checkout = null;
      _lines.clear();
    });
  }

  ZfaMoney get _total {
    final subtotals = <ZfaMoney>[
      for (final line in _lines) _lineSubtotal(line),
    ];
    final currencies = <String>{
      for (final subtotal in subtotals) subtotal.currencyCode,
    };
    return ZfaMoney(
      amountMinor: subtotals.fold(
        0,
        (sum, subtotal) => sum + subtotal.amountMinor,
      ),
      currencyCode: currencies.length == 1 ? currencies.single : _currency,
    );
  }

  List<StoreProduct> _visible(List<StoreProduct> products) {
    final selected = _collection;
    if (selected == null) return products;
    final keys = FakeCatalog.collections()
        .firstWhere((collection) => collection.collectionId == selected)
        .productKeys;
    return products
        .where((product) => keys.contains('${product.sellerId}/${product.sku}'))
        .toList();
  }

  Widget _catalogView(List<StoreProduct> products) {
    final visible = _visible(products);
    return Column(
      children: <Widget>[
        Wrap(
          spacing: 8,
          children: <Widget>[
            ChoiceChip(
              label: const Text('All'),
              selected: _collection == null,
              onSelected: (_) => setState(() => _collection = null),
            ),
            for (final collection in FakeCatalog.collections())
              ChoiceChip(
                label: Text(collection.title),
                selected: _collection == collection.collectionId,
                onSelected: (_) =>
                    setState(() => _collection = collection.collectionId),
              ),
          ],
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No products in this scenario'))
              : ListView(
                  children: <Widget>[
                    for (final product in visible)
                      ListTile(
                        key: ValueKey<String>('product-${product.sku}'),
                        title: Text(product.title),
                        subtitle: Text(
                          '${product.brand} · ${_marketPrice(product)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              icon: Icon(
                                _wishlist.contains(
                                      '${product.sellerId}/${product.sku}',
                                    )
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                              ),
                              onPressed: () => setState(() {
                                final key =
                                    '${product.sellerId}/${product.sku}';
                                if (!_wishlist.remove(key)) _wishlist.add(key);
                              }),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_shopping_cart),
                              onPressed: () => _addToCart(product),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProductDetailScreen(
                              product: product,
                              onAdd: _addToCart,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _body() {
    if (_index == 0) {
      // The scenario driver feeds the catalog until the generated application
      // layer lands (zuraffa_codegen#947).
      return FutureBuilder<Result<List<StoreProduct>, AppFailure>>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return switch (snapshot.data!) {
            Ok<List<StoreProduct>, AppFailure>(:final value) => _catalogView(
              value,
            ),
            Err<List<StoreProduct>, AppFailure>(:final failure) => Center(
              child: Text(failure.message),
            ),
          };
        },
      );
    }
    if (_index == 3) {
      return Column(
        children: <Widget>[
          if (_snapshot case final snapshot?)
            ListTile(
              dense: true,
              leading: const Icon(Icons.monitor_heart),
              title: Text(
                'gate ${snapshot.appVersionGate} · breaker '
                '${snapshot.circuitBreakerState} · ${snapshot.connectivity}',
              ),
              subtitle: Text(
                'WAL ${snapshot.walPending} · outbox ${snapshot.outboxPending}',
              ),
            ),
          for (final flag in _flags.entries)
            SwitchListTile(
              dense: true,
              title: Text(flag.key),
              value: flag.value,
              onChanged: (enabled) async {
                await _dashboard.toggleFlag(flag.key);
                setState(() => _snapshot = _dashboard.snapshot());
              },
            ),
          FutureBuilder<Result<List<String>, AppFailure>>(
            future: _inspector.entries(),
            builder: (context, snapshot) {
              final entries = snapshot.data?.valueOrNull ?? const <String>[];
              return Column(
                children: <Widget>[
                  for (final entry in entries)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.terminal),
                      title: Text(entry),
                    ),
                ],
              );
            },
          ),
          const Divider(),
          DropdownButton<CommerceScenarioState>(
            value: _scenario,
            onChanged: (state) => state == null ? null : _selectScenario(state),
            items: <DropdownMenuItem<CommerceScenarioState>>[
              for (final state in CommerceScenarioState.values)
                DropdownMenuItem<CommerceScenarioState>(
                  value: state,
                  child: Text(state.name),
                ),
            ],
          ),
          Expanded(
            child: ListView(
              children: <Widget>[
                for (final entry in _stock.entries.take(6))
                  ListTile(
                    title: Text('${entry.key}: ${entry.value}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_box),
                      onPressed: () =>
                          setState(() => _stock[entry.key] = entry.value + 1),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }
    if (_index == 1) {
      final matches = FakeCatalog.products()
          .where(
            (product) =>
                product.title.toLowerCase().contains(_query.toLowerCase()),
          )
          .toList();
      return Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(hintText: 'Search products'),
            ),
          ),
          Expanded(
            child: ListView(
              children: <Widget>[
                for (final product in matches)
                  ListTile(title: Text(product.title)),
              ],
            ),
          ),
        ],
      );
    }
    if (_index == 2) {
      return Column(
        children: <Widget>[
          Expanded(
            child: _lines.isEmpty
                ? const Center(child: Text('Your cart is empty'))
                : ListView(
                    children: <Widget>[
                      for (final line in _lines)
                        ListTile(
                          title: Text(line.variantKey),
                          subtitle: Text('x${line.quantity}'),
                          trailing: Text(_lineLabel(line)),
                          onTap: () => _decrement(line.variantKey),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: <Widget>[
                Text('Total: ${_total.amountMinor} ${_total.currencyCode}'),
                if (_checkout != null)
                  Text('Checkout: ${_checkout!.step}')
                else
                  TextButton(
                    onPressed: _lines.isEmpty ? null : _beginCheckout,
                    child: const Text('Begin checkout'),
                  ),
                if (_checkout != null)
                  TextButton(
                    onPressed: _completeOrder,
                    child: const Text('Complete order'),
                  ),
                if (_orders.isNotEmpty)
                  Text(
                    'Last order: ${_orders.last.orderId} '
                    '${_orders.last.total.amountMinor} '
                    '${_orders.last.total.currencyCode}',
                  ),
                if (_orders.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(
                      () => _claims.add(
                        ReturnClaim.fromTrusted(
                          orderId: _orders.last.orderId,
                          claimId: 'claim-${_claims.length + 1}',
                          reason: 'size',
                          status: 'submitted',
                        ),
                      ),
                    ),
                    child: const Text('Return claim'),
                  ),
                if (_claims.isNotEmpty)
                  Text('Claim ${_claims.last.claimId} submitted'),
              ],
            ),
          ),
        ],
      );
    }
    if (_index == 4) {
      final market = ZfaMarketScope.maybeOf(context);
      final session = _session.current;
      return ListView(
        children: <Widget>[
          ListTile(
            leading: Icon(session == null ? Icons.person_off : Icons.person),
            title: Text(
              session == null ? 'Guest' : 'Signed in as ${session.customerId}',
            ),
            subtitle: Text('Tenant: ${_tenants.activeTenantId}'),
            trailing: FilledButton(
              onPressed: () async {
                if (_session.current == null) {
                  final signed = await _session.signIn(
                    customerId: 'cust-1',
                    restoreToken: 'demo',
                  );
                  if (!mounted) return;
                  final failure = signed.errorOrNull;
                  if (failure != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(failure.message)));
                  }
                } else {
                  await _session.signOut();
                }
                setState(() {});
              },
              child: Text(session == null ? 'Sign in' : 'Sign out'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: <Widget>[
                for (final tenant in <String>['shopper', 'admin'])
                  ChoiceChip(
                    label: Text(tenant == 'admin' ? 'Store Admin' : 'Shopper'),
                    selected: _tenants.activeTenantId == tenant,
                    onSelected: (_) {
                      final result = _profiles.switchTo(tenant);
                      final failure = result.errorOrNull;
                      if (failure != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(failure.message)),
                        );
                      }
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: const Text('Scan barcode'),
            subtitle: const Text('asks for the camera permission'),
            trailing: IconButton(
              icon: const Icon(Icons.camera_alt),
              onPressed: () async {
                final result = await _permissions.ensure('camera');
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result.valueOrNull ?? result.errorOrNull!.message,
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          Center(
            child: DropdownButton<String>(
              value: market?.countryCode ?? 'US',
              onChanged: (country) {
                final picked = FakeCatalog.marketContexts().firstWhere(
                  (candidate) => candidate.countryCode == country,
                );
                widget.onMarketChanged?.call(picked);
              },
              items: <DropdownMenuItem<String>>[
                for (final candidate in FakeCatalog.marketContexts())
                  DropdownMenuItem<String>(
                    value: candidate.countryCode,
                    child: Text(
                      '${candidate.currencyCode} · ${candidate.countryCode}'
                      '${candidate.isRtl ? ' (RTL)' : ''}',
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }
    return Center(child: Text('${_tabs[_index].label} tab'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_tabs[_index].label),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.support_agent),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SupportChatScreen()),
          ),
        ),
      ],
    ),
    body: _body(),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() {
        _index = index;
        _probe.attach(routeStack: _routes, tree: _tree, store: _store);
      }),
      destinations: <Widget>[
        for (final tab in _tabs)
          NavigationDestination(icon: Icon(tab.icon), label: tab.label),
      ],
    ),
  );
}

/// Product detail: every variant with its stock badge. Out-of-stock variants
/// are listed but cannot be added (US1.5).
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAdd,
  });

  final StoreProduct product;
  final void Function(StoreProduct) onAdd;

  @override
  Widget build(BuildContext context) {
    final variants = FakeCatalog.variants()
        .where((variant) => variant.sku == product.sku)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        children: <Widget>[
          for (final variant in variants)
            ListTile(
              title: Text(variant.name),
              subtitle: Text(formatMoney(variant.price)),
              trailing: variant.stock > 0
                  ? IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () => onAdd(product),
                    )
                  : const Chip(label: Text('Out of stock')),
            ),
        ],
      ),
    );
  }
}

/// Buyer <-> support conversation over the generated SupportMessage entity.
class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  static final DateTime _at = DateTime.utc(2026, 12, 17, 12);

  final List<SupportMessage> _messages = <SupportMessage>[
    SupportMessage.fromTrusted(
      threadId: 'thread-1',
      messageId: 'msg-0',
      sender: 'support',
      body: 'Hi! How can we help with your order?',
      sentAt: _at,
      reactions: const <String>[],
    ),
  ];
  final TextEditingController _input = TextEditingController();
  int _next = 1;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    setState(() {
      _messages
        ..add(
          SupportMessage.fromTrusted(
            threadId: 'thread-1',
            messageId: 'msg-${_next++}',
            sender: 'buyer',
            body: body,
            sentAt: _at,
            reactions: const <String>[],
          ),
        )
        ..add(
          SupportMessage.fromTrusted(
            threadId: 'thread-1',
            messageId: 'msg-${_next++}',
            sender: 'support',
            body: 'Thanks - looking into it now.',
            sentAt: _at,
            reactions: const <String>[],
          ),
        );
    });
    _input.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Support')),
    body: Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            children: <Widget>[
              for (final message in _messages)
                ListTile(
                  title: Text(message.body),
                  subtitle: Text(message.sender),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _input,
                  decoration: const InputDecoration(
                    hintText: 'Message support',
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.send), onPressed: _send),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Demo permission dialogs: every capability is granted until a platform
/// adapter (zuraffa_permissions) is wired.
final class _AlwaysGrantedDialogs implements PermissionRequestPort {
  const _AlwaysGrantedDialogs();

  @override
  Future<String> request(String capability) async => 'granted';
}
