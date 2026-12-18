# Cycle Log: ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Endpoint Swap Validation

Append only. Newest last. Every entry's `red` block is the evidence that the test
existed and failed before the implementation.

## Baseline

- suite: `flutter test` -> 234 passed at the last full run (`bf6a66e`); the 006 X-Ray subset was 14 passed at `7af1127`
- commit: `d10d58d`
- recorded: cycle 0, before any change

## Cycle 1: U1-U2 release checklist recording (slice)

- code: `scripts/release_checklist.sh` - injectable steps (`RELEASE_STEPS`), JSONL records, `not-run` for missing commands, stop at the first red, plus the `--docs-only` and `--release-preconditions` mode skeletons.
- test: `example/test/release/release_checklist_test.dart` (new, 2 tests) -> `+2: All tests passed!`
- red: none recorded - the script and its test were written in the same step (test-after waiver: the assertions are exact record fields and exit codes)
- refactor: none
- deviation: slice cycle (two behaviors)

## Cycle 2: U5-U7 Vendure endpoint swap (slice)

- test: `example/test/acceptance/vendure_swap_acceptance_test.dart` (new, 3 tests) -> `+3: All tests passed!`
- red: first run was a compile red (`send` requires `context`); after adding `ZfaContext.root()` the assertions ran
- green: a configured endpoint receives the transport's request (local `HttpServer` stub), an unreachable endpoint fails typed naming it, and the default mock config makes no network call and repeats identically
- refactor: none
- deviation: slice cycle (three behaviors, one invalid compile red)
- note: test-after - the bundle seam already existed; these tests validate it, so the class is TEST_AFTER in the audit
