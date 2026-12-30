import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant, ZuraffaBootstrap;
import 'package:zuraffa_commerce/plugins.dart' show PickedFile;
import 'package:zuraffa_commerce/ui.dart';

import 'commerce_router.dart';
import 'commerce_routes.dart';
import 'src/data/datasources/store_cart_data_source.dart';
import 'src/data/datasources/store_checkout_session_data_source.dart';
import 'src/data/datasources/store_collection_data_source.dart';
import 'src/data/datasources/store_promotion_rule_data_source.dart';
import 'src/domain/domain.dart';
import 'src/domain/usecases/apply_promo.dart';
import 'src/domain/usecases/begin_checkout.dart';
import 'src/domain/usecases/browse_collection.dart';
import 'src/domain/usecases/complete_order.dart';
import 'src/presentation/money_format.dart';
import 'src/presentation/localization/zc_messages.dart';

import 'src/application/agent/inspector.dart';
import 'src/application/routing/guards.dart';
import 'src/application/checkout/checkout_flow.dart';
import 'src/application/checkout/monetization.dart';
import 'src/application/checkout/three_ds.dart';
import 'src/application/identity/profile_switch_service.dart';
import 'src/application/identity/session_service.dart';
import 'src/application/media/gallery_service.dart';
import 'src/application/media/return_photo_service.dart' show FilePickPort;
import 'src/application/operations/dashboard_service.dart';
import 'src/infrastructure/media/media_bucket.dart';
import 'src/infrastructure/notifications/notification_center.dart';
import 'src/infrastructure/permissions/permission_gateway.dart';
import 'src/infrastructure/storage/checkout_journal.dart';
import 'src/infrastructure/storage/tenant_store.dart';
import 'src/infrastructure/vendure/fake_catalog.dart';
import 'src/infrastructure/vendure/scenario_driver.dart';
import 'src/presentation/checkout/three_ds_dialog.dart';
import 'src/presentation/dashboard/gallery_upload_view.dart';
import 'src/presentation/notifications/notification_center_view.dart';
import 'src/presentation/notifications/notification_queue_feedback.dart';
import 'src/xray/zfa_xray.dart';

/// The application composition root.
class ZuraffaCommerceExampleApp extends StatefulWidget {
  const ZuraffaCommerceExampleApp({super.key});

  /// Boots the application root and registers the commerce use cases.
  static Future<Result<ZuraffaBootstrap, AppFailure>> boot() async {
    final booted = await ZuraffaBootstrap.run(
      descriptors: const <ZorphyEntityDescriptor>[
        Cart.descriptor,
        CheckoutSession.descriptor,
        Collection.descriptor,
        PromotionRule.descriptor,
      ],
      modules: <ZfaModule>[
        ZuraffaCommerceBundle(config: ZuraffaCommerceConfig()),
      ],
      persistence: const ZfaPersistenceDescriptor.inMemory(),
    );
    final bootstrap = booted.valueOrNull;
    if (bootstrap != null) {
      _registerCommerceUseCases(bootstrap);
    }
    return booted;
  }

  /// Registers the commerce domain use cases on [bootstrap]'s supervisor,
  /// each backed by its store data source over the booted container store.
  static void _registerCommerceUseCases(ZuraffaBootstrap bootstrap) {
    final store = bootstrap.container.requireStore();
    final collectionAdapter = InMemoryZfaStore<Collection>(
      store: store,
      descriptor: Collection.descriptor,
    );
    final cartAdapter = InMemoryZfaStore<Cart>(
      store: store,
      descriptor: Cart.descriptor,
    );
    final checkoutAdapter = InMemoryZfaStore<CheckoutSession>(
      store: store,
      descriptor: CheckoutSession.descriptor,
    );
    final promotionAdapter = InMemoryZfaStore<PromotionRule>(
      store: store,
      descriptor: PromotionRule.descriptor,
    );
    bootstrap.container
      ..registerStoreAdapter(collectionAdapter)
      ..registerStoreAdapter(cartAdapter)
      ..registerStoreAdapter(checkoutAdapter)
      ..registerStoreAdapter(promotionAdapter);

    bootstrap.registerUseCase<BrowseCollectionIntent, Collection>(
      intentName: 'browse_collection_intent',
      decodeIntent: (wire) =>
          BrowseCollectionIntent.fromWire(wire).getOrThrow(),
      useCase: BrowseCollectionUseCase(
        StoreCollectionDataSource(collectionAdapter),
      ),
    );
    bootstrap.registerUseCase<BeginCheckoutIntent, Cart>(
      intentName: 'begin_checkout_intent',
      decodeIntent: (wire) => BeginCheckoutIntent.fromWire(wire).getOrThrow(),
      useCase: BeginCheckoutUseCase(StoreCartDataSource(cartAdapter)),
    );
    bootstrap.registerUseCase<CompleteOrderIntent, CheckoutSession>(
      intentName: 'complete_order_intent',
      decodeIntent: (wire) => CompleteOrderIntent.fromWire(wire).getOrThrow(),
      useCase: CompleteOrderUseCase(
        StoreCheckoutSessionDataSource(checkoutAdapter),
      ),
    );
    bootstrap.registerUseCase<ApplyPromoIntent, PromotionRule>(
      intentName: 'apply_promo_intent',
      decodeIntent: (wire) => ApplyPromoIntent.fromWire(wire).getOrThrow(),
      useCase: ApplyPromoUseCase(
        StorePromotionRuleDataSource(promotionAdapter),
      ),
    );
  }

  @override
  State<ZuraffaCommerceExampleApp> createState() =>
      _ZuraffaCommerceExampleAppState();
}

class _ZuraffaCommerceExampleAppState extends State<ZuraffaCommerceExampleApp> {
  ZfaMarketContext _market = FakeCatalog.marketContexts().first;

  @override
  Widget build(BuildContext context) => ZuraffaAppRunner(
    bootstrap: ZuraffaCommerceExampleApp.boot,
    builder: (context, bootstrap) => ZfaMarketScope(
      market: _market,
      child: Directionality(
        textDirection: _market.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: CommerceTabShell(
          onMarketChanged: (market) => setState(() => _market = market),
        ),
      ),
    ),
  );
}

/// The five-tab commerce shell: Home, Search, Cart, Dashboard, Account.
class CommerceTabShell extends StatefulWidget {
  const CommerceTabShell({
    super.key,
    this.onMarketChanged,
    this.permissionDialogs = const _AlwaysGrantedDialogs(),
    this.session,
    this.profiles,
    this.notificationInbox,
    this.notificationCenter,
  });

  /// Called from the Account tab when the shopper picks another market.
  final ValueChanged<ZfaMarketContext>? onMarketChanged;

  /// The OS permission dialog seam; granted by default until a platform
  /// adapter (zuraffa_permissions) is wired.
  final PermissionRequestPort permissionDialogs;

  /// The session service seam; the shell builds the app's when null.
  final ShopperSessionService? session;

  /// The profile switcher seam; the shell builds the app's when null.
  final ProfileSwitchService? profiles;

  /// The notification inbox seam; the shell builds the app's when null.
  final ZfaStoreAdapter<NotificationItem>? notificationInbox;

  /// The notification center seam; the shell builds the app's when null.
  final NotificationCenter? notificationCenter;

  @override
  State<CommerceTabShell> createState() => _CommerceTabShellState();
}

class _CommerceTabShellState extends State<CommerceTabShell> {
  String _query = '';
  final List<CartLine> _lines = <CartLine>[];
  final Set<String> _wishlist = <String>{};
  CheckoutSession? _checkout;
  int _checkoutSeq = 0;
  bool _checkoutRunning = false;
  bool _cartLocked = false;
  bool _redeemGiftCard = false;
  bool _applyVipPromo = false;
  bool _vipUnlocked = false;
  bool _plusActive = false;
  GiftCardRedemption? _lastGiftCard;
  final ZfaContext _ctx = ZfaContext.root();
  late final MonetizationService _monetization = monetizationFrom(
    MonetizationService.demo(context: _ctx),
  );
  late final CheckoutFlow _checkoutFlow = CheckoutFlow(
    journal: CheckoutJournal(
      journal: ZfaWalJournal(InMemoryJournalStorage()),
      completed: <String>{},
    ),
    placeOrder: _placeOrder,
    lockCart: () => _cartLocked = true,
    restoreCart: () => _cartLocked = false,
    now: DateTime.now,
  );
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
  CommerceRouterBundle? _bundle;
  bool _probeBound = false;

  /// A router-owned content context (under MaterialApp.router, so it has the
  /// ScaffoldMessenger and Navigator the State's own context lacks in router
  /// mode). Set by the first tab build; used for State-level snackbars/dialogs.
  BuildContext? _uiContext;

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
  late final ShopperSessionService _session =
      widget.session ??
      ShopperSessionService(
        sessions: InMemoryZfaStore<CustomerSession>(
          store: _tenantRoot,
          descriptor: CustomerSession.descriptor,
        ),
        tenants: _tenants,
      );
  late final ProfileSwitchService _profiles =
      widget.profiles ??
      ProfileSwitchService(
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
    dialogs: widget.permissionDialogs,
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
  // True while the dashboard tab is active. The delegate listener in
  // _bindProbe refreshes _snapshot on entry (the monolith refreshed it on
  // every tab select; the router version only refreshed in initState and on
  // flag toggles).
  bool _onDashboard = false;
  late final InMemoryZfaStore<ToolCall> _toolCalls = InMemoryZfaStore<ToolCall>(
    store: _tenantRoot,
    descriptor: ToolCall.descriptor,
  );
  late final AgentInspector _inspector = AgentInspector(toolCalls: _toolCalls);
  late final ZfaStoreAdapter<NotificationItem> _notificationInbox =
      widget.notificationInbox ??
      InMemoryZfaStore<NotificationItem>(
        store: _tenantRoot,
        descriptor: NotificationItem.descriptor,
      );
  late final NotificationCenter _notificationCenter =
      widget.notificationCenter ??
      NotificationCenter(inbox: _notificationInbox, onNavigate: (_) {});
  final InMemoryMediaBucket _galleryBucket = InMemoryMediaBucket();
  final FilePickPort _galleryPicker = const _DemoGalleryPicker();

  @override
  void initState() {
    super.initState();
    _router; // creates the bundle, the delegate and the chrome controller
    _bindProbe();
    _snapshot = _dashboard.snapshot(_ctx).valueOrNull;
    _seedInspector();
    // Seed after the first frame so the router-owned context (_uiContext) is
    // available for the feedback snackbars; seeding in initState would run
    // before MaterialApp.router exists below CommerceTabShell.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_seedNotifications()),
    );
    _refreshPlus();
  }

  /// The live router bundle (delegate + parser + app router), built once.
  CommerceRouterBundle get _router {
    final existing = _bundle;
    if (existing != null) return existing;
    final created = createCommerceRouter(
      tabContent: buildTabContent,
      routeBuilder: _buildRoute,
      session: _guardSession,
      labels: localizedLabels,
      context: _ctx,
    );
    _bundle = created;
    return created;
  }

  void _bindProbe() {
    if (_probeBound) return;
    _probeBound = true;
    _probe = ZfaXray();
    _probe.attach(routeStack: _routes, tree: _tree, store: _store);
    _router.delegate.addListener(() {
      _probe.attach(routeStack: _routes, tree: _tree, store: _store);
      final index = _delegate.currentTab.clamp(0, commerceTabs.length - 1);
      final onDashboard = commerceTabs[index].id == 'dashboard';
      if (onDashboard && !_onDashboard) {
        _onDashboard = true;
        if (mounted) {
          setState(() => _snapshot = _dashboard.snapshot(_ctx).valueOrNull);
        }
      } else if (!onDashboard) {
        _onDashboard = false;
      }
    });
  }

  Future<void> _seedNotifications() async {
    await _queueNotification(
      kind: 'shipment',
      targetRef: 'o-1',
      title: 'Order o-1 shipped',
    );
    await _queueNotification(
      kind: 'backInStock',
      targetRef: FakeCatalog.products().first.sku,
      title: 'Back in stock',
    );
  }

  Future<void> _queueNotification({
    required String kind,
    required String targetRef,
    required String title,
  }) async {
    final queued = await _notificationCenter.queue(
      kind: kind,
      targetRef: targetRef,
      title: title,
    );
    showQueueFeedback(_uiContext ?? context, queued);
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

  ZfaRouterDelegate get _delegate => _router.delegate;

  List<String> get _routes => <String>[commerceTabs[_delegate.currentTab].path];
  String get _tree =>
      'CommerceTabShell/${commerceTabs[_delegate.currentTab].label}';
  Map<String, Object?> get _store => <String, Object?>{
    'StoreProduct': FakeCatalog.products().length,
  };

  @override
  void dispose() {
    _bundle?.dispose();
    _probe.dispose();
    // Only the instance this shell created is ours to close; an injected
    // service stays owned by its caller.
    if (widget.profiles == null) _profiles.dispose(_ctx);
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

  Order _placeOrder({
    required String orderId,
    required String checkoutId,
    required ZfaMoney total,
    required DateTime placedAt,
  }) {
    final order = Order.fromTrusted(
      orderId: orderId,
      checkoutId: checkoutId,
      total: total,
      status: 'placed',
      placedAt: placedAt,
    );
    _orders
      ..removeWhere((existing) => existing.orderId == orderId)
      ..add(order);
    return order;
  }

  Future<void> _beginCheckout() async {
    if (_lines.isEmpty || _checkoutRunning) return;
    _checkoutRunning = true;
    // A monotonic sequence, not the order count: a cancelled checkout places
    // no order, but its committed cancel record must never be re-addressed by
    // the next checkout. A retry of the in-flight checkout keeps its id.
    final checkoutId = _checkout?.checkoutId ?? 'co-${++_checkoutSeq}';
    setState(() {
      _cartLocked = true;
      _checkout =
          _checkout ??
          CheckoutSession.fromTrusted(
            checkoutId: checkoutId,
            cartId: 'cart-1',
            step: 'reserve',
            idempotencyKey: 'idem-$checkoutId',
            paymentRef: null,
          );
    });
    try {
      final result = await _checkoutFlow.run(
        CheckoutRequest(
          checkoutId: checkoutId,
          cartId: 'cart-1',
          lines: List<CartLine>.of(_lines),
          total: _total,
          giftCardProductId: _redeemGiftCard
              ? MonetizationService.giftCardProductId
              : null,
          applyVipPromo: _applyVipPromo,
        ),
        threeDs: _DialogThreeDsChallenge(_uiContext ?? context),
        monetization: _monetization,
        context: _ctx,
      );
      if (!mounted) return;
      switch (result) {
        case Ok(:final value):
          setState(() {
            _checkout = null;
            _cartLocked = false;
            _lines.clear();
            _lastGiftCard = value.giftCard;
            _vipUnlocked = value.vipUnlocked;
          });
          await _refreshPlus();
        case Err(:final failure):
          setState(() => _checkout = _checkout?.copyWith(step: 'payment'));
          ScaffoldMessenger.of(_uiContext ?? context)
              .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      _checkoutRunning = false;
    }
  }

  Future<void> _cancelCheckout() async {
    // Cancel must not close the journal under an in-flight run: the run would
    // still place its order and clear the cart after the cancel.
    if (_checkoutRunning) return;
    final session = _checkout;
    if (session == null) return;
    await _checkoutFlow.cancel(session.checkoutId);
    if (!mounted) return;
    setState(() {
      _checkout = null;
      _cartLocked = false;
    });
  }

  Future<void> _refreshPlus() async {
    final status = await _monetization.plusStatus(_ctx);
    if (!mounted) return;
    // A store failure keeps the last known membership instead of downgrading
    // a paying member to "not subscribed".
    setState(() => _plusActive = status.valueOrNull ?? _plusActive);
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
                        onTap: () => _pushProduct(product),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  /// The localized tab labels for [context]'s market — the chrome's
  /// `AppBar` title / `NavigationBar` labels (the monolith's `_tabLabels`,
  /// made reactive to the market so the chrome updates on a market switch).
  List<String> localizedLabels(BuildContext context) {
    final locale = ZcMessages.forLanguageTag(
      ZfaMarketScope.maybeOf(context)?.languageTag ?? 'en-US',
    );
    return <String>[
      ZcMessages.of(locale, ZcMessage.home),
      ZcMessages.of(locale, ZcMessage.search),
      ZcMessages.of(locale, ZcMessage.cart),
      ZcMessages.of(locale, ZcMessage.dashboard),
      ZcMessages.of(locale, ZcMessage.account),
    ];
  }

  /// The guard session the `/checkout` and `/admin/*` guards read.
  GuardSession _guardSession() => GuardSession(
    authenticated: _session.current(_ctx).valueOrNull != null,
    admin: _tenants.activeTenantId == 'admin',
  );

  /// Opens a product through the router (`/product/:sku`).
  void _pushProduct(StoreProduct product) => _router.delegate.pushNamed(
    'productDetail',
    pathParameters: <String, String>{'slug': product.sku},
    queryParameters: const <String, String>{},
    context: _ctx,
  );

  /// Opens a notification target (`orders/<id>` or `product/<ref>`) through
  /// the router, so the notifications flow stays on the single router path.
  void _pushNotificationTarget(String location) => _router.delegate.pushNamed(
    'notificationTarget',
    pathParameters: const <String, String>{},
    queryParameters: <String, String>{'location': location},
    context: _ctx,
  );

  /// Builds a push route's body from its location.
  Widget _buildRoute(BuildContext context, ZfaRouteState state) {
    if (state.path.startsWith('/product/')) {
      final slug = state.pathParameters['slug'] ?? '';
      final product = FakeCatalog.products()
          .where((p) => p.sku == slug)
          .firstOrNull;
      if (product == null) {
        return Scaffold(
          appBar: AppBar(title: Text('Product $slug')),
          body: Center(child: Text('No product for $slug')),
        );
      }
      return ProductDetailScreen(product: product, onAdd: _addToCart);
    }
    switch (state.path) {
      case '/notifications':
        return NotificationCenterScreen(
          center: _notificationCenter,
          onOpen: _pushNotificationTarget,
        );
      case '/support':
        return const SupportChatScreen();
      case '/notification/target':
        return NotificationTargetScreen(
          location: state.queryParameters['location'] ?? '',
          products: FakeCatalog.products(),
          onAdd: _addToCart,
        );
      case '/checkout':
        return Scaffold(
          appBar: AppBar(title: const Text('Checkout')),
          body: Center(
            child: FilledButton(
              onPressed: _beginCheckout,
              child: const Text('Begin checkout'),
            ),
          ),
        );
      case '/admin/studio':
      case '/admin/importer':
      case '/admin/promos':
      case '/assistant':
      case '/scanner':
        return Scaffold(
          appBar: AppBar(title: Text(state.path)),
          body: Center(child: Text('${state.path} is not built yet.')),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget buildTabContent(BuildContext context, String tabId) {
    // Remember a router-owned context (under MaterialApp.router) for State-level
    // feedback; the first tab stays mounted (the shell uses an IndexedStack).
    _uiContext ??= context;
    if (tabId == 'home') {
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
    if (tabId == 'dashboard') {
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
                'WAL ${snapshot.walPending} · outbox '
                '${snapshot.outboxPending} (demo data)',
              ),
            ),
          for (final flag in _flags.entries)
            SwitchListTile(
              dense: true,
              title: Text(flag.key),
              value: flag.value,
              onChanged: (enabled) async {
                await _dashboard.toggleFlag(flag.key, _ctx);
                setState(
                  () => _snapshot = _dashboard.snapshot(_ctx).valueOrNull,
                );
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
          GalleryUploadView(
            service: GalleryService(
              bucket: _galleryBucket,
              picker: _galleryPicker,
              tenantId: _tenants.activeTenantId,
            ),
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
    if (tabId == 'search') {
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
    if (tabId == 'cart') {
      return Column(
        children: <Widget>[
          Expanded(
            child: _lines.isEmpty
                ? Center(
                    child: Text(ZcMessages.of(_locale, ZcMessage.emptyCart)),
                  )
                : ListView(
                    children: <Widget>[
                      for (final line in _lines)
                        ListTile(
                          title: Text(line.variantKey),
                          subtitle: Text('x${line.quantity}'),
                          trailing: Text(_lineLabel(line)),
                          onTap: _cartLocked
                              ? null
                              : () => _decrement(line.variantKey),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: <Widget>[
                Text('Total: ${_total.amountMinor} ${_total.currencyCode}'),
                if (_checkout != null) ...<Widget>[
                  Text('Checkout: ${_checkout!.step} · WAL-backed'),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        onPressed: _checkoutRunning ? null : _beginCheckout,
                        child: const Text('Retry checkout'),
                      ),
                      TextButton(
                        onPressed: _checkoutRunning ? null : _cancelCheckout,
                        child: const Text('Cancel checkout'),
                      ),
                    ],
                  ),
                ] else
                  TextButton(
                    onPressed: _lines.isEmpty ? null : _beginCheckout,
                    child: Text(
                      ZcMessages.of(_locale, ZcMessage.beginCheckout),
                    ),
                  ),
                SwitchListTile(
                  dense: true,
                  title: const Text('Redeem gift card in checkout'),
                  value: _redeemGiftCard,
                  onChanged: (enabled) =>
                      setState(() => _redeemGiftCard = enabled),
                ),
                SwitchListTile(
                  dense: true,
                  title: const Text('Apply Zuraffa Plus promo'),
                  value: _applyVipPromo,
                  onChanged: (enabled) =>
                      setState(() => _applyVipPromo = enabled),
                ),
                if (_lastGiftCard case final gift?)
                  Text(
                    'Gift card ${gift.entitlementId}: '
                    '${gift.creditedMinor} credited'
                    '${gift.replayed ? ' (replay)' : ''}',
                  ),
                if (_vipUnlocked) const Text('Zuraffa Plus promo unlocked'),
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
    // The Account tab is the last destination: it is the tail of _body.
    final market = ZfaMarketScope.maybeOf(context);
    final session = _session.current(_ctx).valueOrNull;
    // The active market is always selectable: a market outside the curated
    // catalog (e.g. a de-CH locale in tests) would otherwise leave the
    // DropdownButton's value with no matching item.
    final catalogMarkets = FakeCatalog.marketContexts();
    final markets = <ZfaMarketContext>[
      if (market != null &&
          !catalogMarkets.any((c) => c.countryCode == market.countryCode))
        market,
      ...catalogMarkets,
    ];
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
              if (_session.current(_ctx).valueOrNull == null) {
                final signed = await _session.signIn(
                  customerId: 'cust-1',
                  restoreToken: 'demo',
                  context: _ctx,
                );
                if (!mounted) return;
                final failure = signed.errorOrNull;
                if (failure != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(failure.message)));
                }
              } else {
                await _session.signOut(_ctx);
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
                    final result = _profiles.switchTo(tenant, _ctx);
                    final failure = result.errorOrNull;
                    if (failure != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(failure.message)));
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
        ListTile(
          leading: const Icon(Icons.card_giftcard),
          title: const Text('Gift card'),
          subtitle: Text(
            'Balance ${_monetization.balanceMinor(_ctx).valueOrNull ?? 0} minor units',
          ),
          trailing: FilledButton(
            onPressed: () async {
              final redeemed = await _monetization.redeemGiftCard(
                MonetizationService.giftCardProductId,
                context: _ctx,
              );
              if (!mounted) return;
              final failure = redeemed.errorOrNull;
              final credit = redeemed.valueOrNull;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    failure?.message ??
                        'Credited ${credit!.creditedMinor}'
                            '${credit.replayed ? ' (replay)' : ''}',
                  ),
                ),
              );
              setState(() {});
            },
            child: const Text('Buy \$25'),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.workspace_premium),
          title: const Text('Zuraffa Plus'),
          subtitle: Text(_plusActive ? 'Active membership' : 'Not subscribed'),
          trailing: FilledButton(
            onPressed: _plusActive
                ? null
                : () async {
                    await _monetization.subscribeZuraffaPlus(_ctx);
                    await _refreshPlus();
                  },
            child: Text(_plusActive ? 'Member' : 'Subscribe'),
          ),
        ),
        const Divider(),
        Center(
          child: DropdownButton<String>(
            value: market?.countryCode ?? 'US',
            onChanged: (country) {
              final picked = markets.firstWhere(
                (candidate) => candidate.countryCode == country,
              );
              widget.onMarketChanged?.call(picked);
            },
            items: <DropdownMenuItem<String>>[
              for (final candidate in markets)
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

  /// The locale of the active market, English for an unsupported language.
  ZcLocale get _locale => ZcMessages.forLanguageTag(
    ZfaMarketScope.maybeOf(context)?.languageTag ?? 'en-US',
  );

  @override
  Widget build(BuildContext context) {
    _bindProbe();
    final router = _router;
    return ZfaScope<ZfaNavigationPort>(
      value: router.port,
      child: MaterialApp.router(
        title: 'zuraffa_commerce_example',
        routerConfig: router.appRouter.routerConfig,
      ),
    );
  }
}

/// Product detail: every variant as a swatch with its stock badge.
/// Out-of-stock variants are listed but cannot be added (US2.1); prices follow
/// the active market without reloading the catalog (US2.4), and the size guide
/// renders markdown (US2.2).
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAdd,
    this.variants,
    this.sizeGuideMarkdown = defaultSizeGuide,
  });

  /// The shipped size guide: a heading, a table and a note, the three markdown
  /// block shapes the PDP renders.
  static const String defaultSizeGuide = '''
## Size guide

| US | EU | CM |
|----|----|----|
| 8  | 41 | 26 |
| 9  | 42 | 27 |
| 10 | 43 | 28 |

Measure your foot at the end of the day; between sizes, go up.
''';

  final StoreProduct product;
  final void Function(StoreProduct) onAdd;

  /// The variants to show; defaults to the seeded catalog's for [product].
  final List<ProductVariant>? variants;

  /// The markdown size guide.
  final String sizeGuideMarkdown;

  @override
  Widget build(BuildContext context) {
    final market = ZfaMarketScope.maybeOf(context);
    final shown =
        variants ??
        FakeCatalog.variants()
            .where((variant) => variant.sku == product.sku)
            .toList();
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        children: <Widget>[
          for (final variant in shown)
            ListTile(
              key: ValueKey<String>('variant-${variant.variantId}'),
              title: Text(variant.name),
              subtitle: Text(_marketPrice(variant, market)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Chip(
                    label: Text(
                      variant.stock > 0
                          ? '${variant.stock} in stock'
                          : 'Out of stock',
                    ),
                  ),
                  if (variant.stock > 0)
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () => onAdd(product),
                    ),
                ],
              ),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: MarkdownBody(data: sizeGuideMarkdown),
          ),
        ],
      ),
    );
  }

  /// [variant]'s price in the market currency when the seed covers it,
  /// formatted for the market's direction.
  static String _marketPrice(ProductVariant variant, ZfaMarketContext? market) {
    final code = market?.currencyCode;
    final minor = code == null ? null : FakeCatalog.priceMinorByCurrency[code];
    final money = minor == null
        ? variant.price
        : ZfaMoney(amountMinor: minor, currencyCode: code!);
    return market == null
        ? formatMoney(money)
        : formatMoneyForMarket(money, market);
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

/// Demo file picker: answers one small in-memory PNG until the
/// zuraffa_file_picker platform channel is wired.
final class _DemoGalleryPicker implements FilePickPort {
  const _DemoGalleryPicker();

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async => Ok((
    file: PickedFile.fromTrusted(
      path: 'memory/gallery.png',
      name: 'gallery.png',
      size: 4,
      mimeType: 'image/png',
    ),
    bytes: const <int>[1, 2, 3, 4],
  ));
}

/// Bridges the checkout's 3DS port to the challenge dialog.
final class _DialogThreeDsChallenge implements ThreeDsChallengePort {
  _DialogThreeDsChallenge(this._context);

  final BuildContext _context;

  @override
  Future<Result<ThreeDsVerdict, AppFailure>> verify(
    ThreeDsChallenge challenge,
  ) async {
    final verdict = await showDialog<ThreeDsVerdict>(
      context: _context,
      builder: (_) => ThreeDsChallengeDialog(challenge: challenge),
    );
    if (verdict == null) {
      return Err(
        AppFailure.cancelled(
          message: 'The 3DS challenge was dismissed.',
          code: 'three_ds_dismissed',
        ),
      );
    }
    return Ok(verdict);
  }
}
