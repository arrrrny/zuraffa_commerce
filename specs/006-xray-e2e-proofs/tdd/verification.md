---
feature: 006-xray-e2e-proofs
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: 7af1127
behaviors: 39
proven: 0
likely: 0
test_after: 39
no_test: 0
high_smells: 0
criteria_total: 17
criteria_covered: 9
mutation_score: null # no mutation tool in the profile; 2 deliberate mutants sampled, 2 caught
mutants_survived: 0 # of the 2 sampled
suite: 234 passed at the last full run (bf6a66e); xray subset 14 passed at 7af1127
---

# TDD Verification: ZC-006 X-Ray E2E, 6-Plane Proofs, Strict Gates & Matrix

**Verdict: FAIL.** Every behavior in this feature was written test-after: the harness,
the proof planes, the journey and the gates script are the implementation, and their
tests came alongside or after them (the first runs were compile reds, which do not
count as red evidence).

This audit ran in the same session that wrote the tests; every file was judged from
its on-disk content.

## Test-first evidence

| Behavior | Class | Evidence |
| -------- | ----- | -------- |
| U1-U7 | TEST_AFTER | harness written before support_test.dart |
| U8-U19 | TEST_AFTER | planes/matrix written, tests alongside; first runs were compile reds |
| U20-U22 | TEST_AFTER | gates.sh written before its test |
| A1-A17 | TEST_AFTER | journey and acceptance written after the harness |

Existing tests changed: none weakened; the dropped U6 test was removed from 005's
gateway file with its reason recorded (outside this feature).

## Findings

| # | Severity | Finding | Evidence |
| - | -------- | ------- | -------- |
| 1 | HIGH | All 39 behaviors are test-after - no valid red evidence anywhere | `tdd/cycle-log.md` |
| 2 | MED | A2 has no dedicated acceptance test yet | `specs/006-xray-e2e-proofs/tdd/test-list.md` |
| 3 | MED | A13-A15, A17 are BLOCKED by gate drift (M17, M18) and absent environments | `gates.jsonl` |
| 4 | LOW | The TDD profile still describes the pre-`example/` stack | `.specify/memory/tdd-profile.md` |

## Mutation results

No mutation tool in the profile. Deliberate mutants on 2 of 39 behaviors:

| Mutant | Behavior | Survived | Judgment |
| ------ | -------- | -------- | -------- |
| `support.dart` dropped the route condition from `hasAssertions` | U5 | No | Caught by U5 |
| `gates.sh` continued after a red gate | U22 | No | Caught by U22 |

Both restored; tree verified clean.

## Traceability

| Criterion | Tests | End to end |
| --------- | ----- | ---------- |
| A1, A4 | `shopper_journey_test.dart` | Yes |
| A5, A6 | `release_safety_test.dart` | Yes (probe-level) |
| A7-A12 | the six proof planes | Yes |
| A16 | `market_viewport_matrix_test.dart` | Yes |
| A2 | none yet | No |
| A3 | none (M14) | No |
| A13-A15, A17 | gate evidence only | No |

Untested criteria: A2, A3, A13, A14, A15, A17 (blocked, reasons on the list).

## What was not audited

- Mutation sampled 2 of 39 behaviors: no mutation tool.
- Coverage numbers not collected; mutation gate not run.
- The full suite was not re-run at `7af1127` (last full run at `bf6a66e`: 234 passed).
- Visual verification requires device hosts and was not run.
