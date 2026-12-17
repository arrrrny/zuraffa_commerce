# Feature Specification: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

**Feature Branch**: `001-umbrella-bundle-scaffold`

**Created**: 2026-12-17

**Status**: Draft

**Input**: User description: "[ZC-001] Umbrella Bundle + Clean-Room example/ Scaffold. Create the published zuraffa_commerce Dart/Flutter umbrella package that barrel-exports every public Zuraffa v8 fleet package through six sub-barrels (commerce.dart, ui.dart, plugins.dart, ai.dart, native.dart, testing.dart) re-exported from the root barrel lib/zuraffa_commerce.dart. Implement ZuraffaCommerceConfig (mock-first default plus optional live Vendure endpoint swap), ZuraffaCommerceBundle extending ZfaModule that registers all module descriptors and ports with mock-first defaults, and the pure-Dart CommerceBrowserAgentPort seam. Scaffold a clean-room Shopify-like example/ Flutter application using 100% zfa/zorphy CLI generation (zero go_router, get_it, provider, hive_ce, json_serializable, zuraffa_inappwebview), with an empty-state X-Ray probe example/lib/src/xray/zfa_xray.dart and a Day-1 XrayTestClient bootstrap smoke E2E test (ZuraffaBootstrap boot + initial tab mount). Record the api.txt public-surface golden, configure hooksman/zci hooks, add SHA-pinned CI (reusable-flutter.yml + reusable-zuraffa-app.yml) and mutation.yml (--auto-scope --auto-workspace), and require clean gates: dart analyze --fatal-infos, zci manifest-check, 100% zci coverage, zfa doctor/audit, zfa tdd verify, and zuraffa_mutation_gate at a 100% kill floor."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - One-import umbrella consumption (Priority: P1)

A Dart/Flutter application developer adds the single `zuraffa_commerce` dependency and imports the root barrel to reach the entire Zuraffa v8 ecosystem. Domain-focused sub-barrels let them import only what a given file needs (commerce, UI, plugins, AI, native, testing) without ever depending on the fleet packages individually.

**Why this priority**: The umbrella export surface is the product. If a consumer cannot reach every bundled capability through the barrels, nothing else in the package matters.

**Independent Test**: Create a scratch consumer project that depends on `zuraffa_commerce`, import each sub-barrel in isolation and the root barrel, and verify that representative public symbols from every bundled fleet package resolve and compile.

**Acceptance Scenarios**:

1. **Given** a consumer project depending only on `zuraffa_commerce`, **When** it imports `package:zuraffa_commerce/zuraffa_commerce.dart`, **Then** representative public symbols from every bundled fleet package are available with no additional imports.
2. **Given** the same consumer, **When** it imports only `package:zuraffa_commerce/commerce.dart`, **Then** the commerce-domain symbols (core runtime, GraphQL port, Vendure client, bundle and config) are available and UI/plugin/AI/native symbols are not required for compilation.
3. **Given** the six sub-barrels, **When** each is analyzed for export conflicts, **Then** no symbol is exported twice with conflicting definitions, and intentional shared re-exports resolve deterministically.
4. **Given** the published root package, **When** its manifest is inspected, **Then** it contains zero dependencies on a private registry and zero dependency overrides.

---

### User Story 2 - One-call mock-first wiring with a one-line live swap (Priority: P1)

A developer wires the whole commerce stack with a single `ZuraffaCommerceBundle` call. The default configuration is fully offline and deterministic (mock-first). Pointing the same app at a live Vendure Shop API endpoint is a one-value configuration change with zero domain, use-case, or UI rewrites.

**Why this priority**: The bundle is the integration contract every later phase builds on. Getting the mock-first default and the swap seam right in phase 1 prevents rework across all seven phases.

**Independent Test**: Boot the bundle with the default config and assert all module descriptors and ports are registered and that no network is required; boot it again with a live endpoint URI and assert only the GraphQL transport implementation changes while every registration stays identical.

**Acceptance Scenarios**:

1. **Given** no configuration, **When** `ZuraffaCommerceBundle` is constructed, **Then** it registers every bundled module descriptor and port with mock-first defaults and completes without any network access.
2. **Given** an explicit market, **When** the config is built with the mock-first constructor, **Then** the market context is carried into the bundle unchanged.
3. **Given** a live Vendure endpoint URI, **When** the config is built with the live constructor, **Then** the bundle swaps the fake GraphQL transport for the HTTP transport, wrapped in the resilience middleware chain, while every other registration is identical.
4. **Given** a live endpoint that is unreachable, **When** a request is made, **Then** the app receives a typed failure through the circuit breaker instead of an unhandled exception.
5. **Given** the pure-Dart browser capability port, **When** the published package is resolved, **Then** no private browser package appears in the dependency graph, and the port contract is exercised across all five mock scenario states.

---

### User Story 3 - Clean-room example app boots with X-Ray proof (Priority: P2)

A maintainer or curious developer opens `example/`, the Shopify-like showcase app, and sees it boot cleanly with zero legacy dependencies. A debug-only X-Ray probe exposes the running app state, and a Day-1 smoke end-to-end test proves the bootstrap sequence and initial tab mount.

**Why this priority**: The example is the living proof of the umbrella and the harness for every later phase. A booting shell with an X-Ray probe is the minimum that makes later phases testable.

**Independent Test**: From a clean checkout, start the example app, observe the initial tab, and run the smoke E2E suite; assert the bootstrap sequence completed and the initial tab is mounted without any banned package in the resolved dependency graph.

**Acceptance Scenarios**:

1. **Given** a clean checkout, **When** the example app is started, **Then** it boots through the generated bootstrap and mounts the initial tab of the tab-shell navigator.
2. **Given** a running example app in debug mode, **When** the X-Ray probe is queried, **Then** it reports the current route, the UI tree, and the store snapshot through the debug-only extension surface.
3. **Given** a release build of the example app, **When** the X-Ray audit runs, **Then** zero X-Ray extensions and zero inspector state survive tree-shaking.
4. **Given** the example project, **When** its dependency graph is audited, **Then** `go_router`, `get_it`, `provider`, `hive_ce`, `hive_ce_generator`, `json_serializable`, and `zuraffa_inappwebview` are all absent.
5. **Given** the example's domain and application layers, **When** they are audited with the architecture CLI, **Then** every entity, value object, intent, repository, use case, controller, composition and router is generated output with zero hand-written domain/application classes.
6. **Given** the Day-1 smoke suite, **When** it runs in the pure-Dart VM host and the Flutter widget host, **Then** both hosts pass asserting bootstrap completion and initial tab mount through `XrayTestClient`.

---

### User Story 4 - Maintainer quality gates are green from day one (Priority: P2)

A maintainer opens a pull request and the full gate suite proves the change: public API golden, formatting, static analysis, manifest hygiene, coverage, architecture audits, TDD evidence, and mutation testing at a 100% kill floor.

**Why this priority**: The constitution mandates 100% TDD/coverage/mutation. Establishing the gates in phase 1 means every later phase inherits them instead of retrofitting them.

**Independent Test**: Run the documented local gate script on a clean checkout and observe every gate pass; then introduce a deliberate defect in a hand-written surface and observe the corresponding gate fail.

**Acceptance Scenarios**:

1. **Given** the recorded public API golden, **When** a public symbol is added, removed, or changed, **Then** the API check fails until the golden is regenerated deliberately.
2. **Given** the local gate script, **When** it runs on a clean checkout, **Then** formatting, analysis (fatal-infos), manifest check, coverage at 100%, architecture doctor/audit, TDD verification, and mutation testing all pass.
3. **Given** a pull request, **When** CI runs, **Then** it executes the SHA-pinned reusable Flutter and Zuraffa app workflows plus the SHA-pinned mutation workflow scoped automatically to the changed workspace.
4. **Given** a pre-commit and pre-push moment, **When** hooks run, **Then** they enforce the same gates locally as CI does remotely.

---

### Edge Cases

- **Sub-barrel symbol collision**: two fleet packages may export a same-named symbol; the barrel strategy must resolve it deliberately (hide/rename/centralize) and a test must pin the resolution so it cannot silently flip.
- **Fleet package unavailable at resolve time**: if a bundled package cannot be resolved, the build must fail loudly at dependency resolution instead of silently dropping exports.
- **Private browser packages**: `zuraffa_browser_core` / `zuraffa_browser_agent` live on a private registry; the published package must abstract them behind `CommerceBrowserAgentPort` and never reference them in its manifest.
- **Live endpoint configured but unreachable**: construction must still succeed; requests fail with typed `AppFailure` from the circuit breaker, never an unhandled exception.
- **No market specified**: the config falls back to a documented default market (USD) instead of failing.
- **Release build**: X-Ray extensions and inspector state must be absent after tree-shaking (`ZFA020`), proven by an audit test.
- **Headless CI host**: example tests must run in the pure-Dart VM and Flutter widget hosts with no desktop display, so nothing may require a window to pass.
- **Generated code drift**: if a `*.zorphy.dart` or generated `.zfa.dart` is hand-edited, the audit gate must fail.
- **Empty scenario state**: the mock scenario policy's `empty` state must not crash the example app's initial mount.

## Requirements *(mandatory)*

### Functional Requirements

**Barrel surface**

- **FR-001**: The root barrel `lib/zuraffa_commerce.dart` MUST re-export exactly the six domain sub-barrels: `commerce.dart`, `ui.dart`, `plugins.dart`, `ai.dart`, `native.dart`, `testing.dart`.
- **FR-002**: `commerce.dart` MUST export the core and commerce group (`zorphy_annotation`, `zuraffa_core`, `zuraffa`, `zuraffa_graphql`, `zuraffa_vendure`) plus `ZuraffaCommerceBundle` and `ZuraffaCommerceConfig`.
- **FR-003**: `ui.dart` MUST export the UI group (`zuraffa_flutter`, `zuraffa_ui`, `zuraffa_markdown`, `zuraffa_code_editor`).
- **FR-004**: `plugins.dart` MUST export the plugin group (`zuraffa_auth`, `zuraffa_session`, `zuraffa_purchase`, `zuraffa_subscriptions`, `zuraffa_storage`, `zuraffa_minio`, `zuraffa_permissions`, `zuraffa_notifications`, `zuraffa_messaging`, `zuraffa_file_picker`, `zuraffa_intents`, `zuraffa_webview`, `zuraffa_observability`, `zuraffa_dashboard`).
- **FR-005**: `ai.dart` MUST export `zuraffa_agent` and the `CommerceBrowserAgentPort` seam.
- **FR-006**: `native.dart` MUST export the native group (`zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_wasm`, `zuraffa_ocr`, `zuraffa_tesseract`).
- **FR-007**: `testing.dart` MUST export `zuraffa_testing` plus the mock seeders, `MockScenarioPolicy` fixtures, and the commerce assertions of `XrayTestClient`.
- **FR-008**: Barrel exports MUST be conflict-free; any same-named symbol from two packages MUST be resolved explicitly and pinned by a test.

**Configuration & bundle**

- **FR-009**: `ZuraffaCommerceConfig` MUST be a generated Zorphy value object carrying at least the initial market context and an optional Vendure endpoint, with a documented default market when none is supplied.
- **FR-010**: `ZuraffaCommerceConfig` MUST provide a mock-first constructor and a live-Vendure constructor; the mock-first constructor MUST NOT require a network endpoint.
- **FR-011**: `ZuraffaCommerceBundle` MUST extend `ZfaModule` and register every bundled module descriptor and capability port.
- **FR-012**: With the default config, the bundle MUST wire the fake GraphQL transport and MUST complete provisioning with zero network access, deterministically.
- **FR-013**: With a live endpoint configured, the bundle MUST swap only the GraphQL transport to the HTTP implementation wrapped in the resilience middleware chain (`CircuitBreaker`, `Bulkhead`, dedupe, store-cache, failure classifier, flight recorder), leaving every other registration identical.
- **FR-014**: `CommerceBrowserAgentPort` MUST be pure Dart, MUST NOT reference private-registry packages, and MUST be exercisable across all five `MockScenarioPolicy` states.

**Example application**

- **FR-015**: `example/` MUST be a Flutter application depending on `zuraffa_commerce` (and `zuraffa_tui` where the TUI companion is exercised), bootstrapped through `ZuraffaAppRunner` with `ZfaMarketScope` and the generated `ZfaRouterDelegate`.
- **FR-016**: The example MUST contain zero `go_router`, `get_it`, `provider`, `hive_ce`, `hive_ce_generator`, `json_serializable`, and `zuraffa_inappwebview` dependencies.
- **FR-017**: Every entity, value object, intent, repository, use case, controller, DI composition, and router in the example MUST be produced by the `zfa` / `zorphy` CLIs; no hand-written domain or application classes are permitted.
- **FR-018**: The example MUST ship an X-Ray probe at `example/lib/src/xray/zfa_xray.dart` that is compiled only in debug/profile mode and exposes route, UI tree, and store snapshot through the `ext.zuraffa.*` extension surface.
- **FR-019**: The example MUST ship a Day-1 bootstrap smoke E2E test asserting `ZuraffaBootstrap` boot and initial tab mount via `XrayTestClient` in both the pure-Dart VM and Flutter widget hosts.
- **FR-020**: Release builds of the example MUST contain zero X-Ray extensions or inspector state (`ZFA020` audit).

**Quality gates & tooling**

- **FR-021**: A public API golden `api.txt` MUST be recorded and enforced by the API summary check.
- **FR-022**: Repository hooks (`hooksman` via `zci hooks`) MUST enforce the gates at pre-commit and pre-push.
- **FR-023**: CI MUST run SHA-pinned reusable Flutter and Zuraffa app workflows, and a SHA-pinned mutation workflow with automatic scope and workspace detection.
- **FR-024**: `dart format` MUST be clean across `lib`, `test`, and `example`.
- **FR-25**: `dart analyze --fatal-infos` MUST be clean across `lib`, `test`, and `example`.
- **FR-026**: `zci manifest-check` MUST pass: the published manifest has zero private-registry dependencies and zero dependency overrides.
- **FR-027**: `zci coverage` MUST report 100% executable line coverage.
- **FR-027a**: `zfa doctor` and `zfa audit` MUST report clean.
- **FR-028**: `zfa tdd verify` MUST pass with recorded red-green-refactor evidence.
- **FR-029**: Mutation testing MUST pass at a 100% kill floor over the hand-written surfaces.
- **FR-030**: A local CI script MUST reproduce the full gate suite on a developer machine.

### Key Entities

- **ZuraffaCommerceConfig**: Immutable configuration value carrying the initial market context and an optional live Vendure endpoint; constructed in mock-first or live mode.
- **ZuraffaCommerceBundle**: The module that registers all commerce descriptors and capability ports in one call, parameterized by the config.
- **CommerceBrowserAgentPort**: Pure-Dart capability seam abstracting browser-agent operations (competitor price check, supplier stock probe) so private browser packages never leak into the published dependency graph.
- **X-Ray probe**: Debug/profile-only extension surface exposing route, UI tree, and store snapshot to the test client.
- **Sub-barrel**: One of six domain export surfaces composing the umbrella.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A consumer reaches every bundled capability with exactly one dependency and one root-barrel import; per-domain files need exactly one sub-barrel import.
- **SC-002**: Switching an application from mock-first to a live endpoint requires changing exactly one configuration value and zero other code.
- **SC-003**: The full local gate suite passes on a clean checkout with zero network access in mock-first mode.
- **SC-004**: The example app boots to its initial tab and the X-Ray smoke assertions for bootstrap and mount pass in both test hosts.
- **SC-005**: The published dependency graph contains zero private-registry packages and zero overrides.
- **SC-006**: Executable line coverage is 100% and the mutation kill rate is 100% over hand-written surfaces.
- **SC-007**: A release build of the example contains zero X-Ray extensions or inspector state.
- **SC-008**: Zero banned legacy packages appear anywhere in the resolved dependency graphs.

## Assumptions

- Fleet packages are consumed from the local package set (path overrides) during development and from `pub.dev` once released; the published manifest itself carries only hosted dependencies.
- The example targets macOS desktop for interactive use, while all tests run headless in the pure-Dart VM and Flutter widget hosts.
- Mock-first is the default posture; a live Vendure endpoint is opt-in configuration.
- The `zfa` / `zorphy` CLIs are the only sanctioned way to author domain and application code; hand-written surfaces are limited to barrels, config/bundle/port seams, presentation widgets, and tests.
- Upstream fleet packages referenced by the implementation plan are available locally at compatible versions; if one is not, the phase blocks rather than silently drops the export.
- Platform-dependent plugins (webview, OCR, permissions, file picker) degrade to mock-first adapters in headless hosts.
