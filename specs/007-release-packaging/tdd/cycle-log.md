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

## Cycle 3: A1-A3 real preflight (slice)

- recorded (`release-checklist.jsonl`, git-ignored): `dry-run` green (exit 0), `publish-check` green for `zuraffa_commerce@8.0.0-dev.50`, `manifest-check --profile app` green.
- the red runs before it were all real: a dirty tree (uncommitted script/jsonl), local git-ignored overrides present, `docs/` instead of `doc/`, a missing CHANGELOG, and missing CLI arguments (`--package`, `--version`, `--profile`).
- fixes landed: `doc/` rename, `CHANGELOG.md`, the checklist script's per-step logs and correct arguments, the generated outputs ignored.
- U8 DROPPED: an injected `dependency_overrides` entry does not make `zci manifest-check` fail (it checks registry leakage, path deps and lockstep). The non-vacuous evidence is the 006 lockstep failure instead; A2 is recorded against it.
- U9 DONE.

## Cycle 4: A5-A7, U3, U11 docs commands (slice)

- `bash scripts/release_checklist.sh --docs-only` -> all four steps green: `orders`, `queues`, `flags toggle checkout_v2` (the console) and `flutter test test/xray/shopper_journey_test.dart`.
- the only documented command not run is `flutter run -d macos` (interactive, no display in this host) - recorded, not silently skipped.
- generated artifacts removed after reading; the jsonl paths are git-ignored.

## Cycle 5: U4 release preconditions (slice)

- code: `--release-preconditions` checks version lockstep, a clean tree and an absent tag.
- green: on the clean tree all three exit 0.
- refusal evidence: with a temp untracked file the run exits 1 at `clean-tree`; with the `8.0.0-dev.50` tag created it exits 1 at `tag-absent`. Both restored (file removed, tag deleted, tree clean).
- test-after note: the refusals were exercised by hand against the real repo, not from a Dart test (the checks read real git state, which a unit test cannot own without a temp repo).
