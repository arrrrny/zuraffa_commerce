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

> Correction (2026-12-19, review round): cycles 16-24 originally carried
> placeholder entries (a literal `<view>` and one shared `+17` block). They are
> replaced below with re-captured per-behavior evidence: every red line is a
> real run of that behavior's test file with the named view absent, and every
> green line is a real run of that behavior alone (`--plain-name`). The
> aggregate `flutter test --concurrency=2 test/presentation` run at the original
> head was `+17: All tests passed!` across the 9 files.

## Cycle 16: S1 sign-in view widget test (issue 17)

- test: `example/test/presentation/account/sign_in_view_test.dart::S1 the sign-in view shows the guest, signs in and signs out` (new)
- red: `flutter test --concurrency=2 test/presentation/account/sign_in_view_test.dart` (view absent) -> `test/presentation/account/sign_in_view_test.dart:7:8: Error: Error when reading 'lib/src/presentation/account/sign_in_view.dart': No such file or directory`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S1 the sign-in' test/presentation/account/sign_in_view_test.dart` -> `+1: All tests passed!`
- note: the view was then registered in the shell; the acceptance widget journey (`identity_acceptance_test.dart`) and `widget_test.dart` stay green after the rewire.

## Cycle 17: S3 profile switch view widget test (issue 17)

- test: `example/test/presentation/account/profile_switch_view_test.dart::S3 the switcher activates a tenant and emits one event` (new)
- red: `flutter test --concurrency=2 test/presentation/account/profile_switch_view_test.dart` (view absent) -> `test/presentation/account/profile_switch_view_test.dart:7:8: Error: Error when reading 'lib/src/presentation/account/profile_switch_view.dart': No such file or directory`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S3 the switcher' test/presentation/account/profile_switch_view_test.dart` -> `+1: All tests passed!`
- note: same shell registration as cycle 16.

## Cycle 18: S4 dashboard view widget test (issue 17)

- test: `example/test/presentation/dashboard/dashboard_view_test.dart::S4 the dashboard renders the snapshot, toggles a flag and lists the inspector entries` (new)
- red: `flutter test --concurrency=2 test/presentation/dashboard/dashboard_view_test.dart` (view absent) -> `test/presentation/dashboard/dashboard_view_test.dart:7:8: Error: Error when reading 'lib/src/presentation/dashboard/dashboard_view.dart': No such file or directory`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S4 the dashboard' test/presentation/dashboard/dashboard_view_test.dart` -> `+1: All tests passed!`
- note: same shell registration as cycle 16.

## Cycle 19: S5 gallery upload widget test (issue 17)

- test: `example/test/presentation/dashboard/gallery_upload_view_test.dart::S5 an uploaded gallery image is listed from the bucket` (new)
- red: `flutter test --concurrency=2 test/presentation/dashboard/gallery_upload_view_test.dart` (view absent) -> `test/presentation/dashboard/gallery_upload_view_test.dart:8:8: Error: Error when reading 'lib/src/presentation/dashboard/gallery_upload_view.dart': No such file or directory`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S5 an uploaded' test/presentation/dashboard/gallery_upload_view_test.dart` -> `+1: All tests passed!`
- note: shared test file with cycles 20-21; each behavior was run alone for its green line.

## Cycle 20: S6 gallery cancel widget test (issue 17)

- test: `example/test/presentation/dashboard/gallery_upload_view_test.dart::S6 a cancelled pick uploads nothing` (new)
- red: same file and view as cycle 19 -> the identical load error naming `lib/src/presentation/dashboard/gallery_upload_view.dart`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S6 a cancelled' test/presentation/dashboard/gallery_upload_view_test.dart` -> `+1: All tests passed!`
- note: the red is file-level because a missing import fails the whole file; the behavior is named in the green run.

## Cycle 21: S7 gallery typed failure widget test (issue 17)

- test: `example/test/presentation/dashboard/gallery_upload_view_test.dart::S7 a bucket failure is shown as its typed message` (new)
- red: same file and view as cycle 19 -> the identical load error naming `lib/src/presentation/dashboard/gallery_upload_view.dart`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S7 a bucket failure' test/presentation/dashboard/gallery_upload_view_test.dart` -> `+1: All tests passed!`
- note: the red is file-level because a missing import fails the whole file; the behavior is named in the green run.

## Cycle 22: S8 notification center view widget test (issue 17)

- test: `example/test/presentation/notifications/notification_center_view_test.dart::S8 a notification taps through once and is dismissable` (new)
- red: `flutter test --concurrency=2 test/presentation/notifications/notification_center_view_test.dart` (view absent) -> `test/presentation/notifications/notification_center_view_test.dart:6:8: Error: Error when reading 'lib/src/presentation/notifications/notification_center_view.dart': No such file or directory`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S8 a notification' test/presentation/notifications/notification_center_view_test.dart` -> `+1: All tests passed!`
- note: same shell registration as cycle 16.

## Cycle 23: S9 support chat view send widget test (issue 17)

- test: `example/test/presentation/support/support_chat_view_test.dart::S9 sending a message appends it and the support echo` (new)
- red: `flutter test --concurrency=2 test/presentation/support/support_chat_view_test.dart` (view absent) -> `test/presentation/support/support_chat_view_test.dart:6:8: Error: Error when reading 'lib/src/presentation/support/support_chat_view.dart': No such file or directory`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S9 sending' test/presentation/support/support_chat_view_test.dart` -> `+1: All tests passed!`
- note: shared test file with cycle 24.

## Cycle 24: S10 support chat view empty send widget test (issue 17)

- test: `example/test/presentation/support/support_chat_view_test.dart::S10 an empty message sends nothing` (new)
- red: same file and view as cycle 23 -> the identical load error naming `lib/src/presentation/support/support_chat_view.dart`; `+0 -1: Some tests failed.`
- green: `flutter test --concurrency=2 --plain-name 'S10 an empty' test/presentation/support/support_chat_view_test.dart` -> `+1: All tests passed!`
- note: the red is file-level because a missing import fails the whole file; the behavior is named in the green run.

## Cycle 25: S11-S12 support chat review fixes (PR 34 review round)

- test: `example/test/presentation/support/support_chat_view_test.dart::S11 a reopened thread reloads its persisted backlog`, `::S12 a failed send keeps the draft and skips the echo` (new)
- red (against the pre-fix view at `732e347`):
  - `flutter test --concurrency=2 --plain-name S11 test/presentation/support/support_chat_view_test.dart` -> `Expected: exactly one matching candidate / Actual: _TextWidgetFinder:<Found 0 widgets with text "Where is my order?": []>`; `+0 -1: Some tests failed.`
  - `flutter test --concurrency=2 --plain-name S12 test/presentation/support/support_chat_view_test.dart` -> `Expected: exactly one matching candidate / Actual: _TextWidgetFinder:<Found 0 widgets with text "disk full": []>`; `+0 -1: Some tests failed.`
- green (with the fix): `S11` -> `+1: All tests passed!`; `S12` -> `+1: All tests passed!`; the whole file -> `+4: All tests passed!`
- refactor: the view reads the persisted backlog in `_openThread` and merges it by `messageId` with `initialMessages`, sorted by `sentAt`; `_send` keeps the draft and reports the typed failure when the first write fails.
- note: test-after for the fix (the tests were written in the same review round); the red above is the pre-fix run, so the guards are meaningful.
