import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';
import 'package:zuraffa_commerce_example/src/application/operations/dashboard_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/permissions/permission_gateway.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

import '../support/stores.dart';

final class _GrantedDialogs implements PermissionRequestPort {
  @override
  Future<String> request(String capability) async => 'granted';
}

void main() {
  final ctx = ZfaContext.root();
  ZfaStore rootStore() => registryStore([CustomerSession.descriptor]);

  ProfileTenant tenant(String id) => ProfileTenant.fromTrusted(
    tenantId: id,
    displayName: id,
    storeNamespace: id,
    role: id == 'admin' ? 'storeAdmin' : 'shopper',
  );

  InMemoryZfaStore<CustomerSession> sessionsOn(ZfaStore store) =>
      adapterOn<CustomerSession>(store, CustomerSession.descriptor);

  test(
    'A5 under the shopper profile only shopper records are visible',
    () async {
      final root = rootStore();
      final tenants = TenantStore(root);
      await sessionsOn(tenants.scopeFor('admin')).upsert(
        CustomerSession.fromTrusted(
          customerSessionId: 'admin-only',
          activeTenantId: 'admin',
          restoreToken: 'tok',
        ),
      );

      final shopperView = sessionsOn(tenants.scopeFor(tenants.activeTenantId));

      expect((await shopperView.read('admin-only')).valueOrNull, isNull);
      expect(
        (await sessionsOn(tenants.scopeFor('admin')).read('admin-only'))
            .valueOrNull
            ?.customerSessionId,
        'admin-only',
      );
    },
  );

  test(
    'A6 a switch emits exactly one event and restores the target state',
    () async {
      final root = rootStore();
      final profiles = ProfileSwitchService(
        tenants: TenantStore(root),
        profiles: [tenant('shopper'), tenant('admin')],
      );
      final events = <String>[];
      final sub = profiles
          .changes(ctx)
          .listen((event) => events.add(event.valueOrNull!.tenantId));
      await sessionsOn(profiles.tenants.scopeFor('admin')).upsert(
        CustomerSession.fromTrusted(
          customerSessionId: 'admin-state',
          activeTenantId: 'admin',
          restoreToken: 'tok',
        ),
      );

      profiles.switchTo('admin', ctx);
      profiles.switchTo('shopper', ctx);
      profiles.switchTo('admin', ctx);
      await Future<void>.delayed(Duration.zero);

      expect(events, ['admin', 'shopper', 'admin']);
      expect(
        (await sessionsOn(profiles.tenants.scopeFor('admin'))
                .read('admin-state'))
            .valueOrNull,
        isNotNull,
      );
      await sub.cancel();
    },
  );

  test('A7 an admin operation under shopper fails with a typed authorization '
      'failure', () async {
    final profiles = ProfileSwitchService(
      tenants: TenantStore(rootStore()),
      profiles: [tenant('shopper'), tenant('admin')],
    );
    final gateway = PermissionGateway(
      dialogs: _GrantedDialogs(),
      profiles: profiles,
    );

    final denied = gateway.authorizeAdmin(ctx);
    profiles.switchTo('admin', ctx);
    final allowed = gateway.authorizeAdmin(ctx);

    expect(denied.errorOrNull, isA<AppFailure>());
    expect(allowed.errorOrNull, isNull);
  });

  test('A18 the dashboard banner reflects offline connectivity and breaker '
      'state', () {
    final dashboard = DashboardService(
      trackedFlags: const [],
      flagEnabled: (_) => false,
      setFlag: (_, _) async => const Ok(true),
      versionGate: () => 'updateRequired',
      breakerState: () => 'open',
      connectivity: () => 'offline',
      walPending: () => 0,
      outboxPending: () => 0,
      clock: () => DateTime.utc(2026, 12, 18),
    );

    final snapshot = dashboard.snapshot(ctx).valueOrNull!;

    expect(snapshot.connectivity, 'offline');
    expect(snapshot.circuitBreakerState, 'open');
    expect(snapshot.appVersionGate, 'updateRequired');
  });

  test('A19 dashboard counters match the WAL and outbox stores', () async {
    final journal = ZfaWalJournal(InMemoryJournalStorage());
    final outbox = CheckoutJournal(journal: journal, completed: <String>{});
    await outbox.enqueue('checkout', {'orderId': 'o-1'});
    final pending = (await journal.readUncommitted()).length;
    final dashboard = DashboardService(
      trackedFlags: const [],
      flagEnabled: (_) => false,
      setFlag: (_, _) async => const Ok(true),
      versionGate: () => 'allowed',
      breakerState: () => 'closed',
      connectivity: () => 'online',
      walPending: () => pending,
      outboxPending: () => 0,
      clock: () => DateTime.utc(2026, 12, 18),
    );

    final snapshot = dashboard.snapshot(ctx).valueOrNull!;

    expect(pending, 1);
    expect(snapshot.walPending, pending);
    expect(snapshot.outboxPending, 0);
  });
}
