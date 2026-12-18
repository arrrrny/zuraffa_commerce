# Research: ZC-003 Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL

## R1. SDUI composition

- **Decision**: `UiScreenDocument` is the source of truth; one `ZfaSlotNode` per declared slot; `contractId` is derived deterministically from the slot path (`home.hero.0.cta`), so the same document always yields the same tree. An unknown slot type degrades to a documented fallback node and never fails the screen.
- **Rationale**: Deterministic ids make the tree/diff assertions meaningful and keep unknown server shapes forward-compatible.
- **Alternatives considered**: index-based ids (rejected: unstable on reorder), hard failure on unknown slots (rejected: one bad slot would blank the storefront).

## R2. Five-state PDP

- **Decision**: One `AsyncSliceBuilder` maps `idle/loading/ready/error/refreshing` to distinct surfaces; `refreshing` keeps the previous data visible.
- **Rationale**: The state machine is the contract; boolean flags (`isLoading && !hasData`) are how the "flash of empty" bug creeps in.
- **Alternatives considered**: ad-hoc `FutureBuilder` per section (rejected: inconsistent states across sections).

## R3. Offline-first sync

- **Decision**: A local write commits to the store, and the same intent is appended to `ZfaSyncOutbox`; `ZfaSyncWorker` drains on enqueue and on reconnect; conflicts merge with `zfaMergeThreeWay(strategy: localWins)`; each entry is idempotent by intent digest.
- **Rationale**: Local-first UX plus exactly-once effects on drain.
- **Alternatives considered**: network-first with retry (rejected: fails the offline story), last-write-wins by timestamp (rejected: clock skew).

## R4. WAL checkout

- **Decision**: Every checkout step appends a journal record before running and commits it after; `ZfaIdempotencyStore(replayPolicy: safe)` keys each step; `ZfaSupervisor` recovers pending records at startup; the 3DS step suspends the flow until the webview returns.
- **Rationale**: Exactly-once order and charge survive crashes at any step boundary.
- **Alternatives considered**: a single transaction (rejected: the payment is an external side effect), optimistic retry (rejected: double charge).

## R5. Routing and guards

- **Decision**: `zfa make route` generates the route table from `@ZfaRoute` annotations; guards are `ZfaRouteGuard`s answering a typed redirect; `ZfaTabShellNavigator` keeps one nested navigator per tab; cold-start links enter through `zuraffa_intents`.
- **Rationale**: No `go_router`, one declarative route source, and guard behavior that is testable without a device.
- **Alternatives considered**: imperative `Navigator.push` everywhere (rejected: no deep links, no guards).

## R6. 176-country market matrix

- **Decision**: A data-driven table of 176 market rows (country, currency, language, zone, RTL) with a documented fallback row; `ZfaMarketScope` propagates the selection; `Directionality` follows `market.isRtl`; money strings are laid out so the currency stays attached to the amount under RTL.
- **Rationale**: One table, one scope, correct behavior everywhere.
- **Alternatives considered**: per-country widgets (rejected), locale-derived direction (rejected: a language can be written either way).

## R7. Desktop UX

- **Decision**: `ZfaPlatformMenuBar` and `ZfaIntentShortcuts` dispatch the same intents as the on-screen controls.
- **Rationale**: One intent path means the shortcut can never drift from the button.

## R8. Proof strategy

- **Decision**: X-Ray `UiNode` tree/diff by `contractId` for every UI behavior; fault injection between every pair of durable checkout steps; a virtual clock for TTL/expiry; boundary fuzz on every generated wire codec.
- **Rationale**: Matches the 001/002 proof harness and the constitution's 100% X-Ray requirement.
