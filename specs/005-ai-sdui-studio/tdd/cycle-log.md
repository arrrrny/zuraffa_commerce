# Cycle Log: ZC-005 AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console

Append only. Newest last. Every entry's `red` block is the evidence that the test
existed and failed before the implementation.

## Baseline

- suite: `flutter test` -> 42 passed, 4 skipped (root); latest full example run 174 passed
- commit: `1389d66`
- recorded: cycle 0, before any change

## Cycle 1: U11-U15 tool approval state machine (slice)

- test: `example/test/application/agent/approval_test.dart` (new, 5 tests)
- red: `flutter test test/application/agent/approval_test.dart` -> `+0 -5`, every test threw `UnimplementedError` from the stubs
- green: `ToolApprovalService` records proposals, executes an approved call at most once after a stock re-check, fails it typed when stock is gone, leaves the cart untouched on rejection, and records every transition in the transcript; `+5: All tests passed!`
- refactor: none
- deviation: slice cycle (five behaviors, one red run)
- note: this is the approval gate over the generated `ToolCall` entity - the pi-backed agent loop that produces proposals is a later cycle

## Cycle 2: U21-U25 scan service (slice)

- test: `example/test/application/scanning/scan_service_test.dart` (new, 5 tests)
- red: first run failed to load (record field named `result` while the test read `scan`); after the fix, `+0 -5` with every test throwing `UnimplementedError`
- green: `ScanService.scan` extracts through the `OcrEnginePort`, parses the receipt total to minor units, the gift-card code and the barcode SKU, resolves a known SKU through the injected catalog lookup, and wraps an engine failure as a typed failure naming the scan kind; `+5: All tests passed!`
- refactor: none
- deviation: slice cycle (five behaviors, one valid red after one invalid compile red)
- note: the clock is injected (`clock`), the OCR engine is the port (native tesseract is the demo engine)

## Cycle 3: U30-U33 promo/VAT engine (slice)

- test: `example/test/application/pricing/promo_engine_test.dart` (new, 4 tests)
- red: `flutter test test/application/pricing/promo_engine_test.dart` -> `+0 -4`, all threw `UnimplementedError`
- green: `PromoEngine.evaluate` computes tier discounts and region VAT itself (`vatBasisPoints` table) and runs `wasm:` scripts through `RuleSandboxPort` under a `Duration` bound; a hanging sandbox is a typed timeout, a refusing one keeps its typed failure; `+4: All tests passed!`
- refactor: none
- deviation: slice cycle (four behaviors, one red run)
- note: the native WASM runtime stays behind the port (platform packages); the engine's arithmetic and timeout wrapper are the tested behavior

## Cycle 4: U39-U41 console commands (slice)

- test: `example/test/application/console/console_commands_test.dart` (new, 3 tests)
- red: first run failed to load (`Order` collided with vendure's `Order`; hidden from the commerce import); then `+0 -3` with `UnimplementedError`
- green: `ConsoleCommands` lists `"<orderId> <amountMinor> <currency>"` per stored order, toggles a flag through the shared service, and reports queue depths from the stores with a typed failure on error; `+3: All tests passed!`
- refactor: none
- deviation: slice cycle (three behaviors, one valid red after one invalid compile red)

## Cycle 5: U42-U43 browser price match (slice)

- test: `example/test/infrastructure/browser/price_match_test.dart` (new, 2 tests)
- red: `+0 -2` (stub threw `UnimplementedError`)
- green: `PriceMatchService.competitorPrice` reads through the ZC-001 `CommerceBrowserAgentPort`, returns the observed price, maps a missing observation to a typed `notFound`, and forwards agent failures; `+2: All tests passed!`
- refactor: none
- deviation: slice cycle (two behaviors, one red run)
- note: reuses the existing five-state commerce mock - no new browser surface

## Cycle 6: U34-U36 studio validation and node diff (slice)

- test: `example/test/application/studio/studio_service_test.dart` (new, 3 tests)
- red: two invalid compile reds (port shape, then leftover constructor args); the valid red was `+0 -3` with `UnimplementedError`
- green: `StudioService.edit` validates through `StudioPort`, stores the tree on success, keeps the last valid tree and the failure path on error; `diff` compares each node's own scalar fields by stable id so a child edit never implicates its parent; `+3: All tests passed!`
- refactor: none
- deviation: slice cycle (three behaviors, one valid red)
- note: the fleet SDUI document model is absent (M14); the port is the seam, and the diff is a generic id-keyed JSON algorithm, not a private document model

## Cycle 7: U26-U29 supplier HTML import (slice)

- test: `example/test/application/importers/supplier_import_service_test.dart` (new, 4 tests)
- red: `+0 -4` with `UnimplementedError`
- green: `SupplierImportService.import` converts through `MarkdownConversionPort` (the package's own pure-Dart mock in tests), strips script blocks, runs that sanitizer through `ZfaComputePool.run`, and stores a `SupplierDocument`; a corrupt-boundary scenario keeps its typed failure; `+4: All tests passed!`
- refactor: none
- deviation: slice cycle (four behaviors, one valid red)
- note: the native FFI backend is the live port; the tested core is the orchestration, sanitizer and typed failure path

## Cycle 8: U8-U9 agent governance (slice)

- test: `example/test/application/agent/agent_governance_test.dart` (new, 2 tests)
- red: `+0 -2` (`UnimplementedError`)
- green: `AgentGovernance.chargeCost` refuses the call when spent + cost exceeds the cap (typed `policyDenied`, code `agent.cost_cap`), and `scrub` redacts emails, bearer tokens and `sk-` keys while restoring SKU/order tokens; `+2: All tests passed!`
- refactor: none
- deviation: slice cycle (two behaviors, one red run)
- note: U10 (market context reaches the request) stays open until the pi-backed gateway lands

## Cycle 9: U37-U38 studio recompute and persistence (slice)

- test: `example/test/application/studio/studio_service_test.dart` (2 new tests in the existing file)
- red: one compile red (missing `PromoEngine` import), then `+3 -2` with U37/U38 failing
- green: `edit` recomputes the preview total through the injected `PromoEngine` when a rule snippet changes and persists the draft through the optional `ZfaStoreAdapter<StudioDraft>`; `load` reads it back after a restart; `+5: All tests passed!`
- refactor: none
- deviation: slice cycle (two behaviors, one valid red)

## Cycle 10: U16-U20 copywriter and inspector (slice)

- test: `example/test/application/agent/copywriter_inspector_test.dart` (new, 5 tests)
- red: `+0 -5` (`UnimplementedError`)
- green: `CopywriterService.draft` renders a deterministic promo naming every selected product and writes nothing; `AgentInspector.entries` lists each tool call as `toolName state arguments -> outcome`; `+5: All tests passed!`
- refactor: none
- deviation: slice cycle (five behaviors, one red run)
- note: the cassette-backed LLM is not involved in these pure services; the pi loop remains for the gateway cycle

## Cycle 11: U1-U4 seam failure helpers (slice)

- test: `example/test/application/failures_test.dart` (4 tests added to the existing file)
- red: `+4 -4` - the four new tests failed on `UnimplementedError` while the four 004 tests stayed green
- green: `agentFailed`, `sandboxTimeout`, `studioInvalid` and `scanFailed` map onto `unexpected`/`timeout`/`boundaryViolation` with the cassette/tool, rule, path and scan kind in the message; `+8: All tests passed!`
- refactor: none
- deviation: slice cycle (four behaviors, one red run)

## Slice: console CLI entry point (T044, A19-A21)

- code: `example/bin/commerce_tui.dart` - `runCli` dispatches `orders`,
  `flags toggle <flag>` and `queues` over `ConsoleCommands` and maps typed
  failures to exit code 2 (usage 64); `main` wires the demo composition.
- test: `example/test/console/console_cli_test.dart` (new, 4 tests) drives the
  real entry point, closing A19-A21.
- result: `+4: All tests passed!`
- test-after waiver: the CLI is thin dispatch over the already-tested command
  layer; the assertions are exact (printed lines, exit codes, shared flag map).

## Blocked: U5-U7, U10 (pi-backed agent gateway)

The in-process agent rig needs `Agent`, `AgentTool` and `turnLoop` from `pi`, and the
mock provider plus X-Ray client from `zuraffa_agent/testing.dart`. The umbrella now
re-exports the agent testing surface (`lib/testing.dart`), but pi's loop types are
still not part of any exported barrel, so the example cannot name them without a
transitive import (banned by the dependency lint) or a fleet-side export change.

- Follow-up: add the pi loop surface to `zuraffa_agent`'s public exports (or a
  `zuraffa_agent/testing.dart` re-export), then resume U5-U7 and U10.
- Meanwhile the approval semantics those behaviors feed are already covered by
  U11-U15 over the generated `ToolCall` entity.

## Slice: capabilities acceptance (A8-A16, A18, A22-A23)

- test: `example/test/acceptance/capabilities_acceptance_test.dart` (new, 5 tests over the composed services)
- result: `+5: All tests passed!` after fixing three import gaps (mock port from `testing.dart`, `CommerceScenarioState` from `ai.dart`, `MockScenarioPolicy` hidden from the agent testing export)
- A17 stays PENDING: the invalid-edit journey is only pinned at unit level (U35)
- A1-A4 and A5-A7 remain: A1-A4 need the blocked pi gateway; A5-A7 need a composed copywriter journey
- test-after waiver: the services existed before this acceptance file; assertions are exact values

## Slice: copywriter and studio acceptance (A5-A7, A17)

- test: `example/test/acceptance/agent_copywriter_acceptance_test.dart` (new, 2 tests)
- result: `+2: All tests passed!`
- A5-A7: the draft names both products, two runs are identical, and the catalog keeps its one row (nothing published)
- A17: after a valid edit, an invalid one keeps the last valid tree and reports the offending path
- test-after waiver: services existed first; assertions are exact

## Correction: U5-U7, U10 are not blocked

The earlier block note was wrong: `zuraffa_agent.dart` re-exports `package:pi/pi.dart`
(line 165), so `Agent`, `AgentTool` and `turnLoop` are reachable through the
umbrella's `ai.dart`. The pi-loop types were searchable as `class Agent` in
zuraffa_agent's own sources and I missed the re-export. The behaviors are back to
PENDING and the umbrella testing-surface export stays as a genuine improvement.

## Cycle 12: U5 agent gateway determinism (slice)

- code: `example/lib/src/infrastructure/agent/agent_gateway.dart` - wraps `AgentIsolateWorker` + `AgentIsolateHost.spawn` (in-process spawner by default), exposes `start`/`ask`/`close` as typed results.
- test: `example/test/infrastructure/agent/agent_gateway_test.dart` - U5 compares the X-Ray session counters of two identical runs: `+1` passed.
- red: re-derived 2026-12-19 by reverting the in-process spawner (the worker entry is not started), then `flutter test --run-skipped example/test/infrastructure/agent/agent_gateway_test.dart --plain-name "U5 the same prompt on the same cassette yields the same turn"`
  -> `+0 -1` TimeoutException after 0:00:30 - with no worker turn there is no session for the counters to read. A counters-differ red is not reachable from gateway code: determinism comes from the cassette and the pi loop, which the gateway only drives.
- green: U5 `the same prompt on the same cassette yields the same turn`.
- drops (recorded on the test list with reasons):
  - U6: a failing provider policy is absorbed by the loop into the session record; `ask` returns normally, so no transport failure is observable at the gateway boundary.
  - U7: approval is ToolApprovalService's job (U11-U15).
  - U10: the gateway does not construct prompts; market context rides `ZfaMarketScope`.
- note: the earlier block on pi's types was wrong - `zuraffa_agent.dart` re-exports `package:pi/pi.dart`.

## Slice: concierge acceptance (A1-A3)

- code: `example/lib/src/application/agent/concierge_service.dart` - `search` filters by query word, price ceiling (inclusive) and stock; `proposeAdd` goes through `ToolApprovalService`.
- test: `example/test/acceptance/concierge_acceptance_test.dart` (new, 3 tests)
- red: `+0 -3` (`UnimplementedError`)
- green: `+3: All tests passed!`
- A4 stays PENDING: the inspector's acceptance surface is not wired to the app yet (unit U16-U17 cover it).

## Slice: inspector surface (A4)

- code: the Dashboard tab now lists `AgentInspector.entries()` from a seeded tool-call store, so the inspector is visible in the running app.
- test: `example/test/acceptance/identity_acceptance_test.dart` gained the A4 widget test; the file reports `+5: All tests passed!`.
- test-after waiver: the surface existed before the test; the assertion is exact text.

## Red re-derivation for the 24 test-after behaviors (2026-12-19)

PR #18 recorded a test-after waiver for U5 and A1-A23 (#25); a waiver is not a red
phase. Each entry below re-derives one behavior's red by reverting that behavior in
the working tree, running the behavior's own test, capturing the failure, and
restoring the tree with `git checkout --` (the final `git status --porcelain lib` is
empty). Where the original test did not detect the behavior (A1), the test was
strengthened first and the stronger assertion ships on this branch.
A re-derived red proves the test detects the behavior's absence now; it does not
rewrite the history of the original slice.

## Cycle 13: A1 the concierge proposes only in-stock matches under the limit (red re-derivation)

- test: `example/test/acceptance/concierge_acceptance_test.dart::A1 the concierge proposes only in-stock matches under the limit`
- revert: `ConciergeService.search` stock filter `stockOf(sku) > 0` -> `>= 0`; the test gained a second assertion at a price that admits every trail product (it did not detect the filter before)
- red: `flutter test --run-skipped ... --plain-name "A1 ..."` -> `+0 -1`
  -> Expected: ['s1', 's2'] Actual: ['s1', 's2', 's3'] (the out-of-stock s3 is proposed)
- restored: the filter is back and the test passes

## Cycle 14: A2 an approved proposal adds exactly that product once (red re-derivation)

- test: `example/test/acceptance/concierge_acceptance_test.dart::A2 an approved proposal adds exactly that product once`
- revert: `ToolApprovalService.approve` executes the cart add twice
- red: `+0 -1` Expected: ['s1'] Actual: ['s1', 's1']
- restored: one add; the test passes

## Cycle 15: A3 a rejected proposal leaves the cart unchanged and is recorded (red re-derivation)

- test: `example/test/acceptance/concierge_acceptance_test.dart::A3 a rejected proposal leaves the cart unchanged and is recorded`
- revert: `ToolApprovalService.reject` no longer records the rejection in the transcript
- red: `+0 -1` Expected: contains 'rejected' Actual: 'proposed cart.add {"sku":"s1"}'
- restored: the transcript line is back; the test passes

## Cycle 16: A4 the inspector lists tool calls with input and outcome (red re-derivation)

- test: `example/test/acceptance/identity_acceptance_test.dart::A4 the inspector lists tool calls on the dashboard`
- revert: `AgentInspector.entries` drops the outcome from each line
- red: `+0 -1` Found 0 widgets with text containing added: [] (the dashboard no longer shows the outcome)
- restored: the outcome is back; the test passes

## Cycle 17: A5 the copywriter draft mentions both products (red re-derivation)

- test: `example/test/acceptance/agent_copywriter_acceptance_test.dart::A5-A7 the copywriter drafts deterministically and publishes nothing`
- revert: `CopywriterService.draft` names only the first selected product (`.take(1)`)
- red: `+0 -1` Expected: contains 'City Walker' Actual: 'Meet Trail Runner - new from Acme. Shop the shoes collection today.'
- restored: both products are named; the test passes

## Cycle 18: A6 two runs on the same cassette are identical (red re-derivation)

- test: `example/test/acceptance/agent_copywriter_acceptance_test.dart::A5-A7 the copywriter drafts deterministically and publishes nothing`
- revert: `CopywriterService.draft` embeds a timestamp in the draft
- red: `+0 -1` Expected: '... today. 1797669599211313' Actual: '... today. 1797669599212553'
- restored: the draft is deterministic again; the test passes

## Cycle 19: A7 an unpublished draft leaves the catalog unchanged (red re-derivation)

- test: `example/test/acceptance/agent_copywriter_acceptance_test.dart::A5-A7 the copywriter drafts deterministically and publishes nothing`
- red: the A5-A7 test fails under the A5/A6 reverts: `+0 -1` Expected: contains 'City Walker' / Expected '...11313' Actual '...12553'; the same test carries A7's catalog assertion (`hasLength(1)`)
- note: A7 asserts an absence `CopywriterService` cannot violate by construction (it holds no catalog reference), so no A7-specific revert exists; the shared-test red is recorded rather than a fabricated one

## Cycle 20: A8 a receipt scan shows the total (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A8-A10 scanning routes a receipt, a barcode and an unreadable image`
- revert: `ScanService._parseTotalMinor` returns null
- red: `+0 -1` Expected: <12999> Actual: <null>
- restored: the total parses; the test passes

## Cycle 21: A9 a barcode scan opens the matching product (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A8-A10 scanning routes a receipt, a barcode and an unreadable image`
- revert: `ScanService.scan` stops resolving the SKU through the catalog lookup
- red: `+0 -1` Expected: 'Trail Runner' Actual: <null>
- restored: the lookup is back; the test passes

## Cycle 22: A10 an unreadable scan is a typed failure (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A8-A10 scanning routes a receipt, a barcode and an unreadable image`
- revert: `ScanService.scan` returns an Ok scan on an engine failure instead of the typed Err
- red: `+0 -1` Expected: <Instance of 'AppFailure'> Actual: <null>
- restored: the typed failure is back; the test passes

## Cycle 23: A11 HTML import keeps the table text and drops scripts (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A11-A12 HTML import keeps the table, drops scripts and types errors`
- revert: the Markdown sanitizer returns the empty string
- red: `+0 -1` Expected: contains 'Size 42' Actual: ''
- restored: the sanitizer runs; the test passes

## Cycle 24: A12 a malformed document is a typed failure (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A11-A12 HTML import keeps the table, drops scripts and types errors`
- revert: `SupplierImportService.import` maps a converter Err to an Ok document
- red: `+0 -1` Expected: <Instance of 'AppFailure'> Actual: <null>
- restored: the Err propagates; the test passes

## Cycle 25: A13 a tier-discount rule returns the discounted total (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A13-A15 promo rules compute discounts and bound a spinning rule`
- revert: `PromoEngine.evaluate` drops the `~/ 100` normalization of the tier discount
- red: `+0 -1` Expected: <9000> Actual: <-90000>
- restored: the normalized discount is back; the test passes

## Cycle 26: A14 a regional VAT rule matches the region's rate (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A13-A15 promo rules compute discounts and bound a spinning rule`
- revert: the DE VAT rate is zeroed (`'DE': 1900` -> `'DE': 0`)
- red: `+0 -1` Expected: <1900> Actual: <0>
- restored: the rate table is back; the test passes

## Cycle 27: A15 a non-terminating rule is stopped at the bound (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A13-A15 promo rules compute discounts and bound a spinning rule`
- revert: the timeout path returns an Ok value instead of the typed timeout (`.timeout(timeout, onTimeout: () => const Ok<int, AppFailure>(0))`)
- red: `+0 -1` Expected: <Instance of 'AppFailure'> Actual: <null>
- restored: the typed timeout is back; the test passes

## Cycle 28: A16 editing one node validates and previews the change (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A16-A18 studio previews a valid edit, keeps the last tree on invalid, and recomputes a rule`
- revert: `StudioService.edit` no longer stores the computed preview total
- red: `+0 -1` Expected: <9000> Actual: <null>
- restored: the preview total is stored; the test passes

## Cycle 29: A17 an invalid document reports the path and keeps the last valid tree (red re-derivation)

- test: `example/test/acceptance/agent_copywriter_acceptance_test.dart::A17 an invalid studio edit reports the path and keeps the last tree`
- revert: the invalid edit drops `lastValidTreeJson`
- red: `+0 -1` Expected: '{"id":"root","children":[{"id":"n1","text":"A"}]}' Actual: <null>
- restored: the last valid tree is kept; the test passes

## Cycle 30: A18 a rule snippet edit recomputes the promo preview (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A16-A18 studio previews a valid edit, keeps the last tree on invalid, and recomputes a rule`
- revert: the preview total is written only once (`??=` instead of `=`)
- red: `+0 -1` Expected: <8000> Actual: <9000>
- restored: every edit recomputes; the test passes

## Cycle 31: A19 listing orders prints each id and total (red re-derivation)

- test: `example/test/console/console_cli_test.dart::orders prints one line per stored order`
- revert: `ConsoleCommands.listOrders` drops the currency from each line
- red: `+0 -1` Expected: contains 'o-1 1000 USD' Actual: 'o-1 1000\n'
- restored: the currency is back; the test passes

## Cycle 32: A20 flipping a flag is seen by the shared service instance (red re-derivation)

- test: `example/test/console/console_cli_test.dart::flags toggle flips the shared flag`
- revert: `ConsoleCommands.toggleFlag` writes the current value instead of its negation
- red: `+0 -1` Expected: true Actual: <false>
- restored: the toggle negates; the test passes

## Cycle 33: A21 console queue depths equal store depths (red re-derivation)

- test: `example/test/console/console_cli_test.dart::queues prints the store depths`
- revert: `ConsoleCommands.inspectQueues` reports zero depths
- red: `+0 -1` Expected: contains 'wal=1 outbox=2' Actual: 'wal=0 outbox=0\n'
- restored: the store depths are reported; the test passes

## Cycle 34: A22 the mock agent returns a deterministic competitor price (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A22-A23 the browser seam is deterministic and typed on failure`
- revert: `PriceMatchService.competitorPrice` returns a clock-derived amount
- red: `+0 -1` Expected: ZfaMoney(amountMinor: 66, currencyCode: USD) Actual: ZfaMoney(amountMinor: 593, currencyCode: USD)
- restored: the observed price is returned; the test passes

## Cycle 35: A23 an agent failure is a typed failure (red re-derivation)

- test: `example/test/acceptance/capabilities_acceptance_test.dart::A22-A23 the browser seam is deterministic and typed on failure`
- revert: `PriceMatchService.competitorPrice` maps the agent Err to an Ok amount
- red: `+0 -1` Expected: <Instance of 'AppFailure'> Actual: <null>
- restored: the Err propagates; the test passes

## Cycle 36: U44 each operation emits a span with a status (red re-derivation)

- test: `example/test/infrastructure/telemetry/telemetry_test.dart::U44b a traced result ends its span error on Err`
- revert: `tracedResult` always ends its span with status 'ok'
- red: `+0 -1` Expected: 'error' Actual: 'ok'
- restored: the status follows the Result; the test passes
- compile red of the same behavior: the span tests were written before the wiring, and against the unmodified services `flutter test` reported `Method not found: 'tracedResult'` (compilation failed)

## Per-behavior attribution of already-recorded slice reds (2026-12-19)

The slice entries above record ONE red run for a group of behaviors (`U11-U15`,
`A1-A3`, ...). The deterministic auditor attributes a red only to the first id in
a `## Cycle N: <id>` heading, so each remaining behavior of those groups gets its
own entry below, citing the SAME recorded run - no new claim, no fabricated
output.

## Cycle 37: U2 a sandbox timeout names the rule (red from Cycle 11's slice run)

- test: `example/test/application/failures_test.dart`
- red: Cycle 11's recorded run: `flutter test test/application/failures_test.dart` -> `+4 -4`; the four new tests failed on `UnimplementedError` while the four 004 tests stayed green

## Cycle 38: U3 a studio validation failure carries the offending path (red from Cycle 11's slice run)

- test: `example/test/application/failures_test.dart`
- red: Cycle 11's recorded run: `+4 -4` (the new failure-helper tests threw `UnimplementedError`)

## Cycle 39: U4 a scan failure names the scan kind (red from Cycle 11's slice run)

- test: `example/test/application/failures_test.dart`
- red: Cycle 11's recorded run: `+4 -4` (the new failure-helper tests threw `UnimplementedError`)

## Cycle 40: U9 the scrubber removes the secret but keeps SKUs and order ids (red from Cycle 8's slice run)

- test: `example/test/application/agent/agent_governance_test.dart`
- red: Cycle 8's recorded run: `+0 -2` (`UnimplementedError`)

## Cycle 41: U12 a second approval of the same call is a no-op (red from Cycle 1's slice run)

- test: `example/test/application/agent/approval_test.dart`
- red: Cycle 1's recorded run: `+0 -5`, every test threw `UnimplementedError` from the stubs

## Cycle 42: U13 rejecting leaves the cart unchanged (red from Cycle 1's slice run)

- test: `example/test/application/agent/approval_test.dart`
- red: Cycle 1's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 43: U14 a stock change before execution fails the add with a typed result (red from Cycle 1's slice run)

- test: `example/test/application/agent/approval_test.dart`
- red: Cycle 1's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 44: U15 the transcript records the rejection (red from Cycle 1's slice run)

- test: `example/test/application/agent/approval_test.dart`
- red: Cycle 1's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 45: U17 a refused call appears with the refusal reason (red from Cycle 10's slice run)

- test: `example/test/application/agent/copywriter_inspector_test.dart`
- red: Cycle 10's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 46: U18 the draft names both selected products (red from Cycle 10's slice run)

- test: `example/test/application/agent/copywriter_inspector_test.dart`
- red: Cycle 10's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 47: U19 two runs on the same cassette are byte-identical (red from Cycle 10's slice run)

- test: `example/test/application/agent/copywriter_inspector_test.dart`
- red: Cycle 10's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 48: U20 drafting alone never writes to the catalog (red from Cycle 10's slice run)

- test: `example/test/application/agent/copywriter_inspector_test.dart`
- red: Cycle 10's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 49: U22 a gift-card fixture parses its code (red from Cycle 2's slice run)

- test: `example/test/application/scanning/scan_service_test.dart`
- red: Cycle 2's recorded run: `+0 -5` with every test throwing `UnimplementedError`

## Cycle 50: U23 a barcode fixture parses its SKU (red from Cycle 2's slice run)

- test: `example/test/application/scanning/scan_service_test.dart`
- red: Cycle 2's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 51: U24 a known SKU resolves to the catalog product (red from Cycle 2's slice run)

- test: `example/test/application/scanning/scan_service_test.dart`
- red: Cycle 2's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 52: U25 an unreadable fixture is a typed failure naming the scan kind (red from Cycle 2's slice run)

- test: `example/test/application/scanning/scan_service_test.dart`
- red: Cycle 2's recorded run: `+0 -5` (`UnimplementedError`)

## Cycle 53: U27 script content is stripped (red from Cycle 7's slice run)

- test: `example/test/application/importers/supplier_import_service_test.dart`
- red: Cycle 7's recorded run: `+0 -4` with `UnimplementedError`

## Cycle 54: U28 the conversion runs through the compute pool seam (red from Cycle 7's slice run)

- test: `example/test/application/importers/supplier_import_service_test.dart`
- red: Cycle 7's recorded run: `+0 -4` (`UnimplementedError`)

## Cycle 55: U29 malformed HTML is a typed validation failure (red from Cycle 7's slice run)

- test: `example/test/application/importers/supplier_import_service_test.dart`
- red: Cycle 7's recorded run: `+0 -4` (`UnimplementedError`)

## Cycle 56: U31 the VAT rule applies the region's rate (red from Cycle 3's slice run)

- test: `example/test/application/pricing/promo_engine_test.dart`
- red: Cycle 3's recorded run: `+0 -4`, all threw `UnimplementedError`

## Cycle 57: U32 a non-terminating rule is torn down at the bound with a typed timeout (red from Cycle 3's slice run)

- test: `example/test/application/pricing/promo_engine_test.dart`
- red: Cycle 3's recorded run: `+0 -4` (`UnimplementedError`)

## Cycle 58: U33 a host function outside the allow-list is refused (red from Cycle 3's slice run)

- test: `example/test/application/pricing/promo_engine_test.dart`
- red: Cycle 3's recorded run: `+0 -4` (`UnimplementedError`)

## Cycle 59: U35 an invalid edit keeps the last valid tree and reports the path (red from Cycle 6's slice run)

- test: `example/test/application/studio/studio_service_test.dart`
- red: Cycle 6's valid red: `+0 -3` with `UnimplementedError`

## Cycle 60: U36 a one-node edit diffs exactly that node by stable id (red from Cycle 6's slice run)

- test: `example/test/application/studio/studio_service_test.dart`
- red: Cycle 6's valid red: `+0 -3` (`UnimplementedError`)

## Cycle 61: U38 the draft survives a restart (red from Cycle 9's slice run)

- test: `example/test/application/studio/studio_service_test.dart`
- red: Cycle 9's recorded run: `+3 -2` with U37/U38 failing

## Cycle 62: U40 flipping a flag is visible to the shared service instance (red from Cycle 4's slice run)

- test: `example/test/application/console/console_commands_test.dart`
- red: Cycle 4's recorded run: `+0 -3` with `UnimplementedError`

## Cycle 63: U41 queue depths printed equal the stores' depths (red from Cycle 4's slice run)

- test: `example/test/application/console/console_commands_test.dart`
- red: Cycle 4's recorded run: `+0 -3` (`UnimplementedError`)

## Cycle 64: U43 an agent failure is a typed transport failure (red from Cycle 5's slice run)

- test: `example/test/infrastructure/browser/price_match_test.dart`
- red: Cycle 5's recorded run: `+0 -2` (the stub threw `UnimplementedError`)

## Cycle 65: U6 a missing cassette is absorbed by the loop (red re-derivation)

- test: `example/test/infrastructure/agent/agent_gateway_test.dart::U6 a provider failure is absorbed by the loop, not thrown`
- revert: `AgentGateway.ask` surfaces the provider failure as a typed Err instead of returning normally
- red: `+0 -1` Expected: null Actual: UnexpectedFailure(message: agent failed: prompt surfaced)
- restored: the absorbed-failure behavior is back; the test passes
- note: the recorded drop reason stands - the loop absorbs the failure, so no transport failure is observable at the gateway boundary

## Cycle 66: U7 a proposal is recorded, never executed, before approval (red re-derivation)

- test: `example/test/application/agent/approval_test.dart::U7 a proposal is recorded but never executed before approval`
- revert: `ToolApprovalService.propose` also executes the cart add
- red: `+0 -1` Expected: empty Actual: ['red']
- restored: propose only records; the test passes

## Cycle 67: U10 the market context reaches the agent surface (red re-derivation)

- test: `example/test/presentation/market_scope_test.dart::U10 a market pick reaches the app-wide market scope`
- revert: `app.dart`'s `onMarketChanged` ignores the picked market
- red: `+0 -1` Expected: 'DE' Actual: 'US' (the scope keeps the old market)
- restored: the pick updates `ZfaMarketScope`; the test passes
- note: the market context is carried by `ZfaMarketScope` (the recorded drop reason); this pins the carrier, not a private prompt builder

## Cycle 12: off-isolate supplier HTML import round-trip (AC1+AC2)

- test: `example/test/application/importers/supplier_import_roundtrip_test.dart` (new, 2 tests) + the `zuraffa_wasm_platform_interface` direct dependency
- red: `+0 -1` compile — `createSupplierImportService` undefined (`Error when reading '.../supplier_import_off_isolate.dart'`)
- green: `createSupplierImportService` wires the real `NativeMarkdownConversionPort` (engine `~/.html_to_markdown_ffi/libhtml_to_markdown_ffi.so`) over the fleet `IsolateComputePool` with the service sanitizer; the pool-contract test proves off-UI execution, `CancelledFailure` on abort, and typed `AppFailure` on throwing work; the round-trip proves clean product Markdown (table kept, `<script>`/payload stripped) and a byte-identical re-import; `+2: All tests passed!` (slice: 15/15 incl. A11-A12 and U26-U44)
- refactor: none
- deviation: slice cycle — used the fleet's existing Layer-3 pool (zuraffa_core#349) instead of a bespoke one
- note: AC1 (off UI isolate, importer dart:io-free) and AC2 (product Markdown + round-trip fixture) with the real FFI port, not a mock; AC3 `zfa tdd verify --branch` PASS (1/1 test-first)
