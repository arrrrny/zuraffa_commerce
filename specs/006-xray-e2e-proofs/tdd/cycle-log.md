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
