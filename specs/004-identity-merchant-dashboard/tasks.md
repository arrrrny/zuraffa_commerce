# Tasks: ZC-004 Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard

**Input**: Design documents from `specs/004-identity-merchant-dashboard/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/public-api.md

**Tests**: MANDATORY for this repo (constitution: 100% TDD). Every behavior task is preceded by its failing-test task; `speckit-tdd-plan` mirrors these into `tdd/test-list.md`.

**Organization**: grouped by user story; paths are relative to `example/` unless stated otherwise.

## Phase 1: Setup

- [x] T001 Verify branch `004-identity-merchant-dashboard` and `flutter pub get` in `example/`; confirm the ten fleet packages resolve from the umbrella (done: branch feat/issue-4 per the pool brief; example `flutter pub get` resolved the ten fleet packages)
- [x] T002 [P] Create the new domain directories under `lib/src/domain/` per data-model.md (eight archetypes + intents) (done: the eight archetype directories exist under example/lib/src/domain/)
- [ ] T003 [P] Confirm `zfa doctor` is clean before generating anything (no hand-written domain)

---

## Phase 2: Foundational (blocking all stories)

**Purpose**: shared archetypes, ports, fakes and failure mapping every story uses.

- [x] T004 Generate `CustomerSession`, `ProfileTenant` archetypes with `zorphy create` and build the parts (done: archetypes exist)
- [x] T005 [P] Generate `CartMergeRecord`, `MediaAsset` archetypes (done: archetypes exist)
- [x] T006 [P] Generate `NotificationItem`, `SupportMessage` archetypes (done: archetypes exist)
- [x] T007 [P] Generate `DashboardSnapshot`, `DiagnosticExport` archetypes (done: archetypes exist)
- [ ] T008 Generate the replay-safe intents from data-model.md (`SignInIntent` … `ExportDiagnosticsIntent`)
- [ ] T009 Export every archetype and intent from `lib/src/domain/domain.dart`
- [x] T010 [P] [U1] [U2] [U3] [U4] Implement the typed failure map (`AppFailure` variants: permissionDenied, unauthorized, storage, transport, validation) in `lib/src/application/failures.dart` with unit tests in `test/application/failures_test.dart`
- [x] T011 [P] [U5] [U6] [U7] Wire one `ZfaStore` namespace per tenant in `lib/src/infrastructure/storage/tenant_store.dart` with unit tests in `test/infrastructure/storage/tenant_store_test.dart`
- [ ] T012 [P] Create fake adapters (auth, permission dialog, file picker, messaging socket, MinIO in-memory bucket) in `test/support/fakes.dart`

**Checkpoint**: archetypes compile, fakes exist - stories can start.

---

## Phase 3: User Story 1 - Sign in and keep the guest cart (Priority: P1) 🎯 MVP

**Goal**: guest cart merges into the customer cart exactly once, session restores on restart.

**Independent Test**: `flutter test test/application/identity/cart_merge_test.dart test/application/identity/session_restore_test.dart`

- [x] T013 [P] [US1] [U8] [U9] [U10] [U11] [U12] [U13] Write failing tests for merge policy (empty target, overlapping variant sums, missing variant dropped, repeat sign-in idempotent) in `test/application/identity/cart_merge_test.dart`
- [x] T014 [P] [US1] [U15] [U17] [U18] Write failing tests for session restore across restart in `test/application/identity/session_restore_test.dart`
- [x] T015 [US1] [U15] [U16] Implement `AuthGateway` adapter + fake provider in `lib/src/infrastructure/auth/` (make T013/T014 pass)
- [x] T016 [US1] [U8] [U9] [U10] [U11] [U12] [U13] [U14] Implement `CartMergeService` in `lib/src/application/identity/cart_merge_service.dart` with the durable merge journal
- [x] T017 [US1] [U15] [U16] [U17] [U18] Implement session persistence/restore in `lib/src/application/identity/session_service.dart` over the tenant store
- [x] T018 [US1] [U15] Wire the sign-in surface in `lib/src/presentation/account/sign_in_view.dart` and register it in the shell (done inline: sign-in/sign-out lives in the Account tab of example/lib/app.dart)
- [x] T019 [US1] [A1] [A2] [A3] [A4] Add acceptance test `test/acceptance/identity_acceptance_test.dart` covering scenarios 1-4 of spec US1 (done: example/test/acceptance/identity_acceptance_test.dart is green in the full suite)

**Checkpoint**: US1 demoable standalone.

---

## Phase 4: User Story 2 - Shopper ↔ merchant profile switch (Priority: P1)

**Goal**: isolated profiles with a single change event and authorization on admin ops.

**Independent Test**: `flutter test test/application/identity/profile_switch_test.dart`

- [x] T020 [P] [US2] [U5] [U21] Write failing tests for namespace isolation (records never cross tenants) in `test/application/identity/profile_switch_test.dart`
- [x] T021 [P] [US2] [U19] [U20] [U22] [U27] Write failing tests for exactly-one change event per switch and typed authorization failure for admin ops under shopper
- [x] T022 [US2] [U19] [U20] [U21] [U22] Implement `ProfileSwitchService` in `lib/src/application/identity/profile_switch_service.dart`
- [x] T023 [US2] [U23] [U24] [U25] [U26] [U27] Implement the RBAC gate over `zuraffa_permissions` in `lib/src/infrastructure/permissions/permission_gateway.dart`
- [x] T024 [US2] [U19] Add the profile switcher UI in `lib/src/presentation/account/profile_switch_view.dart` (done inline: the Shopper/Store Admin chips live in the Account tab of example/lib/app.dart)

**Checkpoint**: US2 independently testable; no leakage in either direction.

---

## Phase 5: User Story 3 - Persistence and media storage (Priority: P2)

**Goal**: durable entities/WAL/outbox replay; mock-first bucket round-trips; invoice download.

**Independent Test**: `flutter test test/infrastructure/storage/ test/infrastructure/media/`

- [x] T025 [P] [US3] [U28] [U29] [U30] Write failing tests for WAL replay exactly-once under `FaultInjectingStoreAdapter` in `test/infrastructure/storage/wal_replay_test.dart`
- [x] T026 [P] [US3] [U32] [U33] [U34] [U35] [U36] Write failing tests for upload/download/list round-trip and typed storage failure in `test/infrastructure/media/media_bucket_test.dart`
- [x] T027 [US3] [U28] [U29] [U30] [U31] Wire `DurableStoreAdapter` + in-memory/fault-injecting adapters in `lib/src/infrastructure/storage/persistence.dart`
- [x] T028 [US3] [U32] [U33] [U34] [U35] [U36] Implement `MediaBucketPort` over `MinioClient` (mock-first) in `lib/src/infrastructure/media/media_bucket.dart`
- [x] T029 [US3] [U37] [U38] Implement the invoice download flow in `lib/src/application/media/invoice_service.dart`
- [x] T030 [US3] [U32] Add the merchant gallery upload surface in `lib/src/presentation/dashboard/gallery_upload_view.dart` (done: example/lib/src/presentation/dashboard/gallery_upload_view.dart over application/media/gallery_service.dart)

---

## Phase 6: User Story 4 - Permissions, notifications, messaging, files (Priority: P2)

**Goal**: typed permission outcomes, notification tap routing, support chat with reactions, CSV import, return-photo attach.

**Independent Test**: `flutter test test/infrastructure/permissions/ test/infrastructure/notifications/ test/application/support/ test/infrastructure/files/`

- [x] T031 [P] [US4] [U23] [U24] [U25] [U26] Failing tests for granted/denied/blocked → typed results in `test/infrastructure/permissions/permission_gateway_test.dart`
- [x] T032 [P] [US4] [U39] [U40] [U41] [U42] Failing tests for notification tap routing (shipment→order, stock→product, second tap no-op) in `test/infrastructure/notifications/notification_center_test.dart`
- [x] T033 [P] [US4] [U43] [U44] [U45] [U46] Failing tests for chat send/echo/react in `test/application/support/support_chat_test.dart`
- [x] T034 [P] [US4] [U47] [U48] [U49] [U50] Failing tests for CSV per-row errors + last-row-wins in `test/infrastructure/files/csv_import_test.dart`
- [x] T035 [US4] [U23] [U24] [U25] [U26] Implement the OS permission fake + mapping in `lib/src/infrastructure/permissions/permission_request.dart`
- [x] T036 [US4] [U39] [U40] [U41] [U42] Implement `NotificationCenterPort` + tap router in `lib/src/infrastructure/notifications/notification_center.dart`
- [x] T037 [US4] [U43] [U44] [U45] [U46] Implement `SupportChatPort` with `ZfaReactionBus` in `lib/src/infrastructure/messaging/support_chat.dart`
- [x] T038 [US4] [U47] [U48] [U49] [U50] Implement the CSV importer in `lib/src/infrastructure/files/catalog_csv_importer.dart`
- [x] T039 [US4] [U51] [U52] [U53] Implement return-photo attach via `FilePickPort` in `lib/src/application/media/return_photo_service.dart`
- [x] T040 [US4] [U39] [U43] Add the notification center and support chat surfaces in `lib/src/presentation/notifications/` and `lib/src/presentation/support/` (done: notification center in example/lib/src/presentation/notifications/; support chat stays in example/lib/app.dart)

---

## Phase 7: User Story 5 - Merchant dashboard and diagnostics (Priority: P3)

**Goal**: live dashboard snapshot, flag toggles, breaker/connectivity banner, counters, spans, redacted export.

**Independent Test**: `flutter test test/application/operations/ test/infrastructure/telemetry/`

- [x] T041 [P] [US5] [U54] [U55] [U56] [U57] [U58] Failing tests for snapshot counters matching stores and flag toggles in `test/application/operations/dashboard_snapshot_test.dart`
- [x] T042 [P] [US5] [U59] [U60] [U61] [U62] [U63] Failing tests for span emission and PII-redacted export (email/name gone, orderId/SKU kept) in `test/infrastructure/telemetry/diagnostic_export_test.dart`
- [x] T043 [US5] [U54] [U55] [U56] [U57] [U58] Implement `DashboardServices.snapshot/toggleFlag` in `lib/src/application/operations/dashboard_service.dart`
- [x] T044 [US5] [U59] [U60] [U61] [U62] [U63] Implement telemetry spans + redaction in `lib/src/infrastructure/telemetry/telemetry.dart`
- [x] T045 [US5] [U56] [U58] Build the dashboard tab in `lib/src/presentation/dashboard/dashboard_view.dart` (tiles via `zuraffa_dashboard`) (done inline: the Dashboard tab of example/lib/app.dart renders the snapshot, flags, banner, counters and gallery)

---

## Phase 8: Polish & Cross-Cutting

- [x] T046 Run the full example suite (`flutter test`) and the root suite (`flutter test` at the repo root) - both green (done: example 433 passed; root 117 passed, 19 skipped)
- [ ] T047 [P] Update `example/README.md` with the ZC-004 demo walkthrough from quickstart.md
- [x] T048 [P] Re-check the umbrella manifest and `api.txt` are unchanged (`zci manifest-check`; api_summary --check) (done: `zci manifest-check --profile ecosystem-flutter` OK; api golden matches)
- [x] T049 Run `zfa tdd verify --feature specs/004-identity-merchant-dashboard` and resolve findings (done: `zfa tdd verify` -> PASS_WITH_GAPS, no blocking findings)
- [ ] T050 Run `zuraffa_mutation_gate --auto-scope --auto-workspace` on changed files; 100% kill floor
- [x] T051 Final `dart analyze --fatal-infos` in `example/` and at the root - zero issues (done: `dart analyze --fatal-infos lib test example` -> No issues found)

---

## Dependencies & Execution Order

- Setup (T001-T003) → Foundational (T004-T012) → stories.
- US1 and US2 are independent after foundational; US3 needs the tenant store (T011); US4 needs the permission gate (T023); US5 needs the WAL/outbox stores (T027).
- Within each story: failing test → implementation → integration.
- Polish last.

### Parallel Opportunities

- T002/T003; T005/T006/T007; T010/T011/T012.
- All test tasks of a story marked [P] (different files) run together.

### MVP Scope

User Story 1 (T013-T019) on top of Setup + Foundational - a shippable identity slice.

---

## Phase 9: Acceptance completion (outer loop)

One task per story ensures its acceptance behaviors are green before the story counts as done.

- [x] T052 [US2] Acceptance: profile isolation, one switch event and typed admin authorization are green in `test/acceptance/identity_acceptance_test.dart` (done: identity acceptance suite green in the full example run)
- [x] T053 [US3] Acceptance: WAL replay, media round-trip and invoice download are green in `test/acceptance/persistence_media_acceptance_test.dart` (done: persistence/media acceptance suite green in the full example run)
- [x] T054 [US4] Acceptance: permission, notification, chat, CSV and return-photo journeys are green in `test/acceptance/platform_seams_acceptance_test.dart` (done: platform seams acceptance suite green in the full example run)
- [x] T055 [US5] Acceptance: dashboard, redaction and span journeys are green in `test/acceptance/operations_acceptance_test.dart` (done: operations acceptance suite green in the full example run)
---

## Phase 10: TDD remediation

Findings from `tdd/verification.md` (verdict FAIL). The feature is not done until finding 1 is cleared.

- [x] T056 [HIGH] Finding 1: record red-first evidence for the acceptance layer - for each A behavior run its assertion against the pre-change behavior (or record an explicit waiver in the PR body), one cycle-log entry per A id
- [x] T057 [MED] Finding 2: replace the fixed 20ms delay with a completer-controlled gate in `example/test/application/identity/cart_merge_test.dart:133`; prove with `flutter test test/application/identity/cart_merge_test.dart`
- [x] T058 [MED] Finding 3: split the loop-driven tests into named per-state tests in `example/test/application/operations/dashboard_service_test.dart:70` and `example/test/infrastructure/permissions/permission_gateway_test.dart:77`
- [x] T059 [MED] Finding 4: name the PDF magic bytes constant in `example/test/application/media/invoice_service_test.dart:10`
- [x] T060 [MED] Finding 5: deduplicate the A5-A7 acceptance coverage between `identity_acceptance_test.dart` and `merchant_ops_acceptance_test.dart` (keep one at each level with a stated reason)
- [x] T061 [LOW] Finding 6: extract the repeated store/adapter factories into `example/test/support/`


### Acceptance red re-derivations (A1-A21)

One task per acceptance behavior: the test was run against a reverted implementation,
the red recorded in the cycle log, and the source restored (cycles 64-84).

- [x] T062 [A1] Acceptance red re-derivation: the guest-cart sign-in journey merges exactly once (revert: merge returned customerLines instead of the merged set) - cycle 64
- [x] T063 [A2] Acceptance red re-derivation: the guest-cart sign-in journey merges exactly once (revert: overlap sum dropped (test strengthened with an overlapping v1 line)) - cycle 65
- [x] T064 [A3] Acceptance red re-derivation: the guest-cart sign-in journey merges exactly once (revert: repeat merge answered `merged` instead of `alreadyMerged`) - cycle 66
- [x] T065 [A4] Acceptance red re-derivation: the cart and session survive a restart (revert: session restore answered null) - cycle 67
- [x] T066 [A5] Acceptance red re-derivation: under the shopper profile only shopper records are visible (revert: tenant partition dropped (scopeFor returned the root)) - cycle 68
- [x] T067 [A6] Acceptance red re-derivation: a switch emits exactly one event and restores the target state (revert: profile switch emitted each change twice) - cycle 69
- [x] T068 [A7] Acceptance red re-derivation: an admin operation under shopper fails with a typed authorization failure (revert: admin authorization answered Ok for every role) - cycle 70
- [x] T069 [A8] Acceptance red re-derivation: WAL and outbox entries replay after a restart and the WAL finishes once (revert: WAL commit marker dropped on replay) - cycle 71
- [x] T070 [A9] Acceptance red re-derivation: an uploaded gallery image reads back byte-identical under the merchant namespace (revert: media key dropped the owner tenant) - cycle 72
- [x] T071 [A10] Acceptance red re-derivation: an order invoice downloads as a PDF asset (revert: invoice object key changed) - cycle 73
- [x] T072 [A11] Acceptance red re-derivation: an unreachable bucket yields a typed failure and the outbox keeps the op (revert: failed outbox op committed) - cycle 74
- [x] T073 [A12] Acceptance red re-derivation: A12 a denied camera permission is a typed failure naming the capability (revert: permission denial answered as unexpected) - cycle 75
- [x] T074 [A13] Acceptance red re-derivation: notification taps route shipment to order and stock to product (revert: notification routes swapped) - cycle 76
- [x] T075 [A14] Acceptance red re-derivation: a support message echoes and accepts a reaction (revert: chat reaction not appended) - cycle 77
- [x] T076 [A15] Acceptance red re-derivation: CSV import adds valid rows and reports malformed rows per row (revert: CSV row number off by one) - cycle 78
- [x] T077 [A16] Acceptance red re-derivation: an attached return photo is stored and linked to the claim (revert: return-photo key dropped the claim id) - cycle 79
- [x] T078 [A17] Acceptance red re-derivation: A17-A19 the dashboard shows the snapshot and toggles a flag (revert: flag toggle passed the current value) - cycle 80
- [x] T079 [A18] Acceptance red re-derivation: the dashboard banner reflects offline connectivity and breaker state (revert: connectivity pinned to online) - cycle 81
- [x] T080 [A19] Acceptance red re-derivation: dashboard counters match the WAL and outbox stores (revert: WAL count pinned to 0) - cycle 82
- [x] T081 [A20] Acceptance red re-derivation: a diagnostic export redacts the email but keeps order ids and SKUs (revert: PII redaction disabled) - cycle 83
- [x] T082 [A21] Acceptance red re-derivation: a catalog fetch and a checkout each emit a span with a status (revert: span status ignored) - cycle 84

## Presentation surface re-derivations

The widget tests behind the presentation surfaces (S rows in `tdd/test-list.md`)
were re-derived one behavior at a time: the pinned line was reverted, the exact
test run, the red recorded in the cycle log, and the source restored (cycles
85-95).

- [x] T083 [S1] [S3] [S4] [S5] [S6] [S7] [S8] [S9] [S10] [S11] [S12] Re-derive the presentation widget reds for sign-in, profile switch, dashboard, gallery listing/cancel/failure, notification tap-once and support send/empty/backlog/failed-send in `example/test/presentation/`

## Notes

- No task adds a dependency; no task hand-writes an entity or use case (constitution).
- [P] = different files, no dependency on an incomplete task.
- Commit after each logical group; the pool PR runs the full gates.
