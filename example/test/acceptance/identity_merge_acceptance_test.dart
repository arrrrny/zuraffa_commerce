import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/cart_merge_service.dart';
import 'package:zuraffa_commerce_example/src/application/identity/session_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/tenant_store.dart';

import '../support/stores.dart';

/// The composed identity stack exactly as the app wires it.
({ShopperSessionService session, CartMergeService merge}) boot(ZfaStore root) {
  final tenants = TenantStore(root);
  return (
    session: ShopperSessionService(
      sessions: InMemoryZfaStore<CustomerSession>(
        store: root,
        descriptor: CustomerSession.descriptor,
      ),
      tenants: tenants,
    ),
    merge: CartMergeService(
      InMemoryZfaStore<CartMergeRecord>(
        store: root,
        descriptor: CartMergeRecord.descriptor,
      ),
    ),
  );
}

void main() {
  final ctx = ZfaContext.root();
  ZfaStore rootStore() => registryStore(<ZorphyEntityDescriptor>[
    CustomerSession.descriptor,
    CartMergeRecord.descriptor,
    CartLine.descriptor,
  ]);

  CartLine line(String cartId, String variant, int qty) => CartLine.fromTrusted(
    cartId: cartId,
    variantKey: variant,
    quantity: qty,
    unitPrice: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
  );

  final at = DateTime.utc(2026, 12, 18);

  test('A1-A3 the guest-cart sign-in journey merges exactly once', () async {
    final root = rootStore();
    final app = boot(root);
    final cartStore = InMemoryZfaStore<CartLine>(
      store: TenantStore(root).scopeFor('shopper'),
      descriptor: CartLine.descriptor,
    );
    final guestCart = <CartLine>[
      line('guest', 'v1', 2),
      line('guest', 'v2', 1),
    ];

    await app.session.signIn(
      customerId: 'cust-1',
      restoreToken: 'tok-1',
      context: ctx,
    );
    final first = await app.merge.merge(
      guestSessionId: 'guest-1',
      customerId: 'cust-1',
      now: at,
      guestLines: guestCart,
      customerLines: <CartLine>[line('shopper', 'v1', 5)],
      variantExists: (_) => true,
      context: ctx,
    );
    for (final merged in first.valueOrNull!.merged) {
      await cartStore.upsert(merged);
    }
    guestCart.clear();

    expect(guestCart, isEmpty);
    expect((await cartStore.readAll()).valueOrNull!.map((l) => l.variantKey), [
      'v1',
      'v2',
    ]);
    // The overlapping v1 line is one summed line, and the record counts it.
    expect(
      (await cartStore.readAll()).valueOrNull!
          .singleWhere((l) => l.variantKey == 'v1')
          .quantity,
      7,
    );
    expect(first.valueOrNull!.record.outcome, 'merged');
    expect(first.valueOrNull!.record.mergedLineCount, 2);

    // A repeat sign-in retries the same merge: nothing changes.
    final repeat = await app.merge.merge(
      guestSessionId: 'guest-1',
      customerId: 'cust-1',
      now: at,
      guestLines: [line('guest', 'v1', 9)],
      customerLines: (await cartStore.readAll()).valueOrNull!,
      variantExists: (_) => true,
      context: ctx,
    );

    expect(repeat.valueOrNull!.record.outcome, 'alreadyMerged');
    expect((await cartStore.readAll()).valueOrNull, hasLength(2));
  });

  test('A4 the cart and session survive a restart', () async {
    final root = rootStore();
    final first = boot(root);
    final cart = InMemoryZfaStore<CartLine>(
      store: TenantStore(root).scopeFor('shopper'),
      descriptor: CartLine.descriptor,
    );
    await first.session.signIn(
      customerId: 'cust-1',
      restoreToken: 'tok-1',
      context: ctx,
    );
    await cart.upsert(line('shopper', 'v1', 3));

    // A fresh process over the same stores.
    final restarted = boot(root);
    final restored = await restarted.session.restore(ctx);
    final lines = await InMemoryZfaStore<CartLine>(
      store: TenantStore(root).scopeFor('shopper'),
      descriptor: CartLine.descriptor,
    ).readAll();

    expect(restored.valueOrNull?.customerId, 'cust-1');
    expect(lines.valueOrNull!.single.quantity, 3);
  });
}
