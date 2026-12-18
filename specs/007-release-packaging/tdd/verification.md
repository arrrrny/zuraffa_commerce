---
feature: 007-release-packaging
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: a690053
behaviors: 23
proven: 0
likely: 0
test_after: 22
no_test: 1
high_smells: 0
criteria_total: 12
criteria_covered: 11
mutation_score: null # no mutation tool in the profile; no mutants sampled (the release surface is commands, not logic)
mutants_survived: 0
suite: no full-suite run during this audit; the affected files are green as recorded per slice
---

# TDD Verification: ZC-007 pub.dev Release, Ecosystem Guide & Live Vendure Swap Validation

**Verdict: FAIL.** The release work is real and green, but almost every behavior is
test-after (tests and code written together), and A11 (the publish + tag) has no
test by design - it is a human-gated action.

This audit ran in the same session that wrote the tests; every file was judged from
its on-disk content.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| U1-U2 | TEST_AFTER | script and test written together (`eaf71e3`) |
| U5-U7 | TEST_AFTER | the seam existed; tests written after it (`3fc9a67`) |
| U4 | TEST_AFTER | refusals exercised by hand against real git state (`a690053`) |
| U9 | TEST_AFTER | manifest check green on the clean tree |
| U8 | DROPPED | the manifest check does not flag `dependency_overrides` |
| U3, U11, A4-A7, A12 | TEST_AFTER | docs written, then their commands run (`afcf1a7`) |
| A1, A3 | TEST_AFTER | the preflight commands are the acceptance; no red recorded per behavior |
| A2 | TEST_AFTER | non-vacuity rests on the 006 lockstep failure, not an injected override |
| A8-A10 | TEST_AFTER | swap test after the seam |
| A11 | NO_TEST | human-gated publish + tag |

Existing tests changed: none weakened in this feature.

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| 1 | HIGH | 22 behaviors test-after, no recorded red | `tdd/cycle-log.md` |
| 2 | MED | A fixed 50ms delay stands in for a condition in the swap test | `example/test/acceptance/vendure_swap_acceptance_test.dart:36` |
| 3 | MED | The repo-root resolver is duplicated across two test files | `example/test/gates/gates_script_test.dart`, `example/test/release/release_checklist_test.dart` |
| 4 | LOW | A1/A3's evidence lives in a git-ignored jsonl, not in a committed test | `release-checklist.jsonl` (ignored) |

## Mutation results

No mutation tool and no mutants sampled: the release surface is shell commands and
docs, where the deliberate-mutant step cannot be automated honestly. The refusals of
the preconditions were exercised by hand instead (dirty tree, existing tag).

## Traceability

All 12 acceptance criteria map to a behavior; A11 is the single gap and is
human-gated by the spec's own assumption.

## What was not audited

- No full-suite run during this audit; per-slice runs are green as recorded.
- Coverage and mutation gates: not run (see 006's gate drift M17/M18).
- The actual publish and tag (A11) cannot be audited before they happen.
