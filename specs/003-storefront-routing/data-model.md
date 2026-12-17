# Data Model: ZC-003 Storefront Routing

## SDUI

| Type | Fields |
| :--- | :--- |
| `UiScreenDocument` | `screenId`, `version`, `slots: List<UiSlot>` |
| `UiSlot` | `id`, `type`, `props: Map<String, Object?>`, `children` |
| `UiNode` (runtime) | `contractId` (path-derived), `type`, `children`, `props` |

## Async state

| Variant | Fields |
| :--- | :--- |
| `AsyncSlice.idle` | - |
| `AsyncSlice.loading` | - |
| `AsyncSlice.ready` | `data`, `isRefreshing` |
| `AsyncSlice.error` | `AppFailure failure` |

## Sync & checkout

| Type | Fields |
| :--- | :--- |
| `ZfaSyncOutbox` entry | `id`, `intentDigest`, `payload`, `mergePolicy`, `attempts`, `status` |
| Checkout journal record | `step`, `idempotencyKey`, `status (pending/committed)`, `at` |
| `ZuraffaPlusState` | `active`, `expiresAt`, `plan` |

## Routing

| Type | Fields |
| :--- | :--- |
| `ZfaRouteState` | `location`, `path`, `matchedLocation`, `queryParameters`, `tabStacks` |
| Guard verdict | `pass` \| `redirect(location)` \| `refuse(AppFailure)` |

## Market

| Type | Fields |
| :--- | :--- |
| `ZfaMarketContext` | `languageTag`, `countryCode`, `currencyCode`, `timeZoneId`, `isRtl` |
| Market table row | the same five fields, 176 rows + one documented fallback |

## State transitions

```text
AsyncSlice: idle -> loading -> ready -> (refreshing -> ready) | error -> loading
OutboxEntry: queued -> draining -> done | conflict(resolved localWins) | skipped
CheckoutSession: journaled(step n) -> committed(step n) -> ... -> orderPlaced
RouteState: parse(location) -> guarded -> delegate(stack per tab)
```

## Validation rules

- `contractId` is unique within a rendered tree and deterministic for a document.
- A guard redirect must either resolve or terminate in a documented fallback.
- A checkout step may commit once per idempotency key, ever.
- An outbox entry drains at most once per digest.
- RTL money strings keep the currency token adjacent to the amount.
