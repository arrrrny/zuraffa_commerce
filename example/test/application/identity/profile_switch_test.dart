import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/profile_switch_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

void main() {
  final ctx = ZfaContext.root();
  ZfaStore rootStore() =>
      ZfaStore(registry: ZfaTypeRegistry([CustomerSession.descriptor]));

  ProfileTenant tenant(String id) => ProfileTenant.fromTrusted(
    tenantId: id,
    displayName: id == 'admin' ? 'Store Admin' : 'Shopper',
    storeNamespace: id,
    role: id == 'admin' ? 'storeAdmin' : 'shopper',
  );

  ProfileSwitchService serviceOn(ZfaStore root) => ProfileSwitchService(
    tenants: TenantStore(root),
    profiles: [tenant('shopper'), tenant('admin')],
  );

  group('profile switch', () {
    test('U19 a switch emits exactly one change event', () async {
      final service = serviceOn(rootStore());
      final changes = <ProfileTenant>[];
      final sub = service
          .changes(ctx)
          .listen((event) => changes.add(event.valueOrNull!));

      service.switchTo('admin', ctx);
      await Future<void>.delayed(Duration.zero);

      expect(changes.map((p) => p.tenantId), ['admin']);
      await sub.cancel();
    });

    test('U19b dispose closes the change stream', () async {
      final service = serviceOn(rootStore());

      service.dispose(ctx);

      await expectLater(service.changes(ctx), emitsDone);
    });

    test('U20 switching to the active tenant emits nothing', () async {
      final service = serviceOn(rootStore());
      final changes = <ProfileTenant>[];
      final sub = service
          .changes(ctx)
          .listen((event) => changes.add(event.valueOrNull!));

      service.switchTo('shopper', ctx);
      await Future<void>.delayed(Duration.zero);

      expect(changes, isEmpty);
      await sub.cancel();
    });

    test('U21 a switch restores the target tenant\'s previous state', () async {
      final root = rootStore();
      final service = serviceOn(root);
      final adminStore = InMemoryZfaStore<CustomerSession>(
        store: service.tenants.scopeFor('admin'),
        descriptor: CustomerSession.descriptor,
      );
      await adminStore.upsert(
        CustomerSession.fromTrusted(
          customerSessionId: 'admin-state',
          activeTenantId: 'admin',
          restoreToken: 'tok',
        ),
      );

      service.switchTo('admin', ctx);
      service.switchTo('shopper', ctx);
      service.switchTo('admin', ctx);

      expect(
        (await adminStore.read('admin-state')).valueOrNull?.customerSessionId,
        'admin-state',
      );
    });

    test('U22 an unknown tenant id fails with a typed validation failure', () {
      final service = serviceOn(rootStore());

      final result = service.switchTo('ghost', ctx);

      expect(result.errorOrNull, isA<AppFailure>());
      expect(service.tenants.activeTenantId, 'shopper');
    });
  });
}
