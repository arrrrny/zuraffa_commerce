# Implementation Plan: ZC-006 100% X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate

**Branch**: `006-xray-e2e-proofs` | **Date**: 2026-12-18 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/006-xray-e2e-proofs/spec.md`

## Summary

Turn ZC-001..005's capabilities into one provable whole: an X-Ray end-to-end suite across complete shopper/merchant journeys in both the Dart VM and Flutter hosts, a release-build inspector check, the six-plane proof harness (virtual clock, boundary fuzz, world differential, fault-injecting store, signal leak, five-state scenarios), and a recorded run of every strict gate including the RTL/LTR × currency × viewport matrix. This phase adds tests, harnesses and gate evidence - no new product surface - so the domain work is minimal and the verification work is the feature.

## Technical Context

**Language/Version**: Dart `^3.14.0`; Flutter `>=3.50.0`

**Primary Dependencies**: the umbrella's fleet packages already in scope - `zuraffa_core/testing` (fuzzing, virtual clock, world differential, fault-injecting adapter, signal leak detector, scenario policy) re-exported through `zuraffa_commerce/testing.dart`, `zuraffa_agent/testing` (X-Ray client, mock provider), the example's services from ZC-004/005, `zuraffa_ci` and `zuraffa_mutation_gate` as dev tooling. No new external dependency.

**Storage**: the in-memory store adapters and the WAL journal already used by the suite.

**Testing**: `flutter test` (widget host) and `dart test` (VM host) over the same journey definitions; `zfa tdd verify`; `zci coverage`; `zuraffa_mutation_gate`.

**Target Platform**: macOS desktop Flutter example; Dart VM.

**Performance Goals**: the E2E suite stays under the per-test 90s timeout; journeys settle by awaiting state, never fixed delays.

**Constraints**: no banned dependency; inspector surface debug-only; every boundary typed; gates recorded with real exit statuses.

**Scale/Scope**: 4 stories, 15 FRs, 6 proof planes, ~10 journey groups, 1 matrix configuration.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Zero legacy dependencies** - PASS: no dependency added.
- **100% zorphy/zfa generation** - PASS: this phase adds no domain types; harness code is test infrastructure.
- **Navigator 2.0 routing / compile-time DI** - PASS: journeys drive the generated router.
- **Single-registry hygiene** - PASS.
- **Mock-first Vendure** - PASS: scenario policy drives the five states.
- **TDD, coverage, mutation, X-Ray** - PASS: this phase IS those gates, executed and recorded.
- **Typed failures** - PASS: fuzz asserts only typed failures escape.
- **Branch convention** - PASS: `006-xray-e2e-proofs` -> PR -> `master`.

No violations. Complexity Tracking is empty.

## Project Structure

### Documentation (this feature)

```text
specs/006-xray-e2e-proofs/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── public-api.md
├── tasks.md
└── tdd/            # test-list.md, cycle-log.md, verification.md
```

### Source Code (repository root)

```text
example/
├── test/
│   ├── xray/
│   │   ├── journeys/
│   │   │   ├── shopper_journey.dart      # shared journey definition (both hosts)
│   │   │   ├── merchant_journey.dart
│   │   │   └── support.dart             # X-Ray assertions: store, route, tree, agent
│   │   ├── shopper_xray_test.dart       # Flutter host runner
│   │   ├── shopper_xray_vm_test.dart    # pure-Dart VM runner
│   │   └── release_safety_test.dart     # ZFA020 non-vacuous check
│   ├── proofs/
│   │   ├── virtual_clock_test.dart
│   │   ├── boundary_fuzz_test.dart
│   │   ├── world_differential_test.dart
│   │   ├── fault_store_test.dart
│   │   ├── signal_leak_test.dart
│   │   └── scenario_policy_test.dart
│   └── matrix/
│       └── market_viewport_matrix_test.dart
├── test_driver/                          # integration driver for zfa test --matrix
└── lib/src/xray/zfa_xray.dart            # existing debug-only probe
scripts/
└── local_ci.sh                          # runs the strict gate list and records results
```

**Structure Decision**: everything lives in the example's test tree plus one gate-recording script; the umbrella gains no public surface beyond the already-exported testing barrel.

## Complexity Tracking

No constitution violations - table intentionally empty.
