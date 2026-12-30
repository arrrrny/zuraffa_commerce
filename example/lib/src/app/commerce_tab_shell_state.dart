import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/ui.dart';

import '../application/agent/inspector.dart';
import '../application/cart/cart_session.dart';
import '../application/checkout/monetization.dart';
import '../application/identity/profile_switch_service.dart';
import '../application/identity/session_service.dart';
import '../application/media/gallery_service.dart';
import '../application/media/return_photo_service.dart' show FilePickPort;
import '../application/operations/dashboard_service.dart';
import '../application/pricing/promo_engine.dart';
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

/// The shell state: the shared services, the [CartSession], the X-Ray probe and
/// the tab dispatch. [CommerceTabShell] (in `commerce_tab_shell.dart`) is the
/// widget; this is the state behind it.
class CommerceTabShellState extends State<CommerceTabShell> {
  int _index = 0;
  final ZfaContext _ctx = ZfaContext.root();
  late final MonetizationService _monetization = widget.monetization ??
      monetizationFrom(MonetizationService.demo(context: _ctx));

  /// The deterministic promo sandbox for the Studio workbench: the engine
  /// computes `tier:`/`vat:` itself and this seam only sees `wasm:` rules, which
  /// need the native runtime behind the port (known ZC-005 gap), so they are
  /// reported as a typed failure rather than silently passing.
  late final PromoEngine _promoEngine = PromoEngine(sandbox: _DemoSandbox());
  final Map<String, int> _stock = <String, int>{
    for (final variant in FakeCatalog.variants())
      variant.variantId: variant.stock,
  };
  late final CartSession _cart = CartSession(
    monetization: _monetization,
    ctx: _ctx,
  );
  CommerceScenarioState _scenario = CommerceScenarioState.happyPath;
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
    _probe = ZfaXray()..attach(routeStack: _routes, tree: _tree, store: _store);
    _seeder = ShellSeeder(
      center: _notificationCenter,
      toolCalls: _toolCalls,
      context: context,
    );
    unawaited(_seeder.seed());
    _refreshPlus();
  }

  @override
  void dispose() {
    _probe.dispose();
    // Only the instance this shell created is ours to close; an injected
    // service stays owned by its caller.
    if (widget.profiles == null) _profiles.dispose(_ctx);
    super.dispose();
  }

  List<String> get _routes => <String>['/${CommerceTabShell.tabs[_index].label.toLowerCase()}'];
  String get _tree => 'CommerceTabShell/${CommerceTabShell.tabs[_index].label}';
  Map<String, Object?> get _store => <String, Object?>{
    'StoreProduct': FakeCatalog.products().length,
  };

  String get _currency =>
      ZfaMarketScope.maybeOf(context)?.currencyCode ?? 'USD';

  /// The locale of the active market, English for an unsupported language.
  ZcLocale get _locale => ZcMessages.forLanguageTag(
    ZfaMarketScope.maybeOf(context)?.languageTag ?? 'en-US',
  );

  /// The tab labels in the active locale, in tab order.
  List<String> get _tabLabels => <String>[
    ZcMessages.of(_locale, ZcMessage.home),
    ZcMessages.of(_locale, ZcMessage.search),
    ZcMessages.of(_locale, ZcMessage.cart),
    ZcMessages.of(_locale, ZcMessage.dashboard),
    ZcMessages.of(_locale, ZcMessage.account),
    'Tools',
    'Studio',
  ];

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

  Future<void> _scan() async {
    final result = await _permissions.ensure('camera');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.valueOrNull ?? result.errorOrNull!.message)),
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
    ScaffoldMessenger.of(context).showSnackBar(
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

  void _selectTab(int index) {
    setState(() {
      _index = index;
      _probe.attach(routeStack: _routes, tree: _tree, store: _store);
    });
  }

  /// Selects [index] from a digit shortcut unless an editable field owns the
  /// focus: a plain digit is text there, so the shell does not switch tabs
  /// while the shopper types.
  void _selectTabFromShortcut(int index) {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext?.findAncestorWidgetOfExactType<EditableText>() != null) {
      return;
    }
    _selectTab(index);
  }

  Widget _body() {
    switch (_index) {
      case 0:
        return HomeView(
          catalogFuture: _catalogFuture,
          priceFor: _marketPrice,
          onAdd: _addToCart,
          onOpenProduct: (product) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProductDetailScreen(
                product: product,
                onAdd: _addToCart,
              ),
            ),
          ),
        );
      case 1:
        return SearchView(products: FakeCatalog.products());
      case 2:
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
          onBeginCheckout: () async {
            if (_cart.checkoutRunning) return;
            final future = _cart.beginCheckout(_currency, context);
            setState(() {});
            await future;
            if (!mounted) return;
            final failure = _cart.lastFailure;
            if (failure != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(failure.message)),
              );
            }
            setState(() {});
          },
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
      case 3:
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
      case 5:
        return const ToolsView();
      case 6:
        return StudioView(promoEngine: _promoEngine);
      default:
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
          market: ZfaMarketScope.maybeOf(context),
          markets: FakeCatalog.marketContexts(),
          onMarketChanged:
              widget.onMarketChanged ?? (ZfaMarketContext _) {},
        );
    }
  }

  @override
  Widget build(BuildContext context) => CommerceTabShell.buildShell(this, context);

  List<String> get tabLabels => _tabLabels;
  int get index => _index;
  Widget get body => _body();
  void selectTab(int index) => _selectTab(index);
  void selectTabFromShortcut(int index) => _selectTabFromShortcut(index);

  static final SupportMessage _welcomeSupport = SupportMessage.fromTrusted(
    threadId: 'thread-1',
    messageId: 'welcome',
    sender: 'support',
    body: 'Hi! How can we help with your order?',
    sentAt: DateTime.utc(2026, 12, 17, 12),
    reactions: <String>[],
  );

  /// The app bar actions (notifications + support chat), built here so the
  /// widget's chrome stays a thin composition over the state.
  List<Widget> appBarActions(BuildContext context) => <Widget>[
    IconButton(
      icon: const Icon(Icons.notifications),
      tooltip: 'Notifications',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => NotificationCenterScreen(
            center: _notificationCenter,
            onOpen: (location) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NotificationTargetScreen(
                  location: location,
                  products: FakeCatalog.products(),
                  onAdd: _addToCart,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    IconButton(
      icon: const Icon(Icons.support_agent),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SupportChatView(
            chat: _supportChat,
            threadId: 'thread-1',
            initialMessages: <SupportMessage>[_welcomeSupport],
          ),
        ),
      ),
    ),
  ];
}
