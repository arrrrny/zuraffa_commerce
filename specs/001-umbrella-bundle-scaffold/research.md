# Research: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

## R1. Barrel composition strategy

- **Decision**: The root barrel re-exports exactly six sub-barrels (`commerce`, `ui`, `plugins`, `ai`, `native`, `testing`). Each sub-barrel exports its group's packages. Where two packages export the same symbol name, the sub-barrel resolves it with an explicit `show`/`hide` clause and a test pins the resolution.
- **Rationale**: One import for consumers, domain-scoped imports for focused files, and deterministic conflict resolution instead of analyzer warnings or silent shadowing.
- **Alternatives considered**: A single flat barrel (rejected: unmanageable conflicts, no domain scoping); per-package barrels only (rejected: violates the one-import umbrella promise).

## R2. Local development vs. published manifest

- **Decision**: `pubspec.yaml` carries hosted constraints only (`^8.0.0-dev.45`). Sibling checkouts resolve through a local-only `pubspec_overrides.yaml` (git-ignored, never published).
- **Rationale**: The constitution's single-registry gate (`zci manifest-check`) must pass on the published manifest while development uses the local fleet.
- **Alternatives considered**: Path dependencies in `pubspec.yaml` (rejected: violates FR-026); a private registry (rejected: banned).

## R3. `ZuraffaCommerceConfig` shape

- **Decision**: A Zorphy-generated immutable value with `initialMarket` (`ZfaMarketContext`, defaulting to `ZfaMarketContext.usUsd()`), an optional `vendureEndpoint` (`Uri?`), and a `mode` discriminator derived from the endpoint (mock-first when null). Named constructors `mockFirst({initialMarket})` and `liveVendure({required Uri vendureEndpoint, initialMarket})`.
- **Rationale**: One-line swap is exactly "set the endpoint"; Zorphy generation satisfies the no-hand-written-domain rule and gives wire codecs for free.
- **Alternatives considered**: A sealed union of mock/live configs (rejected: more ceremony for the same one-value swap); hand-written class (rejected: constitution).

## R4. `ZuraffaCommerceBundle` composition

- **Decision**: `ZuraffaCommerceBundle extends ZfaModule` with `id: 'zuraffa_commerce'` and a fixed `dependsOn` set of the fleet module ids it aggregates. It owns a list of child `ZfaModule`s (GraphQL/commerce, auth/session, storage, messaging, ...) and forwards `registerDescriptors`, `configure`, `start` and `stop` in order, aggregating failures as typed `AppFailure`s. The GraphQL child module is selected by config: fake transport in mock-first mode, HTTP transport wrapped by the resilience middleware in live mode.
- **Rationale**: `ZfaModule` is a descriptor with an ordered lifecycle (zuraffa_core#291); aggregation keeps a single entrypoint while preserving each child's phase semantics.
- **Alternatives considered**: Registering services by `Type` (rejected: `ZfaModule` is explicitly not a service locator); a hand-written bootstrap (rejected: `ZuraffaBootstrap` owns recovery/startup ordering).

## R5. `CommerceBrowserAgentPort` seam

- **Decision**: A pure-Dart `abstract interface class` with operations `checkCompetitorPrice(Uri productUrl)` and `probeSupplierStock({required String sku})`, each returning `Future<Result<T, AppFailure>>`. The example ships a mock-first adapter driven by `MockScenarioPolicy` across all five states. No private package import anywhere in the published tree.
- **Rationale**: Preserves the single-registry law while keeping the future `zuraffa_browser_agent` upgrade a one-adapter swap.
- **Alternatives considered**: Depending on `zuraffa_browser_agent` now (rejected: private registry); no seam (rejected: later upgrade would ripple through UI).

## R6. X-Ray probe and release safety

- **Decision**: `example/lib/src/xray/zfa_xray.dart` exposes `ext.zuraffa.*` extensions (query/dispatch/tree/diff/navigate) only when `kDebugMode || kProfileMode`, backed by a registry populated by the app's composition. A release-mode audit test asserts no inspector state is registered when the guard is off (`ZFA020`).
- **Rationale**: The same probe serves Day-1 smoke E2E and every later phase; compile-time guarding lets tree-shaking remove it from release.
- **Alternatives considered**: Runtime flag only (rejected: state would survive in release); separate test-only harness (rejected: then the shipped app has no probe).

## R7. Example scaffold generation

- **Decision**: `zfa init <app> --with-flutter` creates the example skeleton, followed by `zfa make` for composition/navigation/controllers and `zorphy create` + `zorphy build` for entities/intents. Hand-written code in the example is limited to presentation widgets and the X-Ray probe.
- **Rationale**: The constitution forbids hand-written domain/application classes; the CLI is the source of truth (`zfa doctor` / `zfa audit` clean).
- **Alternatives considered**: Copying an existing demo (rejected: clean-room mandate); hand-rolled app (rejected).

## R8. Quality gate wiring

- **Decision**: `zci hooks` installs hooksman pre-commit/pre-push; `zci init` writes `scripts/local_ci.sh`; CI uses SHA-pinned `reusable-flutter.yml` + `reusable-zuraffa-app.yml` and a SHA-pinned mutation workflow with `--auto-scope --auto-workspace`. The API golden is recorded with `api_summary`.
- **Rationale**: Local and remote gates must be identical, and pinning prevents supply-chain drift.
- **Alternatives considered**: Hand-written workflow YAML (rejected: drift from the fleet's reusable gates); unpinned actions (rejected: constitution).

## R9. Test stack bootstrap for a greenfield repo

- **Decision**: Because no test runner exists before the scaffold, the TDD profile is established immediately after the Phase-0 setup tasks (package manifest + `dart test`/`flutter test` harness) land, before any behavior task runs. Behaviors are then driven red-green-refactor one at a time.
- **Rationale**: `tdd-setup` proves commands by running them; it cannot detect a runner that does not exist yet, and a hopeful profile is worse than none.
- **Alternatives considered**: Guessing a profile up front (rejected: unverified commands create false greens); skipping TDD (rejected: constitution).

## Upstream dependency status (from IMPLEMENTATION_PLAN.md §3)

Cross-repo prerequisites (`zuraffa#2478`, `zuraffa_codegen#868`, etc.) are tracked by the plan's DAG. The local fleet is at `8.0.0-dev.45`; where a prerequisite capability is missing locally, the affected task is blocked and recorded rather than worked around.
