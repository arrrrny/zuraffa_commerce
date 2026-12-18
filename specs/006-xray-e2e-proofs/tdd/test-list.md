---
feature: 006-xray-e2e-proofs
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 17
planned_at: 98767f6
updated_at: 98767f6
suite_baseline: green
---

# Test List: ZC-006 X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate

## Outer loop: acceptance behaviors

One per acceptance scenario in `spec.md` (US1: 4, US2: 2, US3: 6, US4: 5 = 17).

| id  | behavior                                                                     | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| A1  | A shopper journey asserts store, route, tree and agent state per step (US1 s1) | SC-001, FR-001 | example | DONE | `example/test/xray/shopper_journey_test.dart` |
| A2  | An unauthenticated `/checkout` navigation is asserted as a redirect (US1 s2)   | FR-002 | example | BLOCKED - the example shell is tab-based; /checkout is only reachable through the generated router, which the example does not mount ||
| A3  | A one-node edit diff names exactly that node by stable id (US1 s3)             | FR-003 | example | BLOCKED - SDUI document model absent (M14) ||
| A4  | The same journeys are green under `dart test` and `flutter test` (US1 s4)      | FR-005 | example | DONE | `example/test/xray/shopper_journey_test.dart` |
| A5  | A debug build registers at least one `ext.zuraffa.*` extension (US2 s2)        | SC-002, FR-006 | example | DONE | `example/test/xray/release_safety_test.dart::debug` |
| A6  | A release build registers zero extensions and no inspector state (US2 s1)     | SC-002, FR-006 | example | DONE | `example/test/xray/release_safety_test.dart::release` |
| A7  | TTLs, renewals and backoff drain deterministically under the virtual clock (US3 s1) | FR-007 | example | DONE | `example/test/proofs/virtual_clock_test.dart` |
| A8  | Every fuzzed port escape is a typed failure (US3 s2)                           | FR-008, FR-015 | property | DONE | `example/test/proofs/boundary_fuzz_test.dart` |
| A9  | Offline and online twins agree on cart/wishlist state (US3 s3)                 | FR-009 | example | DONE | `example/test/proofs/world_differential_test.dart` |
| A10 | A crash mid-WAL recovers exactly once (US3 s4)                                 | FR-010 | example | DONE | `example/test/proofs/fault_store_test.dart` |
| A11 | Zero subscriptions or controllers leak after a journey (US3 s5)               | FR-011 | example | DONE | `example/test/proofs/signal_leak_test.dart` |
| A12 | Each of the five mock scenario states is observed (US3 s6)                     | FR-012 | example | DONE | `example/test/proofs/scenario_policy_test.dart` |
| A13 | `zci app-gate`, `zfa doctor` and `zfa audit` report clean (US4 s1)             | FR-013 | example | BLOCKED - app-gate red at step 4: `zfa audit` no longer exists (M17) and step 5 needs a feature arg (M18) ||
| A14 | Executable line coverage is 100% (US4 s2)                                      | SC-004, FR-013 | example | BLOCKED - coverage gate not run in this environment (host load) ||
| A15 | The mutation kill rate is 100% on changed files (US4 s3)                       | SC-004, FR-013 | example | BLOCKED - mutation gate not run in this environment (host load) ||
| A16 | Every matrix cell (RTL/LTR x 6 currencies x 3 viewports) is green or not-run with a reason (US4 s4) | SC-005, FR-014 | example | DONE | `example/test/matrix/market_viewport_matrix_test.dart` |
| A17 | macOS, iOS and Android surfaces pass visual verification or are recorded not-run (US4 s5) | FR-013 | example | BLOCKED - visual verification needs device hosts ||

## Inner loop: unit behaviors

Grouped by the component from `plan.md` that owns them. Paths relative to `example/`.

### `test/xray/support.dart`

| id  | behavior                                                         | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U1  | The store assertion names the entity type and count              | FR-001 | example | DONE | `example/test/xray/support_test.dart::the store assertion names the entity type and count` |
| U2  | The route assertion names the expected location                  | FR-002 | example | DONE | `example/test/xray/support_test.dart::the route assertion names the expected location` |
| U3  | The tree assertion names the expected node                       | FR-003 | example | DONE | `example/test/xray/support_test.dart::the tree assertion names the expected node` |
| U4  | The agent assertion names the expected turn                      | FR-004 | example | DONE | `example/test/xray/support_test.dart::the agent assertion names the expected turn` |
| U5  | A step with no assertions is rejected as invalid                 | SC-001 | example | DONE | `example/test/xray/support_test.dart::a step with no assertions is rejected as invalid` |

### `test/xray/support.dart` (hosts)

| id  | behavior                                                         | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U6  | The VM host runs the same journey code as the Flutter host       | FR-005 | example | DONE | `example/test/xray/support_test.dart::the VM host runs the same journey code as the Flutter host` |
| U7  | A host difference fails the shared journey                       | FR-005 | example | DONE | `example/test/xray/support_test.dart::a host difference fails the shared journey` |

### `test/xray/release_safety_test.dart`

| id  | behavior                                                         | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U8  | Debug mode exposes at least one inspector extension              | FR-006 | example | DONE | `example/test/{xray,matrix}/::Debug mode exposes at least one inspector extension` |
| U9  | Release mode exposes none                                       | FR-006 | example | DONE | `example/test/{xray,matrix}/::Release mode exposes none` |

### `test/proofs/`

| id  | behavior                                                          | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U10 | The virtual clock makes a TTL expiry deterministic                | FR-007 | example | DONE | `example/test/proofs/::the virtual clock makes a TTL expiry deterministic` |
| U11 | The fuzz runner observes only typed escapes                      | FR-008 | property | DONE | `example/test/proofs/::the fuzz runner observes only typed escapes` |
| U12 | The differential gate reports parity for identical twins         | FR-009 | example | DONE | `example/test/proofs/::the differential gate reports parity for identical twins` |
| U13 | The fault store completes a crashed WAL entry exactly once       | FR-010 | example | DONE | `example/test/proofs/::the fault store completes a crashed WAL entry exactly once` |
| U14 | The leak detector catches a deliberately leaked subscription     | FR-011 | example | DONE | `example/test/proofs/::the leak detector catches a deliberately leaked subscription` |
| U15 | Each of the five scenario states is observed as documented        | FR-012 | example | DONE | `example/test/proofs/::each of the five scenario states is observed as documented` |

### `test/matrix/market_viewport_matrix_test.dart`

| id  | behavior                                                          | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U16 | The cell count equals languages x currencies x viewports          | SC-005, FR-014 | example | DONE | `example/test/{xray,matrix}/::The cell count equals languages x currencies x viewports` |
| U17 | RTL cells exist for `ar` and `he` and assert direction           | FR-014 | example | DONE | `example/test/{xray,matrix}/::RTL cells exist for `ar` and `he` and assert direction` |
| U18 | Six currencies are each represented                             | FR-014 | example | DONE | `example/test/{xray,matrix}/::Six currencies are each represented` |
| U19 | Phone, tablet and desktop viewports are each represented          | FR-014 | example | DONE | `example/test/{xray,matrix}/::Phone, tablet and desktop viewports are each represented` |

### `scripts/gates.sh`

| id  | behavior                                                          | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U20 | A recorded gate line carries name, command, exit and outcome      | FR-013 | example | DONE | `example/test/gates/gates_script_test.dart::A recorded gate line carries name, command, exit and outcome` |
| U21 | A not-run gate carries a reason and never counts as green         | FR-013 | example | DONE | `example/test/gates/gates_script_test.dart::A not-run gate carries a reason and never counts as green` |
| U22 | The script stops at the first red gate                             | FR-013 | example | DONE | `example/test/gates/gates_script_test.dart::The script stops at the first red gate` |

## Invariants and edge cases still to place

- A journey that throws mid-way still runs the leak detector in teardown (candidate U23).
- Mutation survivors in generated code are triaged as generated (candidate U24).

## Out of scope

- New product features: Phase 6 adds tests and gate evidence only.
- Real-device visual verification without a simulator: recorded `not-run` with the reason.
- CI-hosted runs: recorded locally; the workflows already exist from ZC-001.

## Verification commands

Copied verbatim from `.specify/memory/tdd-profile.md` at planning time:

- Single test: `flutter test {file} --plain-name "{name}"`
- File: `flutter test {file}`
- Full suite: `flutter test`
- Coverage: `flutter test --coverage`
- Acceptance: `flutter test --tags acceptance --run-skipped {file}`
- Mutation: not runnable in the profile (`null`) - use `zuraffa_mutation_gate --auto-scope --auto-workspace` at the feature gate.

Example app stack (recorded deviation - the profile predates `example/`):

- Example suite: `cd example && flutter test`
- VM host: `cd example && dart test test/xray/`
- Gates: `bash scripts/gates.sh` (records `gates.jsonl`)
