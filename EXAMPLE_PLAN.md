---
schema_version: 1
repo: arrrrny/zuraffa_commerce
layout: single-flutter
primary_package: zuraffa_commerce@8.0.0-dev.66
generated_from_commit: afe2e8f
existing_example_status: comprehensive-audit
packages:
  - name: zuraffa_commerce
    path: .
    kind: flutter
    example_dir: example
    entrypoint: example/lib/main.dart
total_requirements: 10
---

# Example Plan — zuraffa_commerce

## 1. Package Mission, Ecosystem Role & Repo Rules

- **Mission**: `zuraffa_commerce` is the fat umbrella bundle for the Zuraffa v8 ecosystem: one `pub.dev` dependency exporting commerce, UI, plugins, AI, native, and testing surfaces — plus `ZuraffaCommerceBundle` (`ZfaModule`), which wires the full commerce stack mock-first with a one-line live-Vendure endpoint swap.
- **Ecosystem role**: Top-level composition umbrella re-exporting **31 external fleet libraries** (across `commerce`, `ui`, `plugins`, `ai`, `native`, and `testing` sub-barrels) with pinned conflict resolution (`test/export_conflicts_test.dart`).
- **Package & barrel inventory**:
  - Single Flutter package: `zuraffa_commerce` (`8.0.0-dev.66`), 0 CLI entrypoints in root package (companion `example/bin/commerce_tui.dart` lives inside `example/`).
  - **7 public barrels**:
    1. `lib/zuraffa_commerce.dart` — umbrella root (10 unique local primary symbols + 5 companions of `ZuraffaCommerceConfig` + 31 external re-exports; pinned `hide` clauses).
    2. `lib/commerce.dart` — 3 primary + 5 companions (`ZuraffaCommerceConfig`) + 4 external re-exports (`vendure` hiding `GraphqlOperation`, `zorphy_annotation`, `zuraffa_core`, `zuraffa_graphql`).
    3. `lib/ui.dart` — 0 local symbols, 4 external re-exports (`zuraffa_code_editor`, `zuraffa_flutter`, `zuraffa_markdown`, `zuraffa_ui`).
    4. `lib/plugins.dart` — 0 local symbols, 14 external re-exports (`zuraffa_auth`, `zuraffa_dashboard`, `zuraffa_file_picker`, `zuraffa_intents`, `zuraffa_messaging`, `zuraffa_webview`, `zuraffa_minio`, `zuraffa_notifications`, `zuraffa_observability`, `zuraffa_permissions`, `zuraffa_purchase`, `zuraffa_session`, `zuraffa_storage`, `zuraffa_subscriptions`; pinned `hide` clauses).
    5. `lib/ai.dart` — 4 primary symbols + 1 external re-export (`zuraffa_agent`).
    6. `lib/native.dart` — 0 local symbols, 5 external re-exports (`zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_ocr`, `zuraffa_tesseract`, `zuraffa_wasm`).
    7. `lib/testing.dart` — 3 primary symbols + 3 external re-exports (`zuraffa_core/testing.dart`, `zuraffa_agent/testing.dart` hiding `MockScenarioPolicy`, `zuraffa_graphql/testing.dart`).
  - Note: Across sub-barrels `commerce.dart` (3) + `ai.dart` (4) + `testing.dart` (3) = 10 unique local primary symbols; summed with `zuraffa_commerce.dart` (10) = 20 primary symbol slots in scanner totals.
- **Mandatory repo rules** (from `AGENTS.md` and `~/.agents/AGENTS.md`):
  - **Zero legacy dependencies**: ZERO `go_router`, `get_it`, `provider`, `hive_ce`, `hive_ce_generator`, `json_serializable`, `zuraffa_inappwebview`.
  - **100% `zorphy` & `zfa` CLI generation**: never hand-write entities/use cases or edit `*.zorphy.dart` parts.
  - **Zero-`go_router` Navigator 2.0 & zero-`get_it` compile-time DI**: generated `ZfaRouterDelegate`/`ZfaRouteInformationParser`/`ZfaTabShellNavigator` + `AppComposition`/`ZfaModule`/`ZfaScope`.
  - **Single-registry (`pub.dev`) hygiene**: zero `pub.zuzu.dev` deps and zero committed `dependency_overrides` in published `pubspec.yaml`.
  - **Mock-first with 1-line live swap**: offline deterministic execution via `FakeGraphQLPort` + `MockScenarioPolicy` + `MockPiProvider`.
  - **100% coverage & X-Ray E2E**: `example/coverage-floor.txt` ratchets at 100%, enforced alongside `zfa proof check`, mutation gate, and `XrayTestClient`.
  - **Typed failures**: zero bare `catch (e)` without `on`; boundaries return `Result<T, AppFailure>`.
  - **Test concurrency cap**: always run `flutter test --concurrency=2`.
  - Spelling rule: GitHub owner is `arrrrny` (exactly four `r`s).

## 2. Current Example Audit & Pub.dev Compliance Gap

| Check | Current State | Required Target | Gap? |
| ----- | ------------- | --------------- | ---- |
| Example directory location | `example/` present at repo root | Pub.dev-discoverable `example/` at repo root | No |
| `example/pubspec.yaml` | Present (`zuraffa_commerce_example`), `publish_to: none`, `zuraffa_commerce: path: ../`, zero overrides (also lists companion `zuraffa_tui`, `zuraffa_tesseract`, `zuraffa_ocr`, `sqlite3`, `zuraffa_webview`) | `publish_to: none` + `path: ../` + zero legacy/override leaks | No (audit direct transitive deps) |
| `example/README.md` | Updated with setup/run, headless verification, `commerce_tui.dart` commands, barrel × REQ audit table, and the known workaround | Add barrel × REQ audit table, `commerce_tui.dart` run command, and headless verification command | No |
| Entrypoint | **3 entrypoints** across **303 Dart files**: `example/lib/main.dart`, `example/lib/app.dart`, `example/bin/commerce_tui.dart` | Self-verifying showcase app + TUI companion CLI + headless suite | No |
| Headless verification test | `example/test/example_verification_test.dart` present and passing 10/10 requirements alongside the existing suites | Add/confirm unified `example/test/example_verification_test.dart` covering the 4 uncovered primary symbols | No |
| Primary API coverage | `zuraffa_commerce.dart`: 10/10, `commerce.dart`: 3/3, `ai.dart`: 4/4, `testing.dart`: 3/3 (all 4 previously uncovered primary symbols now exercised) | 10 / 10 unique local primary symbols (20 / 20 cross-barrel slots) + all 31 external re-export packages verified | No |

### Existing `example/` Layout Summary (303 Dart Files)

| Directory | File Count | Role |
| --------- | ---------- | ---- |
| `bin/` | 1 | `commerce_tui.dart` (companion TUI admin CLI) |
| `lib/` | 2 | `main.dart`, `app.dart` |
| `lib/src/app/` | 4 | Bootstrap, `ZuraffaCommerceExample`, SQLite & JSONL durable storage |
| `lib/src/application/` | 26 | Agent governance/concierge/copywriter/inspector, cart, catalog, checkout/3DS/monetization, console, identity/merge/session, importers, media, operations, pricing, scanning, studio |
| `lib/src/data/` | 15 | Data sources & repositories |
| `lib/src/domain/` | 63 | Zorphy-generated entities/values/intents and `zfa`-generated use cases |
| `lib/src/infrastructure/` | 17 | Fake catalog, market table, scenario driver, agent/browser/CSV/media/messaging/notifications/OCR/permissions/storage/WAL/telemetry |
| `lib/src/presentation/` | 12 | 5-tab shell, PDP, market scope, RTL currency matrix, account, checkout 3DS, dashboard, notifications, support chat, SDUI |
| `lib/src/xray/` | 1 | `zfa_xray.dart` probe registry |
| `test/` | 122 | Unit, widget, routing, acceptance, console CLI, and X-Ray suites |

### Uncovered Local Primary Symbols (4 unique)

1. `zfaDefaultMarket` (`commerce.dart`, `zuraffa_commerce.dart`)
2. `SupplierStock` (`ai.dart`, `zuraffa_commerce.dart`)
3. `MockVendureCommerce` (`testing.dart`, `zuraffa_commerce.dart`)
4. `FakeGraphQLPort` (`testing.dart`, `zuraffa_commerce.dart`)

## 3. Execution & Verification Harness

```bash
# 1. Root package contract & conflict tests
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2 test/export_conflicts_test.dart test/vendure/

# 2. Example app & showcase verification (offline, concurrency capped at 2)
cd example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2 test/example_verification_test.dart
flutter test --concurrency=2 test/console/console_cli_test.dart
```

- **Exit-code & output contract**: Prints `[PASS] REQ-XX: <title>` for each requirement, `[WORKAROUND arrrrny/<repo>#N]` or `[BLOCKED arrrrny/<repo>#N]` if an issue was filed, and ends with `ALL CHECKS PASSED` (exit 0). Any unexpected assertion failure exits non-zero.
- **Offline determinism strategy**: Runs 100% offline using `FakeGraphQLPort`, `MockVendureCommerce`, `MockCommerceBrowserAgentPort`, `MockScenarioPolicy`, in-memory `ZfaStore`/WAL temp directories, loopback `HttpServer` for Vendure wire contract tests, and fake OCR/media/permission/notification/messaging ports. Live Vendure tests (`VENDURE_ENDPOINT` + `VENDURE_API_KEY`) auto-skip when env vars are absent.

> **Clean-resolution note (2026-12-28):** A fresh root `flutter pub get` resolves `zuraffa_core 8.0.0-dev.68` and hits the duplicate DI export conflict tracked in [#145](https://github.com/arrrrny/zuraffa_commerce/issues/145). The example pins `zuraffa_core: 8.0.0-dev.67` per `.workarounds/umbrella-di-dev68/workaround.md` until the upstream dev.68 facade re-emit lands; the example gate below is green under that pin.

## 4. Exhaustive Requirements Matrix

| ID | Package / Barrel | Feature Area | Public Surface | Core Assertions | Status |
| -- | ---------------- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | `zuraffa_commerce` / `zuraffa_commerce.dart` | Umbrella Composition & Conflict Pinning | All 6 sub-barrels, 31 external re-exports, pinned `hide` clauses (`Asset`, `MockScenarioPolicy`, `SessionService`, `Permission`, `Role`, `Product`, `Tag`, `IsolateComputePool`) | Single umbrella import compiles without ambiguous exports and matches `test/export_conflicts_test.dart` | WORKAROUND(#145) |
| REQ-02 | `zuraffa_commerce` / `commerce.dart` | Bundle, Config & Default Market | `ZuraffaCommerceBundle`, `ZuraffaCommerceConfig` (+ 5 Zorphy companions), `ZuraffaCommerceConfigX` (`isMockFirst`, `validate()`), `zfaDefaultMarket` | Mock-first default is valid; live `http(s)` swap validates; invalid URIs return `Err(AppFailure.boundaryViolation)`; `zfaDefaultMarket` resolves | PASS |
| REQ-03 | `zuraffa_commerce` / `commerce.dart` | Core, GraphQL & Vendure Re-exports | `zuraffa_core`, `zorphy_annotation`, `zuraffa_graphql`, `vendure` (hiding `GraphqlOperation`) | Re-exported commerce/GraphQL types execute offline against loopback fake Shop/Admin API | PASS |
| REQ-04 | `zuraffa_commerce` / `ui.dart` | UI Stack Re-exports | `zuraffa_flutter`, `zuraffa_ui`, `zuraffa_markdown`, `zuraffa_code_editor` | Umbrella UI barrel exposes certified widgets, Markdown renderer, code editor, and `ZfaScope` with zero collisions | PASS |
| REQ-05 | `zuraffa_commerce` / `plugins.dart` | Identity, Storage & Ops Plugin Re-exports | 14 plugin packages + conflict `hide` rules (`EntityQuery`, `Freshness`, `EntitlementPatch`, `PortableSession`, `AuthCredentials`, `Redirect` + companions) | All 14 plugin surfaces import cleanly through `plugins.dart` and own their pinned symbols | PASS |
| REQ-06 | `zuraffa_commerce` / `ai.dart` | AI Agent & Browser Port | `zuraffa_agent`, `CommerceScenarioState`, `CompetitorPrice`, `SupplierStock`, `CommerceBrowserAgentPort` | Browser port contract models competitor pricing & `SupplierStock` across all `CommerceScenarioState` values | PASS |
| REQ-07 | `zuraffa_commerce` / `native.dart` | Native, FFI, WASM & OCR Re-exports | `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_ocr`, `zuraffa_tesseract`, `zuraffa_wasm` | All 5 native/WASM/OCR barrels re-export cleanly with no load crash in pure-headless mode | PASS |
| REQ-08 | `zuraffa_commerce` / `testing.dart` | Testing Umbrella & Commerce Fixtures | `FakeGraphQLPort`, `MockVendureCommerce`, `MockCommerceBrowserAgentPort`, `zuraffa_core/testing.dart`, `zuraffa_agent/testing.dart` (hiding `MockScenarioPolicy`), `zuraffa_graphql/testing.dart` | Mock fixtures drive deterministic offline commerce & browser-agent flows without live credentials | PASS |
| REQ-09 | `zuraffa_commerce` / `example/` | Showcase App Audit (303 Dart files) | `example/lib/main.dart`, `example/lib/app.dart`, 5-tab shell, 7 markets, 5 scenarios, ZC-004 ops, X-Ray | Audits 122 test files, 7-market RTL/currency matrix, WAL checkout, profile isolation, and `coverage-floor.txt` (100%) | PASS |
| REQ-10 | `zuraffa_commerce` / `example/bin/` | Companion TUI CLI & Pub.dev Hygiene | `example/bin/commerce_tui.dart`, `example/pubspec.yaml`, `pubspec.yaml` | Verifies TUI admin CLI offline; confirms zero legacy deps (`go_router`/`get_it`/`hive_ce`) and zero committed overrides | PASS |

### REQ-01: Umbrella Composition & Conflict Pinning

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/zuraffa_commerce.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart` (referencing root `test/export_conflicts_test.dart`)
- **Public Surface Covered**: Umbrella re-exports of `commerce.dart`, `ui.dart`, `plugins.dart` (hiding `Asset`, `$Asset`, `AssetCopyWith`, `AssetMockData`, `MockScenarioPolicy`, `SessionService`, `Permission`, `$Role`, `Role` + companions, `$Product`, `Product` + companions, `$Tag`, `Tag` + companions), `ai.dart`, `native.dart` (hiding `IsolateComputePool`), `testing.dart` (total 31 external re-exports + 10 unique local primary symbols + 5 companions)
- **Scenario to Implement**: Import `package:zuraffa_commerce/zuraffa_commerce.dart` alone in a verification test and verify every owned conflict winner resolves unambiguously alongside all 10 local primary symbols.
- **Assertions Required**:
  - Single umbrella import compiles with zero ambiguous export errors.
  - Conflict winners (`commerce.dart` / `ui.dart` over `plugins.dart`, `zuraffa_core` over `native.dart`) match `test/export_conflicts_test.dart`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check for any newly introduced symbol collision across the 31 upstream fleet packages after minor bumps.

### REQ-02: Bundle, Config & Default Market

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/commerce.dart`, `package:zuraffa_commerce/zuraffa_commerce.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZuraffaCommerceBundle`, `ZuraffaCommerceConfig` (+ 5 Zorphy companions), `ZuraffaCommerceConfigX` (`isMockFirst`, `validate()`), `zfaDefaultMarket`
- **Scenario to Implement**: Construct default mock-first `ZuraffaCommerceConfig`, verify `isMockFirst == true` and `validate()` returns `Ok`; swap `vendureEndpoint` to a valid `https://` URI (`isMockFirst == false`, `Ok`); pass relative/non-http/hostless URIs asserting `Err(AppFailure.boundaryViolation)` with `FieldViolation(path: 'vendureEndpoint')`; register `ZuraffaCommerceBundle` and verify `zfaDefaultMarket` defaults and Zorphy companion round-trips (`toWire`/`fromWire`/`copyWith` null-clearing).
- **Assertions Required**:
  - `zfaDefaultMarket` is explicitly exercised (currently uncovered in scanner audit).
  - Clearing `vendureEndpoint` via generated `copyWith` restores `isMockFirst == true`.
  - Invalid endpoints never throw raw exceptions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `ZuraffaCommerceConfig.fromWire` rejects malformed URI strings with a typed boundary error.

### REQ-03: Core, GraphQL & Vendure Re-exports

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/commerce.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart` (alongside root `test/vendure/`)
- **Public Surface Covered**: `package:vendure/vendure.dart` (hiding `GraphqlOperation`), `package:zorphy_annotation/zorphy_annotation.dart`, `package:zuraffa_core/zuraffa_core.dart`, `package:zuraffa_graphql/zuraffa_graphql.dart`
- **Scenario to Implement**: Confirm each re-exported library's core types are reachable through `package:zuraffa_commerce/commerce.dart` and execute an offline request/response check using `vendure-api-key` header contract (NOT `Authorization: Bearer`) against a loopback fake `HttpServer`.
- **Assertions Required**:
  - Re-exported `Result`/`AppFailure`, `ZfaMarketContext`, GraphQL transport, and Vendure client types compile and execute offline.
  - Auth header sends `vendure-api-key` matching Vendure Shop/Admin API contract.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Confirm `GraphqlOperation` conflict remains cleanly resolved in favor of `zuraffa_graphql`.

### REQ-04: UI Stack Umbrella Re-exports

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `package:zuraffa_code_editor/zuraffa_code_editor.dart`, `package:zuraffa_flutter/zuraffa_flutter.dart`, `package:zuraffa_markdown/zuraffa_markdown.dart`, `package:zuraffa_ui/zuraffa_ui.dart`
- **Scenario to Implement**: Import `package:zuraffa_commerce/ui.dart` directly and render a minimal `ZuraffaApp` subtree containing a certified `ZfaCard`, `MarkdownBody`, `CodeField` (minimal controller), and `ZfaScope` headlessly.
- **Assertions Required**:
  - All 4 UI packages resolve cleanly from `ui.dart` with zero SDK `Theme` errors.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check whether `ui.dart` exposes `zuraffa_ui`'s certified `Zfa*` widgets without leaking `Shad*` internals.

### REQ-05: Plugins Barrel & Conflict Resolution

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/plugins.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `zuraffa_auth`, `zuraffa_dashboard`, `zuraffa_file_picker`, `zuraffa_intents`, `zuraffa_messaging`, `zuraffa_webview` (hiding `AuthCredentials`, `PortableSession`), `zuraffa_minio` (hiding `Redirect` + companions), `zuraffa_notifications`, `zuraffa_observability`, `zuraffa_permissions` (hiding `EntityQuery`), `zuraffa_purchase`, `zuraffa_session`, `zuraffa_storage` (hiding `Freshness`), `zuraffa_subscriptions` (hiding `EntitlementPatch`)
- **Scenario to Implement**: Import `package:zuraffa_commerce/plugins.dart` directly and reference representative types from all 14 re-exported plugin packages, verifying each conflict winner (`zuraffa_notifications` → `EntityQuery`, `zuraffa_observability` → `Freshness`, `zuraffa_purchase` → `EntitlementPatch`, `zuraffa_session` → `PortableSession`, `zuraffa_auth` → `AuthCredentials`, `zuraffa_webview` → `Redirect`).
- **Assertions Required**:
  - All 14 plugins are reachable through `plugins.dart` with zero name collisions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `zuraffa_minio` hiding `Redirect` does not break any `zuraffa_minio` API required by `example/`.

### REQ-06: AI Agent & Browser Port Abstraction

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/ai.dart`, `package:zuraffa_commerce/zuraffa_commerce.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `package:zuraffa_agent/zuraffa_agent.dart`, `CommerceScenarioState`, `CompetitorPrice`, `SupplierStock`, `CommerceBrowserAgentPort`
- **Scenario to Implement**: Exercise `CommerceBrowserAgentPort` via `MockCommerceBrowserAgentPort` across every `CommerceScenarioState`, inspecting both `CompetitorPrice` and `SupplierStock` return values (including out-of-stock/error scenarios) alongside `zuraffa_agent` core types.
- **Assertions Required**:
  - `SupplierStock` is explicitly constructed, read, and asserted (currently uncovered in scanner audit).
  - Every `CommerceScenarioState` enum value produces deterministic results.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify private browser packages (`zuraffa_browser_core`/`zuraffa_browser_agent`) remain strictly absent from `pubspec.yaml` and imports.

### REQ-07: Native, FFI, WASM & OCR Re-exports

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/native.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_ocr`, `zuraffa_tesseract`, `zuraffa_wasm`
- **Scenario to Implement**: Import `package:zuraffa_commerce/native.dart` directly and reference representative descriptor/port/abstraction types from all 5 packages offline without loading missing native dylibs in headless CI.
- **Assertions Required**:
  - All 5 native/WASM/OCR packages compile and resolve cleanly via `native.dart`.
  - Headless invocation fails cleanly with typed failure when native binaries are absent.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check whether `IsolateComputePool` stays cleanly hidden by `zuraffa_commerce.dart` when `native.dart` is combined with `commerce.dart`.

### REQ-08: Testing Umbrella & Commerce Mock Fixtures

- **Package & Barrel(s)**: `zuraffa_commerce` — `package:zuraffa_commerce/testing.dart`, `package:zuraffa_commerce/zuraffa_commerce.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `FakeGraphQLPort`, `MockVendureCommerce`, `MockCommerceBrowserAgentPort`, plus re-exported `zuraffa_core/testing.dart`, `zuraffa_agent/testing.dart` (hiding `MockScenarioPolicy`), `zuraffa_graphql/testing.dart`
- **Scenario to Implement**: Stand up `FakeGraphQLPort` with scripted responses and error payloads, instantiate `MockVendureCommerce` and exercise offline product/cart fixture flows, and drive `MockCommerceBrowserAgentPort` across scenario states.
- **Assertions Required**:
  - `FakeGraphQLPort` and `MockVendureCommerce` are explicitly exercised and verified (both currently uncovered in scanner audit).
  - `MockScenarioPolicy` resolves unambiguously from `zuraffa_core/testing.dart`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `FakeGraphQLPort` records request headers/variables deterministically for contract assertions.

### REQ-09: Showcase App Comprehensive Audit (`example/`)

- **Package & Barrel(s)**: `zuraffa_commerce` — `example/lib/main.dart`, `example/lib/app.dart`
- **Target Example File(s)**: `example/test/` (122 existing test files) + `example/test/example_verification_test.dart`
- **Public Surface Covered**: 5-tab shell (Home, Search, Cart, Dashboard, Account), 7-market currency + RTL selector (`ZfaMarketScope`), 5 scenario states, ZC-004 identity/cart-merge/tenant-store/media/permissions/notifications/messaging/CSV/telemetry/feature-flag demos, Navigator 2.0 routing, `ZfaScope` DI, `example/lib/src/xray/zfa_xray.dart`
- **Scenario to Implement**: Audit and run key acceptance suites (`full_purchase_flow_acceptance_test.dart`, `identity_merge_acceptance_test.dart`, `app_composition_acceptance_test.dart`, `storefront_sdui_test.dart`, `rtl_currency_matrix_test.dart`, `probe_registry_test.dart`) and confirm `example/coverage-floor.txt` remains at 100% and zero regressions exist against the 4 newly-covered symbols.
- **Assertions Required**:
  - Guest-cart merge journals once in `CartMergeRecord`; repeat sign-in is a no-op.
  - Admin operations under `shopper` profile return typed authorization failures.
  - All 7 markets format exact minor-unit amounts and flip RTL cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check whether `example/lib/` duplicates any fixture that should reuse `MockVendureCommerce` / `FakeGraphQLPort` directly from `package:zuraffa_commerce/testing.dart`.

### REQ-10: Companion TUI CLI & Pub.dev Hygiene Audit

- **Package & Barrel(s)**: `zuraffa_commerce` — `example/bin/commerce_tui.dart`, `pubspec.yaml`, `example/pubspec.yaml`
- **Target Example File(s)**: `example/test/console/console_cli_test.dart`, `example/test/example_verification_test.dart`
- **Public Surface Covered**: `example/bin/commerce_tui.dart` + manifest hygiene rules
- **Scenario to Implement**: Run `example/test/console/console_cli_test.dart` verifying offline TUI admin workflows, and audit both `pubspec.yaml` and `example/pubspec.yaml` confirming zero legacy packages (`go_router`, `get_it`, `provider`, `hive_ce`, `json_serializable`, `zuraffa_inappwebview`), zero `pub.zuzu.dev` dependencies, and zero committed `dependency_overrides`.
- **Assertions Required**:
  - `commerce_tui.dart` handles `--help` and non-TTY invocation cleanly with exit code discipline.
  - `pubspec.yaml` passes single-registry hygiene checks (`zci manifest-check`).
  - `example/README.md` documents `commerce_tui.dart` and the barrel × REQ table.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Note `example/pubspec.yaml` declares `zuraffa_tesseract`, `zuraffa_ocr`, `zuraffa_flutter`, `zuraffa_ui`, `zuraffa_core`, `zuraffa_webview` directly alongside `zuraffa_commerce: path: ../`; audit whether these direct deps are strictly required (e.g. `zuraffa_tui` is intentionally outside root umbrella).

## 5. Public API Coverage Accounting

| Package | Barrel | Total Symbols | Primary Symbols | Zorphy Companions (Parents) | Covered by REQs | Unaccounted |
| ------- | ------ | ------------- | --------------- | --------------------------- | --------------- | ----------- |
| `zuraffa_commerce` | `zuraffa_commerce.dart` | 15 (31 ext re-exports) | 10 (union of `commerce`, `ai`, `testing`) | 5 (1: `ZuraffaCommerceConfig`) | `REQ-01`, `REQ-02`, `REQ-06`, `REQ-08` | `0` |
| `zuraffa_commerce` | `commerce.dart` | 8 (4 ext re-exports) | 3 (`ZuraffaCommerceBundle`, `ZuraffaCommerceConfig`, `zfaDefaultMarket`) | 5 (1: `ZuraffaCommerceConfig`) | `REQ-02..REQ-03` | `0` |
| `zuraffa_commerce` | `ui.dart` | 0 (4 ext re-exports) | 0 | 0 (0) | `REQ-04` | `0` |
| `zuraffa_commerce` | `plugins.dart` | 0 (14 ext re-exports) | 0 | 0 (0) | `REQ-05` | `0` |
| `zuraffa_commerce` | `ai.dart` | 4 (1 ext re-export) | 4 (`CommerceScenarioState`, `CompetitorPrice`, `SupplierStock`, `CommerceBrowserAgentPort`) | 0 (0) | `REQ-06` | `0` |
| `zuraffa_commerce` | `native.dart` | 0 (5 ext re-exports) | 0 | 0 (0) | `REQ-07` | `0` |
| `zuraffa_commerce` | `testing.dart` | 3 (3 ext re-exports) | 3 (`MockVendureCommerce`, `MockCommerceBrowserAgentPort`, `FakeGraphQLPort`) | 0 (0) | `REQ-08` | `0` |
| `zuraffa_commerce` | `example/` showcase + `bin/commerce_tui.dart` | 303 files / 122 tests | 3 entrypoints | — | `REQ-09..REQ-10` | `0` |

*Note: Scanner cross-barrel primary sum is 3 + 4 + 3 + 10 = 20 (10 unique local primary symbols + 10 re-exported in `zuraffa_commerce.dart`).*

## 6. Gap & Workaround Log

| Req ID | Owning Repo | Misfire Summary | Issue (`/oracle-create-issue`) | Workaround / Status |
| ------ | ----------- | --------------- | ------------------------------ | ------------------- |
| REQ-01 | `arrrrny/zuraffa_commerce` (upstream `arrrrny/zuraffa#2614`) | Clean resolution picks `zuraffa_core 8.0.0-dev.68` alongside `zuraffa`/`zuraffa_flutter 8.0.0-dev.66`, producing duplicate DI exports (`ZfaContainer`, `ZuraffaBootstrap`, `ZfaStartupReport`, `ProcessIdempotencyOwnerProvider`) in `lib/zuraffa_commerce.dart` | [#145](https://github.com/arrrrny/zuraffa_commerce/issues/145) | WORKAROUND: `example/pubspec.yaml` pins `zuraffa_core: 8.0.0-dev.67`; record at `.workarounds/umbrella-di-dev68/workaround.md`; REQ-01 passes under the pin |
