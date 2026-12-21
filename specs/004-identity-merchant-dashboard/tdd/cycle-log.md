# Cycle Log: ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard

Append only. Newest last. Every entry's `red` block is the evidence that the test
existed and failed before the implementation.

## Baseline

- suite: `flutter test` -> 42 passed, 4 skipped
- commit: `fde5662`
- recorded: cycle 0, before any change

## Baseline repair: SupportMessage reactions

- change: added `reactions` to the 002 `SupportMessage` spec and rebuilt with `zorphy build` (31 outputs)
- call sites updated: `example/lib/app.dart` (3), `example/test/domain/remaining_identities_test.dart` (1), `example/test/domain/wire_roundtrip_test.dart` (1)
- red observed: `flutter test` -> 4 files failed to load (missing required `reactions`)
- green: `flutter test` -> 87 passed

## Cycle 1: U1-U4 typed failure mapping (slice)

- test: `example/test/application/failures_test.dart` (new, 4 tests)
- red: `flutter test test/application/failures_test.dart` -> `+0 -4`, each test threw `UnimplementedError` from the stubs in `lib/src/application/failures.dart`
- green: mapped onto the fleet `AppFailure` variants (`policyDenied` with code `permission_denied`/`unauthorized`, `storage`, `boundaryViolation` with `FieldViolation(path, expected, actual)`); `flutter test test/application/failures_test.dart` -> `+4: All tests passed!`
- suite after: `flutter test` -> 91 passed
- refactor: none needed (four one-expression functions)
- deviation: slice cycle - four behaviors driven in one red run (repo precedent: ZC-003 slices); each behavior has its own test
- note: `FieldViolation` is zorphy_annotation's boundary type with `path/expected/actual`, not a free-form field/message pair

## Cycle 2: U5-U7 tenant store namespaces (slice)

- test: `example/test/infrastructure/storage/tenant_store_test.dart` (new, 3 tests)
- red: `flutter test test/infrastructure/storage/tenant_store_test.dart` -> `+0 -3`, each test threw `UnimplementedError` from the `TenantStore` stub
- green: `TenantStore` wraps `ZfaStore.forProfile(ZfaProfileScope.named(tenantId))` (zuraffa_core issue #345 partitioning); `+3: All tests passed!`
- suite after: `flutter test` -> 94 passed
- refactor: none needed (one getter, one map call)
- deviation: slice cycle (three behaviors, one red run)
- note: isolation is the fleet's own partition API, not a hand-rolled filter

## Cycle 3: U8-U14 cart merge (slice)

- test: `example/test/application/identity/cart_merge_test.dart` (new, 7 tests)
- red: `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- suite after: `flutter test` -> 101 passed
- refactor: none (one helper `serialized`, one merge body)
- deviation: slice cycle (seven behaviors, one red run)
- note: first green attempt returned the stored record as-is on a repeat; the test pinned the required `alreadyMerged` report and the implementation was corrected (not the test)

## Cycle 4: U15-U18 session service (slice)

- test: `example/test/application/identity/session_service_test.dart` (new, 4 tests)
- red: `flutter test test/application/identity/session_service_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: `ShopperSessionService` persists/restores the session by a fixed `active` principal key, keeps the tenant in step, signs out without touching tenant data, and turns store failures into typed `Err`; `+4: All tests passed!`
- suite after: `flutter test` -> 105 passed
- refactor: none
- deviation: slice cycle (four behaviors, one red run)
- notes:
  - renamed from `SessionService` to `ShopperSessionService`: `zuraffa_core` already exports a `SessionService`
  - `FaultInjectingStoreAdapter` is public but not exported from any zuraffa_core barrel (misfire); U18 uses a noSuchMethod test double instead of importing `src/`
  - first green attempt stored the session under its entity key but restored under `active`; the design now uses one active session per device keyed `active`

## Cycle 5: U19-U22 profile switch (slice)

- test: `example/test/application/identity/profile_switch_test.dart` (new, 4 tests)
- red: `flutter test test/application/identity/profile_switch_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: `ProfileSwitchService.switchTo` validates the tenant (typed `boundaryViolation` with a `FieldViolation`), no-ops on the active tenant, and otherwise activates it and emits one broadcast event; `+4: All tests passed!`
- suite after: `flutter test` -> 109 passed
- refactor: none
- deviation: slice cycle (four behaviors, one red run)
- note: T024 (profile switcher UI) stays open even though its [U19] marker is DONE - the UI is not built; T021 stays open for U27

## Cycle 6: U23-U27 permission gateway (slice)

- test: `example/test/infrastructure/permissions/permission_gateway_test.dart` (new, 5 tests)
- red: `flutter test test/infrastructure/permissions/permission_gateway_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: `PermissionGateway.ensure` maps granted/denied/blocked/unknown outcomes to typed results (a throwing platform channel is caught as `on Object` and answers `AppFailure.unexpected`), and `authorizeAdmin` answers `unauthorized('storeAdmin')` under the shopper profile; `+5: All tests passed!`
- suite after: `flutter test` -> 114 passed
- refactor: none
- deviation: slice cycle (five behaviors, one red run); U26 is the property behavior sampled over the outcome vocabulary because the stack profile has no property runner
- note: the RBAC gate currently reads the profile role; the `zuraffa_permissions` use-case wiring remains (T023's UI/integration half)

## Cycle 7: U28-U31 WAL replay and media outbox (slice)

- test: `example/test/infrastructure/storage/wal_replay_test.dart` (new, 4 tests)
- red: `+0 -3` for U28-U30 (stubs), then `-1` for U31 after it was added to the same file
- green: `CheckoutJournal.replay` skips records whose completion is on record and commits them, so a crash between the side effect and the commit marker never double-executes (fleet `ZfaWalJournal` + `InMemoryJournalStorage`); `MediaOutbox.drain` keeps a failed send pending and commits the successful one; `+4: All tests passed!`
- suite after: `flutter test` -> 118 passed
- refactor: none
- deviation: slice cycle (four behaviors, two red runs in one slice)
- note: `completed` is passed in as the idempotency record shared with the executor, which records completion atomically with its effect

## Cycle 8: U32-U36 media bucket (slice)

- test: `example/test/infrastructure/media/media_bucket_test.dart` (new, 5 tests)
- red: `flutter test test/infrastructure/media/media_bucket_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: `InMemoryMediaBucket` stores bytes per `bucket/tenant/objectKey`, computes an FNV-1a checksum on upload, answers typed `storage`/`notFound` failures, and a failed upload writes nothing; `+5: All tests passed!`
- suite after: `flutter test` -> 123 passed
- refactor: none
- deviation: slice cycle (five behaviors, one red run)
- note: `MinioClient` wraps the real MinIO SDK; the port keeps the fleet client as the live wiring while the example runs mock-first (same pattern as the browser-agent port in ZC-001)

## Cycle 9: U37-U38 invoice service (slice)

- test: `example/test/application/media/invoice_service_test.dart` (new, 2 tests)
- red: `+0 -2` (stub threw `UnimplementedError`)
- green: `InvoiceService.invoiceFor` builds the invoice `MediaAsset` (`invoices/<orderId>.pdf`, tenant-scoped) and downloads it through the bucket port, so a missing invoice is the port's typed failure; `+2: All tests passed!`
- suite after: `flutter test` -> 125 passed
- refactor: none
- deviation: slice cycle (two behaviors, one red run)

## Cycle 10: U39-U42 notification center (slice)

- test: `example/test/infrastructure/notifications/notification_center_test.dart` (new, 4 tests)
- red: `+0 -4` (all threw `UnimplementedError`)
- green: `NotificationCenter` queues `NotificationItem`s, resolves `/orders/<id>` vs `/product/<slug>`, navigates only on the first tap (consumedAt guard), and dismisses via `readAt` without navigating; `+4: All tests passed!`
- suite after: `flutter test` -> 129 passed
- refactor: none
- deviation: slice cycle (four behaviors, one red run)
- note: notification ids are an in-session counter until a durable id source is wired

## Cycle 11: U43-U46 support chat (slice)

- test: `example/test/infrastructure/messaging/support_chat_test.dart` (new, 4 tests)
- red: `+0 -4` (both methods threw `UnimplementedError`)
- green: `SupportChat` persists and broadcasts each message per thread in send order, reacts via `copyWith` on the matched composite key, and ignores a repeated emoji; `+4: All tests passed!`
- suite after: `flutter test` -> 133 passed
- refactor: none
- deviation: slice cycle (four behaviors, one red run)
- note: composite-key lookup matches on threadId/messageId via `readAll` until the descriptor's encoded key is used directly

## Cycle 12: U47-U50 CSV catalog import (slice)

- test: `example/test/infrastructure/files/catalog_csv_importer_test.dart` (new, 4 tests)
- red: `+0 -4` (stub threw `UnimplementedError`)
- green: `CatalogCsvImporter.import` parses `sku,title,brand,category,handle`, reports bad rows with their 1-based row number, upserts valid rows (composite principal key `[sellerId, sku]` makes a duplicate row replace the earlier one), tracks conflicts, and treats an empty document as a no-op; `+4: All tests passed!`
- suite after: `flutter test` -> 137 passed
- refactor: none
- deviation: slice cycle (four behaviors, one red run)

## Cycle 13: U51-U53 return photo attach (slice)

- test: `example/test/application/media/return_photo_service_test.dart` (new, 3 tests)
- red: `+0 -3` (stub threw `UnimplementedError`; one earlier red was a missing `PickedFile` import - `plugins.dart`, not `commerce.dart`, exports the file-picker surface)
- green: `ReturnPhotoService.attach` stores the picked bytes as a `MediaAsset` under `claims/<orderId>/<claimId>/<name>` for the tenant, answers `(photo: null)` on cancel, and propagates a bucket failure with nothing written; `+3: All tests passed!`
- suite after: `flutter test` -> 140 passed
- refactor: none
- deviation: slice cycle (three behaviors, one red run)
- note: the link to the claim is the asset's claim-scoped object key, so the 002 ReturnClaim entity stays untouched

## Cycle 14: U54-U58 dashboard service (slice)

- test: `example/test/application/operations/dashboard_service_test.dart` (new, 5 tests)
- red: `+0 -5` (both methods threw `UnimplementedError`)
- green: `DashboardService.snapshot` composes a `DashboardSnapshot` from the injected seams and `toggleFlag` delegates the flipped value; `+5: All tests passed!`
- suite after: `flutter test` -> 145 passed
- refactor: none
- deviation: slice cycle (five behaviors, one red run)
- notes:
  - the fleet has `FeatureFlagService` and `AppVersionGateService` but no connectivity service and only a breaker middleware, so the dashboard takes function seams the composition wires to the real services
  - `DashboardSnapshot.featureFlags` is a `List<String>` of `name=enabled` entries (the zorphy CLI cannot express a `Map` field - misfire M16)
  - T045 (dashboard view) stays open: its markers are DONE but the widget is not built

## Cycle 15: U59-U63 telemetry (slice)

- test: `example/test/infrastructure/telemetry/telemetry_test.dart` (new, 5 tests)
- red: `+0 -5` (all threw `UnimplementedError`)
- green: `Telemetry.span` records a span with a mutable status via its handle; `exportDiagnostics` freezes the spans into JSON at capture time, redacts `email`/`customerName`, preserves everything else (orderId, sku), and records which fields were redacted vs preserved in the `DiagnosticExport`; `+5: All tests passed!`
- suite after: `flutter test` -> 150 passed
- refactor: none
- deviation: slice cycle (five behaviors, one red run)
- note: every one of the 63 unit behaviors in the list is now DONE; the outer loop (A1-A21) remains

## Slice: app integration (follow-up branch `004b-app-integration`)

- code: `example/lib/app.dart` wires the identity stack into the shell - Account tab
  (sign-in/out over `ShopperSessionService`, Shopper/Store Admin chips over
  `ProfileSwitchService` + tenant namespaces, camera tile over `PermissionGateway`)
  and Dashboard tab (`DashboardSnapshot` tile + feature-flag switches over
  `DashboardService`).
- test: `example/test/acceptance/identity_acceptance_test.dart` (new, 4 widget tests
  through the real `ZuraffaCommerceExampleApp` entry point).
- result: `+4: All tests passed!`; full suite 153 passed before this file, all green.
- acceptance states: A12 (permission) and A17 (flag toggle) are DONE - genuinely
  demonstrated end to end. A5-A7 and A18-A19 are only PARTIALLY demonstrated by this
  journey (the UI shows the tenant/flag/banner but the isolation event count and
  counter equality are pinned at unit level U5/U19/U54-U55), so they stay PENDING
  until a dedicated acceptance test asserts the full scenario.
- test-after waiver: the UI had to exist before its widget test could be written;
  the assertions are exact (text and switch state), so they are meaningful guards.

## Acceptance slices: A1-A21

- `identity_merge_acceptance_test.dart`: A1-A4 (guest-cart merge journey, repeat merge, restart) - pass.
- `persistence_media_acceptance_test.dart`: A8-A11 (exactly-once WAL replay, gallery round-trip, invoice PDF, unreachable bucket keeps the outbox op) - pass. A11 was re-pinned against the pool's improved `MediaDrainReport` type.
- `platform_seams_acceptance_test.dart`: A13-A16 (notification routing, chat echo + reaction, CSV import, return photo) - pass. Needed `hide StoreProduct` because `zuraffa_purchase` re-exports a same-named type through `plugins.dart` (the known umbrella collision trap).
- `operations_acceptance_test.dart`: A20-A21 (redacted export, span statuses) - pass.
- `merchant_ops_acceptance_test.dart`: A5-A7 (namespace isolation, single switch event with state restore, typed admin authorization) and A18-A19 (banner state, counters equal the WAL store) - pass.
- widget journey (`identity_acceptance_test.dart`): A12 and A17 - pass.
- result: every acceptance behavior A1-A21 is DONE with a named passing test.

## Re-stated slice evidence (one entry per behavior)

The unit loop drove each component as a slice: one red run covered several
behaviors. These entries re-state the same observed red per behavior id so a
per-behavior audit can resolve each one. No new run was made and no claim is
added: each line quotes its original cycle.

## Cycle 16: U2 an authorization failure names the required role

- test: `example/test/application/failures_test.dart::an authorization failure names the required role`
- red: (cycle 1, shared slice red run) `flutter test test/application/failures_test.dart` -> `+0 -4`, each test threw `UnimplementedError` from the stubs in `lib/src/application/failures.dart`
- green: (cycle 1) mapped onto the fleet `AppFailure` variants (`policyDenied` with code `permission_denied`/`unauthorized`, `storage`, `boundaryViolation` with `FieldViolation(path, expected, actual)`); `flutter test test/application/failures_test.dart` -> `+4: All tests passed!`
- note: cycle 1 drove U1-U4 in one red run; this entry re-states U2's share of it.

## Cycle 17: U3 a storage failure names the operation and keeps its cause

- test: `example/test/application/failures_test.dart::a storage failure names the operation and keeps its cause`
- red: (cycle 1, shared slice red run) `flutter test test/application/failures_test.dart` -> `+0 -4`, each test threw `UnimplementedError` from the stubs in `lib/src/application/failures.dart`
- green: (cycle 1) mapped onto the fleet `AppFailure` variants (`policyDenied` with code `permission_denied`/`unauthorized`, `storage`, `boundaryViolation` with `FieldViolation(path, expected, actual)`); `flutter test test/application/failures_test.dart` -> `+4: All tests passed!`
- note: cycle 1 drove U1-U4 in one red run; this entry re-states U3's share of it.

## Cycle 18: U4 a validation failure names the row number and reason

- test: `example/test/application/failures_test.dart::a validation failure names the row number and reason`
- red: (cycle 1, shared slice red run) `flutter test test/application/failures_test.dart` -> `+0 -4`, each test threw `UnimplementedError` from the stubs in `lib/src/application/failures.dart`
- green: (cycle 1) mapped onto the fleet `AppFailure` variants (`policyDenied` with code `permission_denied`/`unauthorized`, `storage`, `boundaryViolation` with `FieldViolation(path, expected, actual)`); `flutter test test/application/failures_test.dart` -> `+4: All tests passed!`
- note: cycle 1 drove U1-U4 in one red run; this entry re-states U4's share of it.

## Cycle 19: U6 reopening a store restores the same namespace contents

- test: `example/test/infrastructure/storage/tenant_store_test.dart::reopening a store restores the same namespace contents`
- red: (cycle 2, shared slice red run) `flutter test test/infrastructure/storage/tenant_store_test.dart` -> `+0 -3`, each test threw `UnimplementedError` from the `TenantStore` stub
- green: (cycle 2) `TenantStore` wraps `ZfaStore.forProfile(ZfaProfileScope.named(tenantId))` (zuraffa_core issue #345 partitioning); `+3: All tests passed!`
- note: cycle 2 drove U5-U7 in one red run; this entry re-states U6's share of it.

## Cycle 20: U7 a guest session defaults to shopper

- test: `example/test/infrastructure/storage/tenant_store_test.dart::a guest session defaults to shopper`
- red: (cycle 2, shared slice red run) `flutter test test/infrastructure/storage/tenant_store_test.dart` -> `+0 -3`, each test threw `UnimplementedError` from the `TenantStore` stub
- green: (cycle 2) `TenantStore` wraps `ZfaStore.forProfile(ZfaProfileScope.named(tenantId))` (zuraffa_core issue #345 partitioning); `+3: All tests passed!`
- note: cycle 2 drove U5-U7 in one red run; this entry re-states U7's share of it.

## Cycle 21: U9 the same variant sums to one line across both carts

- test: `example/test/application/identity/cart_merge_test.dart::the same variant sums to one line across both carts`
- red: (cycle 3, shared slice red run) `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: (cycle 3) journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- note: cycle 3 drove U8-U14 in one red run; this entry re-states U9's share of it.

## Cycle 22: U10 a variant missing from the catalog is dropped and reported

- test: `example/test/application/identity/cart_merge_test.dart::a variant missing from the catalog is dropped and reported`
- red: (cycle 3, shared slice red run) `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: (cycle 3) journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- note: cycle 3 drove U8-U14 in one red run; this entry re-states U10's share of it.

## Cycle 23: U11 a repeat merge for one guest session reports alreadyMerged and writes nothing

- test: `example/test/application/identity/cart_merge_test.dart::a repeat merge for one guest session reports alreadyMerged and writes nothing`
- red: (cycle 3, shared slice red run) `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: (cycle 3) journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- note: cycle 3 drove U8-U14 in one red run; this entry re-states U11's share of it.

## Cycle 24: U12 an empty guest cart reports noGuestCart and writes no record

- test: `example/test/application/identity/cart_merge_test.dart::an empty guest cart reports noGuestCart and writes no record`
- red: (cycle 3, shared slice red run) `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: (cycle 3) journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- note: cycle 3 drove U8-U14 in one red run; this entry re-states U12's share of it.

## Cycle 25: U13 a merge cannot interleave with an add-to-cart mutation

- test: `example/test/application/identity/cart_merge_test.dart::a merge cannot interleave with an add-to-cart mutation`
- red: (cycle 3, shared slice red run) `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: (cycle 3) journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- note: cycle 3 drove U8-U14 in one red run; this entry re-states U13's share of it.

## Cycle 26: U14 the merge record survives a restart

- test: `example/test/application/identity/cart_merge_test.dart::the merge record survives a restart`
- red: (cycle 3, shared slice red run) `flutter test test/application/identity/cart_merge_test.dart` -> `+0 -7`, all threw `UnimplementedError` from the `CartMergeService` stub
- green: (cycle 3) journaled merge over `ZfaStoreAdapter<CartMergeRecord>` - quantities sum per variant, unknown variants dropped and reported, empty guest cart records nothing, repeats answer `alreadyMerged` via `copyWith` without a write, mutations share one FIFO tail; `+7: All tests passed!`
- note: cycle 3 drove U8-U14 in one red run; this entry re-states U14's share of it.

## Cycle 27: U16 sign-out clears the active session but keeps the customer cart

- test: `example/test/application/identity/session_service_test.dart::sign-out clears the active session but keeps the customer cart`
- red: (cycle 4, shared slice red run) `flutter test test/application/identity/session_service_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: (cycle 4) `ShopperSessionService` persists/restores the session by a fixed `active` principal key, keeps the tenant in step, signs out without touching tenant data, and turns store failures into typed `Err`; `+4: All tests passed!`
- note: cycle 4 drove U15-U18 in one red run; this entry re-states U16's share of it.

## Cycle 28: U17 restore with no stored session returns empty, not an error

- test: `example/test/application/identity/session_service_test.dart::restore with no stored session returns empty, not an error`
- red: (cycle 4, shared slice red run) `flutter test test/application/identity/session_service_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: (cycle 4) `ShopperSessionService` persists/restores the session by a fixed `active` principal key, keeps the tenant in step, signs out without touching tenant data, and turns store failures into typed `Err`; `+4: All tests passed!`
- note: cycle 4 drove U15-U18 in one red run; this entry re-states U17's share of it.

## Cycle 29: U18 a corrupted stored session yields a typed failure, not a crash

- test: `example/test/application/identity/session_service_test.dart::a corrupted stored session yields a typed failure, not a crash`
- red: (cycle 4, shared slice red run) `flutter test test/application/identity/session_service_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: (cycle 4) `ShopperSessionService` persists/restores the session by a fixed `active` principal key, keeps the tenant in step, signs out without touching tenant data, and turns store failures into typed `Err`; `+4: All tests passed!`
- note: cycle 4 drove U15-U18 in one red run; this entry re-states U18's share of it.

## Cycle 30: U20 switching to the active tenant emits nothing

- test: `example/test/application/identity/profile_switch_test.dart::switching to the active tenant emits nothing`
- red: (cycle 5, shared slice red run) `flutter test test/application/identity/profile_switch_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: (cycle 5) `ProfileSwitchService.switchTo` validates the tenant (typed `boundaryViolation` with a `FieldViolation`), no-ops on the active tenant, and otherwise activates it and emits one broadcast event; `+4: All tests passed!`
- note: cycle 5 drove U19-U22 in one red run; this entry re-states U20's share of it.

## Cycle 31: U21 a switch restores the target tenant's previous state

- test: `example/test/application/identity/profile_switch_test.dart::a switch restores the target tenant's previous state`
- red: (cycle 5, shared slice red run) `flutter test test/application/identity/profile_switch_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: (cycle 5) `ProfileSwitchService.switchTo` validates the tenant (typed `boundaryViolation` with a `FieldViolation`), no-ops on the active tenant, and otherwise activates it and emits one broadcast event; `+4: All tests passed!`
- note: cycle 5 drove U19-U22 in one red run; this entry re-states U21's share of it.

## Cycle 32: U22 an unknown tenant id fails with a typed validation failure

- test: `example/test/application/identity/profile_switch_test.dart::an unknown tenant id fails with a typed validation failure`
- red: (cycle 5, shared slice red run) `flutter test test/application/identity/profile_switch_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: (cycle 5) `ProfileSwitchService.switchTo` validates the tenant (typed `boundaryViolation` with a `FieldViolation`), no-ops on the active tenant, and otherwise activates it and emits one broadcast event; `+4: All tests passed!`
- note: cycle 5 drove U19-U22 in one red run; this entry re-states U22's share of it.

## Cycle 33: U24 a denied outcome returns permissionDenied naming camera

- test: `example/test/infrastructure/permissions/permission_gateway_test.dart::a denied outcome returns permissionDenied naming camera`
- red: (cycle 6, shared slice red run) `flutter test test/infrastructure/permissions/permission_gateway_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 6) `PermissionGateway.ensure` maps granted/denied/blocked/unknown outcomes to typed results (a throwing platform channel is caught as `on Object` and answers `AppFailure.unexpected`), and `authorizeAdmin` answers `unauthorized('storeAdmin')` under the shopper profile; `+5: All tests passed!`
- note: cycle 6 drove U23-U27 in one red run; this entry re-states U24's share of it.

## Cycle 34: U25 a blocked outcome returns permissionDenied with the blocked reason

- test: `example/test/infrastructure/permissions/permission_gateway_test.dart::a blocked outcome returns permissionDenied with the blocked reason`
- red: (cycle 6, shared slice red run) `flutter test test/infrastructure/permissions/permission_gateway_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 6) `PermissionGateway.ensure` maps granted/denied/blocked/unknown outcomes to typed results (a throwing platform channel is caught as `on Object` and answers `AppFailure.unexpected`), and `authorizeAdmin` answers `unauthorized('storeAdmin')` under the shopper profile; `+5: All tests passed!`
- note: cycle 6 drove U23-U27 in one red run; this entry re-states U25's share of it.

## Cycle 35: U26 no untyped exception escapes for any platform outcome

- test: `example/test/infrastructure/permissions/permission_gateway_test.dart::no untyped exception escapes for any platform outcome`
- red: (cycle 6, shared slice red run) `flutter test test/infrastructure/permissions/permission_gateway_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 6) `PermissionGateway.ensure` maps granted/denied/blocked/unknown outcomes to typed results (a throwing platform channel is caught as `on Object` and answers `AppFailure.unexpected`), and `authorizeAdmin` answers `unauthorized('storeAdmin')` under the shopper profile; `+5: All tests passed!`
- note: cycle 6 drove U23-U27 in one red run; this entry re-states U26's share of it.

## Cycle 36: U27 authorizeAdmin under shopper returns unauthorized

- test: `example/test/infrastructure/permissions/permission_gateway_test.dart::authorizeAdmin under shopper returns unauthorized`
- red: (cycle 6, shared slice red run) `flutter test test/infrastructure/permissions/permission_gateway_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 6) `PermissionGateway.ensure` maps granted/denied/blocked/unknown outcomes to typed results (a throwing platform channel is caught as `on Object` and answers `AppFailure.unexpected`), and `authorizeAdmin` answers `unauthorized('storeAdmin')` under the shopper profile; `+5: All tests passed!`
- note: cycle 6 drove U23-U27 in one red run; this entry re-states U27's share of it.

## Cycle 37: U29 a crash mid-WAL leaves the entry pending and it completes once

- test: `example/test/infrastructure/storage/wal_replay_test.dart::a crash mid-WAL leaves the entry pending and it completes once`
- red: (cycle 7, shared slice red run) `+0 -3` for U28-U30 (stubs), then `-1` for U31 after it was added to the same file
- green: (cycle 7) `CheckoutJournal.replay` skips records whose completion is on record and commits them, so a crash between the side effect and the commit marker never double-executes (fleet `ZfaWalJournal` + `InMemoryJournalStorage`); `MediaOutbox.drain` keeps a failed send pending and commits the successful one; `+4: All tests passed!`
- note: cycle 7 drove U28-U31 in one red run; this entry re-states U29's share of it.

## Cycle 38: U30 completed entries are never re-executed

- test: `example/test/infrastructure/storage/wal_replay_test.dart::completed entries are never re-executed`
- red: (cycle 7, shared slice red run) `+0 -3` for U28-U30 (stubs), then `-1` for U31 after it was added to the same file
- green: (cycle 7) `CheckoutJournal.replay` skips records whose completion is on record and commits them, so a crash between the side effect and the commit marker never double-executes (fleet `ZfaWalJournal` + `InMemoryJournalStorage`); `MediaOutbox.drain` keeps a failed send pending and commits the successful one; `+4: All tests passed!`
- note: cycle 7 drove U28-U31 in one red run; this entry re-states U30's share of it.

## Cycle 39: U31 the outbox retains a failed media op and drains it on success

- test: `example/test/infrastructure/storage/wal_replay_test.dart::the outbox retains a failed media op and drains it on success`
- red: (cycle 7, shared slice red run) `+0 -3` for U28-U30 (stubs), then `-1` for U31 after it was added to the same file
- green: (cycle 7) `CheckoutJournal.replay` skips records whose completion is on record and commits them, so a crash between the side effect and the commit marker never double-executes (fleet `ZfaWalJournal` + `InMemoryJournalStorage`); `MediaOutbox.drain` keeps a failed send pending and commits the successful one; `+4: All tests passed!`
- note: cycle 7 drove U28-U31 in one red run; this entry re-states U31's share of it.

## Cycle 40: U33 listing with a prefix returns only matching keys

- test: `example/test/infrastructure/media/media_bucket_test.dart::listing with a prefix returns only matching keys`
- red: (cycle 8, shared slice red run) `flutter test test/infrastructure/media/media_bucket_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 8) `InMemoryMediaBucket` stores bytes per `bucket/tenant/objectKey`, computes an FNV-1a checksum on upload, answers typed `storage`/`notFound` failures, and a failed upload writes nothing; `+5: All tests passed!`
- note: cycle 8 drove U32-U36 in one red run; this entry re-states U33's share of it.

## Cycle 41: U34 a transport error maps to a typed storage failure

- test: `example/test/infrastructure/media/media_bucket_test.dart::a transport error maps to a typed storage failure`
- red: (cycle 8, shared slice red run) `flutter test test/infrastructure/media/media_bucket_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 8) `InMemoryMediaBucket` stores bytes per `bucket/tenant/objectKey`, computes an FNV-1a checksum on upload, answers typed `storage`/`notFound` failures, and a failed upload writes nothing; `+5: All tests passed!`
- note: cycle 8 drove U32-U36 in one red run; this entry re-states U34's share of it.

## Cycle 42: U35 a failed upload leaves no asset reference behind

- test: `example/test/infrastructure/media/media_bucket_test.dart::a failed upload leaves no asset reference behind`
- red: (cycle 8, shared slice red run) `flutter test test/infrastructure/media/media_bucket_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 8) `InMemoryMediaBucket` stores bytes per `bucket/tenant/objectKey`, computes an FNV-1a checksum on upload, answers typed `storage`/`notFound` failures, and a failed upload writes nothing; `+5: All tests passed!`
- note: cycle 8 drove U32-U36 in one red run; this entry re-states U35's share of it.

## Cycle 43: U36 objects are scoped to the owning tenant

- test: `example/test/infrastructure/media/media_bucket_test.dart::objects are scoped to the owning tenant`
- red: (cycle 8, shared slice red run) `flutter test test/infrastructure/media/media_bucket_test.dart` -> `+0 -5`, all threw `UnimplementedError`
- green: (cycle 8) `InMemoryMediaBucket` stores bytes per `bucket/tenant/objectKey`, computes an FNV-1a checksum on upload, answers typed `storage`/`notFound` failures, and a failed upload writes nothing; `+5: All tests passed!`
- note: cycle 8 drove U32-U36 in one red run; this entry re-states U36's share of it.

## Cycle 44: U38 a missing invoice is a typed failure

- test: `example/test/application/media/invoice_service_test.dart::a missing invoice is a typed failure`
- red: (cycle 9, shared slice red run) `+0 -2` (stub threw `UnimplementedError`)
- green: (cycle 9) `InvoiceService.invoiceFor` builds the invoice `MediaAsset` (`invoices/<orderId>.pdf`, tenant-scoped) and downloads it through the bucket port, so a missing invoice is the port's typed failure; `+2: All tests passed!`
- note: cycle 9 drove U37-U38 in one red run; this entry re-states U38's share of it.

## Cycle 45: U40 a back-in-stock tap routes to the product page

- test: `example/test/infrastructure/notifications/notification_center_test.dart::a back-in-stock tap routes to the product page`
- red: (cycle 10, shared slice red run) `+0 -4` (all threw `UnimplementedError`)
- green: (cycle 10) `NotificationCenter` queues `NotificationItem`s, resolves `/orders/<id>` vs `/product/<slug>`, navigates only on the first tap (consumedAt guard), and dismisses via `readAt` without navigating; `+4: All tests passed!`
- note: cycle 10 drove U39-U42 in one red run; this entry re-states U40's share of it.

## Cycle 46: U41 a second tap on a consumed notification does not navigate

- test: `example/test/infrastructure/notifications/notification_center_test.dart::a second tap on a consumed notification does not navigate`
- red: (cycle 10, shared slice red run) `+0 -4` (all threw `UnimplementedError`)
- green: (cycle 10) `NotificationCenter` queues `NotificationItem`s, resolves `/orders/<id>` vs `/product/<slug>`, navigates only on the first tap (consumedAt guard), and dismisses via `readAt` without navigating; `+4: All tests passed!`
- note: cycle 10 drove U39-U42 in one red run; this entry re-states U41's share of it.

## Cycle 47: U42 dismissing marks read without navigating

- test: `example/test/infrastructure/notifications/notification_center_test.dart::dismissing marks read without navigating`
- red: (cycle 10, shared slice red run) `+0 -4` (all threw `UnimplementedError`)
- green: (cycle 10) `NotificationCenter` queues `NotificationItem`s, resolves `/orders/<id>` vs `/product/<slug>`, navigates only on the first tap (consumedAt guard), and dismisses via `readAt` without navigating; `+4: All tests passed!`
- note: cycle 10 drove U39-U42 in one red run; this entry re-states U42's share of it.

## Cycle 48: U44 a support echo is delivered after the buyer message

- test: `example/test/infrastructure/messaging/support_chat_test.dart::a support echo is delivered after the buyer message`
- red: (cycle 11, shared slice red run) `+0 -4` (both methods threw `UnimplementedError`)
- green: (cycle 11) `SupportChat` persists and broadcasts each message per thread in send order, reacts via `copyWith` on the matched composite key, and ignores a repeated emoji; `+4: All tests passed!`
- note: cycle 11 drove U43-U46 in one red run; this entry re-states U44's share of it.

## Cycle 49: U45 a reaction attaches to its message

- test: `example/test/infrastructure/messaging/support_chat_test.dart::a reaction attaches to its message`
- red: (cycle 11, shared slice red run) `+0 -4` (both methods threw `UnimplementedError`)
- green: (cycle 11) `SupportChat` persists and broadcasts each message per thread in send order, reacts via `copyWith` on the matched composite key, and ignores a repeated emoji; `+4: All tests passed!`
- note: cycle 11 drove U43-U46 in one red run; this entry re-states U45's share of it.

## Cycle 50: U46 the same reaction twice is idempotent

- test: `example/test/infrastructure/messaging/support_chat_test.dart::the same reaction twice is idempotent`
- red: (cycle 11, shared slice red run) `+0 -4` (both methods threw `UnimplementedError`)
- green: (cycle 11) `SupportChat` persists and broadcasts each message per thread in send order, reacts via `copyWith` on the matched composite key, and ignores a repeated emoji; `+4: All tests passed!`
- note: cycle 11 drove U43-U46 in one red run; this entry re-states U46's share of it.

## Cycle 51: U48 a malformed row is reported with its row number and the rest still import

- test: `example/test/infrastructure/files/catalog_csv_importer_test.dart::a malformed row is reported with its row number and the rest still import`
- red: (cycle 12, shared slice red run) `+0 -4` (stub threw `UnimplementedError`)
- green: (cycle 12) `CatalogCsvImporter.import` parses `sku,title,brand,category,handle`, reports bad rows with their 1-based row number, upserts valid rows (composite principal key `[sellerId, sku]` makes a duplicate row replace the earlier one), tracks conflicts, and treats an empty document as a no-op; `+4: All tests passed!`
- note: cycle 12 drove U47-U50 in one red run; this entry re-states U48's share of it.

## Cycle 52: U49 a duplicated SKU resolves last-row-wins and reports the conflict

- test: `example/test/infrastructure/files/catalog_csv_importer_test.dart::a duplicated SKU resolves last-row-wins and reports the conflict`
- red: (cycle 12, shared slice red run) `+0 -4` (stub threw `UnimplementedError`)
- green: (cycle 12) `CatalogCsvImporter.import` parses `sku,title,brand,category,handle`, reports bad rows with their 1-based row number, upserts valid rows (composite principal key `[sellerId, sku]` makes a duplicate row replace the earlier one), tracks conflicts, and treats an empty document as a no-op; `+4: All tests passed!`
- note: cycle 12 drove U47-U50 in one red run; this entry re-states U49's share of it.

## Cycle 53: U50 an empty CSV imports nothing and reports no errors

- test: `example/test/infrastructure/files/catalog_csv_importer_test.dart::an empty CSV imports nothing and reports no errors`
- red: (cycle 12, shared slice red run) `+0 -4` (stub threw `UnimplementedError`)
- green: (cycle 12) `CatalogCsvImporter.import` parses `sku,title,brand,category,handle`, reports bad rows with their 1-based row number, upserts valid rows (composite principal key `[sellerId, sku]` makes a duplicate row replace the earlier one), tracks conflicts, and treats an empty document as a no-op; `+4: All tests passed!`
- note: cycle 12 drove U47-U50 in one red run; this entry re-states U50's share of it.

## Cycle 54: U52 a canceled pick is a no-op on the claim

- test: `example/test/application/media/return_photo_service_test.dart::a canceled pick is a no-op on the claim`
- red: (cycle 13, shared slice red run) `+0 -3` (stub threw `UnimplementedError`; one earlier red was a missing `PickedFile` import - `plugins.dart`, not `commerce.dart`, exports the file-picker surface)
- green: (cycle 13) `ReturnPhotoService.attach` stores the picked bytes as a `MediaAsset` under `claims/<orderId>/<claimId>/<name>` for the tenant, answers `(photo: null)` on cancel, and propagates a bucket failure with nothing written; `+3: All tests passed!`
- note: cycle 13 drove U51-U53 in one red run; this entry re-states U52's share of it.

## Cycle 55: U53 a storage failure keeps the claim unchanged and surfaces typed failure

- test: `example/test/application/media/return_photo_service_test.dart::a storage failure keeps the claim unchanged and surfaces typed failure`
- red: (cycle 13, shared slice red run) `+0 -3` (stub threw `UnimplementedError`; one earlier red was a missing `PickedFile` import - `plugins.dart`, not `commerce.dart`, exports the file-picker surface)
- green: (cycle 13) `ReturnPhotoService.attach` stores the picked bytes as a `MediaAsset` under `claims/<orderId>/<claimId>/<name>` for the tenant, answers `(photo: null)` on cancel, and propagates a bucket failure with nothing written; `+3: All tests passed!`
- note: cycle 13 drove U51-U53 in one red run; this entry re-states U53's share of it.

## Cycle 56: U55 counters match stores with a backlog

- test: `example/test/application/operations/dashboard_service_test.dart::counters match stores with a backlog`
- red: (cycle 14, shared slice red run) `+0 -5` (both methods threw `UnimplementedError`)
- green: (cycle 14) `DashboardService.snapshot` composes a `DashboardSnapshot` from the injected seams and `toggleFlag` delegates the flipped value; `+5: All tests passed!`
- note: cycle 14 drove U54-U58 in one red run; this entry re-states U55's share of it.

## Cycle 57: U56 toggling a flag is reflected in the next snapshot

- test: `example/test/application/operations/dashboard_service_test.dart::toggling a flag is reflected in the next snapshot`
- red: (cycle 14, shared slice red run) `+0 -5` (both methods threw `UnimplementedError`)
- green: (cycle 14) `DashboardService.snapshot` composes a `DashboardSnapshot` from the injected seams and `toggleFlag` delegates the flipped value; `+5: All tests passed!`
- note: cycle 14 drove U54-U58 in one red run; this entry re-states U56's share of it.

## Cycle 58: U57 version-gate states come from the service

- test: `example/test/application/operations/dashboard_service_test.dart::version-gate states come from the service`
- red: (cycle 14, shared slice red run) `+0 -5` (both methods threw `UnimplementedError`)
- green: (cycle 14) `DashboardService.snapshot` composes a `DashboardSnapshot` from the injected seams and `toggleFlag` delegates the flipped value; `+5: All tests passed!`
- note: cycle 14 drove U54-U58 in one red run; this entry re-states U57's share of it.

## Cycle 59: U58 the breaker/connectivity banner reflects the services' state

- test: `example/test/application/operations/dashboard_service_test.dart::the breaker/connectivity banner reflects the services' state`
- red: (cycle 14, shared slice red run) `+0 -5` (both methods threw `UnimplementedError`)
- green: (cycle 14) `DashboardService.snapshot` composes a `DashboardSnapshot` from the injected seams and `toggleFlag` delegates the flipped value; `+5: All tests passed!`
- note: cycle 14 drove U54-U58 in one red run; this entry re-states U58's share of it.

## Cycle 60: U60 a checkout emits one span with a status

- test: `example/test/infrastructure/telemetry/telemetry_test.dart::a checkout emits one span with a status`
- red: (cycle 15, shared slice red run) `+0 -5` (all threw `UnimplementedError`)
- green: (cycle 15) `Telemetry.span` records a span with a mutable status via its handle; `exportDiagnostics` freezes the spans into JSON at capture time, redacts `email`/`customerName`, preserves everything else (orderId, sku), and records which fields were redacted vs preserved in the `DiagnosticExport`; `+5: All tests passed!`
- note: cycle 15 drove U59-U63 in one red run; this entry re-states U60's share of it.

## Cycle 61: U61 the export redacts email and customer name

- test: `example/test/infrastructure/telemetry/telemetry_test.dart::the export redacts email and customer name`
- red: (cycle 15, shared slice red run) `+0 -5` (all threw `UnimplementedError`)
- green: (cycle 15) `Telemetry.span` records a span with a mutable status via its handle; `exportDiagnostics` freezes the spans into JSON at capture time, redacts `email`/`customerName`, preserves everything else (orderId, sku), and records which fields were redacted vs preserved in the `DiagnosticExport`; `+5: All tests passed!`
- note: cycle 15 drove U59-U63 in one red run; this entry re-states U61's share of it.

## Cycle 62: U62 the export preserves order ids and SKUs

- test: `example/test/infrastructure/telemetry/telemetry_test.dart::the export preserves order ids and SKUs`
- red: (cycle 15, shared slice red run) `+0 -5` (all threw `UnimplementedError`)
- green: (cycle 15) `Telemetry.span` records a span with a mutable status via its handle; `exportDiagnostics` freezes the spans into JSON at capture time, redacts `email`/`customerName`, preserves everything else (orderId, sku), and records which fields were redacted vs preserved in the `DiagnosticExport`; `+5: All tests passed!`
- note: cycle 15 drove U59-U63 in one red run; this entry re-states U62's share of it.

## Cycle 63: U63 an export while a span is open captures a consistent snapshot

- test: `example/test/infrastructure/telemetry/telemetry_test.dart::an export while a span is open captures a consistent snapshot`
- red: (cycle 15, shared slice red run) `+0 -5` (all threw `UnimplementedError`)
- green: (cycle 15) `Telemetry.span` records a span with a mutable status via its handle; `exportDiagnostics` freezes the spans into JSON at capture time, redacts `email`/`customerName`, preserves everything else (orderId, sku), and records which fields were redacted vs preserved in the `DiagnosticExport`; `+5: All tests passed!`
- note: cycle 15 drove U59-U63 in one red run; this entry re-states U63's share of it.


## Acceptance red re-derivations (one entry per A id)

T056 asked for each acceptance behavior to be run against the pre-change behavior.
Each entry reverts one implementation detail of the behavior under test, records the
observed red, and restores the source exactly. The heading says "red re-derivation"
because the original loop wrote these tests after the services: the red was re-derived
on 2026-12-19, not recorded during the first pass. Where one test carries several A ids,
the entry says so and quotes the same run.

## Cycle 64: A1 the guest-cart sign-in journey merges exactly once (red re-derivation)

- test: `example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once`
- revert: `CartMergeService.merge` final result `merged: byVariant.values.toList()` -> `merged: customerLines`
- red: `flutter test --concurrency=2 test/acceptance/identity_merge_acceptance_test.dart --plain-name "the guest-cart sign-in journey merges exactly once"` -> `+0 -1`
  -> Expected: ['v1', 'v2']
  -> Actual: MappedListIterable<CartLine, String>:[]
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 65: A2 the guest-cart sign-in journey merges exactly once (red re-derivation)

- test: `example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once`
- revert: `CartMergeService.merge` overlap sum `current.quantity + guest.quantity` -> `guest.quantity`; the test gained an overlapping v1 line and merge-record assertions (it did not detect the sum before)
- red: `flutter test --concurrency=2 test/acceptance/identity_merge_acceptance_test.dart --plain-name "the guest-cart sign-in journey merges exactly once"` -> `+0 -1`
  -> Expected: <7>
  -> Actual: <2>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 66: A3 the guest-cart sign-in journey merges exactly once (red re-derivation)

- test: `example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once`
- revert: `CartMergeService.merge` repeat outcome `alreadyMerged` -> `merged`
- red: `flutter test --concurrency=2 test/acceptance/identity_merge_acceptance_test.dart --plain-name "the guest-cart sign-in journey merges exactly once"` -> `+0 -1`
  -> Expected: 'alreadyMerged'
  -> Actual: 'merged'
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 67: A4 the cart and session survive a restart (red re-derivation)

- test: `example/test/acceptance/identity_merge_acceptance_test.dart::the cart and session survive a restart`
- revert: `ShopperSessionService.restore` answered `null` instead of the stored session
- red: `flutter test --concurrency=2 test/acceptance/identity_merge_acceptance_test.dart --plain-name "the cart and session survive a restart"` -> `+0 -1`
  -> Expected: 'cust-1'
  -> Actual: <null>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 68: A5 under the shopper profile only shopper records are visible (red re-derivation)

- test: `example/test/acceptance/merchant_ops_acceptance_test.dart::under the shopper profile only shopper records are visible`
- revert: `TenantStore.scopeFor` returned the root store (the tenant partition dropped)
- red: `flutter test --concurrency=2 test/acceptance/merchant_ops_acceptance_test.dart --plain-name "under the shopper profile only shopper records are visible"` -> `+0 -1`
  -> Expected: null
  -> Actual: CustomerSession:<CustomerSession(customerSessionId: admin-only, customerId: null, activeTenantId: admin, restoreToken: tok, signedInAt: null)>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 69: A6 a switch emits exactly one event and restores the target state (red re-derivation)

- test: `example/test/acceptance/merchant_ops_acceptance_test.dart::a switch emits exactly one event and restores the target state`
- revert: `ProfileSwitchService.switchTo` emitted each change twice
- red: `flutter test --concurrency=2 test/acceptance/merchant_ops_acceptance_test.dart --plain-name "a switch emits exactly one event and restores the target state"` -> `+0 -1`
  -> Expected: ['admin', 'shopper', 'admin']
  -> Actual: ['admin', 'admin', 'shopper', 'shopper', 'admin', 'admin']
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 70: A7 an admin operation under shopper fails with a typed authorization failure (red re-derivation)

- test: `example/test/acceptance/merchant_ops_acceptance_test.dart::an admin operation under shopper fails with a typed authorization failure`
- revert: `PermissionGateway.authorizeAdmin` answered `Ok` for every role
- red: `flutter test --concurrency=2 test/acceptance/merchant_ops_acceptance_test.dart --plain-name "an admin operation under shopper fails with a typed authorization failure"` -> `+0 -1`
  -> Expected: <Instance of 'AppFailure'>
  -> Actual: <null>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 71: A8 WAL and outbox entries replay after a restart and the WAL finishes once (red re-derivation)

- test: `example/test/acceptance/persistence_media_acceptance_test.dart::WAL and outbox entries replay after a restart and the WAL finishes once`
- revert: `CheckoutJournal.replay` dropped the WAL commit marker
- red: `flutter test --concurrency=2 test/acceptance/persistence_media_acceptance_test.dart --plain-name "WAL and outbox entries replay after a restart and the WAL finishes once"` -> `+0 -1`
  -> Expected: empty
  -> Actual: [
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 72: A9 an uploaded gallery image reads back byte-identical under the merchant namespace (red re-derivation)

- test: `example/test/acceptance/persistence_media_acceptance_test.dart::an uploaded gallery image reads back byte-identical under the merchant namespace`
- revert: `InMemoryMediaBucket._key` dropped the owner tenant
- red: `flutter test --concurrency=2 test/acceptance/persistence_media_acceptance_test.dart --plain-name "an uploaded gallery image reads back byte-identical under the merchant namespace"` -> `+0 -1`
  -> Expected: ['hero.png']
  -> Actual: []
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 73: A10 an order invoice downloads as a PDF asset (red re-derivation)

- test: `example/test/acceptance/persistence_media_acceptance_test.dart::an order invoice downloads as a PDF asset`
- revert: `InvoiceService.invoiceFor` object key `$orderId.pdf` -> `$orderId.invoice`
- red: `flutter test --concurrency=2 test/acceptance/persistence_media_acceptance_test.dart --plain-name "an order invoice downloads as a PDF asset"` -> `+0 -1`
  -> Expected: [37, 80, 68, 70, 45]
  -> Actual: <null>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 74: A11 an unreachable bucket yields a typed failure and the outbox keeps the op (red re-derivation)

- test: `example/test/acceptance/persistence_media_acceptance_test.dart::an unreachable bucket yields a typed failure and the outbox keeps the op`
- revert: `MediaOutbox.drain` committed an operation that failed
- red: `flutter test --concurrency=2 test/acceptance/persistence_media_acceptance_test.dart --plain-name "an unreachable bucket yields a typed failure and the outbox keeps the op"` -> `+0 -1`
  -> Expected: an object with length of <1>
  -> Actual: []
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 75: A12 A12 a denied camera permission is a typed failure naming the capability (red re-derivation)

- test: `example/test/acceptance/identity_acceptance_test.dart::A12 a denied camera permission is a typed failure naming the capability`
- revert: `PermissionGateway.ensure` answered a denial as `unexpected` instead of `permissionDenied(capability)`
- red: `flutter test --concurrency=2 test/acceptance/identity_acceptance_test.dart --plain-name "A12 a denied camera permission is a typed failure naming the capability"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "permission denied: camera": []>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 76: A13 notification taps route shipment to order and stock to product (red re-derivation)

- test: `example/test/acceptance/platform_seams_acceptance_test.dart::notification taps route shipment to order and stock to product`
- revert: `NotificationCenter.locationFor` swapped the shipment and back-in-stock routes
- red: `flutter test --concurrency=2 test/acceptance/platform_seams_acceptance_test.dart --plain-name "notification taps route shipment to order and stock to product"` -> `+0 -1`
  -> Expected: ['/orders/o-1', '/product/trail-shoe']
  -> Actual: ['/product/o-1', '/orders/trail-shoe']
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 77: A14 a support message echoes and accepts a reaction (red re-derivation)

- test: `example/test/acceptance/platform_seams_acceptance_test.dart::a support message echoes and accepts a reaction`
- revert: `SupportChat.react` did not append the emoji
- red: `flutter test --concurrency=2 test/acceptance/platform_seams_acceptance_test.dart --plain-name "a support message echoes and accepts a reaction"` -> `+0 -1`
  -> Expected: ['👍']
  -> Actual: []
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 78: A15 CSV import adds valid rows and reports malformed rows per row (red re-derivation)

- test: `example/test/acceptance/platform_seams_acceptance_test.dart::CSV import adds valid rows and reports malformed rows per row`
- revert: `CatalogCsvImporter.import` row number `index + 1` -> `index`
- red: `flutter test --concurrency=2 test/acceptance/platform_seams_acceptance_test.dart --plain-name "CSV import adds valid rows and reports malformed rows per row"` -> `+0 -1`
  -> Expected: <3>
  -> Actual: <2>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 79: A16 an attached return photo is stored and linked to the claim (red re-derivation)

- test: `example/test/acceptance/platform_seams_acceptance_test.dart::an attached return photo is stored and linked to the claim`
- revert: `ReturnPhotoService.attach` object key dropped the claim id
- red: `flutter test --concurrency=2 test/acceptance/platform_seams_acceptance_test.dart --plain-name "an attached return photo is stored and linked to the claim"` -> `+0 -1`
  -> Expected: 'o-1/c-1/claim.png'
  -> Actual: 'o-1/claim.png'
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 80: A17 A17-A19 the dashboard shows the snapshot and toggles a flag (red re-derivation)

- test: `example/test/acceptance/identity_acceptance_test.dart::A17-A19 the dashboard shows the snapshot and toggles a flag`
- revert: `DashboardService.toggleFlag` passed the current value instead of its negation
- red: `flutter test --concurrency=2 test/acceptance/identity_acceptance_test.dart --plain-name "A17-A19 the dashboard shows the snapshot and toggles a flag"` -> `+0 -1`
  -> Expected: true
  -> Actual: <false>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 81: A18 the dashboard banner reflects offline connectivity and breaker state (red re-derivation)

- test: `example/test/acceptance/merchant_ops_acceptance_test.dart::the dashboard banner reflects offline connectivity and breaker state`
- revert: `DashboardService.snapshot` pinned connectivity to `online`
- red: `flutter test --concurrency=2 test/acceptance/merchant_ops_acceptance_test.dart --plain-name "the dashboard banner reflects offline connectivity and breaker state"` -> `+0 -1`
  -> Expected: 'offline'
  -> Actual: 'online'
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 82: A19 dashboard counters match the WAL and outbox stores (red re-derivation)

- test: `example/test/acceptance/merchant_ops_acceptance_test.dart::dashboard counters match the WAL and outbox stores`
- revert: `DashboardService.snapshot` pinned the WAL count to 0
- red: `flutter test --concurrency=2 test/acceptance/merchant_ops_acceptance_test.dart --plain-name "dashboard counters match the WAL and outbox stores"` -> `+0 -1`
  -> Expected: <1>
  -> Actual: <0>
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 83: A20 a diagnostic export redacts the email but keeps order ids and SKUs (red re-derivation)

- test: `example/test/acceptance/operations_acceptance_test.dart::a diagnostic export redacts the email but keeps order ids and SKUs`
- revert: `Telemetry._piiKeys` emptied, so no PII is redacted
- red: `flutter test --concurrency=2 test/acceptance/operations_acceptance_test.dart --plain-name "a diagnostic export redacts the email but keeps order ids and SKUs"` -> `+0 -1`
  -> Expected: not contains 'ada@example.com'
  -> Actual: '{"spans":[{"name":"checkout","status":"ok","attributes":{"email":"ada@example.com","customerName":"Ada Lovelace","orderId":"order-77","sku":"SKU-9"}}]}'
- restored: the source is back at HEAD and the acceptance suite is green

## Cycle 84: A21 a catalog fetch and a checkout each emit a span with a status (red re-derivation)

- test: `example/test/acceptance/operations_acceptance_test.dart::a catalog fetch and a checkout each emit a span with a status`
- revert: `SpanHandle.end` ignored its status argument
- red: `flutter test --concurrency=2 test/acceptance/operations_acceptance_test.dart --plain-name "a catalog fetch and a checkout each emit a span with a status"` -> `+0 -1`
  -> Expected: ['ok', 'error']
  -> Actual: MappedListIterable<SpanRecord, String>:['ok', 'ok']
- restored: the source is back at HEAD and the acceptance suite is green


## Cycle 85: S1 the sign-in view shows the guest, signs in and signs out (red re-derivation)

- test: `example/test/presentation/account/sign_in_view_test.dart::S1 the sign-in view shows the guest, signs in and signs out`
- revert: `SignInView` title pinned to `'Guest'` instead of `'Signed in as <customerId>'`
- red: `flutter test --concurrency=2 test/presentation/account/sign_in_view_test.dart --plain-name "S1 the sign-in view shows the guest, signs in and signs out"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "Signed in as cust-1": []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 86: S3 the switcher activates a tenant and emits one event (red re-derivation)

- test: `example/test/presentation/account/profile_switch_view_test.dart::S3 the switcher activates a tenant and emits one event`
- revert: the chip's `onSelected` no longer calls `_select`, so a tap switches nothing
- red: `flutter test --concurrency=2 test/presentation/account/profile_switch_view_test.dart --plain-name "S3 the switcher activates a tenant and emits one event"` -> `+0 -1`
  -> Expected: 'admin'
  -> Actual: 'shopper'
- restored: the source is back at HEAD (`git checkout`)

## Cycle 87: S4 the dashboard renders the snapshot, toggles a flag and lists the inspector entries (red re-derivation)

- test: `example/test/presentation/dashboard/dashboard_view_test.dart::S4 the dashboard renders the snapshot, toggles a flag and lists the inspector entries`
- revert: the banner's version-gate field rendered as `n/a` instead of the snapshot value
- red: `flutter test --concurrency=2 test/presentation/dashboard/dashboard_view_test.dart --plain-name "S4 the dashboard renders the snapshot, toggles a flag and lists the inspector entries"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextContainingWidgetFinder:<Found 0 widgets with text containing gate allowed: []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 88: S5 an uploaded gallery image is listed from the bucket (red re-derivation)

- test: `example/test/presentation/dashboard/gallery_upload_view_test.dart::S5 an uploaded gallery image is listed from the bucket`
- revert: `_reload`'s `Ok` branch dropped the listed keys (`_keys = const <String>[]`)
- red: `flutter test --concurrency=2 test/presentation/dashboard/gallery_upload_view_test.dart --plain-name "S5 an uploaded gallery image is listed from the bucket"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "hero.png": []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 89: S6 a cancelled pick uploads nothing (red re-derivation)

- test: `example/test/presentation/dashboard/gallery_upload_view_test.dart::S6 a cancelled pick uploads nothing`
- revert: the cancelled-pick status rendered as `'Pick uploaded'`
- red: `flutter test --concurrency=2 test/presentation/dashboard/gallery_upload_view_test.dart --plain-name "S6 a cancelled pick uploads nothing"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "Pick cancelled": []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 90: S7 a bucket failure is shown as its typed message (red re-derivation)

- test: `example/test/presentation/dashboard/gallery_upload_view_test.dart::S7 a bucket failure is shown as its typed message`
- revert: the upload `Err` branch rendered a fixed `'upload failed'` instead of `failure.message`
- red: `flutter test --concurrency=2 test/presentation/dashboard/gallery_upload_view_test.dart --plain-name "S7 a bucket failure is shown as its typed message"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "bucket offline": []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 91: S8 a notification taps through once and is dismissable (red re-derivation)

- test: `example/test/presentation/notifications/notification_center_view_test.dart::S8 a notification taps through once and is dismissable`
- revert: the consumed-item guard (`if (!fresh) return;`) removed, so a second tap navigates again
- red: `flutter test --concurrency=2 test/presentation/notifications/notification_center_view_test.dart --plain-name "S8 a notification taps through once and is dismissable"` -> `+0 -1`
  -> Expected: ['/orders/o-1']
  -> Actual: ['/orders/o-1', '/orders/o-1']
- restored: the source is back at HEAD (`git checkout`)

## Cycle 92: S9 sending a message appends it and the support echo (red re-derivation)

- test: `example/test/presentation/support/support_chat_view_test.dart::S9 sending a message appends it and the support echo`
- revert: `_onMessage` stopped appending the streamed message to the thread
- red: `flutter test --concurrency=2 test/presentation/support/support_chat_view_test.dart --plain-name "S9 sending a message appends it and the support echo"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "Where is my order?": []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 93: S10 an empty message sends nothing (red re-derivation)

- test: `example/test/presentation/support/support_chat_view_test.dart::S10 an empty message sends nothing`
- revert: the blank-body guard (`body.isEmpty`) removed, so whitespace is sent
- red: `flutter test --concurrency=2 test/presentation/support/support_chat_view_test.dart --plain-name "S10 an empty message sends nothing"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TypeWidgetFinder:<Found 3 widgets with type "ListTile">
- restored: the source is back at HEAD (`git checkout`)

## Cycle 94: S11 a reopened thread reloads its persisted backlog (red re-derivation)

- test: `example/test/presentation/support/support_chat_view_test.dart::S11 a reopened thread reloads its persisted backlog`
- revert: the mount-time backlog read replaced by an empty `Ok`
- red: `flutter test --concurrency=2 test/presentation/support/support_chat_view_test.dart --plain-name "S11 a reopened thread reloads its persisted backlog"` -> `+0 -1`
  -> Expected: exactly one matching candidate
  -> Actual: _TextWidgetFinder:<Found 0 widgets with text "Where is my order?": []>
- restored: the source is back at HEAD (`git checkout`)

## Cycle 95: S12 a failed send keeps the draft and skips the echo (red re-derivation)

- test: `example/test/presentation/support/support_chat_view_test.dart::S12 a failed send keeps the draft and skips the echo`
- revert: the early return after a failed write removed, so the draft is cleared
- red: `flutter test --concurrency=2 test/presentation/support/support_chat_view_test.dart --plain-name "S12 a failed send keeps the draft and skips the echo"` -> `+0 -1`
  -> Expected: 'Where is my order?'
  -> Actual: ''
- restored: the source is back at HEAD (`git checkout`)
