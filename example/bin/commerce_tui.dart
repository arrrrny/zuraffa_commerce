// commerce_tui.dart — the interactive zuraffa_tui admin console (#105 Part B,
// #138: catalog/cart surfaces + durable sqlite wiring + headless example/test/tui
// coverage).
//
// Launches a real interactive TUI dashboard (orders, catalog products, cart
// lines, live WAL/outbox depths, live feature flags) bound to the commerce
// kernel's real stores, and dispatches an explicit command (or `--cli`) to the
// headless CLI sharing the same ConsoleCommands; a bare launch starts the
// interactive TUI. The entrypoint is pure Dart VM-safe — it reads the live
// services directly, with no Flutter-coupled aggregator import — so
// `dart run bin/commerce_tui.dart` works on the VM and is driven headless by
// example/test/tui/ and example/test/bin/.
import 'dart:async';
import 'dart:io';

import 'package:nocterm_plus/nocterm.dart' as nocterm;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tui/zuraffa_tui.dart';

import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

const List<String> _trackedFlags = <String>['checkout_v2', 'new_dashboard'];

const List<ZfaFeatureFlag> _defaultFlags = <ZfaFeatureFlag>[
  ZfaFeatureFlag(key: 'checkout_v2'),
  ZfaFeatureFlag(key: 'new_dashboard'),
];

/// The FeatureFlagService market for the entrypoint, built from pure
/// `zuraffa_core` so the VM entrypoint never pulls the Flutter-coupled
/// commerce umbrella (which reaches `dart:ui` via `zuraffa_intents`). Identical
/// to the fake catalog's first market (USD/en-US).
ZfaMarketContext get _entrypointMarket => ZfaMarketContext(
  languageTag: 'en-US',
  countryCode: 'US',
  timeZoneId: 'America/New_York',
  currencyCode: 'USD',
  isRtl: false,
);

/// The live dashboard session: the real commerce kernel plus the dashboard's
/// services, with synchronous caches the screen renders and an async refresh.
final class CommerceTuiSession {
  CommerceTuiSession({
    required this.bootstrap,
    required this.orders,
    required this.catalog,
    required this.cartLines,
    required this.flags,
    List<ZfaFeatureFlag>? initialFlags,
  }) : _applied = <ZfaFeatureFlag>[...(initialFlags ?? _defaultFlags)],
       _wal = 0,
       _outbox = 0 {
    commands = ConsoleCommands(
      orders: orders,
      flagEnabled: (flag) => flags.boolFlag(flag),
      setFlag: (flag, enabled) {
        _applyOne(flag, enabled);
        return Future<Result<bool, AppFailure>>.value(Ok(enabled));
      },
      queueDepths: () async => (
        wal: (await bootstrap.walJournal.readUncommitted()).length,
        outbox: (await bootstrap.outboxStorage.readPending()).length,
      ),
    );
    flags.applySnapshot(_applied);
  }

  final ZuraffaBootstrap bootstrap;
  final InMemoryZfaStore<Order> orders;
  final InMemoryZfaStore<StoreProduct> catalog;
  final InMemoryZfaStore<CartLine> cartLines;
  final FeatureFlagService flags;
  late final ConsoleCommands commands;

  /// The flag keys the dashboard renders; their values live in [flags].
  List<String> get trackedFlags => _trackedFlags;

  List<ZfaFeatureFlag> _applied;
  int _wal;
  int _outbox;
  List<Map<String, Object?>> _orders = const <Map<String, Object?>>[];
  List<Map<String, Object?>> _catalog = const <Map<String, Object?>>[];
  List<Map<String, Object?>> _cartLines = const <Map<String, Object?>>[];

  /// Orders as wire maps, cached by [refresh].
  List<Map<String, Object?>> get ordersWire =>
      List<Map<String, Object?>>.unmodifiable(_orders);

  /// Catalog products as wire maps, cached by [refresh] (#138).
  List<Map<String, Object?>> get catalogWire =>
      List<Map<String, Object?>>.unmodifiable(_catalog);

  /// Cart lines as wire maps, cached by [refresh] (#138).
  List<Map<String, Object?>> get cartWire =>
      List<Map<String, Object?>>.unmodifiable(_cartLines);

  /// Live WAL depth, cached by [refresh].
  int walDepth() => _wal;

  /// Live outbox depth, cached by [refresh].
  int outboxDepth() => _outbox;

  /// Re-reads orders, catalog, cart lines and both queue depths from the real
  /// stores.
  Future<void> refresh() async {
    final ordersResult = await orders.readAll();
    _orders = switch (ordersResult) {
      Ok(:final value) =>
        value.map((order) => order.toWire()).toList(growable: false),
      Err() => <Map<String, Object?>>[],
    };
    final catalogResult = await catalog.readAll();
    _catalog = switch (catalogResult) {
      Ok(:final value) =>
        value.map((product) => product.toWire()).toList(growable: false),
      Err() => <Map<String, Object?>>[],
    };
    final cartResult = await cartLines.readAll();
    _cartLines = switch (cartResult) {
      Ok(:final value) =>
        value.map((line) => line.toWire()).toList(growable: false),
      Err() => <Map<String, Object?>>[],
    };
    _wal = (await bootstrap.walJournal.readUncommitted()).length;
    _outbox = (await bootstrap.outboxStorage.readPending()).length;
  }

  /// Flips [flag] through the live FeatureFlagService; returns the new value.
  bool toggleFlag(String flag) => _applyOne(flag, !flags.boolFlag(flag));

  /// Sets [flag] to [enabled] through the live FeatureFlagService.
  bool _applyOne(String flag, bool enabled) {
    _applied = <ZfaFeatureFlag>[
      for (final entry in _applied)
        entry.key == flag
            ? ZfaFeatureFlag(
                key: entry.key,
                type: ZfaFeatureFlagType.boolean,
                boolValue: enabled,
              )
            : entry,
    ];
    flags.applySnapshot(_applied);
    return flags.boolFlag(flag);
  }

  /// Seeds demo orders, catalog products and cart lines (including `o-seed-1`)
  /// and refreshes the caches.
  Future<void> seedDemoData() async {
    for (final order in _demoOrders()) {
      await orders.upsert(order);
    }
    for (final product in StoreProductMockData.list(count: 6)) {
      await catalog.upsert(product);
    }
    for (final line in CartLineMockData.list(count: 6)) {
      await cartLines.upsert(line);
    }
    await refresh();
  }

  /// Enqueues one real outbox entry and refreshes, so queue depths go live.
  Future<void> seedOutboxEntry() async {
    await bootstrap.outboxStorage.enqueue(
      ZfaOutboxEntry(
        entryId: 'seed-outbox-${DateTime.now().microsecondsSinceEpoch}',
        entityType: 'Order',
        entityKeyWire: <String, Object?>{'orderId': 'o-seed-1'},
        requestId: 'seed-request',
        patchWire: const <String, Object?>{'status': 'placed'},
        createdAtMillis: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await refresh();
  }

  Future<void> dispose() async {
    await bootstrap.dispose();
  }

  static List<Order> _demoOrders() => <Order>[
    Order.fromTrusted(
      orderId: 'o-seed-1',
      checkoutId: 'co-seed-1',
      status: 'placed',
      placedAt: DateTime.utc(2026, 12, 1),
      total: const ZfaMoney(amountMinor: 2500, currencyCode: 'USD'),
    ),
    Order.fromTrusted(
      orderId: 'o-seed-2',
      checkoutId: 'co-seed-2',
      status: 'pending',
      placedAt: DateTime.utc(2026, 12, 2),
      total: const ZfaMoney(amountMinor: 999, currencyCode: 'USD'),
    ),
    Order.fromTrusted(
      orderId: 'o-seed-3',
      checkoutId: 'co-seed-3',
      status: 'shipped',
      placedAt: DateTime.utc(2026, 12, 3),
      total: const ZfaMoney(amountMinor: 5000, currencyCode: 'USD'),
    ),
  ];
}

/// Boots the real commerce kernel with [persistence] (default: SQLite, i.e. the
/// real `SqliteDurableStorage`), wires the live FeatureFlagService +
/// DashboardService + ConsoleCommands, seeds demo data when [seed], and optionally
/// points the sqlite file at [sqliteDatabasePath].
Future<CommerceTuiSession> composeCommerceTui({
  ZfaPersistenceDescriptor? persistence,
  bool seed = true,
  String sqliteDatabasePath = 'zuraffa_durable.db',
}) async {
  final booted = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[
      Order.descriptor,
      StoreProduct.descriptor,
      CartLine.descriptor,
    ],
    modules: const <ZfaModule>[],
    persistence: persistence ?? const SqlitePersistenceDescriptor(),
    sqliteDatabasePath: sqliteDatabasePath,
  );
  final bootstrap = booted.valueOrNull;
  if (bootstrap == null) {
    throw StateError(
      'commerce TUI composition failed to boot: '
      '${booted.errorOrNull}',
    );
  }
  final store = bootstrap.container.requireStore();
  final orders = InMemoryZfaStore<Order>(
    store: store,
    descriptor: Order.descriptor,
  );
  final catalog = InMemoryZfaStore<StoreProduct>(
    store: store,
    descriptor: StoreProduct.descriptor,
  );
  final cartLines = InMemoryZfaStore<CartLine>(
    store: store,
    descriptor: CartLine.descriptor,
  );
  bootstrap.container
    ..registerStoreAdapter(orders)
    ..registerStoreAdapter(catalog)
    ..registerStoreAdapter(cartLines);
  final flags = FeatureFlagService(
    market: _entrypointMarket,
    appVersion: '8.0.0-dev.72',
    defaults: _defaultFlags,
  );
  final session = CommerceTuiSession(
    bootstrap: bootstrap,
    orders: orders,
    catalog: catalog,
    cartLines: cartLines,
    flags: flags,
    initialFlags: _defaultFlags,
  );
  if (seed) {
    await session.seedDemoData();
  } else {
    await session.refresh();
  }
  return session;
}

// --- the dashboard screen ---------------------------------------------------

/// The interactive dashboard root; holds the session, delegates rendering and
/// keys to [CommerceDashboardState], and owns the graceful-exit seam ([onExit])
/// the headless tests drive (`q` without a real TTY).
final class CommerceDashboardScreen extends StatefulScreen {
  CommerceDashboardScreen(this.session, {this.onExit});

  final CommerceTuiSession session;
  final void Function()? onExit;

  @override
  CommerceDashboardState createState() =>
      CommerceDashboardState(session, onExit);
}

/// The dashboard state: order/flag selection, a live refresh ticker, and the
/// panels. Mirrors the zuraffa_tui example's screen/state split.
final class CommerceDashboardState
    extends TuiScreenState<CommerceDashboardScreen> {
  CommerceDashboardState(this.session, this.onExit);

  final CommerceTuiSession session;
  final void Function()? onExit;
  var _selectedOrder = 0;
  final int _selectedFlag = 0;
  Timer? _ticker;
  late final KeyMap _keys = _buildKeys();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 2), (_) => _refresh());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    await session.refresh();
    if (mounted) setState(() {});
  }

  KeyMap _buildKeys() => KeyMap()
    ..bind(KeyScope.app, 'q', 'app.quit')
    ..bind(KeyScope.board, 'j', 'order.next')
    ..bind(KeyScope.board, 'k', 'order.prev')
    ..bind(KeyScope.board, 'f', 'flag.toggle')
    ..bind(KeyScope.board, 'r', 'refresh')
    ..pushScope(KeyScope.app)
    ..pushScope(KeyScope.board);

  String? _keyName(nocterm.KeyboardEvent event) {
    final key = event.logicalKey;
    if (key == nocterm.LogicalKey.enter) return 'enter';
    if (key == nocterm.LogicalKey.escape) return 'escape';
    if (key == nocterm.LogicalKey.arrowUp) return 'k';
    if (key == nocterm.LogicalKey.arrowDown) return 'j';
    final character = event.character;
    if (character == null || character.isEmpty) return null;
    return character;
  }

  void _dispatch(String action) {
    final orders = session.ordersWire;
    final flags = session.trackedFlags;
    switch (action) {
      case 'order.next':
        if (orders.isNotEmpty) {
          setState(() => _selectedOrder = (_selectedOrder + 1) % orders.length);
        }
      case 'order.prev':
        if (orders.isNotEmpty) {
          setState(
            () => _selectedOrder =
                (_selectedOrder - 1 + orders.length) % orders.length,
          );
        }
      case 'flag.toggle':
        if (flags.isNotEmpty) {
          session.toggleFlag(flags[_selectedFlag.clamp(0, flags.length - 1)]);
          setState(() {});
        }
      case 'refresh':
        // Rebuild from the current (already-refreshed) cache now, and refresh
        // the stores in the background so the depths stay live.
        setState(() {});
        _refresh();
      case 'app.quit':
        // Graceful exit: the injected handler when the headless tests supply
        // one, else the real terminal shutdown.
        (onExit ?? nocterm.shutdownApp)();
    }
  }

  @override
  nocterm.Component buildScreen(nocterm.BuildContext context) {
    final orders = session.ordersWire;
    final flags = session.trackedFlags;
    final selectedFlag = flags.isEmpty
        ? ''
        : flags[_selectedFlag.clamp(0, flags.length - 1)];
    return nocterm.Focusable(
      focused: true,
      onKeyEvent: (event) {
        final name = _keyName(event);
        if (name == null) return false;
        final dispatch = _keys.handle(name);
        if (dispatch == null) return _keys.pendingKeys.isNotEmpty;
        _dispatch(dispatch.action);
        return true;
      },
      child: nocterm.Column(
        children: <nocterm.Component>[
          _panel('ORDERS', _ordersBody(orders)),
          _panel('CATALOG', _catalogBody(session.catalogWire)),
          _panel('CART', _cartBody(session.cartWire)),
          _panel('QUEUES', _queuesBody()),
          _panel('FLAGS', _flagsBody(flags, selectedFlag)),
          _statusBar(orders, selectedFlag),
        ],
      ),
    );
  }

  nocterm.Component _panel(String title, nocterm.Component body) =>
      nocterm.Column(
        crossAxisAlignment: nocterm.CrossAxisAlignment.start,
        children: <nocterm.Component>[
          nocterm.Text(
            ' $title',
            style: const nocterm.TextStyle(fontWeight: nocterm.FontWeight.bold),
          ),
          body,
          const nocterm.Divider(),
        ],
      );

  nocterm.Component _ordersBody(List<Map<String, Object?>> orders) {
    if (orders.isEmpty) {
      return const nocterm.Text('  (no orders)', style: _muted);
    }
    return Table(
      headers: const <String>['', 'ORDER', 'STATUS', 'TOTAL'],
      rows: <List<String>>[
        for (var i = 0; i < orders.length; i++)
          <String>[
            i == _selectedOrder ? '›' : ' ',
            '${orders[i]['orderId']}',
            '${orders[i]['status']}',
            '${orders[i]['total']}',
          ],
      ],
      onRowClick: (row) => setState(() => _selectedOrder = row),
    );
  }

  /// Catalog products (#138) — the live catalog rows from the store.
  nocterm.Component _catalogBody(List<Map<String, Object?>> products) {
    if (products.isEmpty) {
      return const nocterm.Text('  (no catalog products)', style: _muted);
    }
    return Table(
      headers: const <String>['SKU', 'TITLE', 'PRICE'],
      rows: <List<String>>[
        for (final product in products)
          <String>[
            '${product['sku']}',
            '${product['title']}',
            '${product['price']}',
          ],
      ],
    );
  }

  /// Cart lines (#138) — the live cart-line rows from the store.
  nocterm.Component _cartBody(List<Map<String, Object?>> lines) {
    if (lines.isEmpty) {
      return const nocterm.Text('  (no cart lines)', style: _muted);
    }
    return Table(
      headers: const <String>['CART', 'VARIANT', 'QTY'],
      rows: <List<String>>[
        for (final line in lines)
          <String>[
            '${line['cartId']}',
            '${line['variantKey']}',
            '${line['quantity']}',
          ],
      ],
    );
  }

  nocterm.Component _queuesBody() => nocterm.Column(
    crossAxisAlignment: nocterm.CrossAxisAlignment.start,
    children: <nocterm.Component>[
      nocterm.Text(
        '  wal=${session.walDepth()}  outbox=${session.outboxDepth()}',
      ),
      nocterm.Text('  (live; refreshes every 2s and on r)', style: _muted),
    ],
  );

  nocterm.Component _flagsBody(List<String> flags, String selectedFlag) =>
      nocterm.Column(
        crossAxisAlignment: nocterm.CrossAxisAlignment.start,
        children: <nocterm.Component>[
          for (var i = 0; i < flags.length; i++)
            nocterm.Text(
              '${i == _selectedFlag ? '›' : ' '} '
              '${flags[i]}=${session.flags.boolFlag(flags[i])}',
              style: flags[i] == selectedFlag ? _bold : null,
            ),
        ],
      );

  nocterm.Component _statusBar(
    List<Map<String, Object?>> orders,
    String selectedFlag,
  ) {
    final orderId = orders.isEmpty
        ? '-'
        : orders[_selectedOrder.clamp(0, orders.length - 1)]['orderId'];
    // The zuraffa_tui status-bar widget (leading identity, trailing hints).
    return StatusBar(
      left: StatusItem(
        ' order: $orderId · flag: $selectedFlag='
        '${session.flags.boolFlag(selectedFlag)}',
      ),
      right: StatusItem(
        ' j/k order  f flag  r refresh  q quit',
        severity: TuiSeverity.info,
      ),
    );
  }

  static const _muted = nocterm.TextStyle(color: nocterm.Colors.grey);
  static const _bold = nocterm.TextStyle(fontWeight: nocterm.FontWeight.bold);
}

/// Builds the TUI app rooted at the dashboard screen for [session], with an
/// optional [onExit] seam the headless tests drive on `q`.
TuiApp buildDashboardApp(
  CommerceTuiSession session, {
  void Function()? onExit,
}) => TuiApp(
  home: CommerceDashboardScreen(session, onExit: onExit),
  onExitAtRoot: onExit ?? nocterm.shutdownApp,
);

/// Runs one console command headless, returning the process exit code
/// (0 success, 2 typed failure, 64 usage).
Future<int> runCli(
  List<String> args,
  ConsoleCommands commands,
  StringSink out, {
  StringSink? err,
}) async {
  final errors = err ?? out;
  switch (args) {
    case ['orders']:
      final listed = await commands.listOrders();
      switch (listed) {
        case Ok(:final value):
          value.forEach(out.writeln);
          return 0;
        case Err(:final failure):
          errors.writeln(failure.message);
          return 2;
      }
    case ['flags', 'toggle', final flag]:
      final toggled = await commands.toggleFlag(flag);
      switch (toggled) {
        case Ok(:final value):
          out.writeln('$flag=$value');
          return 0;
        case Err(:final failure):
          errors.writeln(failure.message);
          return 2;
      }
    case ['queues']:
      final depths = await commands.inspectQueues();
      switch (depths) {
        case Ok(:final value):
          out.writeln('wal=${value.wal} outbox=${value.outbox}');
          return 0;
        case Err(:final failure):
          errors.writeln(failure.message);
          return 2;
      }
    default:
      errors.writeln(
        'usage: commerce_tui [--cli] (orders | flags toggle <flag> | queues)',
      );
      return 64;
  }
}

/// Whether [args] select the headless CLI: any explicit argument is a CLI
/// invocation (a command, `--help`, or `--cli`); a bare launch with no
/// arguments starts the interactive TUI.
bool _isCliInvocation(List<String> args) => args.isNotEmpty;

/// Boots the session and runs the interactive TUI, or a CLI command headless.
///
/// The CLI runs the pure-Dart in-memory composition with no demo seed (the
/// pre-change VM behavior: `queues` reports `wal=0 outbox=0`); the TUI uses the
/// default SQLite + seeded composition.
Future<void> main(List<String> args) async {
  final cli = _isCliInvocation(args);
  final session = await composeCommerceTui(
    persistence: cli ? const ZfaPersistenceDescriptor.inMemory() : null,
    seed: cli ? false : true,
  );
  try {
    if (cli) {
      exitCode = await runCli(
        args.where((a) => a != '--cli').toList(),
        session.commands,
        stdout,
        err: stderr,
      );
    } else {
      await ZuraffaTui.run(buildDashboardApp(session));
    }
  } finally {
    await session.dispose();
  }
}
