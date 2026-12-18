# Tasks: ZC-006 X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate

**Input**: Design documents from `specs/006-xray-e2e-proofs/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/public-api.md

**Tests**: MANDATORY for this repo (constitution: 100% TDD). This phase's deliverable IS the test infrastructure, so each task below is itself a test or a harness the tests drive; `speckit-tdd-plan` mirrors them into `tdd/test-list.md`.

**Organization**: grouped by user story; paths are relative to `example/` unless stated otherwise.

## Phase 1: Setup

- [ ] T001 Verify branch `006-xray-e2e-proofs` and create `test/xray/`, `test/proofs/`, `test/matrix/`
- [ ] T002 Pin the fleet testing surfaces actually exported by `package:zuraffa_commerce/testing.dart` (virtual clock, fuzz runner, world differential, signal leak, scenario policy, X-Ray client)

---

## Phase 2: Foundational (blocking all stories)

- [x] T003 [U1] [U2] [U3] [U4] [U5] Implement `XrayState` + assertion helpers (`expectStoreCount`, `expectRoute`, `expectTreeNode`, `expectAgentTurn`) in `test/xray/support.dart`
- [x] T004 [U6] Implement the `JourneyHost` interface and a headless VM host in `test/xray/support.dart`
- [x] T005 [U7] Implement the Flutter widget host (pumps `ZuraffaCommerceExampleApp`, drives the router) in `test/xray/support.dart`
- [ ] T006 [P] Add `JourneyStep`/`GateResult`/`MatrixCell` records per data-model.md in `test/xray/support.dart`

**Checkpoint**: one journey can run in both hosts.

---

## Phase 3: User Story 1 - X-Ray E2E journeys (Priority: P1) 🎯 MVP

**Goal**: full shopper and merchant journeys asserting store, route, tree and agent state in both hosts.

**Independent Test**: `flutter test test/xray/ && dart test test/xray/`

- [ ] T007 [P] [US1] [A1] Write the shopper journey (browse -> PDP -> cart -> sign-in -> checkout guard) in `test/xray/journeys/shopper_journey.dart`
- [ ] T008 [P] [US1] [A1] Write the merchant journey (profile switch -> dashboard -> flag toggle -> CSV import) in `test/xray/journeys/merchant_journey.dart`
- [ ] T009 [US1] [A1] [A4] Flutter host runner for both journeys in `test/xray/shopper_xray_test.dart`
- [ ] T010 [US1] [A4] VM host runner for both journeys in `test/xray/shopper_xray_vm_test.dart`
- [ ] T011 [US1] [A2] Guard-redirect assertion: unauthenticated `/checkout` redirects (proven by removing the guard once) in `test/xray/guard_xray_test.dart`
- [ ] T012 [US1] [A3] SDUI node-diff assertion: one edited node is named by stable id in `test/xray/tree_diff_xray_test.dart`

---

## Phase 4: User Story 2 - Release-build safety (Priority: P1)

**Goal**: the inspector is debug-only, non-vacuously checked.

**Independent Test**: `flutter test test/xray/release_safety_test.dart`

- [x] T013 [P] [US2] [A5] [U8] Debug-side test: `ext.zuraffa.*` registrations are present in debug in `test/xray/release_safety_test.dart`
- [x] T014 [US2] [A6] [U9] Release-side test: zero registrations and no inspector state survive in release mode in `test/xray/release_safety_test.dart`

---

## Phase 5: User Story 3 - Six proof planes (Priority: P2)

**Goal**: each defect class has a deterministic proof that fails when the defect is injected.

**Independent Test**: `flutter test test/proofs/`

- [x] T015 [P] [US3] [A7] [U10] Virtual clock: TTL expiry, renewal and backoff drain in `test/proofs/virtual_clock_test.dart`
- [x] T016 [P] [US3] [A8] [U11] Boundary fuzz: every port receives adversarial input and only typed failures escape in `test/proofs/boundary_fuzz_test.dart`
- [x] T017 [P] [US3] [A9] [U12] World differential: offline/online cart+wishlist parity in `test/proofs/world_differential_test.dart`
- [x] T018 [P] [US3] [A10] [U13] Fault-injecting store: crash mid-WAL recovers exactly once in `test/proofs/fault_store_test.dart`
- [x] T019 [P] [US3] [A11] [U14] Signal leak: zero leaked subscriptions after a journey, including a failing one in `test/proofs/signal_leak_test.dart`
- [x] T020 [P] [US3] [A12] [U15] Five-state scenario policy: each state is observed in `test/proofs/scenario_policy_test.dart`
- [ ] T021 [US3] Prove each plane catches its defect (inject once, observe failure, restore)

---

## Phase 6: User Story 4 - Strict gates and matrix (Priority: P2)

**Goal**: every gate runs and is recorded; the matrix has no silent skips.

**Independent Test**: `flutter test test/matrix/ && bash ../scripts/gates.sh`

- [x] T022 [P] [US4] [U16] Matrix cell generation: languages x currencies x viewports in `test/matrix/market_viewport_matrix_test.dart`
- [x] T023 [US4] [U17] RTL cell assertions (`ar`, `he`) in `test/matrix/market_viewport_matrix_test.dart`
- [x] T024 [US4] [A16] [U18] [U19] Currency and viewport assertions in `test/matrix/market_viewport_matrix_test.dart`
- [x] T025 [US4] [U20] [U21] [U22] `scripts/gates.sh` records `gates.jsonl` and stops on the first red
- [ ] T026 [US4] [A13] [A14] [A15] [A17] Record every gate's real result (app-gate, doctor, audit, tdd verify, coverage, mutation, matrix, visual) with `not-run` reasons where the environment is absent

---

## Phase 7: Polish & Cross-Cutting

- [ ] T027 Run the full example suite - green
- [ ] T028 [P] Update `example/README.md` with the proof/matrix walkthrough
- [ ] T029 [P] Confirm the umbrella manifest and `api.txt` are unchanged
- [ ] T030 Run `zfa tdd verify --feature specs/006-xray-e2e-proofs` and resolve findings
- [ ] T031 Final `dart analyze --fatal-infos` in `example/` - zero issues

---

## Dependencies & Execution Order

- Setup -> Foundational -> stories.
- US1 is the backbone; US2 independent; US3's planes are independent of each other; US4's matrix needs US1's hosts.
- Polish last.

### MVP Scope

US1 (T007-T012) on top of Setup + Foundational: one journey in both hosts.

---

## Phase 13: TDD remediation

Findings from `tdd/verification.md` (verdict FAIL). The feature is not done until finding 1 is cleared.

- [x] T063 [HIGH] Finding 1: record red-first evidence or an explicit waiver for the 006 behaviors, one line per slice (harness, planes, matrix, gates, journey)
- [ ] T064 [MED] Finding 2: add the dedicated A2 guard-redirect acceptance test in `example/test/xray/guard_xray_test.dart`
- [ ] T065 [MED] Finding 3: re-run the app gate once `zuraffa_ci` fixes M17/M18, and record coverage/mutation/visual results (or their absence) in `gates.jsonl`
- [ ] T066 [LOW] Finding 4: refresh the TDD profile for the `example/` stack (`/skill:speckit-tdd-setup refresh`)

## Notes

- No new dependency; the harnesses come from the already-exported testing surface.
- [P] = different files, no dependency on an incomplete task.
- Environment-bound gates record `not-run` with a reason, never green.
