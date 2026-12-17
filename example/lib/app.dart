import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';

import 'src/infrastructure/vendure/fake_catalog.dart';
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

  Widget _body() {
    if (_index == 0) {
      // Direct seeded read for now; the catalog use cases are tracked in
      // zuraffa_codegen#947 (the application layer cannot be generated yet).
      return ListView(
        children: <Widget>[
          for (final product in FakeCatalog.products())
            ListTile(
              title: Text(product.title),
              subtitle: Text('${product.brand} · ${product.category}'),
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
