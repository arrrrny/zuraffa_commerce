# Phase 0 Research: ZC-006

## D1. X-Ray assertions through the test client

- **Decision**: every journey step asserts through the existing `ZfaXray` probe's attached views (`routeStack`, `tree`, `store`) plus the agent X-Ray extensions from `zuraffa_agent/testing`, wrapped in one `support.dart` with helpers (`expectStoreCount`, `expectRoute`, `expectTreeNode`, `expectAgentTurn`).
- **Rationale**: the probe already exists in the example and is debug-only; one assertion helper set keeps the journeys readable and makes each failure name its plane.
- **Alternatives considered**: ad-hoc assertions per test (duplicated, inconsistent); a UI-driver-only approach (cannot see store or agent state).

## D2. One journey definition, two hosts

- **Decision**: the journey is a plain function over a `JourneyHost` interface; the Flutter runner pumps the widget tree, the VM runner drives the composition headless. Both call the same journey code.
- **Rationale**: satisfies FR-005 without duplicating the scenario; a host difference is then a host bug, not a scenario difference.
- **Alternatives considered**: two copies (they drift); a Flutter-only run (fails the spec).

## D3. Release-build safety check

- **Decision**: a test that asserts the probe registers extensions only when `kDebugMode`-equivalent is true, plus a symbol scan of the release artifact when one is available locally; the debug counterpart asserts presence so the check is non-vacuous.
- **Rationale**: FR-006 / SC-002 - a check that passes for a missing feature is worse than none.
- **Alternatives considered**: grepping the AOT snapshot only (no artifact in unit CI).

## D4. Six proof planes

- **Decision**: one test file per plane using the fleet harness classes from `zuraffa_core/testing`: `ZfaVirtualClock` drives TTL/renewal/backoff; `ZfaBoundaryFuzzRunner` feeds every port; `ZfaWorldDifferentialGate` compares offline/online twins; `FaultInjectingStoreAdapter` (reached through the store's own fault seam, since the class is unexported - recorded misfire) injects crash points; `ZfaSignalLeakDetector` runs in teardown including failure paths; the five-state `MockScenarioPolicy` is exercised state by state.
- **Rationale**: each plane proves one defect class deterministically; reusing fleet harnesses avoids six bespoke frameworks.
- **Alternatives considered**: hand-rolled harness per plane (duplicates the fleet's testing package).

## D5. Matrix configuration

- **Decision**: one widget-test matrix iterating languages `[en, ar, he, tr, de, ja]` (RTL: ar, he), six currencies and three viewport sizes, asserting each cell renders the shell with a market label; cells are generated as separate named tests so a failure names its cell.
- **Rationale**: FR-014 / SC-005 - no silently skipped cells; `zfa test --matrix` consumes the same table through the integration driver.
- **Alternatives considered**: one test looping all cells (a failure loses which cell).

## D6. Strict gate recording

- **Decision**: `scripts/gates.sh` runs the gate list in order, appends each `name, command, exit, timestamp` to `gates.jsonl`, and exits non-zero on the first red; the 006 cycle log links the file. Environment-bound gates (visual verify without a simulator, mutation under host load) record `not-run` with a reason.
- **Rationale**: FR-013 / SC-004 - a gate that did not run must be visible as such.
- **Alternatives considered**: prose claims in the PR (not auditable).

## D-api. Testing-surface pinning

- **Decision**: before each plane's test is written, read the harness class in `zuraffa_core/testing` for its exact constructor; the import is `package:zuraffa_commerce/testing.dart` (the umbrella re-exports both core and agent testing surfaces).
- **Rationale**: the ZC-004/005 experience - fleet testing APIs move between dev releases and transitive imports are lint-banned.
