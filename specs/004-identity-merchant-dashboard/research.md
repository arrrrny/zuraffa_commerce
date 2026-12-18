# Phase 0 Research: ZC-004

Each decision resolves an open question from the plan's Technical Context. Package APIs were read from the local fleet checkouts at 8.0.0-dev.49.

## D1. Guest-cart merge policy

- **Decision**: merge by variant key - quantities sum into a single line; variants missing from the catalog are dropped and reported in the merge record; a durable `CartMergeRecord` (keyed by guest session id) makes retries idempotent. Merge runs serialized against cart mutations.
- **Rationale**: summing is the least surprising behavior and matches Shopify's guest-merge semantics; the journal turns "exactly once" into a testable store invariant instead of a timing assumption.
- **Alternatives considered**: last-writer-wins (loses items), keep-both lines (duplicates the same variant - violates SC-001), no journal (a retry duplicates the cart).

## D2. Profile isolation

- **Decision**: one `ZfaStore` namespace per profile tenant (`shopper`, `admin`), with the active tenant held in session state; a switch rebinds the scoped store and emits exactly one change event. All admin-only operations authorize against the active tenant.
- **Rationale**: namespace isolation is enforced by the store layer, so leaks are impossible by construction, and the switch event gives the UI one consistent invalidation point.
- **Alternatives consulted**: filtering a single shared store by tenant field (relies on every query remembering the filter - one bug leaks data), separate processes (out of scope for one example app).

## D3. Durable persistence

- **Decision**: `zuraffa_storage`'s `DurableStoreAdapter` for the app; `InMemoryPersistenceAdapter` for unit tests; `FaultInjectingStoreAdapter` to simulate crashes mid-WAL. WAL replay finishes each entry at most once (idempotency key per entry).
- **Rationale**: the package already ships the three adapters, so the crash test exercises the same code path shape as production.
- **Alternatives considered**: hand-rolled file persistence (constitution forbids hand-written infra where fleet packages exist).

## D4. Media storage

- **Decision**: `MinioClient` from `zuraffa_storage` wrapped by an app `MediaBucketPort`; mock-first mode in all environments until a live endpoint is configured. Uploads return `MediaAsset` (bucket, key, checksum); invoice PDFs download through the same port.
- **Rationale**: one port for both directions keeps typed failures uniform; mock-first matches the constitution.
- **Alternatives considered**: separate upload/download ports (more surface, no benefit).

## D5. Permissions

- **Decision**: `zuraffa_permissions` RBAC use cases gate app capabilities, and an OS-permission fake (`PermissionRequestPort`) yields `granted | denied | blocked` as typed results naming the capability. Denials map to `AppFailure.permissionDenied`, never an untyped catch.
- **Rationale**: the package provides the permission/role domain; the OS dialog is platform-specific and is faked in tests.
- **Alternatives considered**: use the platform packages directly (not testable on the Dart VM).

## D6. Notifications and tap routing

- **Decision**: `zuraffa_notifications` inbox holds `NotificationItem`s; the app registers a tap handler that maps shipment → order detail and back-in-stock → product page through the generated route table, idempotently (a consumed notification cannot navigate twice).
- **Rationale**: routing through the router (not a raw navigator) is the ZC-003 precedent and respects Navigator 2.0.
- **Alternatives considered**: navigation from the notification payload directly (bypasses guards).

## D7. Support messaging

- **Decision**: `zuraffa_messaging` message entities and transport over a fake socket, with `ZfaReactionBus` delivering reactions; the thread service owns send/receive/attach-reaction and exposes a `Stream<SupportMessage>` for the UI.
- **Rationale**: matches the package's own transport seam and the spec's reaction requirement.
- **Alternatives considered**: a custom chat model (forbidden - it duplicates a fleet domain).

## D8. File picking and CSV import

- **Decision**: `zuraffa_file_picker`'s `PickedFile`/`FilePickOptions` behind an app port with a fake picker; CSV rows import independently - malformed rows are reported per row, duplicated SKUs resolve last-row-wins with a conflict report.
- **Rationale**: picking is OS-dependent, parsing is pure; splitting them keeps the importer fully unit-testable.
- **Alternatives considered**: aborting on the first bad row (contradicts the spec's per-row requirement).

## D9. Dashboard and observability

- **Decision**: `zuraffa_dashboard` tiles (`DashboardTile`, `TilePlacement`) compose a snapshot from live services (`FeatureFlagService`, `AppVersionGateService`, `CircuitBreaker`, `ConnectivityService`, WAL/outbox counters). `zuraffa_observability` spans wrap catalog fetch and checkout; the diagnostic export reads the flight recorder and applies PII redaction (emails/names removed, order IDs/SKUs preserved).
- **Rationale**: the services exist in `zuraffa_core`; the dashboard package is the tile model. Redaction is asserted against fixtures, which is the only way SC-006 is measurable.
- **Alternatives considered**: a hand-built dashboard grid (duplicates the fleet package).

## D10. Exact-API pinning during the loop

- **Decision**: before each behavior's test is written, the loop reads the relevant package source in the local checkout to pin constructor/parameter names; the tdd profile records the verified commands.
- **Rationale**: fleet APIs move fast (dev.49 today), and the plan keeps capability-level names - the loop pins exact signatures just in time.
- **Alternatives considered**: freezing the APIs in this document now (guaranteed staleness by the next fleet release).
