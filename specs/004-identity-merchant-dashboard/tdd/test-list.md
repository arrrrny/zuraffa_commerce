---
feature: 004-identity-merchant-dashboard
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 21
planned_at: fde5662
updated_at: fde5662
suite_baseline: green
---

# Test List: ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard

## Outer loop: acceptance behaviors

One per acceptance scenario in `spec.md` (US1: 4, US2: 3, US3: 4, US4: 5, US5: 5 = 21). Each stays red until the feature works end to end through its real entry point. The scenario is named in the behavior text; `traces` cites the success criterion / functional requirement ids that exist in `spec.md`.

| id  | behavior                                                                                          | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| A1  | Guest lines reach the signed-in cart and the guest cart empties (US1 s1)                          | SC-001, FR-001 | example | DONE | `example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once` |
| A2  | An overlapping variant merges to one summed line with a merge record (US1 s2)                       | SC-001, FR-002 | example | DONE | `example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once` |
| A3  | Repeating sign-in for the same guest session changes nothing (US1 s3)                              | SC-001, FR-001 | example | DONE | `example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once` |
| A4  | The signed-in cart and session survive a restart (US1 s4)                                          | FR-003 | example | DONE | `example/test/acceptance/identity_merge_acceptance_test.dart::the cart and session survive a restart` |
| A5  | Under the shopper profile only shopper records are visible (US2 s1)                                 | SC-003, FR-004 | example | DONE | `example/test/acceptance/merchant_ops_acceptance_test.dart::under the shopper profile only shopper records are visible` |
| A6  | A switch emits exactly one event and restores the target state (US2 s2)                             | SC-003, FR-005 | example | DONE | `example/test/acceptance/merchant_ops_acceptance_test.dart::a switch emits exactly one event and restores the target state` |
| A7  | An admin operation under shopper fails with a typed authorization failure (US2 s3)                  | FR-005, FR-015 | example | DONE | `example/test/acceptance/merchant_ops_acceptance_test.dart::an admin operation under shopper fails with a typed authorization failure` |
| A8  | WAL and outbox entries replay after a restart and the WAL finishes once (US3 s1)                    | SC-002, FR-006 | example | DONE | `example/test/acceptance/persistence_media_acceptance_test.dart::WAL and outbox entries replay after a restart and the WAL finishes once` |
| A9  | An uploaded gallery image reads back byte-identical under the merchant namespace (US3 s2)           | FR-007 | example | DONE | `example/test/acceptance/persistence_media_acceptance_test.dart::an uploaded gallery image reads back byte-identical under the merchant namespace` |
| A10 | An order invoice downloads as a PDF asset (US3 s3)                                                  | FR-007 | example | DONE | `example/test/acceptance/persistence_media_acceptance_test.dart::an order invoice downloads as a PDF asset` |
| A11 | An unreachable bucket yields a typed failure and the outbox keeps the op (US3 s4)                   | FR-007, FR-015 | example | DONE | `example/test/acceptance/persistence_media_acceptance_test.dart::an unreachable bucket yields a typed failure and the outbox keeps the op` |
| A12 | A denied camera permission is a typed failure naming the capability (US4 s1)                        | SC-004, FR-008 | example | DONE | `example/test/acceptance/identity_acceptance_test.dart::A12 a denied camera permission is a typed failure naming the capability` |
| A13 | Notification taps route shipment→order and stock→product (US4 s2)                                   | FR-009 | example | DONE | `example/test/acceptance/platform_seams_acceptance_test.dart::notification taps route shipment to order and stock to product` |
| A14 | A support message echoes and accepts a reaction (US4 s3)                                            | FR-010 | example | DONE | `example/test/acceptance/platform_seams_acceptance_test.dart::a support message echoes and accepts a reaction` |
| A15 | CSV import adds valid rows and reports malformed rows per row (US4 s4)                              | FR-011 | example | DONE | `example/test/acceptance/platform_seams_acceptance_test.dart::CSV import adds valid rows and reports malformed rows per row` |
| A16 | An attached return photo is stored and linked to the claim (US4 s5)                                 | FR-012 | example | DONE | `example/test/acceptance/platform_seams_acceptance_test.dart::an attached return photo is stored and linked to the claim` |
| A17 | Toggling a flag changes the affected surface in-session (US5 s1)                                    | SC-005, FR-013 | example | DONE | `example/test/acceptance/identity_acceptance_test.dart::A17-A19 the dashboard shows the snapshot and toggles a flag` |
| A18 | The dashboard banner reflects offline connectivity and breaker state (US5 s2)                       | SC-005, FR-013 | example | DONE | `example/test/acceptance/merchant_ops_acceptance_test.dart::the dashboard banner reflects offline connectivity and breaker state` |
| A19 | Dashboard counters match the WAL and outbox stores (US5 s3)                                         | SC-005, FR-013 | example | DONE | `example/test/acceptance/merchant_ops_acceptance_test.dart::dashboard counters match the WAL and outbox stores` |
| A20 | A diagnostic export redacts the email but keeps order ids and SKUs (US5 s4)                         | SC-006, FR-014 | example | DONE | `example/test/acceptance/operations_acceptance_test.dart::a diagnostic export redacts the email but keeps order ids and SKUs` |
| A21 | A catalog fetch and a checkout each emit a span with a status (US5 s5)                              | FR-014 | example | DONE | `example/test/acceptance/operations_acceptance_test.dart::a catalog fetch and a checkout each emit a span with a status` |

## Inner loop: unit behaviors

Grouped by the component from `plan.md` / `contracts/public-api.md` that owns them. Paths relative to `example/`.

### `lib/src/application/failures.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U1  | A permission denial names the denied capability                 | FR-015 | example | DONE | `example/test/application/failures_test.dart::a permission denial names the denied capability` |
| U2  | An authorization failure names the required role                | FR-005 | example | DONE | `example/test/application/failures_test.dart::an authorization failure names the required role` |
| U3  | A storage failure names the operation and keeps its cause       | FR-007 | example | DONE | `example/test/application/failures_test.dart::a storage failure names the operation and keeps its cause` |
| U4  | A validation failure names the row number and reason            | FR-011 | example | DONE | `example/test/application/failures_test.dart::a validation failure names the row number and reason` |

### `lib/src/infrastructure/storage/tenant_store.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U5  | A record written under one tenant is unreadable under the other | FR-004 | example | DONE | `example/test/infrastructure/storage/tenant_store_test.dart::a record written under one tenant is unreadable under the other` |
| U6  | Reopening a store restores the same namespace contents          | FR-003 | example | DONE | `example/test/infrastructure/storage/tenant_store_test.dart::reopening a store restores the same namespace contents` |
| U7  | A guest session's active tenant defaults to shopper             | FR-004 | example | DONE | `example/test/infrastructure/storage/tenant_store_test.dart::a guest session defaults to shopper` |

### `lib/src/application/identity/cart_merge_service.dart`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U8  | An empty customer cart receives every guest line                         | FR-001 | example | DONE | `example/test/application/identity/cart_merge_test.dart::an empty customer cart receives every guest line` |
| U9  | The same variant sums to one line across both carts                      | FR-002 | example | DONE | `example/test/application/identity/cart_merge_test.dart::the same variant sums to one line across both carts` |
| U10 | A variant missing from the catalog is dropped and reported               | FR-002 | example | DONE | `example/test/application/identity/cart_merge_test.dart::a variant missing from the catalog is dropped and reported` |
| U11 | A repeat merge for one guest session reports alreadyMerged and writes nothing | FR-001 | example | DONE | `example/test/application/identity/cart_merge_test.dart::a repeat merge for one guest session reports alreadyMerged and writes nothing` |
| U12 | An empty guest cart reports noGuestCart and writes no record             | FR-001 | example | DONE | `example/test/application/identity/cart_merge_test.dart::an empty guest cart reports noGuestCart and writes no record` |
| U13 | A merge cannot interleave with an add-to-cart mutation                   | FR-001 | example | DONE | `example/test/application/identity/cart_merge_test.dart::a merge cannot interleave with an add-to-cart mutation` |
| U14 | The merge record survives a restart                                      | FR-001 | example | DONE | `example/test/application/identity/cart_merge_test.dart::the merge record survives a restart` |

### `lib/src/application/identity/session_service.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U15 | Sign-in persists and restore returns the session after a restart | FR-003 | example | DONE | `example/test/application/identity/session_service_test.dart::sign-in persists and restore returns the session after a restart` |
| U16 | Sign-out clears the active session but keeps the customer cart   | FR-003 | example | DONE | `example/test/application/identity/session_service_test.dart::sign-out clears the active session but keeps the customer cart` |
| U17 | Restore with no stored session returns empty, not an error       | FR-003 | example | DONE | `example/test/application/identity/session_service_test.dart::restore with no stored session returns empty, not an error` |
| U18 | A corrupted stored session yields a typed failure, not a crash   | FR-015 | example | DONE | `example/test/application/identity/session_service_test.dart::a corrupted stored session yields a typed failure, not a crash` |

### `lib/src/application/identity/profile_switch_service.dart`

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U19 | A switch emits exactly one change event                                  | FR-005 | example | DONE | `example/test/application/identity/profile_switch_test.dart::a switch emits exactly one change event` |
| U20 | Switching to the active tenant emits nothing                             | FR-005 | example | DONE | `example/test/application/identity/profile_switch_test.dart::switching to the active tenant emits nothing` |
| U21 | A switch restores the target tenant's previous state                     | FR-004 | example | DONE | `example/test/application/identity/profile_switch_test.dart::a switch restores the target tenant's previous state` |
| U22 | An unknown tenant id fails with a typed validation failure               | FR-005 | example | DONE | `example/test/application/identity/profile_switch_test.dart::an unknown tenant id fails with a typed validation failure` |

### `lib/src/infrastructure/permissions/permission_gateway.dart`

| id  | behavior                                                         | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U23 | A granted outcome returns granted                                | FR-008 | example | DONE | `example/test/infrastructure/permissions/permission_gateway_test.dart::a granted outcome returns granted` |
| U24 | A denied outcome returns permissionDenied naming camera          | FR-008 | example | DONE | `example/test/infrastructure/permissions/permission_gateway_test.dart::a denied outcome returns permissionDenied naming camera` |
| U25 | A blocked outcome returns permissionDenied with the blocked reason | FR-008 | example | DONE | `example/test/infrastructure/permissions/permission_gateway_test.dart::a blocked outcome returns permissionDenied with the blocked reason` |
| U26 | No untyped exception escapes for any platform outcome             | SC-004, FR-015 | property | DONE | `example/test/infrastructure/permissions/permission_gateway_test.dart::no untyped exception escapes for any platform outcome` |
| U27 | authorizeAdmin under shopper returns unauthorized                | FR-005 | example | DONE | `example/test/infrastructure/permissions/permission_gateway_test.dart::authorizeAdmin under shopper returns unauthorized` |

### `lib/src/infrastructure/storage/persistence.dart`

| id  | behavior                                                              | traces | kind    | state   | test |
| --- | --------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U28 | Committed WAL entries replay exactly once on restart                  | FR-006 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart::committed WAL entries replay exactly once on restart` |
| U29 | A crash mid-WAL leaves the entry pending and it completes once        | SC-002, FR-006 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart::a crash mid-WAL leaves the entry pending and it completes once` |
| U30 | Completed entries are never re-executed                               | SC-002, FR-006 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart::completed entries are never re-executed` |
| U31 | The outbox retains a failed media op and drains it on success         | FR-006 | example | DONE | `example/test/infrastructure/storage/wal_replay_test.dart::the outbox retains a failed media op and drains it on success` |

### `lib/src/infrastructure/media/media_bucket.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U32 | Upload then download is byte-identical                          | FR-007 | property | DONE | `example/test/infrastructure/media/media_bucket_test.dart::upload then download is byte-identical` |
| U33 | Listing with a prefix returns only matching keys                | FR-007 | example | DONE | `example/test/infrastructure/media/media_bucket_test.dart::listing with a prefix returns only matching keys` |
| U34 | A transport error maps to a typed storage failure               | FR-015 | example | DONE | `example/test/infrastructure/media/media_bucket_test.dart::a transport error maps to a typed storage failure` |
| U35 | A failed upload leaves no asset reference behind                | FR-007 | example | DONE | `example/test/infrastructure/media/media_bucket_test.dart::a failed upload leaves no asset reference behind` |
| U36 | Objects are scoped to the owning tenant                         | FR-004 | example | DONE | `example/test/infrastructure/media/media_bucket_test.dart::objects are scoped to the owning tenant` |

### `lib/src/application/media/invoice_service.dart`

| id  | behavior                                                    | traces | kind    | state   | test |
| --- | ----------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U37 | An existing order's invoice downloads as PDF bytes          | FR-007 | example | DONE | `example/test/application/media/invoice_service_test.dart::an existing order's invoice downloads as PDF bytes` |
| U38 | A missing invoice is a typed failure                        | FR-015 | example | DONE | `example/test/application/media/invoice_service_test.dart::a missing invoice is a typed failure` |

### `lib/src/infrastructure/notifications/notification_center.dart`

| id  | behavior                                                          | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U39 | A shipment tap routes to order detail                             | FR-009 | example | DONE | `example/test/infrastructure/notifications/notification_center_test.dart::a shipment tap routes to order detail` |
| U40 | A back-in-stock tap routes to the product page                     | FR-009 | example | DONE | `example/test/infrastructure/notifications/notification_center_test.dart::a back-in-stock tap routes to the product page` |
| U41 | A second tap on a consumed notification does not navigate         | FR-009 | example | DONE | `example/test/infrastructure/notifications/notification_center_test.dart::a second tap on a consumed notification does not navigate` |
| U42 | Dismissing marks read without navigating                          | FR-009 | example | DONE | `example/test/infrastructure/notifications/notification_center_test.dart::dismissing marks read without navigating` |

### `lib/src/infrastructure/messaging/support_chat.dart`

| id  | behavior                                                    | traces | kind    | state   | test |
| --- | ----------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U43 | A sent message appears in the thread stream                 | FR-010 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart::a sent message appears in the thread stream` |
| U44 | A support echo is delivered after the buyer message         | FR-010 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart::a support echo is delivered after the buyer message` |
| U45 | A reaction attaches to its message                          | FR-010 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart::a reaction attaches to its message` |
| U46 | The same reaction twice is idempotent                       | FR-010 | example | DONE | `example/test/infrastructure/messaging/support_chat_test.dart::the same reaction twice is idempotent` |

### `lib/src/infrastructure/files/catalog_csv_importer.dart`

| id  | behavior                                                                  | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U47 | Valid rows are imported                                                   | FR-011 | example | DONE | `example/test/infrastructure/files/catalog_csv_importer_test.dart::valid rows are imported` |
| U48 | A malformed row is reported with its row number and the rest still import | FR-011 | example | DONE | `example/test/infrastructure/files/catalog_csv_importer_test.dart::a malformed row is reported with its row number and the rest still import` |
| U49 | A duplicated SKU resolves last-row-wins and reports the conflict          | FR-011 | example | DONE | `example/test/infrastructure/files/catalog_csv_importer_test.dart::a duplicated SKU resolves last-row-wins and reports the conflict` |
| U50 | An empty CSV imports nothing and reports no errors                         | FR-011 | example | DONE | `example/test/infrastructure/files/catalog_csv_importer_test.dart::an empty CSV imports nothing and reports no errors` |

### `lib/src/application/media/return_photo_service.dart`

| id  | behavior                                                              | traces | kind    | state   | test |
| --- | --------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U51 | A picked photo is stored and linked to the claim                      | FR-012 | example | DONE | `example/test/application/media/return_photo_service_test.dart::a picked photo is stored and linked to the claim` |
| U52 | A canceled pick is a no-op on the claim                               | FR-012 | example | DONE | `example/test/application/media/return_photo_service_test.dart::a canceled pick is a no-op on the claim` |
| U53 | A storage failure keeps the claim unchanged and surfaces typed failure | FR-012, FR-015 | example | DONE | `example/test/application/media/return_photo_service_test.dart::a storage failure keeps the claim unchanged and surfaces typed failure` |

### `lib/src/application/operations/dashboard_service.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U54 | Counters match stores when empty                                | SC-005, FR-013 | example | DONE | `example/test/application/operations/dashboard_service_test.dart::counters match stores when empty` |
| U55 | Counters match stores with a backlog                            | SC-005, FR-013 | example | DONE | `example/test/application/operations/dashboard_service_test.dart::counters match stores with a backlog` |
| U56 | Toggling a flag is reflected in the next snapshot               | FR-013 | example | DONE | `example/test/application/operations/dashboard_service_test.dart::toggling a flag is reflected in the next snapshot` |
| U57 | Version-gate states come from the service                       | FR-013 | example | DONE | `example/test/application/operations/dashboard_service_test.dart::version-gate states come from the service` |
| U58 | The breaker/connectivity banner reflects the services' state    | FR-013 | example | DONE | `example/test/application/operations/dashboard_service_test.dart::the breaker/connectivity banner reflects the services' state` |

### `lib/src/infrastructure/telemetry/telemetry.dart`

| id  | behavior                                                            | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U59 | A catalog fetch emits one span with a status                        | FR-014 | example | DONE | `example/test/infrastructure/telemetry/telemetry_test.dart::a catalog fetch emits one span with a status` |
| U60 | A checkout emits one span with a status                             | FR-014 | example | DONE | `example/test/infrastructure/telemetry/telemetry_test.dart::a checkout emits one span with a status` |
| U61 | The export redacts email and customer name                           | SC-006, FR-014 | example | DONE | `example/test/infrastructure/telemetry/telemetry_test.dart::the export redacts email and customer name` |
| U62 | The export preserves order ids and SKUs                              | SC-006, FR-014 | example | DONE | `example/test/infrastructure/telemetry/telemetry_test.dart::the export preserves order ids and SKUs` |
| U63 | An export while a span is open captures a consistent snapshot       | FR-014 | example | DONE | `example/test/infrastructure/telemetry/telemetry_test.dart::an export while a span is open captures a consistent snapshot` |

## Invariants and edge cases still to place

- Two rapid taps for the same order must produce one navigation (covered by U41).
- A merge whose guest cart has one dropped and one valid line must still write the record (covered by U10 + U14).
- The outbox must not duplicate an upload after a crash between store and bucket write (candidate U64 when the persistence component lands).

## Presentation surfaces (issue 17)

| id | behavior | traces | kind | state | test |
| -- | -------- | ------ | ---- | ----- | ---- |
| S1 | The sign-in view shows the guest, signs in and signs out | U15 | example | DONE | `example/test/presentation/account/sign_in_view_test.dart::S1` |
| S3 | The switcher activates a tenant and emits one event | U19 | example | DONE | `example/test/presentation/account/profile_switch_view_test.dart::S3` |
| S4 | The dashboard renders the snapshot, toggles a flag and lists the inspector entries | U56, U58 | example | DONE | `example/test/presentation/dashboard/dashboard_view_test.dart::S4` |
| S5 | An uploaded gallery image is listed from the bucket | U32 | example | DONE | `example/test/presentation/dashboard/gallery_upload_view_test.dart::S5` |
| S6 | A cancelled pick uploads nothing | U35 | example | DONE | `example/test/presentation/dashboard/gallery_upload_view_test.dart::S6` |
| S7 | A bucket failure is shown as its typed message | U34 | example | DONE | `example/test/presentation/dashboard/gallery_upload_view_test.dart::S7` |
| S8 | A notification taps through once and is dismissable | U41, U42 | example | DONE | `example/test/presentation/notifications/notification_center_view_test.dart::S8` |
| S9 | Sending a message appends it and the support echo | U43, U44 | example | DONE | `example/test/presentation/support/support_chat_view_test.dart::S9` |
| S10 | An empty message sends nothing | U43 | example | DONE | `example/test/presentation/support/support_chat_view_test.dart::S10` |
| S11 | A reopened support thread reloads its persisted backlog | U43, U44 | example | DONE | `example/test/presentation/support/support_chat_view_test.dart::S11` |
| S12 | A failed send keeps the draft, shows the failure and skips the echo | U43 | example | DONE | `example/test/presentation/support/support_chat_view_test.dart::S12` |

## Out of scope

- 3DS webview payment confirmation and carrier tracking: Phase 3 surface, depends on `zuraffa_webview#58`.
- Live Vendure endpoint: mock-first only in this feature.
- OAuth/social sign-in providers and password reset: not in the spec's requirements.
- Real OS push delivery: simulated notifications only (spec assumption).
- Physical camera capture: the permission capability is exercised through a fake dialog.

## Verification commands

Copied verbatim from `.specify/memory/tdd-profile.md` at planning time:

- Single test: `flutter test {file} --plain-name "{name}"`
- File: `flutter test {file}`
- Full suite: `flutter test`
- Coverage: `flutter test --coverage`
- Acceptance: `flutter test --tags acceptance --run-skipped {file}`
- Mutation: not runnable in the profile (`null`) - use `zuraffa_mutation_gate --auto-scope --auto-workspace` at the feature gate.

Example app stack (recorded deviation: the profile predates `example/`; these commands were verified green during ZC-002/003):

- Example suite: `cd example && flutter test`
- Example file: `cd example && flutter test test/<path>_test.dart`
- Example single: `cd example && flutter test test/<path>_test.dart --plain-name "<name>"`
