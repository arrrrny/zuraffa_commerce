# Data Model: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

## ZuraffaCommerceConfig (Zorphy value object)

| Field | Type | Required | Default | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `initialMarket` | `ZfaMarketContext` | yes | `ZfaMarketContext.usUsd()` | Locale + currency + country for the whole session. |
| `vendureEndpoint` | `Uri?` | no | `null` | `null` ⇒ mock-first (`FakeGraphQLPort`); non-null ⇒ live (`HttpGraphQLPort` + resilience chain). |

**Derived**

- `isMockFirst` ⇒ `vendureEndpoint == null`.
- `mode` ⇒ `CommerceTransportMode.mock | .live`.

**Constructors**

- `ZuraffaCommerceConfig.mockFirst({ZfaMarketContext initialMarket = usUsd})`
- `ZuraffaCommerceConfig.liveVendure({required Uri vendureEndpoint, ZfaMarketContext initialMarket = usUsd})`

**Validation**

- `vendureEndpoint` must be absolute `http`/`https` with a host; otherwise construction fails with a typed `AppFailure` (no half-configured bundle).
- `initialMarket` is immutable; market switches go through `ZfaMarketScope`, not config mutation.

## ZuraffaCommerceBundle (ZfaModule)

| Member | Contract |
| :--- | :--- |
| `id` | `'zuraffa_commerce'` |
| `dependsOn` | ids of the aggregated fleet modules, in start order |
| `registerDescriptors(ZfaTypeRegistry)` | forwards to all children in order |
| `configure(ZfaBootstrapBuilder)` | forwards to all children; selects the GraphQL child by config |
| `start(ZfaContext)` | sequential start; first failure short-circuits as `Result.err(AppFailure)` |
| `stop()` | reverse order, idempotent |

Children (grouped): core/commerce (`zuraffa_core`, `zuraffa`, `zuraffa_graphql`, `zuraffa_vendure`), UI (`zuraffa_flutter`, `zuraffa_ui`, `zuraffa_markdown`, `zuraffa_code_editor`), plugins (auth, session, purchase, subscriptions, storage, minio, permissions, notifications, messaging, file_picker, intents, webview, observability, dashboard), AI (`zuraffa_agent`), native (ffi, html_to_markdown_ffi, wasm, ocr, tesseract).

## CommerceBrowserAgentPort

```dart
abstract interface class CommerceBrowserAgentPort {
  Future<Result<CompetitorPrice, AppFailure>> checkCompetitorPrice(Uri productUrl);
  Future<Result<SupplierStock, AppFailure>> probeSupplierStock({required String sku});
}
```

| Type | Fields |
| :--- | :--- |
| `CompetitorPrice` | `Uri productUrl`, `ZfaMoney price`, `String? currencyCode`, `DateTime observedAt` |
| `SupplierStock` | `String sku`, `int available`, `bool backordered`, `DateTime observedAt` |

**Contract rules**: pure Dart; no private package types anywhere in the signature; every method returns a typed `Result`; mock adapter honors all five `MockScenarioPolicy` states (`happyPath`, `empty`, `failure`, `timeout`, `cancelled`).

## X-Ray probe (example, debug/profile only)

| Extension | Assertion Surface |
| :--- | :--- |
| `ext.zuraffa.query` | store entity snapshot by type/id |
| `ext.zuraffa.dispatch` | intent dispatch + result |
| `ext.zuraffa.tree` | `UiNode` tree of the mounted screen |
| `ext.zuraffa.diff` | tree diff by `contractId` |
| `ext.zuraffa.navigate` | route stack / guard redirect state |

**State transitions**: `unregistered` (release / before boot) → `registered` (debug/profile after composition) → `disposed` (app teardown). Release-mode audit requires the probe to stay `unregistered`.

## Relationships

```text
ZuraffaCommerceConfig ──parameterizes──▶ ZuraffaCommerceBundle ──provides──▶ AppComposition
        │                                       │
        └──vendureEndpoint?──▶ GraphQL child    └──exposes──▶ ZfaScope / X-Ray probe
CommerceBrowserAgentPort ◀──implemented by── example mock adapter (scenario-driven)
```
