# Implementation Plan: ZC-002 Shopify-Like Domain + 100% Generated Use Cases + Mock Vendure

**Branch**: `002-shopify-domain` | **Date**: 2026-12-17 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/002-shopify-domain/spec.md`

## Summary

Generate the commerce domain (14 Zorphy archetypes with composite identities, 10 replay-safe command intents, indexed repositories and all four use-case shapes) on top of the ZC-001 umbrella, then drive it through a deterministic multi-brand, six-currency fake Vendure transport across the five commerce scenario states. Every artifact is CLI-generated; the hand-written surface is limited to widgets, fixtures and tests. Quality is enforced by the TDD extension, coverage/mutation gates and boundary fuzz proofs.

## Technical Context

**Language/Version**: Dart 3.14 (`sdk: ^3.14.0`), Flutter 3.50.1

**Primary Dependencies**: `zorphy_annotation ^3.9.5`, `zorphy` (generator), `zuraffa_core` (`ZfaStoreAdapter`, `ZfaSyncOutbox`, `ZfaTaskRunner`, `ZfaMemo`, `ZfaBoundaryFuzzRunner`, `ZfaMoney`, `ZfaMarketContext`), `zuraffa` (bootstrap, providers), `zuraffa_graphql` (`GraphqlPort`, `GraphqlOperation`), `zuraffa_vendure` (fake transport data; blocked upstream where it does not compile - see the 001 misfire log), `zuraffa_codegen` (`zfa make`), `zuraffa_flutter` (router, scope).

**Storage**: `ZfaStore` over the durable adapters (`JSONL` / SQLite) with indexed queries from the generated repositories; the outbox carries offline writes.

**Testing**: `flutter test` (widget host, the only viable host - see the 001 profile), TDD extension evidence, `zci coverage --min 100`, `zuraffa_mutation_gate`, `ZfaBoundaryFuzzRunner` for wire boundaries.

**Target Platform**: macOS desktop example + headless test hosts.

**Project Type**: Library (umbrella additions) + Flutter example integration.

**Performance Goals**: Catalog queries answer from the local store in a single indexed read; checkout durable steps resume without double effects; scenario states resolve deterministically (no wall clock).

**Constraints**: 100% coverage and mutation kill on hand-written surfaces; zero hand-written domain/application classes; all five scenario states per transport-backed behavior; tenant-scoped queries fail closed.

**Scale/Scope**: 14 archetypes, 10 intents, ~10 repositories, 4 use-case shapes, 6 currencies, 2+ sellers, 5 scenario states.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Gate (AGENTS.md) | Status | Evidence |
| :--- | :--- | :--- |
| Zero legacy dependencies | PASS | Nothing in this feature adds a banned package. |
| 100% `zorphy`/`zfa` generation | PASS | Every archetype via `zorphy create/add-field/build`, every use case via `zfa make`. |
| Navigator 2.0 + compile-time DI | PASS | Reuses ZC-001's router/scope; no service locator. |
| Single-registry hygiene | PASS | No private registry reference; vendure-dependent work is blocked, not worked around. |
| Mock-first Vendure, 1-line swap | PASS | Fake transport default; live endpoint stays a config value. |
| 100% TDD/coverage/mutation/X-Ray | PASS | Test list per behavior, gates wired, fuzz proofs on boundaries. |
| Typed failures | PASS | All ports return `Result<T, AppFailure>`; recovery yields typed failures. |
| `master` default branch | PASS | Stacked on 001; PR after 001 merges. |

No violations; Complexity Tracking stays empty.

## Project Structure

### Documentation (this feature)

```text
specs/002-shopify-domain/
├── plan.md
├── research.md
├── data-model.md
├── contracts/
│   └── domain-api.md
├── quickstart.md
├── checklists/requirements.md
├── tdd/                # test-list.md, cycle-log.md, verification.md
└── tasks.md            # /skill:speckit-tasks
```

### Source Code (repository root)

```text
zuraffa_commerce/
├── lib/
│   └── src/
│       └── domain/                     # generated archetypes, intents and enums
│           ├── entities/               # one dir per archetype (zorphy output)
│           ├── intents/                # 10 replay-safe command intents
│           └── enums/                  # order status, claim status, ...
├── example/
│   ├── lib/src/
│   │   ├── application/                # zfa make: repositories, use cases, controllers
│   │   ├── infrastructure/            # fake vendure transport, store adapters
│   │   └── presentation/               # catalog, cart, checkout, market, support, ops
│   └── test/                           # TDD suites per behavior
└── test/                               # umbrella contract tests
```

**Structure Decision**: The domain archetypes are generated into the umbrella package (re-exported through `commerce.dart`), while repositories/use cases/controllers are generated into the example by `zfa make` - matching the constitution's split between the published library and the showcase app.

## Complexity Tracking

No constitution violations.
