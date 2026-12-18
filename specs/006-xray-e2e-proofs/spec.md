# Feature Specification: ZC-006 100% X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate

**Feature Branch**: `006-xray-e2e-proofs`

**Created**: 2026-12-18

**Status**: Draft

**Input**: User description: "ZC-006 100% X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate for zuraffa_commerce (IMPLEMENTATION_PLAN.md Phase 6, GitHub issue #6)"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - X-Ray end-to-end journeys across the whole app (Priority: P1)

A maintainer runs one suite that walks complete shopper and merchant journeys across every bundled capability and asserts, at each step, the store's entity state, the navigation stack and guard redirects, the rendered UI tree with its node diffs, and the agent's turns, approvals and cost ledger - all through the X-Ray test client, in both a pure-Dart VM run and a Flutter widget run.

**Why this priority**: This is the only test that fails when every unit is individually right and the composition is wrong; it is the backbone of the phase's "100% X-Ray E2E" claim.

**Independent Test**: Run the suite with one journey deliberately broken (a guard removed) and confirm it fails at the navigation assertion; restore and confirm green.

**Acceptance Scenarios**:

1. **Given** the full app composition, **When** a shopper journey runs, **Then** each step's store snapshot, route, UI tree and agent state match their expectations.
2. **Given** a guard on `/checkout`, **When** the journey navigates there unauthenticated, **Then** the redirect is asserted (not merely observed).
3. **Given** an edited SDUI node, **When** the journey asserts the tree, **Then** the diff names exactly the changed node by its stable id.
4. **Given** the same journeys, **When** they run under `dart test` and under `flutter test`, **Then** both hosts report green.

---

### User Story 2 - Release builds carry no inspector surface (Priority: P1)

A maintainer builds in release mode and proves that no `ext.zuraffa.*` extension, no X-Ray state and no debug probe survives tree-shaking.

**Why this priority**: The X-Ray layer is debug-only by contract; shipping it would be a security and size regression, and it is cheap to verify.

**Independent Test**: Build the release artifact and grep its symbol table / run the ZFA020 assertion, expecting zero inspector symbols.

**Acceptance Scenarios**:

1. **Given** a release build, **When** the inspector check runs, **Then** zero `ext.zuraffa.*` registrations are present.
2. **Given** the same source in debug mode, **When** the check runs, **Then** the extensions are present (the check is not vacuous).

---

### User Story 3 - Six-plane kernel proof harness (Priority: P2)

A maintainer exercises the six proof planes - virtual clock, boundary fuzz, world differential gate, fault-injecting store adapter, signal leak detector, and the five-state mock scenario policy - so each class of defect (time, input, offline divergence, crash, leak, scenario) has a deterministic proof.

**Why this priority**: These are the reusable proofs behind every journey; without them the E2E suite proves only the happy path.

**Independent Test**: Each plane's test runs independently and fails when its injected defect is introduced.

**Acceptance Scenarios**:

1. **Given** a virtual clock, **When** TTLs expire / subscriptions renew / backoff drains, **Then** the outcomes are deterministic and asserted.
2. **Given** the boundary fuzz runner, **When** every port receives adversarial inputs, **Then** every escape is a typed failure.
3. **Given** an offline store and its online twin, **When** the same cart/wishlist operations run, **Then** the differential gate reports parity.
4. **Given** the fault-injecting store adapter, **When** a crash is injected mid-WAL, **Then** recovery completes exactly once.
5. **Given** the signal leak detector, **When** a journey finishes, **Then** zero subscriptions or controllers remain live.
6. **Given** each of the five mock scenario states, **When** a flow runs, **Then** its documented state is observed.

---

### User Story 4 - Strict compliance sweeps and the matrix gate (Priority: P2)

A maintainer runs every strict gate - app gate, doctor/audit, TDD verify, 100% coverage, 100% mutation, the RTL/LTR × currency × viewport matrix, and visual verification - and has each result recorded.

**Why this priority**: These are the project's merge conditions; the phase is not done by assertion, only by green gates.

**Independent Test**: Run each gate and record its exit status; a deliberately introduced gap must turn at least the relevant gate red.

**Acceptance Scenarios**:

1. **Given** the project, **When** `zci app-gate`, `zfa doctor` and `zfa audit` run, **Then** all report clean.
2. **Given** the test suite, **When** coverage runs, **Then** executable line coverage is 100%.
3. **Given** the mutation gate, **When** it runs on changed files, **Then** the kill rate is 100%.
4. **Given** the matrix, **When** tests run for RTL `ar`/`he`, LTR, six currencies and phone/tablet/desktop viewports, **Then** every cell is green.
5. **Given** macOS, iOS and Android targets, **When** visual verification runs, **Then** each surface renders as expected.

### Edge Cases

- A journey that asserts before the app settles: the X-Ray client awaits the settled state, never a fixed delay.
- A release build that still exposes the probe because a non-const reference kept it alive: the check must catch it.
- A leak that only appears when a journey throws mid-way: the detector runs in teardown.
- A matrix cell that cannot run on the host (no simulator): recorded as not-run with the reason, never as green.
- Mutation survivors in generated code: triaged as generated, not silently ignored.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The E2E suite MUST assert store entity snapshots through `ext.zuraffa.query`.
- **FR-002**: The E2E suite MUST assert named-route navigation and guard redirects through the router's current state.
- **FR-003**: The E2E suite MUST assert the UI tree structure and edited-node diffs by stable `contractId`.
- **FR-004**: The E2E suite MUST assert agent turns, approvals and the cost ledger through `ext.zuraffa.agent.*`.
- **FR-005**: The E2E suite MUST run in both the pure-Dart VM and the Flutter widget host.
- **FR-006**: Release builds MUST contain zero `ext.zuraffa.*` extensions or inspector state (ZFA020), verified by a check that is non-vacuous in debug.
- **FR-007**: The virtual clock MUST make TTL expiry, subscription renewal and backoff drainage deterministic and asserted.
- **FR-008**: The boundary fuzz runner MUST drive every port with adversarial inputs and observe only typed failures.
- **FR-009**: The world differential gate MUST compare offline and online twins for cart/wishlist parity.
- **FR-010**: The fault-injecting store adapter MUST prove WAL/SQLite crash recovery completes exactly once.
- **FR-011**: The signal leak detector MUST prove zero leaked subscriptions/controllers after each journey, including on failure paths.
- **FR-012**: The five-state mock scenario policy MUST be exercised with its documented state observed for each.
- **FR-013**: Every strict gate MUST run and its result be recorded: `zci app-gate`, `zfa doctor`, `zfa audit`, `zfa tdd verify`, `zci coverage` (100%), `zuraffa_mutation_gate` (100%), `zfa test --matrix`, and visual verification.
- **FR-014**: The matrix MUST cover RTL (`ar`, `he`) and LTR, at least six currencies, and phone/tablet/desktop viewports.
- **FR-015**: Every boundary failure in the suite MUST be a typed `AppFailure`, never a bare exception.

### Key Entities

- **XrayJourney**: one end-to-end scenario with its ordered assertions.
- **ProofPlane**: one of the six proof harnesses with its injected defect and expected observation.
- **GateResult**: a named gate, its command, exit status and timestamp.
- **MatrixCell**: language × currency × viewport with its outcome (`green` | `red` | `not-run` + reason).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of acceptance criteria in this feature have an X-Ray assertion through the real entry point.
- **SC-002**: A release build exposes 0 inspector symbols, while the debug build exposes at least one (non-vacuous check).
- **SC-003**: All six proof planes run and each fails when its defect is injected (6/6 demonstrated).
- **SC-004**: Every strict gate is recorded with its result; 100% coverage and 100% mutation are met or the shortfall is listed cell by cell.
- **SC-005**: The matrix runs every configured cell; 0 cells are silently skipped.
- **SC-006**: The TDD audit verdict for this feature is PASS or PASS_WITH_GAPS with no blocking finding.

## Assumptions

- The fleet's `zuraffa_testing` and `zuraffa_agent/testing` surfaces provide the proof harness classes; the umbrella re-exports the agent testing surface already.
- Coverage and mutation gates run in CI where the environment is complete; local runs may be limited by host load and are recorded as such.
- Visual verification needs macOS/iOS/Android targets; a missing simulator is recorded `not-run`, never green.
- The ZC-005 work is merged or stacked beneath this branch.
- The repo constitution applies: no banned dependencies, generated domain/use cases, typed failures, English-only output.
