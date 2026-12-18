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
