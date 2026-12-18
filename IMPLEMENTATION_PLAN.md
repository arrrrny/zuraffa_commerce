# `zuraffa_commerce` — Complete v8 Implementation Plan

> **Repository:** [`arrrrny/zuraffa_commerce`](https://github.com/arrrrny/zuraffa_commerce) (default branch: `master`)
> **Constitution:** [`AGENTS.md`](./AGENTS.md)
> **Status:** Planned & Issued (`#1`–`#7`), ready for `phorklift` Phase-2 active canary execution once upstream blockers settle.
> **Purpose:**
> 1. Ship **`zuraffa_commerce`** on `pub.dev` — a fat umbrella package barrel-exporting **every public Zuraffa v8 fleet package** plus a 1-call `ZuraffaCommerceBundle` (`ZfaModule`).
> 2. Build **`example/`** — a Shopify-like rich reference commerce application (NOT `zik_zak`) that **exercises every bundled fleet package**, stays **100% `zfa` / `zorphy` generated**, enforces **100% TDD + 100% line coverage + 100% mutation gate**, and proves every user & admin workflow through **100% X-Ray E2E testing**.
> 3. Serve as **`phorklift`'s** real-world Phase-2 canary project, validating cross-repo `Depends on:` gating, `kimi` runner parity, CI/mutation gates, and automated multi-PR cutover.

---

## 1. Executive Architecture & Non-Negotiable Invariants

1. **Fat Umbrella Bundle (`lib/zuraffa_commerce.dart` + Sub-Barrels):**
   - Root barrel [`lib/zuraffa_commerce.dart`](lib/zuraffa_commerce.dart) re-exports domain sub-barrels:
     - `package:zuraffa_commerce/commerce.dart` — Vendure SDL entities, GraphQL port abstractions, `ZuraffaCommerceBundle`, `ZuraffaCommerceConfig`
     - `package:zuraffa_commerce/ui.dart` — `zuraffa_ui`, `zuraffa_flutter` bridges, Navigator 2.0 router helpers, `zuraffa_markdown`, `zuraffa_code_editor`
     - `package:zuraffa_commerce/plugins.dart` — `zuraffa_auth`, `zuraffa_session`, `zuraffa_purchase`, `zuraffa_subscriptions`, `zuraffa_storage`, `zuraffa_minio`, `zuraffa_permissions`, `zuraffa_notifications`, `zuraffa_messaging`, `zuraffa_file_picker`, `zuraffa_intents`, `zuraffa_webview`, `zuraffa_observability`, `zuraffa_dashboard`
     - `package:zuraffa_commerce/ai.dart` — `zuraffa_agent`, `CommerceBrowserAgentPort`
     - `package:zuraffa_commerce/native.dart` — `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_wasm`, `zuraffa_ocr`, `zuraffa_tesseract`
     - `package:zuraffa_commerce/testing.dart` — mock seeders, `MockScenarioPolicy` fixtures, `XrayTestClient` commerce assertions
2. **Zero Legacy Dependencies (Permanently Banned):**
   - **ZERO** `go_router`, **ZERO** `get_it`, **ZERO** `provider`, **ZERO** `hive_ce`, **ZERO** `hive_ce_generator`, **ZERO** `json_serializable`, **ZERO** `zuraffa_inappwebview`.
3. **100% `zorphy` & `zfa` CLI Code Generation:**
   - Every entity, value object, union, state, and `@ZorphyIntent` is scaffolded via `zorphy create` / `zorphy add-field` / `zorphy build` into colocated `*.zorphy.dart` parts (zero `part '*.g.dart';`, zero hand edits).
   - Every repository, controller, use case (`ZfaUseCase` / `ZfaSyncUseCase` / `ZfaStreamUseCase` / `ZfaDurableUseCase`), DI module (`AppComposition`), and router (`ZfaRouterDelegate`) is generated via `zfa make` / `zfa app` — zero hand-written domain or application classes (`zfa doctor` and `zfa audit` clean).
4. **Zero-`go_router` Navigator 2.0 & Zero-`get_it` Compile-Time DI:**
   - **Routing:** Pure-Flutter Navigator 2.0 (`ZfaRouterDelegate`, `ZfaRouteInformationParser`, `ZfaTabShellNavigator`) implementing `ZfaNavigationPort` (`@ZfaRoute`, `ZfaRouteGuard.canActivate`, strict `<Args>.fromWire` deep-link decoding, `zuraffa_intents` cold-start deep links).
   - **DI:** Constructor-injected compile-time `AppComposition` + `<Entity>Module` / `<Capability>Module` (`ZfaModule` lifecycle) + `ZuraffaBootstrap` + `ZuraffaAppRunner` + typed `ZfaScope<T>` (`InheritedWidget`).
5. **Single-Registry (`pub.dev`) Compliance:**
   - Published `pubspec.yaml` MUST pass `zci manifest-check` with zero `pub.zuzu.dev` dependencies (`reverse-registry-leakage`) and zero `dependency_overrides`.
   - Private `pub.zuzu.dev` packages (`zuraffa_browser_core`, `zuraffa_browser_agent`) are abstracted behind a clean pure-Dart `CommerceBrowserAgentPort` in `zuraffa_commerce` (mock-first in `example/`, ready to upgrade once public on `pub.dev`).
6. **Mock-First `zuraffa_vendure` with 1-Line Live Endpoint Swap:**
   - All commerce queries/mutations execute offline & deterministically against `FakeGraphQLPort` + 5-state `MockScenarioPolicy` (`happyPath`, `empty`, `failure`, `timeout`, `cancelled`) + `MockPiProvider` cassettes + 176-country `ZfaMarketContext` / `ZfaMoney`.
   - Supplying `ZuraffaCommerceConfig(vendureEndpoint: Uri.parse(...))` swaps cleanly to your live Vendure Shop API endpoint with **zero** domain, use-case, or UI rewrite.
7. **100% TDD, 100% Coverage, 100% Mutation Gate & 100% X-Ray E2E:**
   - `zfa tdd verify` (red-green-refactor cycle logs on every feature)
   - `zci coverage` (**100%** executable line coverage)
   - `zuraffa_mutation_gate` (`reusable-mutation.yml` + `--auto-scope --auto-workspace`, **100%** kill floor on hand-written surfaces)
   - `zuraffa_ci` (`zci app-gate`, `scripts/local_ci.sh`, SHA-pinned `reusable-flutter.yml` + `reusable-zuraffa-app.yml`)
   - Unified `zfa_xray.dart` (`ext.zuraffa.*` + `UiNode` tree/diff + `ext.zuraffa.agent.*` + `XrayTestClient`) + `ZFA020` release-mode tree-shake audit.

---

## 2. Full Zuraffa v8 Fleet Package Coverage Matrix

Every package in the Zuraffa ecosystem has an explicit barrel export, module seam, concrete Shopify-like showcase feature, and X-Ray E2E proof:

| Package | Sub-Barrel | Capability / Module Seam | Concrete `example/` Showcase Feature | X-Ray / E2E Proof | Issue |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `zorphy_annotation` | `commerce.dart` | `@ZorphyEntity`, `@ZorphyIntent`, `ZorphyBoundaryResult`, `ZfaMoney` | Composite-key commerce models & strict boundary validation | Boundary fuzz + wire-decode assertions | [ZC-001](https://github.com/arrrrny/zuraffa_commerce/issues/1), [ZC-002](https://github.com/arrrrny/zuraffa_commerce/issues/2) |
| `zuraffa_core` | `commerce.dart` | `ZfaStore`, `ZfaWalJournal`, `ZfaSyncOutbox`, `ZfaReactionBus`, `CircuitBreaker`, `ZfaMarketContext`, `ZfaFlightRecorder` | Multi-currency catalog, WAL checkout, offline wishlist sync, resilience | 6-plane `zuraffa_testing` + `ext.zuraffa.query/dispatch` | [ZC-001](https://github.com/arrrrny/zuraffa_commerce/issues/1)–[ZC-006](https://github.com/arrrrny/zuraffa_commerce/issues/6) |
| `zuraffa` | `commerce.dart` | `ZuraffaBootstrap`, `ZfaContainer`, SQLite/JSONL/Sync/Link providers | Runtime substrate, off-isolate sync worker, WAL recovery | `XrayTestClient` bootstrap & store verification | [ZC-001](https://github.com/arrrrny/zuraffa_commerce/issues/1), [ZC-002](https://github.com/arrrrny/zuraffa_commerce/issues/2) |
| `zuraffa_flutter` | `ui.dart` | `ZuraffaAppRunner`, `ZfaScope`, `ZfaRouterDelegate`, `ZfaAppLifecycleBridge`, `ZfaMarketScope`, `ZfaPlatformMenuBar`, `ZfaIntentShortcuts` | App shell, tab navigation stack, macOS menu shortcuts, live market switcher | `ext.zuraffa.navigate` + `ZfaSignalLeakDetector` | [ZC-001](https://github.com/arrrrny/zuraffa_commerce/issues/1), [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3) |
| `zuraffa_ui` | `ui.dart` | `UiScreenDocument`, `ZfaSlotNode`, `ZfaMoney` widgets, `ZfaContractInspectorOverlay` | SDUI Storefront home, promo banners, virtualized catalog grids, RTL toggle (`ar`/`he`) | `ext.zuraffa.tree` + `ext.zuraffa.diff` (`UiNode` by `contractId`) | [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3), [ZC-006](https://github.com/arrrrny/zuraffa_commerce/issues/6) |
| `zuraffa_graphql` | `commerce.dart` | `ZfaGraphQLPort` / `FakeGraphQLPort` / `HttpGraphQLPort` | Transport layer for Vendure queries, mutations & offline fault injection | Transport scenario switching across 5 states | [ZC-002](https://github.com/arrrrny/zuraffa_commerce/issues/2) |
| `zuraffa_vendure` | `commerce.dart` | `VendureClient` + SDL Shop API generated entities & operations | Catalog, collections, PDP variants, cart, promos & order history (mock-first, 1-line swap) | `ext.zuraffa.dispatch` cart & checkout E2E | [ZC-002](https://github.com/arrrrny/zuraffa_commerce/issues/2), [ZC-007](https://github.com/arrrrny/zuraffa_commerce/issues/7) |
| `zuraffa_auth` | `plugins.dart` | `AuthService` / `ZfaModule` | Sign-in/sign-up, token refresh & guest-to-customer cart merge | Auth guard redirect -> login -> cart preserved | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_session` | `plugins.dart` | `SessionService` + per-tenant `ZfaStore` isolation | Live **Shopper ↔ Store Admin** multi-profile switcher | Verify tenant isolation across profile swap | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_purchase` | `plugins.dart` | `PurchaseService` (`PurchaseEntitlementPort`) | Digital store gift cards & instant store-credit redemption | Journaled IAP receipt + idempotent claim E2E | [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3) |
| `zuraffa_subscriptions` | `plugins.dart` | `SubscriptionService` + `PolicyMiddleware` | VIP **"Zuraffa Plus"** free-shipping & early-access membership gate | Gated VIP promo unlocks strictly when subscribed | [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3) |
| `zuraffa_storage` (`zuraffa_sqlite`) | `plugins.dart` | `SqliteStorageModule`, `KeyValueStore`, `SecureStorage` | Persistent catalog cache, WAL receipts, outbox & encrypted tokens | Crash-before/crash-after recovery proof | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4), [ZC-006](https://github.com/arrrrny/zuraffa_commerce/issues/6) |
| `zuraffa_minio` | `plugins.dart` | `MinioStoragePort` | Product gallery images, return-claim photos & PDF invoice downloads | Upload/download object presign & metadata check | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_permissions` | `plugins.dart` | `PermissionsPort` (`ZfaPlatformPort`) | Camera / Photos / Notifications runtime permission prompts & denial UX | Denied/granted permission `AppFailure` assertions | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_notifications` | `plugins.dart` | `NotificationsPort` | Order-shipped, back-in-stock & flash-sale deep-link alerts | Simulated notification tap -> PDP route transition | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_messaging` | `plugins.dart` | `MessagingPort` + `ZfaReactionBus` | Live Buyer ↔ Store Support order help chat | Message dispatch -> `UiNode` transcript update | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_file_picker` | `plugins.dart` | `FilePickerPort` | Merchant CSV bulk product import & buyer return photo upload | Picked file -> parser/upload -> confirmation | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_intents` | `plugins.dart` | `ShareIntentService` + OS deep-link bridge | Cold-start links (`zuraffacommerce://product/:slug`) & native product share | Deep-link dispatch -> `ZfaRouterDelegate` route check | [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3) |
| `zuraffa_webview` | `plugins.dart` | `WebViewPort` + interactive/headless views | 3DS payment verification modal & carrier package tracker | Embedded tracker navigation & completion E2E | [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3) |
| `zuraffa_observability` | `plugins.dart` | OTel spans/metrics + `ZfaFlightRecorder` | Checkout/network trace spans & one-tap PII-safe incident bundle export | Assert trace emission & redacted flight bundle | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_dashboard` | `plugins.dart` | Dashboard widgets & telemetry cards | **Merchant Operations & Analytics** tab (GMV, funnel, WAL/sync health, feature flags) | Toggle `FeatureFlagService` -> live UI diff | [ZC-004](https://github.com/arrrrny/zuraffa_commerce/issues/4) |
| `zuraffa_agent` | `ai.dart` | `ZuraffaAgentPackageModule`, `GovernanceExtension`, `SecretScrubber.commerceSafe()`, `MockPiProvider` | **AI Personal Shopper & Merchant Assistant** (Q&A + promo copywriter + spend ledger) | `ext.zuraffa.agent.*` turn, approval & budget E2E | [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5), [ZC-006](https://github.com/arrrrny/zuraffa_commerce/issues/6) |
| `zuraffa_markdown` | `ui.dart` | SDUI & Flutter Markdown renderer | Rich editorial PDP descriptions, size charts & return-policy guides | Verify rendered markdown blocks in `UiNode` tree | [ZC-003](https://github.com/arrrrny/zuraffa_commerce/issues/3) |
| `zuraffa_code_editor` | `ui.dart` | Syntax-highlighted code/JSON editor | **Live Storefront SDUI & Promo Studio** editing `UiScreenDocument` JSON live | Edit promo banner JSON -> immediate storefront `diff` | [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5) |
| `zuraffa_html_to_markdown_ffi` + `zuraffa_ffi` | `native.dart` | Isolate-backed `NativeBackend` over `ZfaComputePool` | **Supplier Catalog HTML Importer** converting supplier spec HTML to Markdown off UI thread | Convert HTML fixture -> updated `StoreProduct` body | [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5) |
| `zuraffa_wasm` | `native.dart` | Sandboxed WASM runtime + timeout guard | **Merchant Discount, Bundle & VAT Rule Engine** | Execute sample `.wasm` rule -> deterministic `ZfaMoney` total | [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5) |
| `zuraffa_ocr` + `zuraffa_tesseract` | `native.dart` | OCR capability port + fixture/native recognizer | **Receipt, Gift-Card Code & Barcode Scanner** feeding `ReturnClaim` / search | Scan fixture receipt -> extracted SKU & claim draft | [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5) |
| `zuraffa_tui` | `example/bin/` | Terminal UI sharing `ZuraffaCommerceBundle` | **Terminal Store Admin Companion** (`example/bin/commerce_tui.dart`) | TUI action dispatches shared intent & updates store | [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5), [ZC-006](https://github.com/arrrrny/zuraffa_commerce/issues/6) |
| `CommerceBrowserAgentPort` *(seam)* | `ai.dart` | Capability port wrapping future `zuraffa_browser_agent` | Mock-first competitor price-check & supplier stock probe (preserves `pub.dev` single-registry law) | Port contract test across all 5 `MockScenarioPolicy` states | [ZC-001](https://github.com/arrrrny/zuraffa_commerce/issues/1), [ZC-005](https://github.com/arrrrny/zuraffa_commerce/issues/5) |
| `zorphy`, `zuraffa_codegen`, `zuraffa_ci`, `zuraffa_mutation_gate` | `dev_dependencies` | CLI generators, `zci app-gate`, `reusable-*.yml`, `zmutation_gate` | Build, TDD verify, 100% coverage, 100% mutation & `api.txt` enforcement | Mandatory green CI gates on every PR | [ZC-001](https://github.com/arrrrny/zuraffa_commerce/issues/1), [ZC-006](https://github.com/arrrrny/zuraffa_commerce/issues/6) |

---

## 3. Dependency DAG & Upstream Prerequisites

```mermaid
flowchart TD
  CG868["zuraffa_codegen#868 (controller dispose, xray split, zfa audit)"]
  CG760["zuraffa_codegen#760 (zci + mutation auto-wiring)"]
  CGGQL["zuraffa_codegen#812, #866, #867 (GraphQL/ZfaMoney fixes)"]
  GQL13["zuraffa_graphql#13 (security + mutation CI green + api.txt)"]
  VEND35["zuraffa_vendure#35 (align ZfaGraphQLPort + SDL PR #34)"]
  ZFA2478["zuraffa#2478 (Layer 3 facades green + dev.45 lockstep)"]
  ZFA2460["zuraffa#2460 (5-repo lockstep release train)"]
  ZCI42["zuraffa_ci#42 (app-gate, federated-plugin, reusable workflows)"]
  MG27["zuraffa_mutation_gate#27 (--auto-scope + reusable-mutation.yml)"]
  WV58["zuraffa_webview#58 (federated parity + api.txt + SHA-pinned CI)"]
  AG298["zuraffa_agent#298 (re-emit controller dispose + signal leak test)"]
  AG280["zuraffa_agent#280 (ext.zuraffa.agent.* X-Ray + CI + mutation)"]
  BA2["zuraffa_browser_agent#2 (v8 package scaffold)"]

  ZC1["zuraffa_commerce#1 [ZC-001] Umbrella Bundle + example/ Scaffold"]
  ZC2["zuraffa_commerce#2 [ZC-002] Shopify Domain + Mock Vendure/GraphQL"]
  ZC3["zuraffa_commerce#3 [ZC-003] Storefront UI + Nav 2.0 + 176-Country RTL"]
  ZC4["zuraffa_commerce#4 [ZC-004] Auth/Session/Storage/MinIO/Ops/Dashboard"]
  ZC5["zuraffa_commerce#5 [ZC-005] AI Agent/OCR/FFI/WASM/CodeEditor/TUI"]
  ZC6["zuraffa_commerce#6 [ZC-006] 100% X-Ray E2E + TDD + Mutation + Matrix"]
  ZC7["zuraffa_commerce#7 [ZC-007] pub.dev Release + Docs + Live Swap Guide"]

  CG868 --> ZFA2478
  CG868 --> AG298
  GQL13 --> VEND35
  CGGQL --> VEND35

  ZFA2478 --> ZC1
  ZFA2460 --> ZC1
  CG868 --> ZC1
  CG760 --> ZC1
  ZCI42 --> ZC1
  MG27 --> ZC1

  ZC1 --> ZC2
  VEND35 --> ZC2
  GQL13 --> ZC2

  ZC2 --> ZC3
  ZC3 --> ZC4
  WV58 --> ZC4

  ZC4 --> ZC5
  AG298 --> ZC5
  AG280 --> ZC5
  BA2 --> ZC5

  ZC5 --> ZC6
  ZC6 --> ZC7
```

### Upstream Prerequisite Status

| Issue | Purpose | Repo |
| :--- | :--- | :--- |
| [`zuraffa_codegen#868`](https://github.com/arrrrny/zuraffa_codegen/issues/868) | Emit `_state.dispose()` in `.zfa.dart` controllers, split `xray_seam_factory.dart`, add `zfa audit` | `arrrrny/zuraffa_codegen` |
| [`zuraffa_codegen#812`](https://github.com/arrrrny/zuraffa_codegen/issues/812), [`#866`](https://github.com/arrrrny/zuraffa_codegen/issues/866), [`#867`](https://github.com/arrrrny/zuraffa_codegen/issues/867) | Fix GraphQL raw string `$vars`, `__typename` private field, missing `ZfaMoney` import | `arrrrny/zuraffa_codegen` |
| [`zuraffa_graphql#13`](https://github.com/arrrrny/zuraffa_graphql/issues/13) | Restore `Static security checks` + `mutation (0..3)` green and pin `ZfaGraphQLPort` in `api.txt` | `arrrrny/zuraffa_graphql` |
| [`zuraffa_vendure#35`](https://github.com/arrrrny/zuraffa_vendure/issues/35) | Fix `vendure_client.dart` & `fake_graphql_port.dart` compile drift, land PR `#34` | `arrrrny/zuraffa_vendure` |
| [`zuraffa#2478`](https://github.com/arrrrny/zuraffa/issues/2478) | Re-emit `zuraffa` + `zuraffa_flutter` Layer 3 facades byte-identical & green | `arrrrny/zuraffa` |
| [`zuraffa_agent#298`](https://github.com/arrrrny/zuraffa_agent/issues/298) | Re-emit `AgentSessionDocumentController.dispose()` + `ZfaSignalLeakDetector` proof | `arrrrny/zuraffa_agent` |
| [`zuraffa_webview#58`](https://github.com/arrrrny/zuraffa_webview/issues/58) | Complete `zuraffa_webview` federated parity, `api.txt`, SHA-pinned CI | `arrrrny/zuraffa_webview` |
| [`zuraffa_browser_agent#2`](https://github.com/arrrrny/zuraffa_browser_agent/issues/2) | Greenfield v8 scaffold on `ZfaModule` (needed for downstream seam verification) | `arrrrny/zuraffa_browser_agent` |
| [`phorklift#31`](https://github.com/arrrrny/phorklift/issues/31) | Atomic cross-process `ClaimTaskUseCase` (recommended before multi-worker `phorklift` dispatch) | `arrrrny/phorklift` |

*(Already closed foundational pieces that unlocked this architecture: [`zuraffa_ci#42`](https://github.com/arrrrny/zuraffa_ci/issues/42), [`zuraffa_mutation_gate#27`](https://github.com/arrrrny/zuraffa_mutation_gate/issues/27), [`zuraffa_codegen#757`](https://github.com/arrrrny/zuraffa_codegen/issues/757), [`#760`](https://github.com/arrrrny/zuraffa_codegen/issues/760), [`zuraffa_ui#181`](https://github.com/arrrrny/zuraffa_ui/issues/181), [`zuraffa_agent#280`](https://github.com/arrrrny/zuraffa_agent/issues/280).)*

---

## 4. Detailed Phase-by-Phase Execution Plan

### Phase 1 — `[ZC-001]` Umbrella Bundle + Clean-Room `example/` Scaffold
**GitHub Issue:** [`arrrrny/zuraffa_commerce#1`](https://github.com/arrrrny/zuraffa_commerce/issues/1)
**Depends on:** `arrrrny/zuraffa#2478`, `arrrrny/zuraffa#2460`, `arrrrny/zuraffa_codegen#868`, `arrrrny/zuraffa_codegen#760`, `arrrrny/zuraffa_ci#42`, `arrrrny/zuraffa_mutation_gate#27`

#### Target Layout
```text
zuraffa_commerce/
├── AGENTS.md
├── IMPLEMENTATION_PLAN.md
├── pubspec.yaml                       # Published pub.dev package (zero pub.zuzu.dev / overrides)
├── api.txt                            # Generated api_summary golden
├── lib/
│   ├── zuraffa_commerce.dart          # Fat umbrella barrel exporting all sub-barrels
│   ├── commerce.dart
│   ├── ui.dart
│   ├── plugins.dart
│   ├── ai.dart
│   ├── native.dart
│   ├── testing.dart
│   └── src/
│       ├── bundle/
│       │   ├── zuraffa_commerce_bundle.dart    # ZfaModule registering all descriptors & ports
│       │   └── zuraffa_commerce_config.dart    # @ZorphyValue (mock-first + vendureEndpoint)
│       └── ports/
│           └── commerce_browser_agent_port.dart
├── test/                              # 100% unit + barrel + manifest contract tests
├── example/
│   ├── pubspec.yaml                   # zfa-app on zuraffa_commerce + zuraffa_tui
│   ├── lib/
│   │   ├── main.dart                  # ZuraffaAppRunner + ZfaMarketScope + ZfaRouterDelegate
│   │   └── src/
│   │       ├── domain/                # 100% zorphy-generated entities & intents
│   │       ├── application/           # 100% zfa make generated usecases & repos
│   │       ├── infrastructure/        # Mock-first capability adapters
│   │       ├── presentation/          # Controllers (zfa make) + zuraffa_ui/Flutter widgets
│   │       ├── routing/               # Generated Navigator 2.0 ZfaRouterDelegate
│   │       ├── di/                    # Generated AppComposition + ZuraffaCommerceExampleModule
│   │       └── xray/                  # Generated debug/profile-only zfa_xray.dart
│   ├── bin/
│   │   └── commerce_tui.dart          # Terminal admin companion (Phase 5)
│   └── test/                          # 100% TDD unit, widget & XrayTestClient E2E suites
├── scripts/local_ci.sh                # Generated via zci init
└── .github/workflows/
    ├── ci.yml                         # SHA-pinned reusable-flutter.yml + reusable-zuraffa-app.yml
    └── mutation.yml                   # SHA-pinned reusable-mutation.yml (--auto-scope --auto-workspace)
```

#### Execution Steps
1. Initialize root package and `example/` app cleanly using `zfa` + `zorphy` + `zci init` (zero hand-crafted boilerplate or `go_router`/`get_it`/`provider`/`hive_ce`).
2. Implement `ZuraffaCommerceConfig` (`@ZorphyValue` generated via `zorphy create` + `zorphy build`), `CommerceBrowserAgentPort`, `ZuraffaCommerceBundle extends ZfaModule`, and all barrel exports.
3. Scaffold empty-state X-Ray probe `example/lib/src/xray/zfa_xray.dart` + Day-1 bootstrap `XrayTestClient` smoke E2E test (`ZuraffaBootstrap` boot + initial tab mount).
4. Record `api.txt` golden, configure `hooksman` pre-commit/pre-push (`zci hooks`), and confirm `dart analyze --fatal-infos`, `zci manifest-check`, `zci coverage` (100%), `zfa audit`, `zfa tdd verify`, and `zuraffa_mutation_gate` pass cleanly.

---

### Phase 2 — `[ZC-002]` Shopify-Like Domain + 100% Generated Use Cases + Mock Vendure
**GitHub Issue:** [`arrrrny/zuraffa_commerce#2`](https://github.com/arrrrny/zuraffa_commerce/issues/2)
**Depends on:** `arrrrny/zuraffa_commerce#1`, `arrrrny/zuraffa_vendure#35`, `arrrrny/zuraffa_graphql#13`

#### Generated Archetypes (`zorphy create` — Zero Hand-Written Entities/Intents)
- **Catalog & Merchandising:** `Collection` (`collectionId`), `StoreProduct` (`(sellerId, sku)` + `handle`), `ProductVariant` (`(sellerId, sku, variantId)`), `InventoryItem` (`(warehouseId, sku)`), `ProductReview` (`(productKey, reviewId)`), `StorefrontPage` (`slug`).
- **Cart, Checkout & Orders:** `Cart` (`cartId`), `CartLine` (`(cartId, variantKey)`), `PromotionRule` (`promoCode`), `CheckoutSession` (`checkoutId`), `Order` (`orderId`), `ReturnClaim` (`(orderId, claimId)`).
- **Customer & Ops:** `CustomerProfile` (`(tenantId, customerId)`), `SupportMessage` (`(threadId, messageId)`).
- **@ZorphyIntent Commands (`replaySafe` annotated):** `BrowseCollectionIntent`, `SearchCatalogIntent`, `AddToCartIntent`, `ApplyPromoIntent`, `BeginCheckoutIntent`, `CompleteOrderIntent`, `ToggleWishlistIntent`, `SubmitReturnClaimIntent`, `SwitchMarketIntent`, `SwitchProfileIntent`.

#### Generated Repositories & Use Cases (`zfa make` — Zero Hand-Written UseCases)
- Generate all repositories over `ZfaStoreAdapter<T>` with indexed queries (`zfaStoreIndex` by category, brand, slug, `isWishlisted`).
- Generate all use cases across the v8 execution shapes:
  - `ZfaSyncUseCase` (pure client tax/bundle/filtering helpers), `ZfaUseCase` (catalog/cart/auth actions), `ZfaStreamUseCase` (live price/stock & messaging streams), `ZfaDurableUseCase` (`ZfaTaskRunner` + `ZfaMemo` for multi-step checkout & order fulfillment).
- Wire `FakeGraphQLPort` inside `zuraffa_vendure` seeded with realistic multi-brand Shopify-style data across currencies (`USD`, `EUR`, `GBP`, `TRY`, `JPY`, `AED`) and driven deterministically across all 5 `MockScenarioPolicy` states.
- **TDD & Quality Gate:** Red-green-refactor cycle logs (`zfa tdd verify`), 100% line coverage, 100% mutation kill rate, and boundary fuzz proof (`ZfaBoundaryFuzzRunner`).

---

### Phase 3 — `[ZC-003]` Storefront, PDP, WAL Checkout, Navigator 2.0 & 176-Country RTL
**GitHub Issue:** [`arrrrny/zuraffa_commerce#3`](https://github.com/arrrrny/zuraffa_commerce/issues/3)
**Depends on:** `arrrrny/zuraffa_commerce#2`

#### Surfaces & Package Wiring
1. **SDUI Storefront (`zuraffa_ui`):** Home hero carousel, flash collections, and promotional grids rendered via `UiScreenDocument` + `ZfaSlotNode` with virtualized lists/tables and deterministic `contractId`s on every interactive element.
2. **Rich PDP (`zuraffa_flutter` + `zuraffa_markdown`):** Variant swatches, inventory stock badges, price formatted with `ZfaMoney`, markdown size guides/specs rendered via `zuraffa_markdown`, and 5-state loading/error UX (`AsyncSlice<T>`).
3. **Wishlist & Cart Sync (`zuraffa_core`):** Offline-first wishlist & saved-filters synced through `ZfaSyncOutbox` + `ZfaSyncWorker(ZfaSyncDrainPolicy.onEnqueue())` + `zfaMergeThreeWay(ZfaConflictStrategy.localWins)`.
4. **WAL Checkout & Digital Monetization (`zuraffa_webview` + `zuraffa_purchase` + `zuraffa_subscriptions`):**
   - Idempotent checkout journaled into `ZfaWalJournal` + `ZfaSupervisor` + `ZfaIdempotencyStore(replayPolicy: ZfaReplayPolicy.safe)`.
   - 3DS payment confirmation & carrier package tracker rendered via `zuraffa_webview`.
   - Digital Gift Card purchase flow via `zuraffa_purchase`, and VIP **"Zuraffa Plus"** free-shipping subscription gated with `PolicyMiddleware` via `zuraffa_subscriptions`.
5. **Zero-`go_router` Navigator 2.0 & Deep Links (`zuraffa_flutter` + `zuraffa_intents`):**
   - Generated `ZfaTabShellNavigator` (`Home`, `Search`, `Cart`, `Dashboard`, `Account`) + `ZfaRouterDelegate` + `ZfaRouteInformationParser` with `ZfaRouteGuard` protecting `/checkout` and `/admin/*`.
   - Cold-start deep links (`zuraffacommerce://product/:slug`) & native share buttons via `zuraffa_intents`.
6. **176-Country Localization & Desktop UX:**
   - Instant locale (`en`, `tr`, `de`, `ar`, `he`, `ja`) + currency + RTL switcher via `ZfaMarketScope`, plus macOS `ZfaPlatformMenuBar` & keyboard shortcuts (`ZfaIntentShortcuts`).

---

### Phase 4 — `[ZC-004]` Identity, Multi-Profile Session, Storage/MinIO, Messaging & Merchant Dashboard
**GitHub Issue:** [`arrrrny/zuraffa_commerce#4`](https://github.com/arrrrny/zuraffa_commerce/issues/4)
**Depends on:** `arrrrny/zuraffa_commerce#3`, `arrrrny/zuraffa_webview#58`

1. **`zuraffa_auth` + `zuraffa_session`:** Sign-in flow that merges an anonymous guest cart cleanly into the authenticated customer cart, plus live **Shopper ↔ Store Admin** tenant switching using isolated `ZfaStore` namespaces.
2. **`zuraffa_storage` (`zuraffa_sqlite`) + `zuraffa_minio`:** SQLite persistence for all entities/WAL/outbox, plus mock-first MinIO bucket operations for uploading merchant product gallery assets / return-claim photos and downloading PDF order invoices.
3. **`zuraffa_permissions` + `zuraffa_notifications` + `zuraffa_messaging` + `zuraffa_file_picker`:**
   - Permission gate (`camera` / `photos` / `notifications`) converting OS denials into typed `AppFailure` states.
   - Notification center + simulated push-tap routing for order shipments & back-in-stock alerts.
   - Buyer ↔ Store Support real-time messaging tab wired with `ZfaReactionBus`.
   - Merchant CSV catalog uploader + customer return-photo attachment via `zuraffa_file_picker`.
4. **`zuraffa_observability` + `zuraffa_dashboard`:**
   - OTel spans/metrics across checkout and catalog fetches, plus a one-tap PII-redacted `ZfaFlightRecorderTrigger` diagnostic export.
   - Full **Merchant Operations & Analytics Dashboard** tab powered by `zuraffa_dashboard`, exposing live `FeatureFlagService` toggles, `AppVersionGateService`, `CircuitBreaker`/`ConnectivityService` status banner, and WAL/outbox health counters.

---

### Phase 5 — `[ZC-005]` AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console
**GitHub Issue:** [`arrrrny/zuraffa_commerce#5`](https://github.com/arrrrny/zuraffa_commerce/issues/5)
**Depends on:** `arrrrny/zuraffa_commerce#4`, `arrrrny/zuraffa_agent#298`, `arrrrny/zuraffa_agent#280`, `arrrrny/zuraffa_browser_agent#2`

1. **AI Personal Shopper & Merchant Assistant (`zuraffa_agent`):**
   - Compose `ZuraffaAgentPackageModule` + `GovernanceExtension` + `SecretScrubber.commerceSafe()` (preserving barcodes/SKUs/order IDs) + `ZfaMarketContext` propagation + `ZfaCostLedger` caps + deterministic `MockPiProvider` cassettes + `ext.zuraffa.agent.*` X-Ray inspector.
   - Demo both a **Shopper Concierge** ("Find trail shoes under €140 in stock") with tool-approval UI for adding recommended items to cart, and a **Merchant Copywriter** drafting promo descriptions.
2. **Receipt, Gift-Card & Barcode Scanner (`zuraffa_ocr` + `zuraffa_tesseract`):**
   - Extract SKU, gift-card code, or receipt total via fixture/Tesseract OCR feeding `SubmitReturnClaimIntent` and instant catalog lookup.
3. **Supplier HTML Importer (`zuraffa_html_to_markdown_ffi` + `zuraffa_ffi`):**
   - Run FFI conversion from raw supplier HTML specs into sanitized Markdown inside `ZfaComputePool` off the main UI isolate.
4. **Sandboxed Promo & VAT Engine (`zuraffa_wasm`):**
   - Evaluate merchant tier discounts, bundle pricing, and regional VAT scripts inside a time-bounded WASM sandbox, falling back deterministically to `AppFailure` on timeout.
5. **Live SDUI & Promo Studio (`zuraffa_code_editor`):**
   - Admin workbench allowing live editing of `UiScreenDocument` JSON + WASM rule snippets with instant schema validation and live storefront preview (asserted via `UiNode` diff).
6. **Terminal Store Admin Companion (`zuraffa_tui` — `example/bin/commerce_tui.dart`):**
   - Launchable CLI TUI sharing the exact same `ZuraffaCommerceBundle` / `AppComposition` / X-Ray API to inspect live orders, flip `FeatureFlagService` toggles, and inspect `ZfaWalJournal` / `ZfaSyncOutbox` queues.
7. **Browser-Agent Seam (`CommerceBrowserAgentPort`):**
   - Mock-first competitor price-match / supplier stock check behind `CommerceBrowserAgentPort` (upgradable directly to `zuraffa_browser_agent` once public on `pub.dev`).

---

### Phase 6 — `[ZC-006]` 100% X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate
**GitHub Issue:** [`arrrrny/zuraffa_commerce#6`](https://github.com/arrrrny/zuraffa_commerce/issues/6)
**Depends on:** `arrrrny/zuraffa_commerce#5`

1. **Unified 100% X-Ray E2E Suite (`XrayTestClient`):**
   - Execute full end-to-end user & merchant journeys across **all bundled fleet packages** in both headless pure-Dart VM (`dart test`) and Flutter widget/device host (`flutter test`), asserting:
     - `ZfaStore` entity snapshots (`ext.zuraffa.query`)
     - Named-route navigation & guard redirects (`ext.zuraffa.navigate` / `ZfaRouterDelegate.currentState`)
     - `UiScreenDocument` structural UI tree & live edits (`ext.zuraffa.tree` + `ext.zuraffa.diff` by `contractId`)
     - AI agent turns, approvals & cost ledger (`ext.zuraffa.agent.*`)
   - Verify release-build safety (`ZFA020`): zero `ext.zuraffa.*` extensions or inspector state survive release builds.
2. **6-Plane Kernel Proof Harness (`zuraffa_testing`):**
   - `ZfaVirtualClock` (TTL expiries, subscription renewals, backoff drainage), `ZfaBoundaryFuzzRunner`, `ZfaWorldDifferentialGate` (offline cart/wishlist parity), `FaultInjectingStoreAdapter` (WAL/SQLite crash recovery), `ZfaSignalLeakDetector` (zero leaked subscriptions/controllers), and 5-state `MockScenarioPolicy`.
3. **Strict Compliance Sweeps:**
   - `zci app-gate`, `zfa doctor` / `zfa audit`, `zfa tdd verify`, `zci coverage` (**100%**), `zuraffa_mutation_gate` (**100%**), `zfa test --matrix` (RTL `ar`/`he`, LTR, 6+ currencies, phone/tablet/desktop viewports), and macOS/iOS/Android `visual-verify`.

---

### Phase 7 — `[ZC-007]` `pub.dev` Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation
**GitHub Issue:** [`arrrrny/zuraffa_commerce#7`](https://github.com/arrrrny/zuraffa_commerce/issues/7)
**Depends on:** `arrrrny/zuraffa_commerce#6`

1. Pass `dart pub publish --dry-run`, `zci publish-check`, and `zci manifest-check` with zero warnings, zero path overrides, and zero private-registry leakage.
2. Publish comprehensive `README.md`, `ARCHITECTURE.md`, and `example/README.md` with barrel cheat-sheets, X-Ray E2E walkthrough, TUI launch guide, and live Vendure endpoint swap instructions.
3. Publish `zuraffa_commerce` to `pub.dev` and tag on `master`.

---

## 5. Live Vendure Demo Endpoint Switchover Contract

When you are ready to point `zuraffa_commerce` / `example/` at a live Vendure Shop API endpoint, **no domain model, use case, repository, or UI widget changes**:

```dart
// Default (mock-first — works 100% offline in CI, TDD & X-Ray E2E):
const config = ZuraffaCommerceConfig.mockFirst(
  initialMarket: ZfaMarketContext.usUsd(),
);

// Future 1-line switchover to your live demo Vendure GraphQL Shop API:
final liveConfig = ZuraffaCommerceConfig.liveVendure(
  vendureEndpoint: Uri.parse('https://your-demo-vendure.example/shop-api'),
  initialMarket: ZfaMarketContext.usUsd(),
);
```

Internally, `ZuraffaCommerceBundle` swaps `FakeGraphQLPort` -> `HttpGraphQLPort` (protected by `CircuitBreaker`, `Bulkhead`, `DedupeMiddleware`, `ZfaStoreCacheMiddleware`, `ZfaChainedFailureClassifier`, and `ZfaFlightRecorder`), while every `@ZorphyEntity`, `ZfaUseCase`, `ZfaStore`, Navigator 2.0 route, and `UiScreenDocument` stays identical.

---

## 6. Unified Quality Gates & `phorklift` Canary Playbook

### Required Verification Commands
```bash
# 1. Codegen, TDD & Hygiene Verification
dart run zorphy build
dart run zuraffa_codegen:zfa doctor
dart run zuraffa_codegen:zfa audit
dart run zuraffa_codegen:zfa tdd verify

# 2. Format, Static Analysis & Manifest Contracts
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos lib test example
dart run zuraffa_ci:zci manifest-check --profile ecosystem-flutter
(cd example && dart run zuraffa_ci:zci app-gate)

# 3. API Golden, 100% Line Coverage & 100% Mutation Gate
dart run api_summary:api_summary --check api.txt
dart run zuraffa_ci:zci coverage --min 100
dart run zuraffa_mutation_gate:zmutation_gate --auto-scope --auto-workspace --min-kill-rate 100

# 4. Full Matrix, Local CI & Publish Dry-Run
(cd example && dart run zuraffa_codegen:zfa test --matrix)
./scripts/local_ci.sh
dart pub publish --dry-run
```

### Running `zuraffa_commerce` as `phorklift`'s Phase-2 Canary
1. **Recommended prerequisite:** Land [`arrrrny/phorklift#31`](https://github.com/arrrrny/phorklift/issues/31) (once `compareAndSet` lands in a published `zuraffa` release) and unblock Actions billing on `arrrrny/phorklift` (note `arrrrny/zuraffa_commerce` is public, so its CI runs unrestricted).
2. **Isolate canary state (`docs/cutover.md` Phase 2):** Run `phorklift` against a dedicated `PHORKLIFT_DB` (leaving production `forklift.db` untouched) with the `kimi` lane over `GenericCliRunnerRegistry`.
3. **Ingest the full DAG:** Queue `arrrrny/zuraffa_commerce#1`–`#7`; verify `phorklift` automatically holds `#1` on upstream cross-repo `Depends on:` edges (`zuraffa#2478`, `zuraffa_codegen#868`, `zuraffa_ci#42`, etc.) and releases `#1` → `#2` → `#3` → `#4` → `#5` → `#6` → `#7` sequentially as PRs merge onto `master`.
