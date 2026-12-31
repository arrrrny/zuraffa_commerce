import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/ui.dart';

import '../../commerce_router.dart';
import '../../commerce_routes.dart';
import '../application/agent/inspector.dart';
import '../application/cart/cart_session.dart';
import '../application/checkout/monetization.dart';
import '../application/identity/profile_switch_service.dart';
import '../application/identity/session_service.dart';
import '../application/media/gallery_service.dart';
import '../application/media/return_photo_service.dart' show FilePickPort;
import '../application/operations/dashboard_service.dart';
import '../application/pricing/promo_engine.dart';
import '../application/routing/guards.dart';
import '../domain/domain.dart';
import '../infrastructure/media/media_bucket.dart';
import '../infrastructure/messaging/support_chat.dart';
import '../infrastructure/notifications/notification_center.dart';
import '../infrastructure/permissions/permission_gateway.dart';
import '../infrastructure/storage/tenant_store.dart';
import '../infrastructure/vendure/fake_catalog.dart';
import '../infrastructure/vendure/scenario_driver.dart';
import '../presentation/account/account_view.dart';
import '../presentation/cart/cart_view.dart';
import '../presentation/dashboard/dashboard_view.dart';
import '../presentation/dashboard/gallery_upload_view.dart';
import '../presentation/home/home_view.dart';
import '../presentation/localization/zc_messages.dart';
import '../presentation/money_format.dart';
import '../presentation/notifications/notification_center_view.dart';
import '../presentation/pdp/product_detail_screen.dart';
import '../presentation/media/demo_gallery_picker.dart';
import '../presentation/search/search_view.dart';
import '../presentation/studio/studio_view.dart';
import '../presentation/support/support_chat_view.dart';
import '../presentation/tools/tools_view.dart';
import '../xray/zfa_xray.dart';
import 'commerce_tab_shell.dart';
import 'commerce_tab_shell_seeding.dart';

const String _appVersion = '8.0.0-dev.70';

/// The deterministic promo sandbox for the Studio workbench: the engine
/// computes `tier:`/`vat:` itself and this seam only sees `wasm:` rules, which
/// need the native runtime behind the port (known ZC-005 gap), so they are
/// reported as a typed failure rather than silently passing.
class _DemoSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async {
    if (source.startsWith('wasm:')) {
      return Err(
        AppFailure.unexpected(
          message:
              'wasm: rule needs the native runtime behind the sandbox port: $source',
        ),
      );
    }
    return Ok(inputs['subtotalMinor'] ?? 0);
  }
}

/// The shell state: the shared services, the [CartSession], the router bundle,
/// the X-Ray probe and the tab and route bodies. [CommerceTabShell] (in
/// `commerce_tab_shell.dart`) is the widget; this is the state behind it.
class CommerceTabShellState extends State<CommerceTabShell> {
  final ZfaContext _ctx = ZfaContext.root();
  late final MonetizationService _monetization =
      widget.monetization ??
      monetizationFrom(MonetizationService.demo(context: _ctx));
  late final _DemoSandbox _demoSandbox = _DemoSandbox();
  late final PromoEngine _promoEngine = PromoEngine(sandbox: _demoSandbox);

  /// Test seam: evaluates a promo rule through the deterministic demo sandbox
  /// directly — the `wasm:` arm reports a typed failure, any other arm passes
  /// the subtotal through — so both sandbox branches are exercised without
  /// driving the studio editor.
  Future<Result<int, AppFailure>> evaluateDemoRule(
    String source, {
    Map<String, int> inputs = const <String, int>{'subtotalMinor': 1000},
  }) => _demoSandbox.evaluate(source, inputs);

  final Map<String, int> _stock = <String, int>{
    for (final variant in FakeCatalog.variants())
      variant.variantId: variant.stock,
  };
  late final CartSession _cart = CartSession(
    monetization: _monetization,
    ctx: _ctx,
    journal: _walJournal,
  );
  CommerceScenarioState _scenario = CommerceScenarioState.happyPath;
  late Future<Result<List<StoreProduct>, AppFailure>> _catalogFuture =
      _loadCatalog();
  late final ZfaXray _probe;
  CommerceRouterBundle? _bundle;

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
  final List<ProfileTenant> _profileTenants = <ProfileTenant>[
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
  ];
  late final ProfileSwitchService _profiles =
      widget.profiles ??
      ProfileSwitchService(tenants: _tenants, profiles: _profileTenants);
  late final PermissionGateway _permissions = PermissionGateway(
    dialogs: widget.permissionDialogs,
    profiles: _profiles,
  );
  final Map<String, bool> _flags = <String, bool>{'checkout_v2': false};

  // Real storage and services: the bootstrap's sqlite-backed journal/outbox
  // when the app boots it, otherwise real in-memory implementations for the
  // standalone shell (tests). Nothing here is a hardcoded stub.
  ZfaMarketContext _market = FakeCatalog.marketContexts().first;
  late final ZuraffaBootstrap? _bootstrap = widget.bootstrap;
  late final ZfaClock _clock = ZfaSystemClock();
  late final ZfaWalJournal _walJournal =
      _bootstrap?.walJournal ?? ZfaWalJournal(InMemoryJournalStorage());
  late final ZfaOutboxStorage _outboxStorage =
      _bootstrap?.outboxStorage ?? InMemoryOutboxStorage();
  late final ZfaConnectivityService _connectivity = ZfaConnectivityService();
  late final AppVersionGateService _versionGate =
      widget.versionGate ??
      AppVersionGateService(market: _market, currentVersion: _appVersion);
  late final CircuitBreakerMiddleware<Object?, Object?> _breaker =
      widget.breaker ??
      CircuitBreakerMiddleware(clock: _clock, channel: 'commerce-dashboard');
  late final ZfaFlightRecorder _flightRecorder = ZfaFlightRecorder(
    clock: _clock,
    maxEntries: 200,
    maxBytes: 256 * 1024,
  );
  late final String _bootId = DateTime.now().toUtc().toIso8601String();

  // Live counters, refreshed from the real journal/outbox before each snapshot
  // (see _refreshCounters) — never hardcoded. Default 0 so a read before the
  // first refresh cannot throw LateInitializationError.
  int _walPending = 0;
  int _outboxPending = 0;

  late final DashboardService _dashboard = DashboardService(
    trackedFlags: _flags.keys.toList(),
    flagEnabled: (flag) => _flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      _flags[flag] = enabled;
      return Ok<bool, AppFailure>(enabled);
    },
    versionGate: () => _gateLabel(),
    breakerState: () => _breakerLabel(),
    connectivity: () => _connectivityLabel(),
    walPending: () => _walPending,
    outboxPending: () => _outboxPending,
  );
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
  final FilePickPort _galleryPicker = const DemoGalleryPicker();
  late final SupportChat _supportChat = SupportChat(
    messages: InMemoryZfaStore<SupportMessage>(
      store: _tenantRoot,
      descriptor: SupportMessage.descriptor,
    ),
  );
  bool _plusActive = false;
  late ShellSeeder _seeder;

  @override
  void initState() {
    super.initState();
    _router; // creates the bundle, the delegate and the chrome controller
    _bindProbe();
    _flightRecorder.recordBootMilestone('commerce_example_boot');
    _flightRecorder.recordMarketContext(_market);
    _flightRecorder.recordConnectivity(_connectivity.current);
    unawaited(_refreshCounters());
    _seeder = ShellSeeder(center: _notificationCenter, toolCalls: _toolCalls);
    // Seed after the first frame so the router-owned context (_uiContext) is
    // available for the feedback snackbars; seeding in initState would run
    // before MaterialApp.router exists below CommerceTabShell.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_seeder.seed(_uiContext ?? context)),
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

  ZfaRouterDelegate get _delegate => _router.delegate;

  void _bindProbe() {
    _probe = ZfaXray()..attach(routeStack: _routes, tree: _tree, store: _store);
    _router.delegate.addListener(() {
      _probe.attach(routeStack: _routes, tree: _tree, store: _store);
    });
  }

  @override
  void dispose() {
    _bundle?.dispose();
    _probe.dispose();
    // Only the instance this shell created is ours to close; an injected
    // service stays owned by its caller.
    if (widget.profiles == null) _profiles.dispose(_ctx);
    super.dispose();
  }

  List<String> get _routes => <String>[commerceTabs[_delegate.currentTab].path];
  String get _tree =>
      'CommerceTabShell/${commerceTabs[_delegate.currentTab].label}';
  Map<String, Object?> get _store => <String, Object?>{
    'StoreProduct': FakeCatalog.products().length,
  };

  String get _currency =>
      ZfaMarketScope.maybeOf(context)?.currencyCode ?? 'USD';

  /// The locale of the active market, English for an unsupported language.
  ZcLocale get _locale => ZcMessages.forLanguageTag(
    ZfaMarketScope.maybeOf(context)?.languageTag ?? 'en-US',
  );

  Future<Result<List<StoreProduct>, AppFailure>> _loadCatalog() =>
      ScenarioDriver(state: _scenario, now: DateTime.now).catalog();

  void _selectScenario(CommerceScenarioState state) {
    setState(() {
      _scenario = state;
      _catalogFuture = _loadCatalog();
    });
  }

  String _marketPrice(StoreProduct product) {
    final minor = FakeCatalog.priceMinorByCurrency[_currency];
    if (minor == null) {
      final variant = FakeCatalog.variants().firstWhere(
        (candidate) => candidate.sku == product.sku,
      );
      return formatMoney(variant.price);
    }
    return formatMoney(ZfaMoney(amountMinor: minor, currencyCode: _currency));
  }

  /// Adds [product] to the cart session and rebuilds the cart/catalog views.
  void _addToCart(StoreProduct product) {
    _cart.add(product, _currency);
    setState(() {});
  }

  Future<void> _refreshPlus() async {
    final status = await _monetization.plusStatus(_ctx);
    if (!mounted) return;
    // A store failure keeps the last known membership instead of downgrading
    // a paying member to "not subscribed".
    setState(() => _plusActive = status.valueOrNull ?? _plusActive);
  }

  /// Reads the pending WAL records and outbox entries from the real storage.
  /// Returns false, leaving the last-known counters untouched, when either read
  /// fails, so a transient sqlite/disk error can't wedge the live counters.
  Future<bool> _refreshCounters() async {
    try {
      final walPending = (await _walJournal.readUncommitted()).length;
      final outboxPending = (await _outboxStorage.readPending()).length;
      _walPending = walPending;
      _outboxPending = outboxPending;
      return true;
    } catch (_) {
      return false;
    }
  }

  String _gateLabel() => switch (_versionGate.status) {
    AppVersionStatus.supported => 'allowed',
    AppVersionStatus.softUpgradeAvailable => 'updateRequired',
    AppVersionStatus.forceUpgradeRequired => 'blocked',
    AppVersionStatus.regionalMaintenance => 'blocked',
  };

  String _breakerLabel() => switch (_breaker.state) {
    ZfaCircuitState.closed => 'closed',
    ZfaCircuitState.open => 'open',
    ZfaCircuitState.halfOpen => 'halfOpen',
  };

  String _connectivityLabel() =>
      _connectivity.current.isOnline ? 'online' : 'offline';

  /// One-tap diagnostic export: freezes the recorder's ring into a PII-safe
  /// incident bundle and shows its canonical `.zfa.trace.json` artifact.
  Future<void> _exportDiagnosticBundle() async {
    final bundle = _flightRecorder.export(
      appVersion: _appVersion,
      bootId: _bootId,
    );
    if (!mounted) return;
    await showDialog<void>(
      context: _uiContext ?? context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ZfaFlightRecorder diagnostic bundle'),
        content: SingleChildScrollView(
          child: SelectableText(bundle.toTraceJson()),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _scan() async {
    final result = await _permissions.ensure('camera');
    if (!mounted) return;
    ScaffoldMessenger.of(_uiContext ?? context).showSnackBar(
      SnackBar(
        content: Text(result.valueOrNull ?? result.errorOrNull!.message),
      ),
    );
  }

  Future<void> _buyGiftCard() async {
    final redeemed = await _monetization.redeemGiftCard(
      MonetizationService.giftCardProductId,
      context: _ctx,
    );
    if (!mounted) return;
    final failure = redeemed.errorOrNull;
    final credit = redeemed.valueOrNull;
    ScaffoldMessenger.of(_uiContext ?? context).showSnackBar(
      SnackBar(
        content: Text(
          failure?.message ??
              'Credited ${credit!.creditedMinor}${credit.replayed ? ' (replay)' : ''}',
        ),
      ),
    );
    setState(() {});
  }

  Future<void> _subscribePlus() async {
    await _monetization.subscribeZuraffaPlus(_ctx);
    await _refreshPlus();
  }

  /// Drives the cart checkout and reports its typed failure through the
  /// router-owned snackbar context.
  Future<void> _beginCheckout() async {
    final context = _uiContext ?? this.context;
    if (_cart.checkoutRunning) return;
    final future = _cart.beginCheckout(_currency, context);
    setState(() {});
    await future;
    if (!mounted) return;
    final failure = _cart.lastFailure;
    if (failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
    setState(() {});
  }

  /// The localized tab labels for [context]'s market — the chrome's
  /// `AppBar` title / `NavigationBar` labels (made reactive to the market so
  /// the chrome updates on a market switch).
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
      'Tools',
      'Studio',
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
        return SupportChatView(
          chat: _supportChat,
          threadId: 'thread-1',
          initialMessages: <SupportMessage>[_welcomeSupport],
        );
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

  /// Builds the tab body for [tabId] on a router-owned [context].
  Widget buildTabContent(BuildContext context, String tabId) {
    // Remember a router-owned context (under MaterialApp.router) for State-level
    // feedback; the first tab stays mounted (the shell uses an IndexedStack).
    _uiContext ??= context;
    if (tabId == 'home') {
      return HomeView(
        catalogFuture: _catalogFuture,
        priceFor: _marketPrice,
        onAdd: _addToCart,
        onOpenProduct: _pushProduct,
      );
    }
    if (tabId == 'search') {
      return SearchView(products: FakeCatalog.products());
    }
    if (tabId == 'cart') {
      return CartView(
        lines: _cart.lines,
        total: _cart.total(_currency),
        lineLabel: (line) => _cart.lineLabel(line, _currency),
        checkout: _cart.checkout,
        checkoutRunning: _cart.checkoutRunning,
        lastGiftCard: _cart.lastGiftCard,
        vipUnlocked: _cart.vipUnlocked,
        orders: _cart.orders,
        claims: _cart.claims,
        redeemGiftCard: _cart.redeemGiftCard,
        applyVipPromo: _cart.applyVipPromo,
        onDecrement: (key) {
          _cart.decrement(key);
          setState(() {});
        },
        onBeginCheckout: _beginCheckout,
        onCancelCheckout: () async {
          await _cart.cancelCheckout();
          if (mounted) setState(() {});
        },
        onReturnClaim: () {
          _cart.returnClaim();
          setState(() {});
        },
        onChangedRedeemGiftCard: (value) {
          _cart.redeemGiftCard = value;
          setState(() {});
        },
        onChangedApplyVipPromo: (value) {
          _cart.applyVipPromo = value;
          setState(() {});
        },
        emptyCartText: ZcMessages.of(_locale, ZcMessage.emptyCart),
        beginCheckoutText: ZcMessages.of(_locale, ZcMessage.beginCheckout),
      );
    }
    if (tabId == 'dashboard') {
      return Column(
        children: <Widget>[
          Expanded(
            child: DashboardView(
              dashboard: _dashboard,
              inspector: _inspector,
              scenario: _scenario,
              onScenarioChanged: _selectScenario,
              stock: _stock,
              onRestock: (key) =>
                  setState(() => _stock[key] = (_stock[key] ?? 0) + 1),
              onRefresh: _refreshCounters,
              onExportDiagnosticBundle: _exportDiagnosticBundle,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: GalleryUploadView(
              service: GalleryService(
                bucket: _galleryBucket,
                picker: _galleryPicker,
                tenantId: _tenants.activeTenantId,
              ),
            ),
          ),
        ],
      );
    }
    if (tabId == 'tools') {
      return const ToolsView();
    }
    if (tabId == 'studio') {
      return StudioView(promoEngine: _promoEngine);
    }
    // The Account tab is the last destination.
    final market = ZfaMarketScope.maybeOf(context);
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
    return AccountView(
      session: _session,
      tenants: _tenants,
      profiles: _profiles,
      availableProfiles: _profileTenants,
      onSignInChanged: () => setState(() {}),
      onProfileChanged: () => setState(() {}),
      onScanPressed: _scan,
      onBuyGiftCard: _buyGiftCard,
      giftBalanceText:
          'Balance ${_monetization.balanceMinor(_ctx).valueOrNull ?? 0}'
          ' minor units',
      plusActive: _plusActive,
      onSubscribePressed: _subscribePlus,
      market: market,
      markets: markets,
      onMarketChanged: widget.onMarketChanged ?? (ZfaMarketContext _) {},
    );
  }

  static final SupportMessage _welcomeSupport = SupportMessage.fromTrusted(
    threadId: 'thread-1',
    messageId: 'welcome',
    sender: 'support',
    body: 'Hi! How can we help with your order?',
    sentAt: DateTime.utc(2026, 12, 17, 12),
    reactions: <String>[],
  );

  @override
  Widget build(BuildContext context) {
    final scopeMarket = ZfaMarketScope.maybeOf(context);
    if (scopeMarket != null && scopeMarket != _market) {
      _market = scopeMarket;
      _versionGate.market = scopeMarket;
      _flightRecorder.recordMarketContext(scopeMarket);
    }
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
