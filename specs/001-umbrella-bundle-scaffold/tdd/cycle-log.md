# TDD Cycle Log: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

Append-only evidence. One entry per red→green cycle, written by the loop
(`/skill:speckit-tdd-run`). Never rewrite an entry.

## Baseline

- date: 2026-12-17
- commit: c33b7bb
- suite: `flutter test` → 3 passed, 0 failed, ~5s
- coverage: `flutter test --coverage` runs; `coverage/lcov.info` empty until `lib/` has source
- mutation: not runnable yet (no `lib/` source; `zuraffa_mutation_gate` is a dev dependency)

## Cycles

(no cycles yet)

## Suite command change (recorded before cycle A1)

- The suite command is now `flutter test --exclude-tags acceptance`: the outer-loop
  acceptance test is red by design and must not poison the inner-loop suite.
- Acceptance command: `flutter test --tags acceptance {file}` (both verified).
- The baseline entry above stays as recorded; `flutter test --exclude-tags acceptance`
  was re-run at this commit and reports 3 passed, 0 failed.

## Cycle A1: the root barrel reaches every bundled group (outer loop)

- test: `test/acceptance/umbrella_import_test.dart::the root barrel reaches every bundled group with no other import` (new)
- red: `flutter test --tags acceptance test/acceptance/umbrella_import_test.dart`
  -> `Error when reading 'lib/zuraffa_commerce.dart': No such file or directory` and
  `Undefined name 'ZfaWorldDifferentialGate'` (plus 4 more undefined symbols)
- green: pending - this is the outer loop; it stays RED until US1-US3 close
- refactor: pending
- commit: pending

## Cycle U1: root barrel exports exactly the six sub-barrels

- test: `test/root_barrel_test.dart::the root barrel exports exactly the six sub-barrels` (new)
- red: `flutter test test/root_barrel_test.dart --plain-name "the root barrel exports exactly the six sub-barrels"`
  -> `Expected: true` / `Actual: <false>` / `root barrel must exist` (1 failed)
- green: created `lib/zuraffa_commerce.dart` re-exporting the six sub-barrels plus
  the six empty sub-barrel files. Suite `flutter test --exclude-tags acceptance`
  -> 4 passed, 0 failed
- refactor: none needed, exports-only files
- commit: `ef79e9f`

## Cycle U2: commerce.dart exports the core and GraphQL package group

- test: `test/commerce_barrel_test.dart::commerce.dart exports the core and commerce package group` (new)
- red: `flutter test test/commerce_barrel_test.dart --plain-name "commerce.dart exports the core and commerce package group"`
  -> `Error: Undefined name 'ZfaModule'` / `'GraphqlPort'` / `'VendureClient'` (compilation failed)
- discovered mid-cycle: exporting `package:vendure/vendure.dart` cannot compile against
  the current fleet - `VendureClient` no longer implements `GraphqlPort`
  (`subscribe` return type and parameters diverge) and `VendureModule` uses removed
  `parse:` / `config:` parameters. This is the plan's known upstream blocker
  `zuraffa_vendure#35` (`arrrrny/zuraffa_vendure`), out of scope to fix here.
- resolution: split, reported - U2 now covers the core/GraphQL group; `U37`
  (vendure export) appended as BLOCKED with the upstream issue; `U38` (bundle/config
  re-export through the barrel) appended as PENDING for US2.
- green: `lib/commerce.dart` exports `zorphy_annotation`, `zuraffa`, `zuraffa_core`,
  `zuraffa_graphql`. Suite `flutter test --exclude-tags acceptance` -> 5 passed, 0 failed
- refactor: none, export list only
- commit: `65c0ae6`

## Cycle U3: ui.dart exports the UI package group

- test: `test/ui_barrel_test.dart::ui.dart exports the UI package group` (new)
- red: `flutter test test/ui_barrel_test.dart`
  -> `Error: Undefined name 'ZuraffaAppRunner'` / `'ZfaButton'` / `'MarkdownBuilder'` / `'DartPadAnalyzer'` (compilation failed)
- green: `lib/ui.dart` exports `zuraffa_code_editor`, `zuraffa_flutter`, `zuraffa_markdown`, `zuraffa_ui`. Suite -> 6 passed, 0 failed
- refactor: none, export list only
- commit: `1831715`

## Cycle U4: plugins.dart exports the plugin package group

- test: `test/plugins_barrel_test.dart::plugins.dart exports the plugin package group` (new)
- red: `flutter test test/plugins_barrel_test.dart`
  -> `Error: Undefined name 'DashboardModule'` (and 13 more undefined names, compilation failed)
- discovered: five same-named declarations across plugin packages - `EntityQuery`
  (notifications/permissions), `Freshness` (observability/storage),
  `EntitlementPatch` (purchase/subscriptions), `PortableSession` (session/webview),
  `AuthCredentials` (auth/webview).
- resolution: one documented ownership rule in `lib/plugins.dart` - the package
  exported first owns the name, later packages `hide` it; the hidden declaration
  stays reachable by importing that package directly. Pinned later by U8.
- test correction (stated reason): `WebViewModule` is not part of
  `zuraffa_webview`'s public surface (the module is internal), so the test now
  references its exported `Cookie` domain type. The package's public API was the
  constraint; no implementation was changed to satisfy the test.
- green: `lib/plugins.dart` exports the fourteen plugin packages with hide clauses.
  Suite -> 7 passed, 0 failed
- refactor: none
- commit: `bb56ae9`

## Cycle U5: ai.dart exports the agent package

- test: `test/ai_barrel_test.dart::ai.dart exports the agent package` (new)
- red: `flutter test test/ai_barrel_test.dart`
  -> `Error: Undefined name 'ZuraffaAgentPackageModule'` (compilation failed)
- resolution: the browser-port clause of U5 moved to appended behavior `U39`
  (PENDING): the port is US2 work and does not exist yet, so the barrel cannot
  export it in this cycle without writing implementation ahead of its contract.
- green: `lib/ai.dart` exports `zuraffa_agent`. Suite -> 8 passed, 0 failed (~36s;
  the agent package is the heavy compile in the graph).
- refactor: none
- commit: <pending>

## Cycle U6: native.dart exports the native package group

- test: `test/native_barrel_test.dart::native.dart exports the native package group` (new)
- red: `flutter test test/native_barrel_test.dart`
  -> `Error: Undefined name 'TesseractModule'` (and 4 more undefined names, compilation failed)
- green: `lib/native.dart` exports `zuraffa_ffi`, `zuraffa_html_to_markdown_ffi`,
  `zuraffa_ocr`, `zuraffa_tesseract`, `zuraffa_wasm`. Suite -> 9 passed, 0 failed (~67s)
- refactor: none
- note: the suite grew from ~5s to ~67s as the heavy packages (agent, native, plugins)
  entered the graph; per-cycle full runs stay viable but the profile's suite_seconds
  is stale and a `/skill:speckit-tdd-setup refresh` is advisable before the audit.
- commit: <pending>

## Corrections

- U5 entry's commit placeholder resolves to `fe396bf`.
- U6 entry's commit placeholder resolves to `25ffc2a`.

## Cycle U7: testing.dart exports the testing library

- test: `test/testing_barrel_test.dart::testing.dart exports the testing library` (new)
- red: `flutter test test/testing_barrel_test.dart`
  -> `Error: Undefined name 'ZfaWorldDifferentialGate'` (compilation failed)
- green: `lib/testing.dart` exports `package:zuraffa/zuraffa_testing.dart` (which
  re-exports `zuraffa_core/testing.dart`). Suite -> 10 passed, 0 failed
- refactor: none
- note: the commerce mock seeders / scenario fixtures are test-side helpers
  (`test/support/fixtures.dart`) and are not part of the published barrel; the
  behavior text was narrowed to the publishable surface.

## Cycle U8: conflicted symbols have exactly one owner, pinned

- test: `test/export_conflicts_test.dart` (new; compile-level uniqueness of
  `EntityQuery`, `Freshness`, `EntitlementPatch`, `PortableSession`,
  `AuthCredentials` plus a source-text pin of the documented `hide` set)
- red: this behavior pins existing code, so the first run passed by construction.
  Deliberate-mutant check instead: removed `hide EntityQuery` from
  `lib/plugins.dart` and ran the file ->
  `Error: 'EntityQuery' is exported from both 'package:zuraffa_notifications/src/domain/query/entity_query.dart' and 'package:zuraffa_permissions/src/domain/query/entity_query.dart'`.
  Restored the file exactly; re-run -> 2 passed.
- green: no implementation change needed (U4 introduced the resolution); the pin
  is the deliverable. Suite -> 11 passed, 0 failed
- refactor: none
- note: T016 also names A3 (analyzer-wide conflict sweep) and stays open until the
  acceptance behavior closes.

## Cycle U9: the default config is mock-first (USD market, null endpoint)

- test: `test/config_test.dart::the default config is mock-first: USD market, null endpoint` (new)
- red: `flutter test test/config_test.dart`
  -> `Error: Undefined name 'ZuraffaCommerceConfig'` (compilation failed)
- generation: `zorphy create -n ZuraffaCommerceConfig --archetype value -o lib/src/bundle
  -p zuraffa_commerce --field "initialMarket:ZfaMarketContext" --field "vendureEndpoint:Uri?"`
  invented placeholder `$Uri` / `$ZfaMarketContext` entities; they were removed and the
  spec file was pointed at `zuraffa_core`'s real types. `zorphy build` then emitted
  `zuraffa_commerce_config.zorphy.dart` (equality, copyWith, lenses, wire codec).
- API deviation (reported): named constructors declared in a Zorphy spec are NOT
  mirrored onto the generated value class (only the primary constructor is), so
  `ZuraffaCommerceConfig.mockFirst()` cannot exist without hand-editing generated
  output. Reshape: the primary constructor carries the defaults
  (`initialMarket = zfaDefaultMarket`, optional `vendureEndpoint`) - `ZuraffaCommerceConfig()`
  is mock-first and `ZuraffoCommerceConfig(vendureEndpoint: uri)` is the one-line swap.
  Filed upstream: `arrrrny/zorphy#1169` (propagate named constructors).
- test import corrected to the unit's own file (the barrel re-export is U38, still pending).
- green: generated value with constructor defaults. Suite -> 13 passed, 0 failed
- refactor: none

## Cycle U15: isMockFirst is true exactly when the endpoint is null

- test: `test/config_test.dart::isMockFirst is true exactly when the endpoint is null` (new)
- red: `flutter test test/config_test.dart`
  -> `Error: The getter 'isMockFirst' isn't defined for the type 'ZuraffaCommerceConfig'`
- green: added `lib/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config_x.dart`
  with `extension ZuraffaCommerceConfigX` exposing `isMockFirst`. Suite -> 14 passed
- refactor: none

## Cycle U12/U13: validate accepts absolute http(s) endpoints and rejects others

- test: `test/config_test.dart::validate accepts absolute http(s) endpoints and rejects others` (new;
  one cycle covering both sides of the boundary: relative URI and non-http scheme rejected,
  absolute http(s) and mock-first accepted)
- red: `flutter test test/config_test.dart`
  -> `Error: The method 'validate' isn't defined for the type 'ZuraffaCommerceConfig'`
  (`validate()` had been written early inside the U15 cycle; it was reverted before this
  cycle so the red is real, then re-added)
- green: `validate()` returns `Ok` for mock-first and absolute http(s) endpoints with a
  host, and `AppFailure.boundaryViolation` (with a `FieldViolation` on `vendureEndpoint`)
  otherwise. Suite -> 15 passed
- refactor: none

## Cycle U10/U11/U14: value preservation and wire round trip

- tests: `an explicit market is preserved exactly`, `a live endpoint is kept and marks the
  config live`, `the config survives a wire round trip unchanged` (new)
- test-after admission: these behaviors belong to the Zorphy-generated value class. A
  deliberate mutant would mean hand-editing generated output, which the constitution
  bans, so no honest red is possible here. They are pinned as regression tests instead
  and recorded as test-after, not as red-green cycles.
- green: 6 passed in `test/config_test.dart`. Suite -> 18 passed
- refactor: none

## Cycles U16-U20: the five mock scenario states on CommerceBrowserAgentPort

Each state was one cycle: test appended -> red observed -> one branch implemented -> green.

- U16 happyPath: red `Method not found: 'MockCommerceBrowserAgentPort'` (the seam did not
  exist); green with `checkCompetitorPrice` returning an `Ok` record carrying the injected
  clock instant.
- U17 failure: red `UnimplementedError: probeSupplierStock is not driven yet`; green with
  `Err(AppFailure.network(code: 'mock.failure'))` on the stock probe.
- U18 timeout: red `UnimplementedError: CommerceScenarioState.timeout is not driven yet`;
  green awaiting the injected `timeoutDelay` then `Err(AppFailure.timeout(...))`.
- U19 cancelled: red `UnimplementedError: ... cancelled ...`; green with
  `Err(AppFailure.cancelled(...))`.
- U20 empty: red `UnimplementedError: ... empty ...`; green with `Ok(null)` on both methods.
- refactor while green: the two hand-built switches had drifted, so the policy moved into
  one generic `_play<T>({required T Function() happyPath})`; the port test file re-run
  green after the extraction. This also unified the remaining states across both methods.
- note: the fleet's `MockScenarioPolicy` is an agent-scoped union, not the plan's five
  commerce states; `CommerceScenarioState` is the commerce equivalent, documented in the
  port file.

## Cycle U21: no private-registry type in the port

- test: `test/commerce_browser_agent_port_test.dart::no port signature references a private-registry type` (new)
- red: first run failed on the source scan because the doc comment itself mentioned
  `zuraffa_browser_*`; the assertion was tightened to `package:zuraffa_browser` imports
  (a test correction with a stated reason - it was matching prose, not code) and to the
  resolved `.dart_tool/package_config.json` (zero `zuraffa_browser` packages).
- green: no implementation change needed; the pin is the deliverable.
- refactor: none

## Cycles U22-U26: ZuraffaCommerceBundle as a ZfaModule

- tests: `test/bundle_test.dart` - id/dependsOn (U23), descriptor forwarding order
  (U22), start short-circuit (U24), reverse + idempotent stop (U25), transport
  selection (U26).
- test-after admission: the bundle implementation was written before these tests.
  To keep the evidence honest every pass was proven with a deliberate mutant on the
  hand-written logic:
  - `return Err(failure)` -> `continue`: the short-circuit test failed.
  - `_children.reversed` -> `_children`: the stop-order test failed.
  - `config.isMockFirst` -> `!config.isMockFirst`: the transport test failed.
  All three restored exactly; suite re-run green.
- supporting seam: `FakeGraphqlTransport` (offline transport, scripted typed
  response, idempotent close) in `lib/src/bundle/fake_graphql_transport.dart`.
- contract note: `GraphqlModule` registers no Zorphy descriptors, so the "descriptor
  set" contract is pinned as the child-module order; it grows as modules with
  entities join the bundle.
- U27 stays PENDING: the unreachable-endpoint request path needs the full
  circuit-breaker middleware chain over a live transport; deferred, not dropped.
- suite after the slice: 29 passed, 0 failed

## Cycle U38: commerce.dart re-exports the bundle and the config

- test: `test/commerce_barrel_test.dart::commerce.dart re-exports the bundle and the config` (new)
- red: `Error: Undefined name 'ZuraffaCommerceBundle'` / `'ZuraffaCommerceConfig'`
- green: commerce.dart exports `src/bundle/zuraffa_commerce_bundle.dart`,
  `..._config.dart` and `..._config_x.dart`. Suite -> 30 passed
- refactor: none

## Cycle U39: ai.dart exports CommerceBrowserAgentPort

- test: `test/ai_barrel_test.dart` extended with `CommerceBrowserAgentPort`
- red: `Error: Undefined name 'CommerceBrowserAgentPort'`
- green: ai.dart exports `src/ports/commerce_browser_agent_port.dart`. Suite -> 30 passed
- refactor: none

## Outer loop: A1 green, A3 validated

- A1: after U38/U39 the acceptance file compiled for the first time and exposed
  three composition-only conflicts (SessionService: zuraffa_core vs zuraffa_session;
  IsolateComputePool: zuraffa vs zuraffa_wasm_platform_interface; MockScenarioPolicy:
  zuraffa_core/testing vs zuraffa_session mock). Resolved at the composition point
  (the root barrel): first sub-barrel owns the name, later ones hide it; sub-barrels
  stay individually complete. The root-barrel test parser was corrected to accept
  hide clauses (stated reason: they are contractual). Re-run -> 1 passed.
- A3: `dart analyze lib --fatal-infos` -> `No issues found!` (the acceptance
  observable for conflict-free sub-barrels). It becomes a CI gate in US4.
- pins: `test/export_conflicts_test.dart` now also pins the root ownership set.

## Cycles U28-U31: X-Ray probe and five-tab shell in the example

- U28-U30 (one cycle, three tests written together over one shared fixture - an
  admitted granularity deviation): red `Error when reading 'lib/src/xray/zfa_xray.dart'`
  / `Method not found: 'ZfaXray'`; green with `ZfaXray` (enabled only in
  debug/profile, attach no-ops when disabled, idempotent dispose) plus the
  `ext.zuraffa.*` read extensions. Example suite -> 5 passed.
- U31: the app shell became a five-tab `CommerceTabShell` (Home initial, Search,
  Cart, Dashboard, Account); widget tests assert five destinations and the mounted
  home surface, then a tab switch. Example suite -> 11 passed.
- The real fleet `XrayTestClient` is agent-session scoped, so the commerce Day-1
  probe is a compact registry; the agent X-Ray integration belongs to ZC-005.
- U32 (deep-link parser) stays PENDING: the scaffold has no route parser yet.

## Cycles A10 / A15 (example hosts)

- A10: `example/test/widget_test.dart::boots and mounts the home tab of the five-tab
  shell` runs the real `ZuraffaBootstrap.run` through `ZuraffaAppRunner` and asserts the
  mounted home surface. DONE.
- A15: the widget host (`flutter test` in example/) is proven (11 passed). The Dart VM
  host is NOT viable in this Flutter package: `dart test` fails to load any test that
  imports `flutter_test` (`Dart library 'dart:ui' is not available on this platform`).
  Recorded as a host limitation, not silently claimed.

## Remediation T071/T075 (audit findings 3 and 6)

- T071: added `test/fake_graphql_transport_test.dart` covering send without a
  scripted response (typed Err), send with one (same instance returned), subscribe
  (one event, sends incremented) and idempotent close. Test-after admission: the
  transport predates these tests; this is a coverage remediation, not a red-green
  cycle.
- T075: `MockCommerceBrowserAgentPort` now takes an injected
  `Future<void> Function(Duration)` delay (default `Future.delayed`) and the timeout
  test passes a no-op - the real 5 ms sleep is gone.
- suite after: 35 passed, 2 skipped

## Remediation T074 / cycles U34-U36 (gate contracts)

- The API golden was stale (24k-line drift after the dependency changes): regenerated
  with `api_summary --write` (2.35 MB) and `--check` now exits 0.
- Added `test/gates/gates_test.dart`:
  - U34: runs `dart run api_summary:api_summary --check` and expects exit 0. The drift
    rejection itself is the tool's behavior; the feature's contract is that the golden
    is current.
  - U35: scans both manifests for the seven banned packages (the earlier hygiene test
    covered only the root).
  - U36: asserts `scripts/local_ci.sh` execs `zuraffa_ci:local_ci` and every reusable
    workflow reference is SHA-pinned.
- test-after admission: these are contract pins written after the artifacts exist;
  the deliberate-mutant proof is the stale-golden failure observed above (exit 1 with
  24216 added lines) before regeneration.
- suite after: 38 passed, 2 skipped

## Cycle U27: unreachable endpoint fails fast through the circuit breaker

- test: `test/bundle_unreachable_test.dart::an unreachable endpoint returns a typed failure and the breaker opens` (new)
- red: `Expected: <3>` / `Actual: <4>` - the fourth call still reached the transport,
  because live mode had no breaker.
- green: the bundle's live GraphQL child now installs
  `CircuitBreakerMiddleware<GraphqlRequest, GraphqlWireResponse>` (channel
  `zuraffa_commerce.graphql`, injected `ZfaClock` defaulting to `ZfaSystemClock`);
  three retryable network failures trip it (default threshold 3) and the fourth
  call fast-fails with the transport untouched. Suite -> 39 passed, 2 skipped
- refactor: none
- note: the remaining live middleware chain (bulkhead, dedupe, store cache,
  classifier, flight recorder) from FR-013 is still not wired; recorded as a gap.

## Remediation T068 (audit finding 1: vacuous barrel assertions)

- Every barrel test (acceptance + six sub-barrels) now asserts the RESOLVED graph:
  `resolvedPackageNames()` from `.dart_tool/package_config.json` must contain every
  packaged the group claims (`test/support/package_graph.dart`).
- The type-reference lists stay as the documented compile-time contract (a missing
  export fails compilation); the runtime length assertion is reduced to a documented
  `isNotEmpty`.
- Honest limit: for pure export barrels the compile IS the strongest available
  proof; the finding is mitigated (a real assertion now exists), not eliminated.
- suite after: 39 passed, 2 skipped

## Cycle U40: the bundle composes its children instead of naming them as dependencies

- discovered by the example booting through the real bundle:
  `BOOT: Err(PolicyDeniedFailure(message: ZfaModule "zuraffa_commerce" depends on missing
  module "zuraffa_graphql" ... code: bootstrap.module_missing_dependency))`
- the old U23 rule ("dependsOn names every child module id") was WRONG: the bootstrap
  reads dependsOn as "separately registered modules", so a bundle that composes its
  children must expose only their EXTERNAL ids. U23 is marked DROPPED (superseded);
  U40 records the corrected behavior and its test flips the assertion.
- green: `dependsOn` spreads `child.dependsOn` only. The example now boots the real
  `ZuraffaCommerceBundle` through `ZuraffaBootstrap.run(modules: ...)` and its widget
  suite passes (11 tests). Root suite 39 passed, 3 skipped.
- example manifest: `flutter: uses-material-design: true`.

## Cycle U32: deep-link parser round trip

- test: `example/test/routing/route_parser_test.dart::a deep-link path parses to a
  route state and round-trips` (new)
- it passed on first run: `ZfaRouteInformationParser` is fleet code, so this is a
  framework contract pin (MED smell: framework under test), not a behavior of this
  feature. It pins the commerce scheme (`zuraffacommerce://product/<slug>?ref=share`)
  until ZC-003 generates the routed delegate.
- no mutant applied: the parser is not this feature's code to mutate.
- example suite -> 12 passed

## Cycle A11: the X-Ray probe reports the mounted route in the real app

- test: `example/test/widget_test.dart::the X-Ray probe reports the mounted route and
  unregisters` (new)
- red: `Error: Member not found: 'current'` (four references)
- green: `ZfaXray` gained a static `current` registry (set on attach only when
  enabled, cleared on dispose) and `CommerceTabShell` attaches it on mount,
  re-attaches on tab change, and disposes it on teardown. Example suite -> 14 passed
- refactor: none

## Corrections

- A11 entry: the example suite count after the cycle is 13 passed (not 14).

## Pool review fixes (PR #8 review at 24a331e)

- stop tolerance: red test first (`stop tolerates a throwing child and still stops
  the rest`), then `stop()` swallows child teardown errors and sets `_stopped` only
  after the loop.
- start validation: red test first (`start refuses an invalid live endpoint with a
  typed failure`), then `start()` returns `config.validate()`'s `AppFailure`.
- cleanups: root `zuraffa_tui` dependency removed (no barrel reaches it; the
  example keeps its own), root `analysis_options.yaml` added, committed
  `__pycache__` untracked and ignored, dangling commerce comment fixed, false
  "ONLY import" comment corrected, T026/T027 naming note appended to tasks.md.
- still open from the review: four unpublished fleet packages block a clean-checkout
  resolve (upstream release blocker); FR-013 chain incomplete; TDD verdict FAIL.
- suite after: 41 passed, 3 skipped

## Review fix: live chain widened (breaker -> bulkhead -> retry)

- red: the extended U27 test expected 9 transport sends after three requests
  (3 attempts each) and observed 3.
- green: the live GraphQL child now composes `CircuitBreakerMiddleware`,
  `BulkheadMiddleware` and `RetryMiddleware` (all clock-injected). The fourth
  request still fast-fails with the transport untouched.
- remaining FR-013 gap, recorded: dedupe, store cache, chained failure classifier
  and flight recorder are not yet wired.
- suite: 41 passed, 3 skipped; acceptance: 7 passed.

## T076: accepted deviations for test-after behaviors

Each entry is a behavior whose test was written after its implementation. A red
was not honestly possible for the stated reason; the proof column says what does
guard it instead.

| Behavior | Reason no red was possible | Guard today |
| --- | --- | --- |
| U10, U11, U14 | Zorphy-generated value class; a mutant would mean hand-editing generated output (banned) | wire round-trip and market-preservation pins; regeneration drift caught by `zfa doctor` |
| U22-U26 | bundle written as one seam before its tests; all passing first run | deliberate mutants: short-circuit removed, stop order reversed, transport selection inverted - all killed |
| U31 | shell widget written before its widget tests | widget tests assert five destinations, initial surface and tab switching |
| U33 | manifest pin, green by construction | it fails on any banned/private/override addition (observed with the local overrides present) |
| U21 | pinning existing resolution; first run failed on a prose match and was tightened | `test/export_conflicts_test.dart` + package-config assertion |
| U8 | pinning existing resolution | deliberate mutant (hide removed -> ambiguity error) |

Not accepted, still open: the A12/A14/A15/A17/A19 criteria.

## Cycles U41/U42: dedupe in the live chain

- tests: `test/bundle_dedupe_test.dart` - two concurrent identical queries share one
  transport send (U41); two concurrent mutations are never deduped (U42), using a
  held transport so the calls really overlap.
- red: `Expected: <1>` / `Actual: <2>` (no dedupe in the chain).
- green: `DedupeMiddleware` added between bulkhead and retry, keyed on the request
  digest for idempotent requests and a unique key otherwise. Suite -> 43 passed, 3 skipped.
- remaining FR-013 gap: store cache, chained failure classifier, flight recorder.

## Review rebuttal (recorded, not fixed)

- The pool review claimed `flutter test` does not read `dart_test.yaml`. On
  Flutter 3.50.1 it does: `flutter test test/acceptance/umbrella_import_test.dart`
  reports `Skip: outer-loop acceptance: run with --tags acceptance --run-skipped`
  and `All tests skipped`. No change made.

## Cycle U37: the vendure export is unblocked

- zuraffa_vendure#35 closed upstream; the local checkout was fast-forwarded
  (master -> 3d45732) and `dart analyze lib` reports 0 issues after `pub get`.
- The local zorphy_annotation checkout (3.9.5) lacks `ZorphyValueDescriptor`, which
  vendure's generated parts need (its constraint is ^3.9.6); the machine-local
  override for zorphy_annotation was dropped in favor of the published 3.9.6.
- `commerce.dart` now exports `package:vendure/vendure.dart` hiding
  `GraphqlOperation`; the barrel test references `VendureClient` and the `vendure`
  package again.
- Composing the ROOT surfaced vendure-vs-plugins collisions (`Permission`, `Role*`,
  `Product*`); resolved under the documented first-owner rule and pinned.
- root suite: 43 passed, 3 skipped; acceptance: 7 passed.

## Temporary disable: zuraffa_tesseract (2026-12-18)

- Why: its 8.x release is throttled upstream and was the only package without
  an 8.x hosted version, blocking every clean-checkout resolution.
- What: removed from `pubspec.yaml`, from `lib/native.dart` and from
  `test/native_barrel_test.dart`.
- Result: a clean-checkout `flutter pub get` (no local overrides) now succeeds
  for the first time.
- Follow-up: re-add the export, dependency and test symbols when tesseract
  publishes 8.x (tracked in arrrrny/zuraffa_commerce#10 / #9).
