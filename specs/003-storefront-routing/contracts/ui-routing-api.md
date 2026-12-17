# UI & Routing Contract: `zuraffa_commerce` (ZC-003)

## SDUI render contract

```dart
UiNode renderDocument(UiScreenDocument document, {required ZfaSlotRegistry registry});
```

Invariants:

1. `renderDocument(d)` is pure: the same document yields an equal tree.
2. Every interactive node's `contractId` is path-derived and stable across reorder-free edits.
3. An unregistered slot type renders the fallback node, and the rest of the tree is unaffected.
4. Collection slots are virtualized: only the visible window builds children.

## Routing contract

```dart
abstract interface class ZfaRouteGuard {
  Future<ZfaGuardVerdict> canActivate(ZfaRouteState state, {required ZfaContext context});
}
```

- Verdicts: pass, redirect(location), or refuse(typed `AppFailure`).
- `/checkout` requires authentication; `/admin/*` requires the admin role.
- A redirect chain terminates in at most N hops (documented fallback).
- Deep links (`zuraffacommerce://...`) parse into `ZfaRouteState` and restore the tab stacks.

## Sync contract

```dart
Future<Result<void, AppFailure>> enqueue(SyncWrite write);
Stream<SyncDrainEvent> drain({required ZfaContext context});
```

- Enqueue is local-first: the store commit and the outbox append share one logical write.
- Drain is exactly-once per `intentDigest`; a conflict resolves `localWins` and records the merged value.
- A write for a deleted entity settles as a typed skip.

## Checkout contract

```dart
Future<Result<Order, AppFailure>> placeOrder(CheckoutRequest request, {required ZfaContext context});
```

- Every step is journaled (pending → committed) with an idempotency key.
- Recovery replays pending records only.
- 3DS suspension: the step stays pending until the webview returns a verdict.
- A cancelled checkout restores the cart and closes the journal.

## Market contract

- The market table answers a `ZfaMarketContext` for every ISO country, with a documented fallback.
- `Directionality` follows `market.isRtl`; money rendering keeps currency adjacent to amount.
- A market switch re-renders without refetching catalog data.
