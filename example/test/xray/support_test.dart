import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  XrayState state({
    List<String>? routes,
    Map<String, Object?>? store,
    Object? tree,
    List<String>? agentTurns,
  }) => XrayState(
    routes: routes ?? ['/home'],
    tree: tree ?? 'CommerceTabShell/Home',
    store: store ?? {'StoreProduct': 2},
    agentTurns: agentTurns ?? ['turn-1'],
  );

  Future<void> runJourney(JourneyHost host) async {
    await host.start();
    await host.go('/cart');
    await host.settle();
  }

  void expectSameState(XrayState a, XrayState b) {
    expect(a.store, b.store, reason: 'the shared journey state');
  }

  group('xray assertions', () {
    test('U1 the store assertion names the entity type and count', () {
      expect(
        () => expectStoreCount(state(), 'StoreProduct', 2),
        returnsNormally,
      );
      expect(
        () => expectStoreCount(state(), 'StoreProduct', 3),
        throwsA(isA<TestFailure>()),
      );
    });

    test('U2 the route assertion names the expected location', () {
      expect(() => expectRoute(state(), '/home'), returnsNormally);
      expect(() => expectRoute(state(), '/cart'), throwsA(isA<TestFailure>()));
    });

    test('U3 the tree assertion names the expected node', () {
      expect(
        () => expectTreeNode(state(), 'CommerceTabShell'),
        returnsNormally,
      );
      expect(
        () => expectTreeNode(state(), 'ProductDetail'),
        throwsA(isA<TestFailure>()),
      );
    });

    test('U4 the agent assertion names the expected turn', () {
      expect(() => expectAgentTurn(state(), 'turn-1'), returnsNormally);
      expect(
        () => expectAgentTurn(state(), 'turn-9'),
        throwsA(isA<TestFailure>()),
      );
    });

    test('U5 a step with no assertions is rejected as invalid', () {
      expect(
        () => validateStep(JourneyStep(name: 'empty')),
        throwsArgumentError,
      );
      expect(
        () => validateStep(JourneyStep(name: 'ok', route: '/home')),
        returnsNormally,
      );
    });
  });

  group('journey hosts', () {
    test(
      'U6 the VM host runs the same journey code as the Flutter host',
      () async {
        final vm = VmJourneyHost(
          initialStore: <String, Object?>{'StoreProduct': 2},
        );

        await runJourney(vm);

        expectRoute(vm.read(), '/cart');
        await vm.dispose();
      },
    );

    testWidgets('U7 a host difference fails the shared journey', (
      tester,
    ) async {
      final flutterHost = FlutterJourneyHost(tester);
      await runJourney(flutterHost);
      final vm = VmJourneyHost(initialStore: <String, Object?>{});
      await runJourney(vm);

      expect(
        () => expectSameState(vm.read(), flutterHost.read()),
        throwsA(isA<TestFailure>()),
      );
      await flutterHost.dispose();
      await vm.dispose();
    });
  });
}
