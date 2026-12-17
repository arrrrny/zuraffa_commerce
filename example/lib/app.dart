import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ui.dart';

import 'src/domain/domain.dart';
import 'src/presentation/money_format.dart';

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

  @override
  Widget build(BuildContext context) => ZuraffaAppRunner(
    bootstrap: ZuraffaCommerceExampleApp.boot,
    builder: (context, bootstrap) => ZfaMarketScope(
      market: _market,
      child: MaterialApp(
        title: 'zuraffa_commerce_example',
        home: CommerceTabShell(
          onMarketChanged: (market) => setState(() => _market = market),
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
  CommerceScenarioState _scenario = CommerceScenarioState.happyPath;
  late Future<Result<List<StoreProduct>, AppFailure>> _catalogFuture =
      _loadCatalog();
  late final ZfaXray _probe;

  @override
  void initState() {
    super.initState();
    _probe = ZfaXray()..attach(routeStack: _routes, tree: _tree, store: _store);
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
    final variant = FakeCatalog.variants().firstWhere(
      (candidate) => candidate.sku == product.sku,
    );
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
    return minor == null
        ? product.category
        : formatMoney(ZfaMoney(amountMinor: minor, currencyCode: code));
  }

  int get _totalMinor => _lines.fold(
    0,
    (sum, line) => sum + line.unitPrice.amountMinor * line.quantity,
  );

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
            Ok<List<StoreProduct>, AppFailure>(:final value) =>
              value.isEmpty
                  ? const Center(child: Text('No products in this scenario'))
                  : ListView(
                      children: <Widget>[
                        for (final product in value)
                          ListTile(
                            key: ValueKey<String>('product-${product.sku}'),
                            title: Text(product.title),
                            subtitle: Text(
                              '${product.brand} · ${_marketPrice(product)}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.add_shopping_cart),
                              onPressed: () => _addToCart(product),
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    ProductDetailScreen(product: product),
                              ),
                            ),
                          ),
                      ],
                    ),
            Err<List<StoreProduct>, AppFailure>(:final failure) => Center(
              child: Text(failure.message),
            ),
          };
        },
      );
    }
    if (_index == 3) {
      return Center(
        child: DropdownButton<CommerceScenarioState>(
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
      final currency = _lines.isEmpty
          ? 'USD'
          : _lines.first.unitPrice.currencyCode;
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
                          trailing: Text(
                            '${line.unitPrice.amountMinor * line.quantity} '
                            '${line.unitPrice.currencyCode}',
                          ),
                          onTap: () => setState(
                            () => _lines.removeWhere(
                              (candidate) =>
                                  candidate.variantKey == line.variantKey,
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Total: $_totalMinor $currency'),
          ),
        ],
      );
    }
    if (_index == 4) {
      final market = ZfaMarketScope.maybeOf(context);
      return Center(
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
      );
    }
    return Center(child: Text('${_tabs[_index].label} tab'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_tabs[_index].label)),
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
  const ProductDetailScreen({super.key, required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final code = ZfaMarketScope.maybeOf(context)?.currencyCode ?? 'USD';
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
              subtitle: Text(
                formatMoney(
                  ZfaMoney(
                    amountMinor:
                        FakeCatalog.priceMinorByCurrency[code] ??
                        variant.price.amountMinor,
                    currencyCode: code,
                  ),
                ),
              ),
              trailing: variant.stock > 0
                  ? IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () {},
                    )
                  : const Chip(label: Text('Out of stock')),
            ),
        ],
      ),
    );
  }
}
