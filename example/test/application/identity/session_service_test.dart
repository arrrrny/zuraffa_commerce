import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/session_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

/// A session store whose read answers a typed failure, as a corrupted
/// payload would.
final class _FailingReadAdapter implements ZfaStoreAdapter<CustomerSession> {
  @override
  ZorphyEntityDescriptor<CustomerSession> get descriptor =>
      CustomerSession.descriptor;

  @override
  Future<Result<CustomerSession?, AppFailure>> read(Object key) async =>
      Err<CustomerSession?, AppFailure>(
        AppFailure.storage(message: 'corrupt payload'),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final ctx = ZfaContext.root();
  ZfaStore rootStore() => ZfaStore(
    registry: ZfaTypeRegistry([
      CustomerSession.descriptor,
      CartLine.descriptor,
    ]),
  );

  InMemoryZfaStore<CustomerSession> sessionsOn(ZfaStore store) =>
      InMemoryZfaStore<CustomerSession>(
        store: store,
        descriptor: CustomerSession.descriptor,
      );

  group('session service', () {
    test('U15 sign-in persists and restore returns the session after a '
        'restart', () async {
      final root = rootStore();
      final service = ShopperSessionService(
        sessions: sessionsOn(root),
        tenants: TenantStore(root),
      );
      await service.signIn(
        customerId: 'cust-1',
        restoreToken: 'tok-1',
        context: ctx,
      );

      final restarted = ShopperSessionService(
        sessions: sessionsOn(root),
        tenants: TenantStore(root),
      );
      final restored = await restarted.restore(ctx);

      expect(restored.valueOrNull?.customerId, 'cust-1');
      expect(restarted.current(ctx).valueOrNull?.customerId, 'cust-1');
    });

    test(
      'U16 sign-out clears the active session but keeps the customer cart',
      () async {
        final root = rootStore();
        final tenants = TenantStore(root);
        final service = ShopperSessionService(
          sessions: sessionsOn(root),
          tenants: tenants,
        );
        await service.signIn(
          customerId: 'cust-1',
          restoreToken: 'tok-1',
          context: ctx,
        );
        final cart = InMemoryZfaStore<CartLine>(
          store: tenants.scopeFor('shopper'),
          descriptor: CartLine.descriptor,
        );
        await cart.upsert(
          CartLine.fromTrusted(
            cartId: 'cart-1',
            variantKey: 'v1',
            quantity: 1,
            unitPrice: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
          ),
        );

        await service.signOut(ctx);

        final kept = await cart.readAll();
        expect(kept.valueOrNull, hasLength(1));
        expect(service.current(ctx).valueOrNull, isNull);
        final restarted = ShopperSessionService(
          sessions: sessionsOn(root),
          tenants: TenantStore(root),
        );
        expect((await restarted.restore(ctx)).valueOrNull, isNull);
      },
    );

    test(
      'U17 restore with no stored session returns empty, not an error',
      () async {
        final root = rootStore();
        final service = ShopperSessionService(
          sessions: sessionsOn(root),
          tenants: TenantStore(root),
        );

        final restored = await service.restore(ctx);

        expect(restored.valueOrNull, isNull);
        expect(restored.errorOrNull, isNull);
      },
    );

    test(
      'U18 a corrupted stored session yields a typed failure, not a crash',
      () async {
        final service = ShopperSessionService(
          sessions: _FailingReadAdapter(),
          tenants: TenantStore(rootStore()),
        );

        final restored = await service.restore(ctx);

        expect(restored.errorOrNull, isA<AppFailure>());
        expect(service.current(ctx).valueOrNull, isNull);
      },
    );

    test('U44 a thrown store failure during restore is typed', () async {
      final service = ShopperSessionService(
        sessions: _ThrowingReadAdapter(),
        tenants: TenantStore(rootStore()),
      );

      final restored = await service.restore(ctx);

      expect(restored.errorOrNull, isA<AppFailure>());
    });

    test('U44 sign-in and sign-out surface store failures', () async {
      final service = ShopperSessionService(
        sessions: _FailingWriteAdapter(),
        tenants: TenantStore(rootStore()),
      );

      final signedIn = await service.signIn(
        customerId: 'cust-1',
        restoreToken: 'tok-1',
        context: ctx,
      );
      final signedOut = await service.signOut(ctx);

      expect(signedIn.errorOrNull, isA<AppFailure>());
      expect(signedOut.errorOrNull, isA<AppFailure>());
    });
  });
}

final class _ThrowingReadAdapter implements ZfaStoreAdapter<CustomerSession> {
  @override
  ZorphyEntityDescriptor<CustomerSession> get descriptor =>
      CustomerSession.descriptor;

  @override
  Future<Result<CustomerSession?, AppFailure>> read(Object key) async =>
      throw AppFailure.storage(message: 'thrown');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FailingWriteAdapter implements ZfaStoreAdapter<CustomerSession> {
  @override
  ZorphyEntityDescriptor<CustomerSession> get descriptor =>
      CustomerSession.descriptor;

  @override
  Future<Result<CustomerSession?, AppFailure>> read(Object key) async =>
      const Ok(null);

  @override
  Future<Result<CustomerSession, AppFailure>> upsert(
    CustomerSession entity,
  ) async => Err(AppFailure.storage(message: 'write broke'));

  @override
  Future<Result<bool, AppFailure>> delete(Object key) async =>
      Err(AppFailure.storage(message: 'delete broke'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
