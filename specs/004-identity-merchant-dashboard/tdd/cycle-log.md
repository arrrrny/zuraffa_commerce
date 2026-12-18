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
