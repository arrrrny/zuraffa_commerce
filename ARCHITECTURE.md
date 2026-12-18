# Architecture

`zuraffa_commerce` is a fat umbrella over the Zuraffa v8 fleet plus a rich Shopify-like example. This document explains how the pieces fit; the README is the usage guide.

## The package

```text
lib/
├── zuraffa_commerce.dart   # root barrel: everything + the pinned hide list
├── commerce.dart          # core, GraphQL, Vendure, the bundle + config
├── ui.dart                # flutter, ui, markdown, code editor
├── plugins.dart           # auth, session, purchase, subscriptions, storage,
│                          # minio, permissions, notifications, messaging,
│                          # file picker, intents, webview, observability, dashboard
├── ai.dart                # zuraffa_agent + the commerce browser-agent port
├── native.dart            # ffi, html-to-markdown, wasm, ocr, tesseract
└── testing.dart           # the fleet testing surfaces + commerce fixtures
```

### One owner per name

The fleet exports many identical names from different packages. The root barrel resolves every collision exactly once with the **first sub-barrel owns the name** rule: the earlier sub-barrel exports the symbol and each later one `hide`s it. The ownership set is pinned by `test/export_conflicts_test.dart`, so a fleet update that introduces a new collision fails the suite instead of silently changing which type an import gets.

Consumers that want a narrower surface import the sub-barrel (`ui.dart`) instead of the root, which also keeps them out of the hide list's way.

## The bundle

`ZuraffaCommerceBundle` is a `ZfaModule`: it registers every module of the stack and is started by `ZuraffaBootstrap`.

```text
ZuraffaCommerceConfig          # @ZorphyValue: mock-first by default
  vendureEndpoint: Uri?        # the one-line live swap
  market: ZfaMarketContext     # country/currency/locale/RTL

ZuraffaCommerceBundle(config:)
  └─ GraphQL child
       ├─ mock: FakeGraphqlTransport   (offline, deterministic)
       └─ live: HttpGraphqlTransport(endpoint)
            └─ dedupe -> circuit breaker -> bulkhead -> retry
```

The transport is the *only* registration the endpoint changes - every other registration is identical in both modes (`test/bundle_test.dart` pins that the live config swaps only the transport).

Configuration is injected, never located: there is no service locator; the bundle and the example's composition pass their dependencies through constructors (`ZfaScope` for compiled scopes).

## Ports

Every external capability is behind a port so the example runs mock-first:

| Port | Live adapter | Mock |
| --- | --- | --- |
| `GraphqlTransport` | `HttpGraphqlTransport` | `FakeGraphqlTransport` |
| `CommerceBrowserAgentPort` | `zuraffa_browser_agent` (when public) | `MockCommerceBrowserAgentPort` (5 states) |
| `MediaBucketPort` | `MinioClient` | `InMemoryMediaBucket` |
| `OcrEnginePort` | `zuraffa_tesseract` | fixture engine |
| `RuleSandboxPort` | `zuraffa_wasm` | scripted sandbox |
| `PermissionRequestPort` | `zuraffa_permissions` platform impl | scripted dialogs |
| `StudioPort` | the fleet SDUI model (when it lands) | scripted validation |

A port returns `Result<T, AppFailure>`; a raw exception never crosses a boundary.

## The example app

```text
example/
├── bin/commerce_tui.dart          # the console over the same composition
└── lib/src/
    ├── domain/                    # zorphy-generated archetypes + intents
    ├── data/                      # generated data sources over ZfaStoreAdapter
    ├── application/               # services over the generated domain
    ├── infrastructure/            # the port adapters above
    ├── presentation/              # Flutter surfaces
    ├── routing/                   # Navigator 2.0 guards
    └── xray/                      # the debug-only probe
```

- The domain is generated (`zorphy create` + `zorphy build`); use cases and data sources come from `zfa make`. No entity or use case is hand-written.
- The X-Ray probe is debug/profile-only: in release it registers nothing and tree-shaking removes it (`ZFA020`).
- Tests double the ports, never the subject: `test/support/` holds the shared fakes.

## Mock-first, live when configured

Every flow is deterministic and offline by default. Switching a capability to live is one configuration line, and the swap is validated (`example/test/acceptance/vendure_swap_acceptance_test.dart`): the configured endpoint really receives requests, an unreachable one fails typed, and the mock stays deterministic.

## Known fleet gaps

Every upstream misfire with its workaround and follow-up trigger is recorded in `docs/fleet-misfires.md` (M1-M18). Nothing is worked around silently: each entry names the package, the workaround in place, and when to remove it.
