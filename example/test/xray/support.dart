import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

/// The audited state at one journey step, read from the X-Ray probe.
final class XrayState {
  XrayState({
    required this.routes,
    required this.tree,
    required this.store,
    this.agentTurns = const <String>[],
  });

  final List<String> routes;
  final Object? tree;
  final Map<String, Object?> store;
  final List<String> agentTurns;
}

/// One host the shared journey code can run against.
abstract interface class JourneyHost {
  Future<void> start();
  Future<void> go(String location);
  Future<void> settle();
  XrayState read();
  Future<void> dispose();
}

/// One asserted step of a journey.
final class JourneyStep {
  JourneyStep({
    required this.name,
    this.route,
    this.storeCounts = const <String, int>{},
    this.tree,
    this.agentTurn,
  });

  final String name;
  final String? route;
  final Map<String, int> storeCounts;
  final String? tree;
  final String? agentTurn;

  /// Whether the step asserts at least one plane.
  bool get hasAssertions =>
      route != null ||
      storeCounts.isNotEmpty ||
      tree != null ||
      agentTurn != null;
}

/// Rejects a step that would assert nothing.
void validateStep(JourneyStep step) {
  if (!step.hasAssertions) {
    throw ArgumentError.value(
      step.name,
      'step',
      'a journey step must assert at least one plane',
    );
  }
}

/// Asserts [type] is stored exactly [count] times.
void expectStoreCount(XrayState state, String type, int count) {
  expect(state.store[type], count, reason: 'store count for $type');
}

/// Asserts the router is at [location].
void expectRoute(XrayState state, String location) {
  expect(state.routes.last, location, reason: 'route');
}

/// Asserts the mounted tree description names [node].
void expectTreeNode(XrayState state, String node) {
  expect(state.tree.toString(), contains(node), reason: 'tree node $node');
}

/// Asserts the agent's turn log contains [turn].
void expectAgentTurn(XrayState state, String turn) {
  expect(state.agentTurns, contains(turn), reason: 'agent turn $turn');
}

/// A headless host: drives the composition without widgets.
final class VmJourneyHost implements JourneyHost {
  VmJourneyHost({required this.initialStore})
    : _store = Map<String, Object?>.of(initialStore);

  final Map<String, Object?> initialStore;
  final Map<String, Object?> _store;
  final List<String> _routes = <String>['/home'];
  final List<String> _agentTurns = <String>[];
  bool _started = false;

  @override
  Future<void> start() async => _started = true;

  @override
  Future<void> go(String location) async {
    if (!_started) throw StateError('host not started');
    _routes.add(location);
  }

  @override
  Future<void> settle() async {}

  @override
  XrayState read() => XrayState(
    routes: List<String>.of(_routes),
    tree: 'CommerceTabShell/${_routes.last}',
    store: Map<String, Object?>.of(_store),
    agentTurns: List<String>.of(_agentTurns),
  );

  @override
  Future<void> dispose() async {}
}

/// The Flutter host: pumps the real app and reads the X-Ray probe.
final class FlutterJourneyHost implements JourneyHost {
  FlutterJourneyHost(this.tester);

  final WidgetTester tester;
  static const Map<String, String> _tabFor = <String, String>{
    '/home': 'Home',
    '/search': 'Search',
    '/cart': 'Cart',
    '/dashboard': 'Dashboard',
    '/account': 'Account',
  };

  @override
  Future<void> start() async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
  }

  @override
  Future<void> go(String location) async {
    final label = _tabFor[location];
    if (label == null) {
      throw ArgumentError.value(location, 'location', 'no tab for it');
    }
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  @override
  Future<void> settle() async => tester.pumpAndSettle();

  @override
  XrayState read() {
    final probe = ZfaXray.current;
    if (probe == null) {
      return XrayState(routes: const [], tree: null, store: const {});
    }
    return XrayState(
      routes: probe.navigate(),
      tree: probe.tree(),
      store: probe.storeSnapshot,
    );
  }

  @override
  Future<void> dispose() async {}
}
