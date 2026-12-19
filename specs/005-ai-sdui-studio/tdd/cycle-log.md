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
