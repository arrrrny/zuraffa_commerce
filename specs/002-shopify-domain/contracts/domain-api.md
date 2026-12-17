# Domain API Contract: `zuraffa_commerce` (ZC-002)

The public domain surface, re-exported through `commerce.dart`.

## Intent contract

```dart
// Every command intent is a replay-safe Zorphy intent.
Future<Result<T, AppFailure>> dispatch<T>(ZfaIntent intent, {required ZfaContext context});
```

Invariants:

1. Dispatching the same intent twice (same identity + fields) has exactly the effect of dispatching it once.
2. A failed dispatch leaves the store unchanged (the WAL entry is not applied).
3. A recovered WAL replays intents in order; already-applied digests are skipped.

## Repository query contract

```dart
abstract interface class CatalogQueries<T> {
  Future<Result<List<T>, AppFailure>> byCategory(String category, {required ZfaContext context});
  Future<Result<List<T>, AppFailure>> byBrand(String brand, {required ZfaContext context});
  Future<Result<T?, AppFailure>> bySlug(String slug, {required ZfaContext context});
  Future<Result<List<T>, AppFailure>> wishlisted({required ZfaContext context});
}
```

- Every method returns typed results.
- A missing tenant on a tenant-scoped query is a fail-closed `AppFailure`.

## Use-case shapes

| Shape | Contract |
| :--- | :--- |
| `ZfaSyncUseCase<I, O>` | pure `O call(I input)`; no I/O |
| `ZfaUseCase<I, O>` | `Future<Result<O, AppFailure>> call(I input, {required ZfaContext context})` |
| `ZfaStreamUseCase<I, O>` | `Stream<Result<O, AppFailure>> call(I input, {required ZfaContext context})` |
| `ZfaDurableUseCase<I, O>` | resumable execution through `ZfaTaskRunner` + `ZfaMemo` |

## Transport contract

- Mock-first: the fake port answers every operation from the seeded catalog.
- Five states: `happyPath` (data), `empty` (typed empty), `failure` (typed error), `timeout` (bounded timeout failure), `cancelled` (cancelled failure).
- Live: `HttpGraphqlTransport` behind the resilience chain; no domain change.

## Example app contract

Tab shell (Home, Search, Cart, Dashboard, Account) hosts catalog, cart, checkout, market switch, support and ops surfaces. Every interactive element carries a deterministic `contractId` for X-Ray tree/diff assertions.
