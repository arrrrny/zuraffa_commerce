import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

void main() {
  ZfaStore rootStore() =>
      ZfaStore(registry: ZfaTypeRegistry([CustomerSession.descriptor]));

  InMemoryZfaStore<CustomerSession> adapterOn(ZfaStore store) =>
      InMemoryZfaStore<CustomerSession>(
        store: store,
        descriptor: CustomerSession.descriptor,
      );

  CustomerSession session(String id) => CustomerSession.fromTrusted(
    customerSessionId: id,
    activeTenantId: 'shopper',
    restoreToken: 'tok-$id',
  );

  group('tenant store namespaces', () {
    test('U5 a record written under one tenant is unreadable under the '
        'other', () async {
      final tenants = TenantStore(rootStore());
      await adapterOn(tenants.scopeFor('shopper')).upsert(session('s1'));

      final shopperRead = await adapterOn(tenants.scopeFor('shopper'))
          .read('s1');
      final adminRead = await adapterOn(tenants.scopeFor('admin')).read('s1');

      expect(shopperRead.valueOrNull?.customerSessionId, 's1');
      expect(adminRead.valueOrNull, isNull);
    });

    test('U6 reopening a store restores the same namespace contents', () async {
      final root = rootStore();
      await adapterOn(TenantStore(root).scopeFor('shopper'))
          .upsert(session('s1'));

      final reopened = TenantStore(root).scopeFor('shopper');

      expect(
        (await adapterOn(reopened).read('s1')).valueOrNull?.customerSessionId,
        's1',
      );
    });

    test('U7 a guest session defaults to shopper', () {
      expect(TenantStore(rootStore()).activeTenantId, 'shopper');
    });

    test('U34 a tenant-scoped query without a tenant fails closed', () {
      final tenants = TenantStore(rootStore());

      final missing = tenants.requireScope(null);

      expect(missing, isA<Err<ZfaStore, AppFailure>>());
      expect(missing.errorOrNull?.code, 'tenant.required');
      expect(tenants.requireScope('  '), isA<Err<ZfaStore, AppFailure>>());
      expect(tenants.requireScope('admin'), isA<Ok<ZfaStore, AppFailure>>());
    });

    test('U44 the active scope follows the active tenant', () async {
      final tenants = TenantStore(rootStore());
      await adapterOn(tenants.activeScope).upsert(session('s1'));

      tenants.activate('admin');

      expect(tenants.activeTenantId, 'admin');
      expect(
        (await adapterOn(tenants.activeScope).read('s1')).valueOrNull,
        isNull,
      );
    });
  });
}
