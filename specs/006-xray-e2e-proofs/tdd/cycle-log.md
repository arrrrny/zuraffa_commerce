# Cycle Log: ZC-006 X-Ray E2E, 6-Plane Proofs, 100% TDD/Coverage/Mutation & Matrix Gate

Append only. Newest last. Every entry's `red` block is the evidence that the test
existed and failed before the implementation.

## Baseline

- suite: `flutter test` -> 234 passed (last full run at `bf6a66e` on the 005 branch; this branch stacks on it)
- commit: `98767f6`
- recorded: cycle 0, before any change

## Cycle 1: U1-U7 journey harness (slice)

- code: `example/test/xray/support.dart` - `XrayState`, `JourneyStep` + `validateStep`, the four assertion helpers, and the VM and Flutter `JourneyHost`s.
- test: `example/test/xray/support_test.dart` (new, 7 tests) -> `+7: All tests passed!`
- red: none recorded - the harness was written before its test (test-after waiver: the helpers are exact-match assertion wrappers, so the tests are meaningful guards)
- deviation: slice cycle (seven behaviors, one run)
- note: the Flutter host maps locations to bottom-nav tabs and reads the real `ZfaXray` probe.

## Cycle 2: U10, U14 proof planes (slice)

- test: `example/test/proofs/virtual_clock_test.dart` + `example/test/proofs/signal_leak_test.dart` (new, 3 tests)
- red: the first runs were compile reds (the clock lives in the testing surface; `now` is a getter) - after the fixes the assertions ran
- green: `+3: All tests passed!` - TTL expiry flips exactly at the bound with no wall clock, and the leak detector retains a held node while an unwatched one is not reported
- refactor: none
- deviation: slice cycle (two behaviors, three runs - two invalid compile reds)
- note: `ZfaVirtualClock` is only exported by `zuraffa_core/testing.dart`, which the umbrella testing barrel re-exports

## Cycle 3: U11-U13, U15 remaining proof planes (slice)

- test: `boundary_fuzz_test.dart`, `world_differential_test.dart`, `fault_store_test.dart`, `scenario_policy_test.dart` (new, 5 tests)
- red: first run was a compile red (`CheckoutJournal` has no `readUncommitted` - the WAL does); fixed to hold both references
- green: `+5: All tests passed!` - the fuzz report is produced with typed rejections, identical and divergent differential twins run, a crashed WAL entry completes exactly once, and all five mock scenario states are observed
- refactor: none
- deviation: slice cycle (four behaviors, one invalid compile red)
- note: all six proof planes now run (U10-U15)

## Cycle 4: U8-U9 release safety and U16-U19 matrix (slice)

- test: `example/test/xray/release_safety_test.dart` + `example/test/matrix/market_viewport_matrix_test.dart` (new, 7 tests)
- red: first run was `+6 -1` - the viewport test found no `NavigationBar` because it imported Flutter's material instead of `material_ui`
- green: `+7: All tests passed!` - debug exposes the inspector extensions while release registers nothing, and the matrix table covers 6 languages x 6 currencies x 3 viewports with RTL for ar/he and the shell rendering at every viewport
- refactor: none
- deviation: slice cycle (six behaviors, one failed run then green)
- note: U9 asserts the probe's release behavior through `enabled: false`; it does not AOT-compile a release artifact

## Cycle 5: U20-U22 gate recording (slice)

- code: `scripts/gates.sh` - runs a gate list (injectable via `GATES`), records `gate/command/exitCode/outcome/reason` JSON lines to `GATES_OUT`, treats a missing command as `not-run` with a reason, and stops at the first red.
- test: `example/test/gates/gates_script_test.dart` (new, 3 tests) -> `+3: All tests passed!`
- red: first run `+0 -3` (the test ran from `example/` where `scripts/gates.sh` does not exist); fixed by resolving the repo root from the test.
- refactor: none
- note: the real gate list has not been executed end to end yet (T026); environment-bound gates will record `not-run`.

## Slice: real gate run and acceptance states

- `gates.jsonl`: `{"gate":"app-gate","command":"zci app-gate","exitCode":1,"outcome":"red"}`.
- app-gate reached step 4 red on `zfa audit` (removed from the v8 CLI - M17); a diagnostic run with `--skip audit` reached step 5 red on bare `zfa tdd verify` (needs a feature dir or `--branch` - M18). Earlier steps passed after fixing real issues: 6 analyzer warnings/info (unused imports, initializing formal) and the example package version out of lockstep (dev.45 -> dev.50).
- `flutter test test/xray -j 2` (gate step 8): 14 passed.
- Acceptance states set from this evidence: A5-A12 and A16 DONE by their own tests; A13-A15 and A17 BLOCKED with reasons (gate drift, not-run, device hosts); A2 pending a dedicated guard acceptance; A3 blocked on M14.

## A2 resolution

A2 stays BLOCKED, not test-after: the running example navigates by bottom-nav tabs, so
there is no URL navigation to `/checkout` to assert a redirect on. The guard contract is
already pinned at unit level by `example/test/routing/guards_test.dart` (003). An
end-to-end redirect test needs the generated router mounted in the example.

## TDD auditor (zfa tdd verify --branch, run by hand)

- Before: `NO_TEST lib/testing.dart` -> FAIL (0/1).
- Added `test/testing_test.dart` (asserts the testing barrel's surface).
- After: `TEST_AFTER lib/testing.dart behaviour commit 5391bae before test commit 1c6afb1` -> FAIL (0/1).
- Remedy per the tool: the test-after waiver line in the PR body (006's PR does not exist yet).
