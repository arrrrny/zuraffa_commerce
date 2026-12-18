# Public API Contract: `zuraffa_commerce` (ZC-001)

This is a library feature: the public surface **is** the product. The contract below is enforced by `api.txt` plus barrel tests.

## Root barrel

`package:zuraffa_commerce/zuraffa_commerce.dart` re-exports exactly:

```dart
export 'commerce.dart';
export 'ui.dart';
export 'plugins.dart';
export 'ai.dart';
export 'native.dart';
export 'testing.dart';
```

Invariants:

1. No symbol is exported by the root barrel outside these six sub-barrels.
2. No sub-barrel exports a symbol that resolves to two conflicting declarations; intentional overlaps use explicit `show`/`hide` and are pinned by a test.

## Sub-barrel groups

| Sub-barrel | Group | Package set |
| :--- | :--- | :--- |
| `commerce.dart` | core & commerce | `zorphy_annotation`, `zuraffa_core`, `zuraffa`, `zuraffa_graphql`, `zuraffa_vendure`; plus `ZuraffaCommerceBundle`, `ZuraffaCommerceConfig` |
| `ui.dart` | UI | `zuraffa_flutter`, `zuraffa_ui`, `zuraffa_markdown`, `zuraffa_code_editor` |
| `plugins.dart` | plugins | auth, session, purchase, subscriptions, storage, minio, permissions, notifications, messaging, file_picker, intents, webview, observability, dashboard |
| `ai.dart` | AI | `zuraffa_agent`, `CommerceBrowserAgentPort` |
| `native.dart` | native | `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`, `zuraffa_wasm`, `zuraffa_ocr`, `zuraffa_tesseract` |
| `testing.dart` | testing | `zuraffa_testing` + mock seeders, `MockScenarioPolicy` fixtures, X-Ray commerce assertions |

## `ZuraffaCommerceConfig`

```dart
ZuraffaCommerceConfig.mockFirst({ZfaMarketContext initialMarket});
ZuraffaCommerceConfig.liveVendure({required Uri vendureEndpoint, ZfaMarketContext initialMarket});
```

- `mockFirst` performs no network access.
- `liveVendure` validates the endpoint (absolute http/https + host) and fails typed otherwise.
- Value equality and wire codec come from Zorphy generation.

## `ZuraffaCommerceBundle`

```dart
final class ZuraffaCommerceBundle extends ZfaModule {
  ZuraffaCommerceBundle({required ZuraffaCommerceConfig config});
}
```

- `id == 'zuraffa_commerce'`.
- Registers every bundled descriptor/port; mock-first by default.
- Live mode replaces only the GraphQL transport (HTTP + circuit breaker, bulkhead, dedupe, cache, classifier, flight recorder).
- `start` returns `Result<void, AppFailure>`; the first child failure short-circuits.

## `CommerceBrowserAgentPort`

```dart
abstract interface class CommerceBrowserAgentPort {
  Future<Result<CompetitorPrice, AppFailure>> checkCompetitorPrice(Uri productUrl);
  Future<Result<SupplierStock, AppFailure>> probeSupplierStock({required String sku});
}
```

- Pure Dart; no private-registry types in any signature.
- All outcomes typed: no thrown exceptions across the boundary.

## Example app contract

- Boots via `ZuraffaAppRunner` + `ZfaMarketScope` + generated `ZfaRouterDelegate`; five-tab shell (Home, Search, Cart, Dashboard, Account).
- Zero banned packages in the resolved graph.
- X-Ray probe present in debug/profile, absent in release (`ZFA020`).
- Day-1 smoke: `ZuraffaBootstrap` started, initial tab mounted, asserted through `XrayTestClient`.
