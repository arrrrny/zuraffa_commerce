// commerce_tui.dart — the interactive zuraffa_tui admin console (#105 Part B).
//
// Launches a real interactive TUI dashboard (orders, live WAL/outbox depths,
// live feature flags) bound to the commerce kernel's real stores, and keeps a
// `--cli` headless mode sharing the exact same ConsoleCommands. The dashboard
// is Flutter-coupled through DashboardService (as the app is) and is driven
// headless by example/test/bin/commerce_tui_test.dart.
import 'dart:async';
import 'dart:io';

import 'package:nocterm_plus/nocterm.dart' as nocterm;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_tui/zuraffa_tui.dart';

import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/application/operations/dashboard_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

const List<String> _trackedFlags = <String>['checkout_v2', 'new_dashboard'];

const List<ZfaFeatureFlag> _defaultFlags = <ZfaFeatureFlag>[
  ZfaFeatureFlag(key: 'checkout_v2'),
  ZfaFeatureFlag(key: 'new_dashboard'),
];

/// The live dashboard session: the real commerce kernel plus the dashboard's
/// services, with synchronous caches the screen renders and an async refresh.
final class CommerceTuiSession {
  CommerceTuiSession({
    required this.bootstrap,
    required this.orders,
    required this.flags,
    List<ZfaFeatureFlag>? initialFlags,
  }) : _applied = <ZfaFeatureFlag>[...(initialFlags ?? _defaultFlags)],
       _wal = 0,
       _outbox = 0 {
    dashboard = DashboardService(
      trackedFlags: _trackedFlags,
      flagEnabled: (flag) => flags.boolFlag(flag),
      setFlag: (flag, enabled) {
        _applyOne(flag, enabled);
        return Future<Result<bool, AppFailure>>.value(Ok(enabled));
      },
      versionGate: () => 'open',
      breakerState: () => 'closed',
      connectivity: () => 'online',
      walPending: () => _wal,
      outboxPending: () => _outbox,
    );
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
  final FeatureFlagService flags;
  late final DashboardService dashboard;
  late final ConsoleCommands commands;

  List<ZfaFeatureFlag> _applied;
  int _wal;
  int _outbox;
  List<Map<String, Object?>> _orders = const <Map<String, Object?>>[];

  /// Orders as wire maps, cached by [refresh].
  List<Map<String, Object?>> get ordersWire =>
      List<Map<String, Object?>>.unmodifiable(_orders);

  /// Live WAL depth, cached by [refresh].
  int walDepth() => _wal;

  /// Live outbox depth, cached by [refresh].
  int outboxDepth() => _outbox;

  /// Re-reads orders and both queue depths from the real stores.
  Future<void> refresh() async {
    final result = await orders.readAll();
    final all = switch (result) {
      Ok(:final value) => value,
      Err() => <Order>[],
    };
    _orders = all.map((order) => order.toWire()).toList(growable: false);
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

  /// Seeds demo orders (including `o-seed-1`) and refreshes the caches.
  Future<void> seedDemoData() async {
    for (final order in _demoOrders()) {
      await orders.upsert(order);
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
/// DashboardService + ConsoleCommands, and seeds demo data when [seed].
Future<CommerceTuiSession> composeCommerceTui({
  ZfaPersistenceDescriptor? persistence,
  bool seed = true,
}) async {
  final booted = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[Order.descriptor],
    modules: const <ZfaModule>[],
    persistence: persistence ?? const SqlitePersistenceDescriptor(),
  );
  final bootstrap = booted.valueOrNull;
  if (bootstrap == null) {
    throw StateError(
      'commerce TUI composition failed to boot: '
      '${booted.errorOrNull}',
    );
  }
  final orders = InMemoryZfaStore<Order>(
    store: bootstrap.container.requireStore(),
    descriptor: Order.descriptor,
  );
  bootstrap.container.registerStoreAdapter(orders);
  final flags = FeatureFlagService(
    market: FakeCatalog.marketContexts().first,
    appVersion: '8.0.0-dev.72',
    defaults: _defaultFlags,
  );
  final session = CommerceTuiSession(
    bootstrap: bootstrap,
    orders: orders,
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
/// keys to [CommerceDashboardState].
final class CommerceDashboardScreen extends StatefulScreen {
  CommerceDashboardScreen(this.session);

  final CommerceTuiSession session;

  @override
  CommerceDashboardState createState() => CommerceDashboardState(session);
}

/// The dashboard state: order/flag selection, a live refresh ticker, and the
/// panels. Mirrors the zuraffa_tui example's screen/state split.
final class CommerceDashboardState
    extends TuiScreenState<CommerceDashboardScreen> {
  CommerceDashboardState(this.session);

  final CommerceTuiSession session;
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
    final flags = session.dashboard.trackedFlags;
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
        nocterm.shutdownApp();
    }
  }

  @override
  nocterm.Component buildScreen(nocterm.BuildContext context) {
    final orders = session.ordersWire;
    final flags = session.dashboard.trackedFlags;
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
          _panel('QUEUES', _queuesBody()),
          _panel('FLAGS', _flagsBody(flags, selectedFlag)),
          _statusBar(orders, selectedFlag),
          _hintBar(),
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
  ) => nocterm.Row(
    children: <nocterm.Component>[
      nocterm.Text(
        ' order: '
        '${orders.isEmpty ? '-' : orders[_selectedOrder.clamp(0, orders.length - 1)]['orderId']}'
        ' · flag: $selectedFlag=${session.flags.boolFlag(selectedFlag)}',
        style: _muted,
      ),
      const nocterm.Spacer(),
    ],
  );

  nocterm.Component _hintBar() =>
      nocterm.Text(' j/k order  f flag  r refresh  q quit', style: _muted);

  static const _muted = nocterm.TextStyle(color: nocterm.Colors.grey);
  static const _bold = nocterm.TextStyle(fontWeight: nocterm.FontWeight.bold);
}

/// Builds the TUI app rooted at the dashboard screen for [session].
TuiApp buildDashboardApp(CommerceTuiSession session) => TuiApp(
  home: CommerceDashboardScreen(session),
  onExitAtRoot: nocterm.shutdownApp,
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
        'usage: commerce_tui --cli (orders | flags toggle <flag> | queues)',
      );
      return 64;
  }
}

/// Boots the session and runs the interactive TUI, or `--cli` headless.
Future<void> main(List<String> args) async {
  final cli = args.contains('--cli');
  final commandArgs = cli
      ? args.where((a) => a != '--cli').toList()
      : <String>['queues'];
  final session = await composeCommerceTui();
  try {
    if (cli) {
      exitCode = await runCli(
        commandArgs,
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
