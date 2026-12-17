import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

/// The application composition root.
class ZuraffaCommerceExampleApp extends StatelessWidget {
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
  Widget build(BuildContext context) => ZuraffaAppRunner(
    bootstrap: boot,
    builder: (context, bootstrap) => MaterialApp(
      title: 'zuraffa_commerce_example',
      home: const CommerceTabShell(),
    ),
  );
}

/// The five-tab commerce shell: Home, Search, Cart, Dashboard, Account.
class CommerceTabShell extends StatefulWidget {
  const CommerceTabShell({super.key});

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_tabs[_index].label)),
    body: Center(child: Text('${_tabs[_index].label} tab')),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: <Widget>[
        for (final tab in _tabs)
          NavigationDestination(icon: Icon(tab.icon), label: tab.label),
      ],
    ),
  );
}
