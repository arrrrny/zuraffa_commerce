---
feature: 004-identity-merchant-dashboard
verdict: FAIL
standard: tdd-test-quality-rubric.md
verified_at: af82c22
behaviors: 94
proven: 0
likely: 24
test_after: 70
no_test: 0
high_smells: 163
criteria_total: 0
criteria_covered: 0
mutation_score: unmeasured
mutants_survived: 0
suite: not run (auditor does not run the suite)
---

# TDD Verification: 004-identity-merchant-dashboard

**Verdict: FAIL.** A1 is DONE with no red-phase entry.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| A1 | TEST_AFTER | Guest lines reach the signed-in cart and the guest cart empties (US1 s1) |
| A2 | TEST_AFTER | An overlapping variant merges to one summed line with a merge record (US1 s2) |
| A3 | TEST_AFTER | Repeating sign-in for the same guest session changes nothing (US1 s3) |
| A4 | TEST_AFTER | The signed-in cart and session survive a restart (US1 s4) |
| A5 | TEST_AFTER | Under the shopper profile only shopper records are visible (US2 s1) |
| A6 | TEST_AFTER | A switch emits exactly one event and restores the target state (US2 s2) |
| A7 | TEST_AFTER | An admin operation under shopper fails with a typed authorization failure (US2 s3) |
| A8 | TEST_AFTER | WAL and outbox entries replay after a restart and the WAL finishes once (US3 s1) |
| A9 | TEST_AFTER | An uploaded gallery image reads back byte-identical under the merchant namespace (US3 s2) |
| A10 | TEST_AFTER | An order invoice downloads as a PDF asset (US3 s3) |
| A11 | TEST_AFTER | An unreachable bucket yields a typed failure and the outbox keeps the op (US3 s4) |
| A12 | TEST_AFTER | A denied camera permission is a typed failure naming the capability (US4 s1) |
| A13 | TEST_AFTER | Notification taps route shipment→order and stock→product (US4 s2) |
| A14 | TEST_AFTER | A support message echoes and accepts a reaction (US4 s3) |
| A15 | TEST_AFTER | CSV import adds valid rows and reports malformed rows per row (US4 s4) |
| A16 | TEST_AFTER | An attached return photo is stored and linked to the claim (US4 s5) |
| A17 | TEST_AFTER | Toggling a flag changes the affected surface in-session (US5 s1) |
| A18 | TEST_AFTER | The dashboard banner reflects offline connectivity and breaker state (US5 s2) |
| A19 | TEST_AFTER | Dashboard counters match the WAL and outbox stores (US5 s3) |
| A20 | TEST_AFTER | A diagnostic export redacts the email but keeps order ids and SKUs (US5 s4) |
| A21 | TEST_AFTER | A catalog fetch and a checkout each emit a span with a status (US5 s5) |
| U1 | LIKELY | A permission denial names the denied capability |
| U2 | TEST_AFTER | An authorization failure names the required role |
| U3 | TEST_AFTER | A storage failure names the operation and keeps its cause |
| U4 | TEST_AFTER | A validation failure names the row number and reason |
| U5 | LIKELY | A record written under one tenant is unreadable under the other |
| U6 | TEST_AFTER | Reopening a store restores the same namespace contents |
| U7 | TEST_AFTER | A guest session's active tenant defaults to shopper |
| U8 | LIKELY | An empty customer cart receives every guest line |
| U9 | TEST_AFTER | The same variant sums to one line across both carts |
| U10 | TEST_AFTER | A variant missing from the catalog is dropped and reported |
| U11 | TEST_AFTER | A repeat merge for one guest session reports alreadyMerged and writes nothing |
| U12 | TEST_AFTER | An empty guest cart reports noGuestCart and writes no record |
| U13 | TEST_AFTER | A merge cannot interleave with an add-to-cart mutation |
| U14 | TEST_AFTER | The merge record survives a restart |
| U15 | LIKELY | Sign-in persists and restore returns the session after a restart |
| U16 | TEST_AFTER | Sign-out clears the active session but keeps the customer cart |
| U17 | TEST_AFTER | Restore with no stored session returns empty, not an error |
| U18 | TEST_AFTER | A corrupted stored session yields a typed failure, not a crash |
| U19 | LIKELY | A switch emits exactly one change event |
| U20 | TEST_AFTER | Switching to the active tenant emits nothing |
| U21 | TEST_AFTER | A switch restores the target tenant's previous state |
| U22 | TEST_AFTER | An unknown tenant id fails with a typed validation failure |
| U23 | LIKELY | A granted outcome returns granted |
| U24 | TEST_AFTER | A denied outcome returns permissionDenied naming camera |
| U25 | TEST_AFTER | A blocked outcome returns permissionDenied with the blocked reason |
| U26 | TEST_AFTER | No untyped exception escapes for any platform outcome |
| U27 | TEST_AFTER | authorizeAdmin under shopper returns unauthorized |
| U28 | LIKELY | Committed WAL entries replay exactly once on restart |
| U29 | TEST_AFTER | A crash mid-WAL leaves the entry pending and it completes once |
| U30 | TEST_AFTER | Completed entries are never re-executed |
| U31 | TEST_AFTER | The outbox retains a failed media op and drains it on success |
| U32 | LIKELY | Upload then download is byte-identical |
| U33 | TEST_AFTER | Listing with a prefix returns only matching keys |
| U34 | TEST_AFTER | A transport error maps to a typed storage failure |
| U35 | TEST_AFTER | A failed upload leaves no asset reference behind |
| U36 | TEST_AFTER | Objects are scoped to the owning tenant |
| U37 | LIKELY | An existing order's invoice downloads as PDF bytes |
| U38 | TEST_AFTER | A missing invoice is a typed failure |
| U39 | LIKELY | A shipment tap routes to order detail |
| U40 | TEST_AFTER | A back-in-stock tap routes to the product page |
| U41 | TEST_AFTER | A second tap on a consumed notification does not navigate |
| U42 | TEST_AFTER | Dismissing marks read without navigating |
| U43 | LIKELY | A sent message appears in the thread stream |
| U44 | TEST_AFTER | A support echo is delivered after the buyer message |
| U45 | TEST_AFTER | A reaction attaches to its message |
| U46 | TEST_AFTER | The same reaction twice is idempotent |
| U47 | LIKELY | Valid rows are imported |
| U48 | TEST_AFTER | A malformed row is reported with its row number and the rest still import |
| U49 | TEST_AFTER | A duplicated SKU resolves last-row-wins and reports the conflict |
| U50 | TEST_AFTER | An empty CSV imports nothing and reports no errors |
| U51 | LIKELY | A picked photo is stored and linked to the claim |
| U52 | TEST_AFTER | A canceled pick is a no-op on the claim |
| U53 | TEST_AFTER | A storage failure keeps the claim unchanged and surfaces typed failure |
| U54 | LIKELY | Counters match stores when empty |
| U55 | TEST_AFTER | Counters match stores with a backlog |
| U56 | TEST_AFTER | Toggling a flag is reflected in the next snapshot |
| U57 | TEST_AFTER | Version-gate states come from the service |
| U58 | TEST_AFTER | The breaker/connectivity banner reflects the services' state |
| U59 | LIKELY | A catalog fetch emits one span with a status |
| U60 | TEST_AFTER | A checkout emits one span with a status |
| U61 | TEST_AFTER | The export redacts email and customer name |
| U62 | TEST_AFTER | The export preserves order ids and SKUs |
| U63 | TEST_AFTER | An export while a span is open captures a consistent snapshot |
| -- | TEST_AFTER | -------- |
| S1 | LIKELY | The sign-in view shows the guest, signs in and signs out |
| S3 | LIKELY | The switcher activates a tenant and emits one event |
| S4 | LIKELY | The dashboard renders the snapshot, toggles a flag and lists the inspector entries |
| S5 | LIKELY | An uploaded gallery image is listed from the bucket |
| S6 | LIKELY | A cancelled pick uploads nothing |
| S7 | LIKELY | A bucket failure is shown as its typed message |
| S8 | LIKELY | A notification taps through once and is dismissable |
| S9 | LIKELY | Sending a message appends it and the support echo |
| S10 | LIKELY | An empty message sends nothing |

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| 1 | HIGH | A1 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 2 | HIGH | A1 traces to a missing test | example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once |
| 3 | HIGH | A2 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 4 | HIGH | A2 traces to a missing test | example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once |
| 5 | HIGH | A3 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 6 | HIGH | A3 traces to a missing test | example/test/acceptance/identity_merge_acceptance_test.dart::the guest-cart sign-in journey merges exactly once |
| 7 | HIGH | A4 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 8 | HIGH | A4 traces to a missing test | example/test/acceptance/identity_merge_acceptance_test.dart::the cart and session survive a restart |
| 9 | HIGH | A5 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 10 | HIGH | A5 traces to a missing test | example/test/acceptance/merchant_ops_acceptance_test.dart::under the shopper profile only shopper records are visible |
| 11 | HIGH | A6 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 12 | HIGH | A6 traces to a missing test | example/test/acceptance/merchant_ops_acceptance_test.dart::a switch emits exactly one event and restores the target state |
| 13 | HIGH | A7 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 14 | HIGH | A7 traces to a missing test | example/test/acceptance/merchant_ops_acceptance_test.dart::an admin operation under shopper fails with a typed authorization failure |
| 15 | HIGH | A8 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 16 | HIGH | A8 traces to a missing test | example/test/acceptance/persistence_media_acceptance_test.dart::WAL and outbox entries replay after a restart and the WAL finishes once |
| 17 | HIGH | A9 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 18 | HIGH | A9 traces to a missing test | example/test/acceptance/persistence_media_acceptance_test.dart::an uploaded gallery image reads back byte-identical under the merchant namespace |
| 19 | HIGH | A10 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 20 | HIGH | A10 traces to a missing test | example/test/acceptance/persistence_media_acceptance_test.dart::an order invoice downloads as a PDF asset |
| 21 | HIGH | A11 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 22 | HIGH | A11 traces to a missing test | example/test/acceptance/persistence_media_acceptance_test.dart::an unreachable bucket yields a typed failure and the outbox keeps the op |
| 23 | HIGH | A12 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 24 | HIGH | A12 traces to a missing test | example/test/acceptance/identity_acceptance_test.dart::A12 a denied camera permission is a typed failure naming the capability |
| 25 | HIGH | A13 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 26 | HIGH | A13 traces to a missing test | example/test/acceptance/platform_seams_acceptance_test.dart::notification taps route shipment to order and stock to product |
| 27 | HIGH | A14 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 28 | HIGH | A14 traces to a missing test | example/test/acceptance/platform_seams_acceptance_test.dart::a support message echoes and accepts a reaction |
| 29 | HIGH | A15 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 30 | HIGH | A15 traces to a missing test | example/test/acceptance/platform_seams_acceptance_test.dart::CSV import adds valid rows and reports malformed rows per row |
| 31 | HIGH | A16 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 32 | HIGH | A16 traces to a missing test | example/test/acceptance/platform_seams_acceptance_test.dart::an attached return photo is stored and linked to the claim |
| 33 | HIGH | A17 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 34 | HIGH | A17 traces to a missing test | example/test/acceptance/identity_acceptance_test.dart::A17-A19 the dashboard shows the snapshot and toggles a flag |
| 35 | HIGH | A18 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 36 | HIGH | A18 traces to a missing test | example/test/acceptance/merchant_ops_acceptance_test.dart::the dashboard banner reflects offline connectivity and breaker state |
| 37 | HIGH | A19 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 38 | HIGH | A19 traces to a missing test | example/test/acceptance/merchant_ops_acceptance_test.dart::dashboard counters match the WAL and outbox stores |
| 39 | HIGH | A20 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 40 | HIGH | A20 traces to a missing test | example/test/acceptance/operations_acceptance_test.dart::a diagnostic export redacts the email but keeps order ids and SKUs |
| 41 | HIGH | A21 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 42 | HIGH | A21 traces to a missing test | example/test/acceptance/operations_acceptance_test.dart::a catalog fetch and a checkout each emit a span with a status |
| 43 | HIGH | U1 traces to a missing test | example/test/application/failures_test.dart::a permission denial names the denied capability |
| 44 | HIGH | U2 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 45 | HIGH | U2 traces to a missing test | example/test/application/failures_test.dart::an authorization failure names the required role |
| 46 | HIGH | U3 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 47 | HIGH | U3 traces to a missing test | example/test/application/failures_test.dart::a storage failure names the operation and keeps its cause |
| 48 | HIGH | U4 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 49 | HIGH | U4 traces to a missing test | example/test/application/failures_test.dart::a validation failure names the row number and reason |
| 50 | HIGH | U5 traces to a missing test | example/test/infrastructure/storage/tenant_store_test.dart::a record written under one tenant is unreadable under the other |
| 51 | HIGH | U6 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 52 | HIGH | U6 traces to a missing test | example/test/infrastructure/storage/tenant_store_test.dart::reopening a store restores the same namespace contents |
| 53 | HIGH | U7 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 54 | HIGH | U7 traces to a missing test | example/test/infrastructure/storage/tenant_store_test.dart::a guest session defaults to shopper |
| 55 | HIGH | U8 traces to a missing test | example/test/application/identity/cart_merge_test.dart::an empty customer cart receives every guest line |
| 56 | HIGH | U9 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 57 | HIGH | U9 traces to a missing test | example/test/application/identity/cart_merge_test.dart::the same variant sums to one line across both carts |
| 58 | HIGH | U10 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 59 | HIGH | U10 traces to a missing test | example/test/application/identity/cart_merge_test.dart::a variant missing from the catalog is dropped and reported |
| 60 | HIGH | U11 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 61 | HIGH | U11 traces to a missing test | example/test/application/identity/cart_merge_test.dart::a repeat merge for one guest session reports alreadyMerged and writes nothing |
| 62 | HIGH | U12 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 63 | HIGH | U12 traces to a missing test | example/test/application/identity/cart_merge_test.dart::an empty guest cart reports noGuestCart and writes no record |
| 64 | HIGH | U13 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 65 | HIGH | U13 traces to a missing test | example/test/application/identity/cart_merge_test.dart::a merge cannot interleave with an add-to-cart mutation |
| 66 | HIGH | U14 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 67 | HIGH | U14 traces to a missing test | example/test/application/identity/cart_merge_test.dart::the merge record survives a restart |
| 68 | HIGH | U15 traces to a missing test | example/test/application/identity/session_service_test.dart::sign-in persists and restore returns the session after a restart |
| 69 | HIGH | U16 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 70 | HIGH | U16 traces to a missing test | example/test/application/identity/session_service_test.dart::sign-out clears the active session but keeps the customer cart |
| 71 | HIGH | U17 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 72 | HIGH | U17 traces to a missing test | example/test/application/identity/session_service_test.dart::restore with no stored session returns empty, not an error |
| 73 | HIGH | U18 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 74 | HIGH | U18 traces to a missing test | example/test/application/identity/session_service_test.dart::a corrupted stored session yields a typed failure, not a crash |
| 75 | HIGH | U19 traces to a missing test | example/test/application/identity/profile_switch_test.dart::a switch emits exactly one change event |
| 76 | HIGH | U20 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 77 | HIGH | U20 traces to a missing test | example/test/application/identity/profile_switch_test.dart::switching to the active tenant emits nothing |
| 78 | HIGH | U21 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 79 | HIGH | U21 traces to a missing test | example/test/application/identity/profile_switch_test.dart::a switch restores the target tenant's previous state |
| 80 | HIGH | U22 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 81 | HIGH | U22 traces to a missing test | example/test/application/identity/profile_switch_test.dart::an unknown tenant id fails with a typed validation failure |
| 82 | HIGH | U23 traces to a missing test | example/test/infrastructure/permissions/permission_gateway_test.dart::a granted outcome returns granted |
| 83 | HIGH | U24 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 84 | HIGH | U24 traces to a missing test | example/test/infrastructure/permissions/permission_gateway_test.dart::a denied outcome returns permissionDenied naming camera |
| 85 | HIGH | U25 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 86 | HIGH | U25 traces to a missing test | example/test/infrastructure/permissions/permission_gateway_test.dart::a blocked outcome returns permissionDenied with the blocked reason |
| 87 | HIGH | U26 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 88 | HIGH | U26 traces to a missing test | example/test/infrastructure/permissions/permission_gateway_test.dart::no untyped exception escapes for any platform outcome |
| 89 | HIGH | U27 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 90 | HIGH | U27 traces to a missing test | example/test/infrastructure/permissions/permission_gateway_test.dart::authorizeAdmin under shopper returns unauthorized |
| 91 | HIGH | U28 traces to a missing test | example/test/infrastructure/storage/wal_replay_test.dart::committed WAL entries replay exactly once on restart |
| 92 | HIGH | U29 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 93 | HIGH | U29 traces to a missing test | example/test/infrastructure/storage/wal_replay_test.dart::a crash mid-WAL leaves the entry pending and it completes once |
| 94 | HIGH | U30 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 95 | HIGH | U30 traces to a missing test | example/test/infrastructure/storage/wal_replay_test.dart::completed entries are never re-executed |
| 96 | HIGH | U31 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 97 | HIGH | U31 traces to a missing test | example/test/infrastructure/storage/wal_replay_test.dart::the outbox retains a failed media op and drains it on success |
| 98 | HIGH | U32 traces to a missing test | example/test/infrastructure/media/media_bucket_test.dart::upload then download is byte-identical |
| 99 | HIGH | U33 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 100 | HIGH | U33 traces to a missing test | example/test/infrastructure/media/media_bucket_test.dart::listing with a prefix returns only matching keys |
| 101 | HIGH | U34 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 102 | HIGH | U34 traces to a missing test | example/test/infrastructure/media/media_bucket_test.dart::a transport error maps to a typed storage failure |
| 103 | HIGH | U35 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 104 | HIGH | U35 traces to a missing test | example/test/infrastructure/media/media_bucket_test.dart::a failed upload leaves no asset reference behind |
| 105 | HIGH | U36 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 106 | HIGH | U36 traces to a missing test | example/test/infrastructure/media/media_bucket_test.dart::objects are scoped to the owning tenant |
| 107 | HIGH | U37 traces to a missing test | example/test/application/media/invoice_service_test.dart::an existing order's invoice downloads as PDF bytes |
| 108 | HIGH | U38 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 109 | HIGH | U38 traces to a missing test | example/test/application/media/invoice_service_test.dart::a missing invoice is a typed failure |
| 110 | HIGH | U39 traces to a missing test | example/test/infrastructure/notifications/notification_center_test.dart::a shipment tap routes to order detail |
| 111 | HIGH | U40 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 112 | HIGH | U40 traces to a missing test | example/test/infrastructure/notifications/notification_center_test.dart::a back-in-stock tap routes to the product page |
| 113 | HIGH | U41 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 114 | HIGH | U41 traces to a missing test | example/test/infrastructure/notifications/notification_center_test.dart::a second tap on a consumed notification does not navigate |
| 115 | HIGH | U42 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 116 | HIGH | U42 traces to a missing test | example/test/infrastructure/notifications/notification_center_test.dart::dismissing marks read without navigating |
| 117 | HIGH | U43 traces to a missing test | example/test/infrastructure/messaging/support_chat_test.dart::a sent message appears in the thread stream |
| 118 | HIGH | U44 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 119 | HIGH | U44 traces to a missing test | example/test/infrastructure/messaging/support_chat_test.dart::a support echo is delivered after the buyer message |
| 120 | HIGH | U45 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 121 | HIGH | U45 traces to a missing test | example/test/infrastructure/messaging/support_chat_test.dart::a reaction attaches to its message |
| 122 | HIGH | U46 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 123 | HIGH | U46 traces to a missing test | example/test/infrastructure/messaging/support_chat_test.dart::the same reaction twice is idempotent |
| 124 | HIGH | U47 traces to a missing test | example/test/infrastructure/files/catalog_csv_importer_test.dart::valid rows are imported |
| 125 | HIGH | U48 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 126 | HIGH | U48 traces to a missing test | example/test/infrastructure/files/catalog_csv_importer_test.dart::a malformed row is reported with its row number and the rest still import |
| 127 | HIGH | U49 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 128 | HIGH | U49 traces to a missing test | example/test/infrastructure/files/catalog_csv_importer_test.dart::a duplicated SKU resolves last-row-wins and reports the conflict |
| 129 | HIGH | U50 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 130 | HIGH | U50 traces to a missing test | example/test/infrastructure/files/catalog_csv_importer_test.dart::an empty CSV imports nothing and reports no errors |
| 131 | HIGH | U51 traces to a missing test | example/test/application/media/return_photo_service_test.dart::a picked photo is stored and linked to the claim |
| 132 | HIGH | U52 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 133 | HIGH | U52 traces to a missing test | example/test/application/media/return_photo_service_test.dart::a canceled pick is a no-op on the claim |
| 134 | HIGH | U53 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 135 | HIGH | U53 traces to a missing test | example/test/application/media/return_photo_service_test.dart::a storage failure keeps the claim unchanged and surfaces typed failure |
| 136 | HIGH | U54 traces to a missing test | example/test/application/operations/dashboard_service_test.dart::counters match stores when empty |
| 137 | HIGH | U55 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 138 | HIGH | U55 traces to a missing test | example/test/application/operations/dashboard_service_test.dart::counters match stores with a backlog |
| 139 | HIGH | U56 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 140 | HIGH | U56 traces to a missing test | example/test/application/operations/dashboard_service_test.dart::toggling a flag is reflected in the next snapshot |
| 141 | HIGH | U57 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 142 | HIGH | U57 traces to a missing test | example/test/application/operations/dashboard_service_test.dart::version-gate states come from the service |
| 143 | HIGH | U58 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 144 | HIGH | U58 traces to a missing test | example/test/application/operations/dashboard_service_test.dart::the breaker/connectivity banner reflects the services' state |
| 145 | HIGH | U59 traces to a missing test | example/test/infrastructure/telemetry/telemetry_test.dart::a catalog fetch emits one span with a status |
| 146 | HIGH | U60 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 147 | HIGH | U60 traces to a missing test | example/test/infrastructure/telemetry/telemetry_test.dart::a checkout emits one span with a status |
| 148 | HIGH | U61 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 149 | HIGH | U61 traces to a missing test | example/test/infrastructure/telemetry/telemetry_test.dart::the export redacts email and customer name |
| 150 | HIGH | U62 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 151 | HIGH | U62 traces to a missing test | example/test/infrastructure/telemetry/telemetry_test.dart::the export preserves order ids and SKUs |
| 152 | HIGH | U63 is DONE with no red-phase entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 153 | HIGH | U63 traces to a missing test | example/test/infrastructure/telemetry/telemetry_test.dart::an export while a span is open captures a consistent snapshot |
| 154 | HIGH | -- traces to a missing test | ---- |
| 155 | HIGH | S1 traces to a missing test | example/test/presentation/account/sign_in_view_test.dart::S1 |
| 156 | HIGH | S3 traces to a missing test | example/test/presentation/account/profile_switch_view_test.dart::S3 |
| 157 | HIGH | S4 traces to a missing test | example/test/presentation/dashboard/dashboard_view_test.dart::S4 |
| 158 | HIGH | S5 traces to a missing test | example/test/presentation/dashboard/gallery_upload_view_test.dart::S5 |
| 159 | HIGH | S6 traces to a missing test | example/test/presentation/dashboard/gallery_upload_view_test.dart::S6 |
| 160 | HIGH | S7 traces to a missing test | example/test/presentation/dashboard/gallery_upload_view_test.dart::S7 |
| 161 | HIGH | S8 traces to a missing test | example/test/presentation/notifications/notification_center_view_test.dart::S8 |
| 162 | HIGH | S9 traces to a missing test | example/test/presentation/support/support_chat_view_test.dart::S9 |
| 163 | HIGH | S10 traces to a missing test | example/test/presentation/support/support_chat_view_test.dart::S10 |
| 164 | MED | A1 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 165 | MED | A2 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 166 | MED | A3 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 167 | MED | A4 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 168 | MED | A5 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 169 | MED | A6 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 170 | LOW | A6 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 171 | MED | A7 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 172 | MED | A8 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 173 | LOW | A8 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 174 | MED | A9 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 175 | LOW | A9 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 176 | MED | A10 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 177 | LOW | A10 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 178 | MED | A11 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 179 | LOW | A11 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 180 | MED | A12 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 181 | LOW | A12 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 182 | MED | A13 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 183 | LOW | A13 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 184 | MED | A14 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 185 | LOW | A14 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 186 | MED | A15 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 187 | LOW | A15 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 188 | MED | A16 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 189 | LOW | A16 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 190 | MED | A17 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 191 | LOW | A17 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 192 | MED | A18 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 193 | LOW | A18 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 194 | MED | A19 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 195 | LOW | A19 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 196 | MED | A20 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 197 | LOW | A20 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 198 | MED | A21 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 199 | LOW | A21 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 200 | MED | U2 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 201 | MED | U3 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 202 | MED | U4 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 203 | MED | U6 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 204 | MED | U7 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 205 | MED | U9 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 206 | MED | U10 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 207 | MED | U11 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 208 | MED | U12 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 209 | MED | U13 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 210 | MED | U14 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 211 | MED | U16 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 212 | MED | U17 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 213 | MED | U18 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 214 | MED | U20 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 215 | MED | U21 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 216 | MED | U22 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 217 | MED | U24 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 218 | MED | U25 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 219 | MED | U26 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 220 | MED | U27 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 221 | MED | U29 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 222 | MED | U30 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 223 | MED | U31 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 224 | MED | U33 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 225 | MED | U34 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 226 | MED | U35 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 227 | MED | U36 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 228 | MED | U38 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 229 | MED | U40 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 230 | MED | U41 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 231 | MED | U42 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 232 | MED | U44 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 233 | MED | U45 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 234 | MED | U46 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 235 | MED | U48 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 236 | MED | U49 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 237 | MED | U50 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 238 | MED | U52 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 239 | MED | U53 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 240 | MED | U55 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 241 | MED | U56 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 242 | MED | U57 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 243 | MED | U58 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 244 | MED | U60 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 245 | MED | U61 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 246 | MED | U62 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 247 | MED | U63 has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 248 | MED | -- has no cycle-log entry | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tdd/cycle-log.md |
| 249 | LOW | S6 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 250 | LOW | S7 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 251 | LOW | S8 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 252 | LOW | S9 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |
| 253 | LOW | S10 has no tasks.md task | /var/tmp/issue-17-05e15976-e557-4bb3-9c2a-d070eeca5c88/specs/004-identity-merchant-dashboard/tasks.md |

## Mutation results

Scope: 146 source file(s).
Measured: false.

No mutants recorded.

## Traceability

Criteria total: 0. Covered: 0.

## What was not audited

Mutation was scoped to the feature's files, not the whole repository.
Performance and load behavior: not assessed.
The suite was not executed; the audit reads evidence, it does not grade a pass.
