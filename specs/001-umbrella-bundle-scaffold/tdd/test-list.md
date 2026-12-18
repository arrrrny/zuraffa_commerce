---
feature: 001-umbrella-bundle-scaffold
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 19
planned_at: c33b7bb
updated_at: c33b7bb
suite_baseline: green
---

# Test List: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

## Outer loop: acceptance behaviors

One per acceptance scenario in `spec.md` (`USn.m` = user story n, scenario m).
Criterion ids are referenced as `US1.1` … `US4.4`.

| id  | behavior                                                                                              | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| A1  | Importing the root barrel makes every bundled group reachable with no other import                     | US1.1, FR-001..007 | example | DONE | `test/acceptance/umbrella_import_test.dart::the root barrel reaches every bundled group with no other import` |
| A2  | Importing only `commerce.dart` compiles a commerce-only file without UI/plugin/AI/native imports        | US1.2, FR-002 | example | DONE | `test/acceptance/commerce_only_import_test.dart::a commerce-only file compiles with the commerce sub-barrel alone` |
| A3  | The six sub-barrels analyze with no conflicting re-exports and overlaps are pinned                     | US1.3, FR-008 | example | DONE | `dart analyze lib --fatal-infos` -> No issues found |
| A4  | The published manifest contains zero private-registry dependencies and zero overrides                   | US1.4, FR-026 | example | DONE | `test/manifest_hygiene_test.dart` |
| A5  | Default bundle registers every descriptor/port and starts with zero network access                     | US2.1, FR-011, FR-012 | example | DONE | `test/acceptance/bundle_swap_test.dart::A5: the default bundle starts mock-first with zero network` |
| A6  | An explicit market is carried into the bundle unchanged                                               | US2.2, FR-009 | example | DONE | `test/acceptance/bundle_swap_test.dart::A6: an explicit market is carried into the bundle unchanged` |
| A7  | A live endpoint swaps only the GraphQL transport; every other registration is identical                | US2.3, FR-013 | example | DONE | `test/acceptance/bundle_swap_test.dart::A7: a live endpoint swaps only the GraphQL transport` |
| A8  | An unreachable live endpoint yields a typed `AppFailure`, never an uncaught exception                  | US2.4, FR-013 | example | DONE | `test/acceptance/bundle_swap_test.dart::A8: an unreachable endpoint answers a typed failure` |
| A9  | The browser port resolves with no private package and honors all five scenario states                  | US2.5, FR-014 | example | DONE | `test/acceptance/bundle_swap_test.dart::A9: the browser port honors all five scenario states` |
| A10 | The example app boots through the bootstrap and mounts the initial tab                                  | US3.1, FR-015 | example | DONE | `example/test/widget_test.dart::boots and mounts the home tab of the five-tab shell` |
| A11 | In debug/profile the X-Ray probe reports route, UI tree and store snapshot                              | US3.2, FR-018 | example | DONE | `example/test/widget_test.dart::the X-Ray probe reports the mounted route and unregisters` |
| A12 | A release build retains zero X-Ray extensions or inspector state (`ZFA020`)                              | US3.3, FR-020 | example | PENDING | |
| A13 | The example dependency graph contains none of the seven banned packages                                 | US3.4, FR-016 | example | DONE | `test/gates/gates_test.dart::root and example manifests contain no banned package` |
| A14 | The example's domain/application layers are generated-only (`zfa doctor`/`audit` clean)                  | US3.5, FR-017 | example | PENDING | |
| A15 | The Day-1 smoke suite passes on both the VM host and the widget host                                    | US3.6, FR-019 | example | PENDING | |
| A16 | A public-surface change without a golden regeneration fails the API check                               | US4.1, FR-021 | example | DONE | `test/gates/gates_test.dart::the API golden matches the public surface` (drift failures observed twice in practice) |
| A17 | The local CI script passes every gate on a clean checkout                                              | US4.2, FR-030 | example | PENDING | |
| A18 | CI executes the SHA-pinned reusable Flutter/app and mutation workflows                                  | US4.3, FR-023 | example | DONE | `test/gates/gates_test.dart::CI is SHA-pinned and local CI wires the fleet gate` |
| A19 | Pre-commit/pre-push hooks enforce the same gates as CI                                                 | US4.4, FR-022 | example | PENDING | |

## Inner loop: unit behaviors

### `lib/zuraffa_commerce.dart` and sub-barrels

| id  | behavior                                                                     | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U1  | The root barrel exports exactly the six sub-barrels and nothing else          | A1, FR-001 | example | DONE | `test/root_barrel_test.dart::the root barrel exports exactly the six sub-barrels` |
| U2  | `commerce.dart` exports the core and GraphQL package group                    | A2, FR-002 | example | DONE | `test/commerce_barrel_test.dart::commerce.dart exports the core and commerce package group` |
| U3  | `ui.dart` exports the four UI packages                                         | A1, FR-003 | example | DONE | `test/ui_barrel_test.dart::ui.dart exports the UI package group` |
| U4  | `plugins.dart` exports the fourteen plugin packages                           | A1, FR-004 | example | DONE | `test/plugins_barrel_test.dart::plugins.dart exports the plugin package group` |
| U5  | `ai.dart` exports the agent package                                            | A1, FR-005 | example | DONE | `test/ai_barrel_test.dart::ai.dart exports the agent package` |
| U6  | `native.dart` exports the five native packages                                | A1, FR-006 | example | DONE | `test/native_barrel_test.dart::native.dart exports the native package group` |
| U7  | `testing.dart` exports the testing library                                     | A1, FR-007 | example | DONE | `test/testing_barrel_test.dart::testing.dart exports the testing library` |
| U8  | Every duplicated symbol has exactly one owning sub-barrel, pinned             | A3, FR-008 | example | DONE | `test/export_conflicts_test.dart` |
| U37 | `commerce.dart` exports vendure package symbols                               | A2, FR-002 | example | DONE | `test/commerce_barrel_test.dart::commerce.dart exports the core and commerce package group` |
| U38 | `commerce.dart` re-exports `ZuraffaCommerceBundle` and `ZuraffaCommerceConfig` | A2, FR-002 | example | DONE | `test/commerce_barrel_test.dart::commerce.dart re-exports the bundle and the config` |
| U39 | `ai.dart` exports `CommerceBrowserAgentPort`                                   | A1, FR-005 | example | DONE | `test/ai_barrel_test.dart::ai.dart exports the agent package` |

### `lib/src/bundle/zuraffa_commerce_config.dart` (Zorphy-generated)

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U9  | The default constructor is mock-first: USD market, null endpoint           | A5, FR-009 | example | DONE | `test/config_test.dart::the default config is mock-first: USD market, null endpoint` |
| U10 | `mockFirst(initialMarket: x)` preserves `x` exactly                        | A6, FR-009 | example | DONE | `test/config_test.dart::an explicit market is preserved exactly` |
| U11 | `liveVendure()` keeps an absolute https endpoint and marks itself live     | A7, FR-010 | example | DONE | `test/config_test.dart::a live endpoint is kept and marks the config live` |
| U12 | `liveVendure()` rejects a relative URI with a typed failure                | A7, FR-010 | example | DONE | `test/config_test.dart::validate accepts absolute http(s) endpoints and rejects others` |
| U13 | `liveVendure()` rejects a non-http(s) scheme with a typed failure          | A7, FR-010 | example | DONE | `test/config_test.dart::validate accepts absolute http(s) endpoints and rejects others` |
| U14 | Config survives a Zorphy wire encode/decode round trip unchanged          | A6, FR-009 | example | DONE | `test/config_test.dart::the config survives a wire round trip unchanged` |
| U15 | `isMockFirst` is true exactly when the endpoint is null (both sides)       | A5, A7, FR-010 | example | DONE | `test/config_test.dart::isMockFirst is true exactly when the endpoint is null` |

### `lib/src/ports/commerce_browser_agent_port.dart`

| id  | behavior                                                                       | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U16 | `checkCompetitorPrice` returns `Ok` with a price on `happyPath`                  | A9, FR-014 | example | DONE | `test/commerce_browser_agent_port_test.dart::checkCompetitorPrice returns a price on happyPath` |
| U17 | `probeSupplierStock` returns the specific `AppFailure` on `failure`             | A9, FR-014 | example | DONE | `test/commerce_browser_agent_port_test.dart::probeSupplierStock returns the specific AppFailure on failure` |
| U18 | `timeout` resolves to a timeout failure within the bounded budget               | A9, FR-014 | example | DONE | `test/commerce_browser_agent_port_test.dart::timeout resolves to a timeout failure within the bounded budget` |
| U19 | `cancelled` resolves to a cancelled failure                                     | A9, FR-014 | example | DONE | `test/commerce_browser_agent_port_test.dart::cancelled resolves to a cancelled failure` |
| U20 | `empty` yields an empty result instead of throwing                              | A9, FR-014 | example | DONE | `test/commerce_browser_agent_port_test.dart::empty yields an empty result instead of throwing` |
| U21 | No port signature references a private-registry type                            | A9, FR-014 | example | DONE | `test/commerce_browser_agent_port_test.dart::no port signature references a private-registry type` |

### `lib/src/bundle/zuraffa_commerce_bundle.dart`

| id  | behavior                                                                       | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U22 | The registered descriptor set equals the contract list                          | A5, FR-011 | example | DONE | `test/bundle_test.dart::registerDescriptors forwards to every child in start order` |
| U23 | `id` is `zuraffa_commerce` and `dependsOn` names every child module id           | A5, FR-011 | example | DROPPED | superseded by U40: the bootstrap refused the child id as a missing module |
| U40 | The bundle's `dependsOn` exposes no aggregated child id (external deps only) | A5, FR-011 | example | DONE | `test/bundle_test.dart::the bundle id and dependency set name its children` |
| U24 | `start` short-circuits on the first child failure with that `AppFailure`         | A8, FR-013 | example | DONE | `test/bundle_test.dart::start short-circuits on the first child failure` |
| U25 | `stop` runs in reverse order and is idempotent                                  | A5, FR-011 | example | DONE | `test/bundle_test.dart::stop runs in reverse order and is idempotent` |
| U26 | Live config swaps only the GraphQL child; all other child ids are identical     | A7, FR-013 | example | DONE | `test/bundle_test.dart::the live config swaps only the GraphQL transport` |
| U27 | A request to an unreachable endpoint crosses the circuit breaker and returns `Err` | A8, FR-013 | example | DONE | `test/bundle_unreachable_test.dart::an unreachable endpoint returns a typed failure and the breaker opens` |
| U41 | Two concurrent identical idempotent queries share one transport send          | A5, FR-013 | example | DONE | `test/bundle_dedupe_test.dart::two concurrent identical queries share one transport send` |
| U42 | Two concurrent mutations are never deduped                                    | A5, FR-013 | example | DONE | `test/bundle_dedupe_test.dart::two concurrent mutations are never deduped` |

### `example/lib/src/xray/zfa_xray.dart`

| id  | behavior                                                                  | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U28 | The probe is unregistered before boot and in release mode                 | A12, FR-020 | example | DONE | `example/test/xray/probe_registry_test.dart::release mode registers nothing (ZFA020)` |
| U29 | After composition in debug the probe exposes query, tree and navigate     | A11, FR-018 | example | DONE | `example/test/xray/probe_registry_test.dart::debug mode exposes route, tree and store after composition` |
| U30 | Disposing the app unregisters every probe extension                       | A11, FR-018 | example | DONE | `example/test/xray/probe_registry_test.dart::dispose unregisters every extension` |

### `example/lib/src/routing/`

| id  | behavior                                                              | traces | kind    | state   | test |
| --- | --------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U31 | The initial location is the home tab and the shell mounts five tabs   | A10, FR-015 | example | DONE | `example/test/widget_test.dart::boots and mounts the home tab of the five-tab shell` |
| U32 | A deep-link path parses to a route state and round-trips through the parser | A10, FR-015 | example | DONE | `example/test/routing/route_parser_test.dart::a deep-link path parses to a route state and round-trips` |

### Gates and tooling

| id  | behavior                                                                 | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------ | ------ | ------- | ------- | ---- |
| U33 | The published manifest declares no overrides, no private host, no banned package | A4, FR-026 | example | DONE | `test/manifest_hygiene_test.dart` |
| U34 | The API golden check fails when the public surface drifts                  | A16, FR-021 | example | DONE | `test/gates/gates_test.dart::the API golden matches the public surface` |
| U35 | Root and example manifests contain none of the banned packages           | A13, FR-016 | example | DONE | `test/gates/gates_test.dart::root and example manifests contain no banned package` |
| U36 | `scripts/local_ci.sh` exists, is executable and wires every gate          | A17, FR-030 | example | DONE | `test/gates/gates_test.dart::CI is SHA-pinned and local CI wires the fleet gate` |

## Invariants and edge cases still to place

- Barrel conflict resolution must remain stable across fleet version bumps (no silent flip when two packages converge on a name).
- A bundled package that cannot resolve must fail the build loudly, never drop an export silently.
- `MockScenarioPolicy.empty` must not crash the example's initial mount.
- Headless hosts must not require a desktop window for any test to pass.

## Out of scope

- Real Vendure network integration (live endpoint contract tests belong to ZC-002/ZC-007).
- Full storefront/PDP/checkout UX (ZC-002/ZC-003).
- AI agent turns, OCR, WASM, TUI content (ZC-005).
- Full X-Ray journey matrix and 6-plane proofs (ZC-006).
- `pub.dev` publishing (ZC-007).

## Verification commands (from the stack profile)

```bash
# single test
flutter test {file} --plain-name "{name}"
# one file
flutter test {file}
# whole suite
flutter test
# coverage
flutter test --coverage
```

Mutation is not yet runnable (no `lib/` source); it is recorded in the profile as
`null` until the first source file lands.
