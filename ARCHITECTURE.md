# Architecture — zuraffa_commerce

`zuraffa_commerce` is the fat umbrella bundle for the Zuraffa v8 ecosystem: one
dependency and one import for commerce, UI, plugins, AI, native and testing
surfaces, plus `ZuraffaCommerceBundle`, a single `ZfaModule` that wires the whole
commerce stack mock-first with a one-line live-Vendure swap. This page is the
architecture reference; the quickstart is in `README.md` and the showcase app in
`example/`.

## 1. Package topology

- The root barrel `lib/zuraffa_commerce.dart` re-exports the six sub-barrels
  below; cross-package name collisions are resolved once at the root — the first
  sub-barrel exported owns a name and later ones `hide` it
  (`test/export_conflicts_test.dart` pins the set).

| Barrel | Exports (fleet packages / surfaces) | Notes |
| --- | --- | --- |
| `commerce.dart` | `vendure` (hides `GraphqlOperation`), `zorphy_annotation`, `zuraffa_core`, `zuraffa_graphql`, plus the commerce bundle/config (`zuraffa_commerce_bundle.dart`, `zuraffa_commerce_config.dart`, `zuraffa_commerce_config_x.dart`) | commerce core + bundle + config |
| `ui.dart` | `zuraffa_code_editor`, `zuraffa_flutter`, `zuraffa_markdown`, `zuraffa_ui` | UI layer |
| `plugins.dart` | `zuraffa_auth`, `zuraffa_dashboard`, `zuraffa_file_picker`, `zuraffa_intents`, `zuraffa_messaging`, `zuraffa_webview`, `zuraffa_minio`, `zuraffa_notifications`, `zuraffa_observability`, `zuraffa_permissions`, `zuraffa_purchase`, `zuraffa_session`, `zuraffa_storage`, `zuraffa_subscriptions` | 14 plugins |
| `ai.dart` | `zuraffa_agent`, `CommerceBrowserAgentPort` (`src/ports/commerce_browser_agent_port.dart`) | AI + the browser-agent port seam |
| `native.dart` | `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_ocr`, `zuraffa_tesseract`, `zuraffa_wasm` (hides `ChannelInvoke`) | FFI / OCR / WASM / native |
| `testing.dart` | `zuraffa_core/testing`, `zuraffa_graphql/testing`, `MockVendureCommerce`, `MockCommerceBrowserAgentPort`, `FakeGraphQLPort` (hides `MockScenarioPolicy` from the agent testing barrel) | mock fixtures / testing surface |

## 2. The commerce bundle & config

`ZuraffaCommerceConfig` is a Zorphy-generated value archetype
(`$ZuraffaCommerceConfig` in `zuraffa_commerce_config.zorphy.dart`, with derived
rules in `ZuraffaCommerceConfigX`):

- `initialMarket` — `ZfaMarketContext` (default `zfaDefaultMarket`: en-US / US /
  USD / America/New_York, LTR).
- `vendureEndpoint` — `Uri?`; `null` means mock-first (no network).
- Derived: `isMockFirst` (= `vendureEndpoint == null`) and `validate()` — mock-first
  is always valid; a live endpoint must be an absolute `http`/`https` URI with a
  host, else `Err(AppFailure.boundaryViolation)` carrying a
  `FieldViolation(path: 'vendureEndpoint')`.

`ZuraffaCommerceBundle` (`lib/src/bundle/zuraffa_commerce_bundle.dart`) extends
`ZfaModule` and is the one-call wiring:

- Factory:
  `ZuraffaCommerceBundle(config:, {graphqlTransport, children, clock, auth, session, purchase, subscriptions, storage, permissions, notifications, messaging, filePicker, sessionStoreDir, sessionSecrets, objectStorage})`.
- Default composition (start order): `SessionModule → SubscriptionsModule →
  PurchaseModule → AuthModule → PermissionsModule → NotificationsModule →
  StorageModule → MessagingModule → FilePickerModule → GraphqlModule`, with an
  injectable `ObjectStoragePort` seam (`zuraffa_minio` client / `zuraffa_storage`
  port) and per-module injections. An explicit `children` list replaces the whole
  default composition.
- Transport: mock-first → offline `FakeGraphqlTransport` with no interceptors;
  live (`vendureEndpoint` set) → `HttpGraphqlTransport` behind the wire pipeline
  `zuraffa_core` exposes — `CircuitBreakerMiddleware`, `BulkheadMiddleware`,
  `DedupeMiddleware` (idempotent requests only; unique keys for non-idempotent
  ones) and `RetryMiddleware`.
- Lifecycle: `start(ZfaContext)` validates the config then starts children in order
  (fail-closed); `stop()` is idempotent, stops children in reverse, and deletes the
  owned temp session root (0700, `systemTemp`) unless one was supplied/injected.
  `id == 'zuraffa_commerce'`; `dependsOn` exposes only external ids.

Setup and the one-line live swap (full detail in `README.md`):

```dart
// Mock-first: fully offline, deterministic, no endpoint needed.
final bundle = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());

// The one-line live swap: every registration stays identical.
final live = ZuraffaCommerceBundle(
  config: ZuraffaCommerceConfig(
    vendureEndpoint: Uri.parse('https://your-vendure.example/shop-api'),
  ),
);
```

## 3. Mock-first ports & fixtures

Every commerce flow runs offline/deterministically on `FakeGraphQLPort`,
`MockScenarioPolicy`, and `MockPiProvider` cassettes, swappable to a live Vendure
endpoint via the config above. The testing surface (`testing.dart`) exports
`FakeGraphQLPort`, `MockVendureCommerce`, `MockCommerceBrowserAgentPort` and the
fleet testing barrels; private browser packages (`zuraffa_browser_core` /
`zuraffa_browser_agent`) stay abstracted behind `CommerceBrowserAgentPort` until
published on pub.dev. `ZfaMarketContext` / `ZfaMoney` cover the 176-country matrix.

## 4. The showcase app (`example/`)

A Shopify-like app (five tabs: Home, Search, Cart, Dashboard, Account) exercising
the bundled packages across the seven-market matrix and five scenario states.
Details, headless verification, the TUI companion, and the barrel × requirement
audit (REQ-01..10) are in `example/README.md`. The example is a separate Flutter
package (`zuraffa_commerce_example`, `publish_to: none`) depending on
`zuraffa_commerce` via path.

## 5. X-Ray E2E

`example/lib/src/xray/` implements the 100% X-Ray E2E harness:

- `XrayTestClient` drives probes over an `XrayProbeTransport`.
- `XrayInProcessTransport` — headless: calls the app's probe functions directly in
  the `dart test` isolate.
- `XrayVmServiceTransport` — live: calls the generated `ext.zuraffa.*` VM-service
  extensions on a running app (`vmServiceConnectUri` from `flutter run`), with
  `kZfaXrayExtensionPrefix = 'ext.zuraffa.'`.
- `zfa_xray/` holds the bindings, JSON dispatch, poll/open-stream, registrar and
  state; the `UiNode` tree/diff and `ext.zuraffa.agent.*` complete the surface.
  Tests: `example/test/xray/`.

## 6. Companion TUI

`example/bin/commerce_tui.dart` (with `tui_composition_flutter.dart` /
`tui_composition_vm.dart`) is the CLI/TUI companion — e.g. `orders`,
`flags toggle <flag>`, `queues`, and `--help` (usage, exit 64). Covered by
`example/test/bin/commerce_tui_test.dart` and `example/test/console/`.

## 7. Quality gates — 100% TDD, coverage & mutation

- **100% TDD**: every behavior has a red-green-refactor cycle recorded under
  `specs/<n>/tdd/cycle-log.md`; `zfa tdd verify` audits the pairing (mirrored test
  paths, single-line RED evidence, commit order).
- **100% coverage**: `zci coverage` at a 100% floor, ratcheted in
  `example/coverage-floor.txt` (currently 100) and enforced by
  `scripts/check_coverage.sh`.
- **100% mutation**: `zuraffa_mutation_gate` (`--auto-scope --auto-workspace`) with
  a 100% kill floor, scoped by `mutation-scope.xml` (repo + example).
- **Public surface**: `api.txt` goldens; `dart analyze --fatal-infos`; `dart format`.
- **Registry / publish gates**: `dart pub publish --dry-run`,
  `zci publish-check --package zuraffa_commerce@<version>`, and
  `zci manifest-check --profile app` — zero warnings, zero path overrides, zero
  private-registry leakage (recorded in `release-checklist.jsonl`).
- **CI**: SHA-pinned reusable workflows in `.github/workflows/`; `./scripts/local_ci.sh`
  runs the same gate locally.

## 8. Publish & registry layout

- Root `pubspec.yaml` is the published package `zuraffa_commerce` (version
  `8.0.0-dev.72`, `publish_to` pub.dev) with hosted constraints only — no
  `dependency_overrides`, no `pub.zuzu.dev` leakage, no path overrides in the
  published manifest. `example/pubspec.yaml` is `publish_to: none`.
- The current version is published on pub.dev and tagged `v8.0.0-dev.72`.
- `doc/fleet-misfires.md` records upstream fixes and temporary workarounds
  (renamed from `docs/` to `doc/` for the pub package-layout convention).
  `IMPLEMENTATION_PLAN.md`, `specs/`, and `release-checklist.jsonl` (the recorded
  gate results) accompany the repo.
