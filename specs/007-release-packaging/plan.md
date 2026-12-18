# Implementation Plan: ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation

**Branch**: `007-release-packaging` | **Date**: 2026-12-18 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/007-release-packaging/spec.md`

## Summary

Make the umbrella releasable: the publish preflight passes with zero warnings, the ecosystem guide documents every barrel and every walkthrough, the live Vendure endpoint swap is validated through the existing config seam, and the release itself (upload + tag) is a human-gated action recorded when authorized. This phase adds docs, a validation test and a release checklist - no product surface.

## Technical Context

**Language/Version**: Dart `^3.14.0`; Flutter `>=3.50.0`

**Primary Dependencies**: existing only - the umbrella's own barrels, `ZuraffaCommerceConfig`/`ZuraffaCommerceBundle` (ZC-001), `zuraffa_ci` + `zuraffa_mutation_gate` as dev tooling, `dart pub` itself.

**Storage**: N/A - release tooling only.

**Testing**: `flutter test` for the swap validation; the preflight commands (`dart pub publish --dry-run`, `zci publish-check`, `zci manifest-check`) are the acceptance for packaging.

**Target Platform**: macOS host for the release steps; the package targets Flutter platforms.

**Project Type**: library (umbrella) + example app.

**Performance Goals**: N/A (release tooling).

**Constraints**: zero path overrides in the published manifest; zero private-registry leakage; docs must run as written.

**Scale/Scope**: 4 stories, 9 FRs, 1 endpoint-swap test, 3 docs, 1 release checklist.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Zero legacy dependencies** - PASS: nothing added.
- **100% zorphy/zfa generation** - PASS: no domain types added.
- **Navigator 2.0 / compile-time DI** - PASS: the swap goes through `ZuraffaCommerceConfig`, the bundle's constructor injection.
- **Single-registry hygiene** - PASS: this phase proves it.
- **Mock-first Vendure** - PASS: the swap validation keeps the mock deterministic and tests the configured endpoint.
- **TDD, coverage, mutation, X-Ray** - PASS: the swap test is red-first; the release checklist records the gates.
- **Typed failures** - PASS: an unreachable endpoint is a typed failure.
- **Branch convention** - PASS: `007-release-packaging` -> PR -> `master`.

No violations. Complexity Tracking is empty.

## Project Structure

### Documentation (this feature)

```text
specs/007-release-packaging/
├── plan.md
├── research.md
├── quickstart.md
├── tasks.md
└── tdd/            # test-list.md, cycle-log.md, verification.md
```

### Source Code (repository root)

```text
README.md                            # the ecosystem guide (barrels + walkthroughs)
ARCHITECTURE.md                      # bundle, ports, sub-barrels, first-owner rule
example/README.md                    # the demo scenarios
example/test/acceptance/
└── vendure_swap_acceptance_test.dart # the live-endpoint seam validation
scripts/
└── release_checklist.sh             # runs dry-run + publish-check + manifest-check, records results
```

**Structure Decision**: docs at the repo root (the package guide is the root README), the swap validation in the example's acceptance layer (it drives the real bundle), and one checklist script so the preflight is reproducible.

## Complexity Tracking

No constitution violations - table intentionally empty.
