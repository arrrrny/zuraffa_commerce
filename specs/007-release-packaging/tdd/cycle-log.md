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

## Waivers (T022)

One line per behavior group, as the remediation task requires:

- U1-U2, U3, U4, U5-U7, U9, U11: test-after waivers are recorded in their cycle entries above.
- U8: DROPPED - the manifest check does not flag `dependency_overrides`.
- A1, A3: accepted by the recorded preflight lines (dry-run 0, publish-check 0, manifest-check 0 on the clean tree, quoted in cycle 3).
- A2: accepted by the 006 lockstep failure (a real manifest violation observed).
- A4-A7, A12: accepted by the docs-only run (all four documented commands exit 0).
- A8-A10: accepted by the swap test.
- A11: human-gated; not waived, simply not yet due.

## Final stack validation

- root suite: `flutter test` -> 42 passed, 4 skipped
- example suite: `cd example && flutter test` -> 266 passed
- both green on `007-release-packaging` (the top of the stack), so the whole 004-007 tree works together, not just per-slice.
