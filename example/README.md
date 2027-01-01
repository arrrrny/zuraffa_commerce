# zuraffa_commerce_example

The Shopify-like showcase app for `zuraffa_commerce`: it exercises the umbrella's barrels, the `ZuraffaCommerceBundle`, and the generated commerce domain.

## Setup and run

```bash
cd example
flutter pub get
flutter run -d macos
```

All generated Zorphy/Zuraffa sources are checked in; no codegen step is required to run the example.

## Headless verification

```bash
cd example
flutter test --concurrency=2 test/example_verification_test.dart
flutter test --concurrency=2 test/console/console_cli_test.dart
flutter test --concurrency=2
```

`test/example_verification_test.dart` walks `REQ-01` through `REQ-10`, prints
`[PASS] REQ-XX: <title>` for each one, and ends with `ALL CHECKS PASSED`.

## Companion TUI CLI

```bash
cd example
dart run bin/commerce_tui.dart orders
dart run bin/commerce_tui.dart flags toggle checkout_v2
dart run bin/commerce_tui.dart queues
dart run bin/commerce_tui.dart --help   # prints usage, exits 64
```

## Workflow: live Vendure swap, X-Ray E2E, and 100% TDD/coverage/mutation

**Live Vendure swap (one line)** — the bundle is mock-first by default; setting the
endpoint swaps only the GraphQL transport and leaves every registration identical:

```dart
final live = ZuraffaCommerceBundle(
  config: ZuraffaCommerceConfig(
    vendureEndpoint: Uri.parse('https://your-vendure.example/shop-api'),
  ),
);
```

**X-Ray E2E** — `XrayTestClient` drives probes over `XrayInProcessTransport`
(headless) or `XrayVmServiceTransport` (live, generated `ext.zuraffa.*` VM-service
extensions), with the `UiNode` tree/diff and `ext.zuraffa.agent.*`; see
`example/lib/src/xray/` and `example/test/xray/`.

**100% TDD / coverage / mutation** — red-green-refactor cycles are recorded under
`specs/<n>/tdd/cycle-log.md` and audited by `zfa tdd verify`; coverage is held at
a 100% floor (`example/coverage-floor.txt`, enforced by `scripts/check_coverage.sh`);
the mutation gate (`zuraffa_mutation_gate`, 100% kill floor) is scoped by
`mutation-scope.xml`.

**Registry / publish gates** (zero warnings / overrides / leakage):

```bash
dart pub publish --dry-run
zci publish-check --package "zuraffa_commerce@$(sed -n 's/^version: //p' pubspec.yaml | tr -d '\r')"
zci manifest-check --profile app
```

## What the five tabs do

| Tab | Surface |
| --- | --- |
| Home | Catalog over the seeded seven-market catalog; the scenario selector drives its five states |
| Search | Live title filtering |
| Cart | `CartLine` list with exact minor-unit totals; WAL-backed checkout with retry/cancel |
| Dashboard | Scenario selector, stock nudger, agent tool-call inspector, feature-flag toggles with the breaker/connectivity banner and WAL/outbox counters, and the merchant gallery uploader |
| Account | Sign-in/out, Shopper ↔ Store Admin profile switch, camera-permission scan, gift card, Zuraffa Plus, and the seven-market selector (currency + RTL flag) through `ZfaMarketScope` |

Tapping a product opens its detail screen: every variant with a market-formatted price and a stock badge; out-of-stock variants are listed but not addable.

The app bar carries two surfaces: the notification center (shipment and back-in-stock alerts; a tap routes to the order or product once, a dismiss marks read) and buyer ↔ support chat.

## Identity, storage and ops demo (ZC-004)

- Guest-cart merge on sign-in is journaled in `CartMergeRecord`; a repeat sign-in is a no-op.
- Profiles are isolated `ZfaStore` namespaces (`shopper`, `admin`); switching emits exactly one change event and admin operations under `shopper` fail with a typed authorization failure.
- Media flows through the mock-first `MediaBucketPort` (gallery upload, return-claim photos, invoice download).
- Permissions, notifications, messaging and CSV import run against production-shaped ports with in-memory adapters.
- The dashboard snapshot, feature-flag kill switches, version gate, breaker/connectivity banner and WAL/outbox counters come from live services; diagnostic export is PII-redacted.

## Barrel × requirement audit

| REQ | Public surface | Headless assertion |
| --- | --- | --- |
| REQ-01 | `zuraffa_commerce.dart` — all 6 sub-barrels, 31 external re-exports, pinned `hide` clauses | One umbrella import compiles; conflict winners (`Tag`, `Redirect`, `IsolateComputePool`) match the root contract |
| REQ-02 | `commerce.dart` — `ZuraffaCommerceBundle`, `ZuraffaCommerceConfig`, `ZuraffaCommerceConfigX`, `zfaDefaultMarket` | Mock-first default validates; live `http(s)` swap validates; invalid URIs return `Err(AppFailure.boundaryViolation)`; `fromWire` round-trips and rejects malformed endpoints; `bundle.stop()` cleans its store |
| REQ-03 | `commerce.dart` — `zuraffa_core`, `zorphy_annotation`, `zuraffa_graphql`, `vendure` (hiding `GraphqlOperation`) | Offline loopback `HttpGraphqlTransport` request succeeds; `vendure-api-key`/`vendure-token` headers are sent without `Authorization` |
| REQ-04 | `ui.dart` — `zuraffa_flutter`, `zuraffa_ui`, `zuraffa_markdown`, `zuraffa_code_editor` | `ZuraffaApp` renders `ZfaCard`, `MarkdownBody`, `CodeField`, and `ZfaScope` headlessly with zero collisions |
| REQ-05 | `plugins.dart` — 14 plugin packages plus pinned conflict owners | All 14 plugin surfaces resolve; `EntityQuery`, `Freshness`, `EntitlementPatch`, `PortableSession`, `AuthCredentials`, and `Redirect` resolve to the documented owners |
| REQ-06 | `ai.dart` — `zuraffa_agent`, `CommerceScenarioState`, `CompetitorPrice`, `SupplierStock`, `CommerceBrowserAgentPort` | `MockCommerceBrowserAgentPort` covers every scenario state; `SupplierStock` is constructed/read; private browser packages stay out of manifests |
| REQ-07 | `native.dart` — `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_ocr`, `zuraffa_tesseract`, `zuraffa_wasm` | All 5 native/WASM/OCR barrels resolve headlessly and `IsolateComputePool` remains unambiguous |
| REQ-08 | `testing.dart` — `FakeGraphQLPort`, `MockVendureCommerce`, `MockCommerceBrowserAgentPort`, `zuraffa_*` testing barrels | Every `MockScenarioPolicy` drives deterministic catalog/channel results; `MockVendureCommerce` swaps policies offline with no credentials |
| REQ-09 | `example/` showcase — 7-market RTL/currency matrix, cart merge, tenant isolation, X-Ray, acceptance flows | Coverage floor stays `100`; `AE`/`IL` flip RTL; all 7 markets format exact minor units; merge journals once and repeats are no-ops; release X-Ray stays disabled; debug X-Ray attaches/queries/disposes |
| REQ-10 | `example/bin/commerce_tui.dart`, `example/pubspec.yaml`, `pubspec.yaml` | TUI CLI returns 64 on `--help`, 0 on `queues`/`flags toggle`, and both manifests contain zero banned/private/override entries |

## Resolved gaps

- **[#145](https://github.com/arrrrny/zuraffa_commerce/issues/145) — umbrella DI export conflict:** resolved by the aligned `8.0.0-dev.70` fleet train, where `zuraffa_flutter` re-exports `zuraffa_core`'s DI declarations and `zuraffa_notifications`/`zuraffa_permissions` re-export core's canonical `EntityQuery`. The `zuraffa_core` dev.68 pin and `.workarounds/umbrella-di-dev68` record are gone; the example resolves and passes all 10 requirements on dev.70.
