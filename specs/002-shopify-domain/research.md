# Research: ZC-002 Shopify-Like Domain + Generated Use Cases + Mock Vendure

## R1. Composite identities

- **Decision**: Use Zorphy `--principal-key` with ordered comma-separated keys (`sellerId,sku`; `cartId,variantKey`; `tenantId,customerId`; ...). Single-key archetypes keep `id`-style keys named in the spec.
- **Rationale**: The identity is declared in the spec and generated into equality, hashing, lenses and the wire codec - no hand-written key logic.
- **Alternatives considered**: synthetic UUID ids with uniqueness checks in repositories (rejected: the natural key is the business identity and must be enforced by the store).

## R2. Repository queries and indexes

- **Decision**: `zfa make --store` generates `<Entity>Repository` over `ZfaStoreAdapter<T>`; the query surface exposes filters by category, brand, slug and wishlist flag, backed by `zfaStoreIndex` declarations.
- **Rationale**: Indexed reads are the difference between a storefront that scales and one that scans everything.
- **Alternatives considered**: in-memory list filtering in use cases (rejected: hides the index contract and duplicates query logic).

## R3. Use-case shape mapping

- **Decision**: `ZfaSyncUseCase` for pure helpers (tax rounding, bundle pricing, catalog filtering), `ZfaUseCase` for catalog/cart/auth actions, `ZfaStreamUseCase` for live price/stock and messaging, `ZfaDurableUseCase` (`ZfaTaskRunner` + `ZfaMemo`) for checkout and fulfillment.
- **Rationale**: Each shape encodes its own execution semantics (sync, once, stream, durable/resumable); picking the wrong one is a correctness bug.
- **Alternatives considered**: one shape everywhere (rejected: durable steps would lose resumability).

## R4. Durable checkout

- **Decision**: The checkout is a durable task graph: session snapshot → shipping → payment authorization → order persist → cart clear. Each step is idempotent by key; `ZfaMemo` records completed steps; the runner resumes after crashes.
- **Rationale**: Exactly-once order/charge is the strongest requirement in the feature.
- **Alternatives closed**: a single long-running future (rejected: unrecoverable), retry-everything (rejected: double charge).

## R5. Replay-safe intents

- **Decision**: Every command intent is `@ZorphyIntent(replaySafe: true)` with an intent digest in the WAL; replay compares the digest and skips already-applied state.
- **Rationale**: The fleet's WAL recovery replays intents; exactly-once is enforced by digest equality, not by hope.
- **Alternatives considered**: non-replay-safe intents with manual dedupe stores (rejected: duplicative).

## R6. Mock Vendure data and scenario driving

- **Decision**: A deterministic seeded catalog (≥2 sellers, ≥6 currencies) drives the fake GraphQL port; the five `CommerceScenarioState` values are selected by the same policy object the 001 port uses. No wall clock: `now` is injected.
- **Rationale**: Determinism is a test requirement and a demo requirement.
- **Alternatives considered**: random fixtures (rejected: flaky), real endpoint (rejected: offline CI).

## R7. Boundary fuzz

- **Decision**: `ZfaBoundaryFuzzRunner` feeds malformed wire payloads into every generated `fromWire`; the contract is typed `BoundaryErr`, never an uncaught error.
- **Rationale**: Wire decoding is the trust boundary (constitution rule 7).
- **Alternatives considered**: example-only malformed cases (rejected: sampling misses the boundary classes the runner enumerates).

## R8. Tenant scoping

- **Decision**: Every tenant-scoped query takes the tenant from the principal in `ZfaContext`; a missing tenant is a fail-closed `AppFailure`, never an unscoped scan.
- **Rationale**: Cross-tenant leakage is the worst failure class in a multi-profile app.
- **Alternatives considered**: explicit tenant parameter at each call site (rejected: easy to forget; the context is authoritative).
