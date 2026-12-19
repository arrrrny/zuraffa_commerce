import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/operations/dashboard_service.dart';

void main() {
  final ctx = ZfaContext.root();
  group('dashboard service', () {
    test('U54 counters match stores when empty', () {
      final service = DashboardService(
        trackedFlags: ['checkout_v2'],
        flagEnabled: (_) => false,
        setFlag: (_, _) async => const Ok(true),
        versionGate: () => 'allowed',
        breakerState: () => 'closed',
        connectivity: () => 'online',
        walPending: () => 0,
        outboxPending: () => 0,
        clock: () => DateTime.utc(2026, 12, 18),
      );

      final snapshot = service.snapshot(ctx).valueOrNull!;

      expect(snapshot.walPending, 0);
      expect(snapshot.outboxPending, 0);
    });

    test('U55 counters match stores with a backlog', () {
      final service = DashboardService(
        trackedFlags: const [],
        flagEnabled: (_) => false,
        setFlag: (_, _) async => const Ok(true),
        versionGate: () => 'allowed',
        breakerState: () => 'closed',
        connectivity: () => 'online',
        walPending: () => 3,
        outboxPending: () => 2,
        clock: () => DateTime.utc(2026, 12, 18),
      );

      final snapshot = service.snapshot(ctx).valueOrNull!;

      expect(snapshot.walPending, 3);
      expect(snapshot.outboxPending, 2);
    });

    test('U56 toggling a flag is reflected in the next snapshot', () async {
      var enabled = false;
      final service = DashboardService(
        trackedFlags: ['checkout_v2'],
        flagEnabled: (_) => enabled,
        setFlag: (_, next) async {
          enabled = next;
          return Ok(next);
        },
        versionGate: () => 'allowed',
        breakerState: () => 'closed',
        connectivity: () => 'online',
        walPending: () => 0,
        outboxPending: () => 0,
        clock: () => DateTime.utc(2026, 12, 18),
      );

      final toggled = await service.toggleFlag('checkout_v2', ctx);
      final snapshot = service.snapshot(ctx).valueOrNull!;

      expect(toggled.valueOrNull, isTrue);
      expect(snapshot.featureFlags, ['checkout_v2=true']);
    });

    DashboardService serviceWithGate(String gate) => DashboardService(
      trackedFlags: const [],
      flagEnabled: (_) => false,
      setFlag: (_, _) async => const Ok(true),
      versionGate: () => gate,
      breakerState: () => 'closed',
      connectivity: () => 'online',
      walPending: () => 0,
      outboxPending: () => 0,
      clock: () => DateTime.utc(2026, 12, 18),
    );

    test('U57 an allowed version gate renders allowed', () {
      expect(
        serviceWithGate('allowed').snapshot(ctx).valueOrNull!.appVersionGate,
        'allowed',
      );
    });

    test('U57 an update-required version gate renders updateRequired', () {
      expect(
        serviceWithGate('updateRequired')
            .snapshot(ctx)
            .valueOrNull!
            .appVersionGate,
        'updateRequired',
      );
    });

    test('U57 a blocked version gate renders blocked', () {
      expect(
        serviceWithGate('blocked').snapshot(ctx).valueOrNull!.appVersionGate,
        'blocked',
      );
    });

    test(
      'U58 the breaker/connectivity banner reflects the services\' state',
      () {
        final service = DashboardService(
          trackedFlags: const [],
          flagEnabled: (_) => false,
          setFlag: (_, _) async => const Ok(true),
          versionGate: () => 'allowed',
          breakerState: () => 'open',
          connectivity: () => 'offline',
          walPending: () => 0,
          outboxPending: () => 0,
          clock: () => DateTime.utc(2026, 12, 18),
        );

        final snapshot = service.snapshot(ctx).valueOrNull!;

        expect(snapshot.circuitBreakerState, 'open');
        expect(snapshot.connectivity, 'offline');
      },
    );
  });
}
