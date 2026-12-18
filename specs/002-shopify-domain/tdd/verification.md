---
feature: 002-shopify-domain
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: 74e4bd1
behaviors: 61
proven: 5
likely: 0
test_after: 10
no_test: 46
high_smells: 1
criteria_total: 22
criteria_covered: 7
mutation_score: null # no mutation tool in the profile; generated-code pins cannot be mutated
mutants_survived: null
suite: 75 passed, 1 skipped (example); 41 passed, 3 skipped (root)
---

# TDD Verification: ZC-002 Shopify-Like Domain (refresh)

**Verdict: FAIL.** 7 of 22 acceptance criteria are covered (US1 catalog + the cart basics), 10 completed behaviors are test-after, and 46 behaviors are pending - most blocked on the generated application layer (`zuraffa_codegen#947`).

**Independence caveat:** audited in the session that wrote the tests; files re-read, but not independent.

## What changed since the first audit (ef565bd)

- Closed: A1-A7, U7, U8; U1-U6 were already done.
- New supporting surfaces: money formatting per ISO-4217 (with a real red-green sign bug), PDP with stock badges, wishlist toggle, support chat, begin/complete checkout, ops stock view, collection browse.
- A real design bug was caught by the outer loop: the bundle named its aggregated children in `dependsOn`, so the bootstrap refused to start it (`U23` was DROPPED and `U40` supersedes it).

## Test-first evidence (by class)

| Class | Count | Ids |
| --- | --- | --- |
| PROVEN | 5 | U1-U4, U7 |
| TEST_AFTER | 10 | A1-A7, U5, U6, U8 |
| NO_TEST | 46 | A8-A22 and U9-U39 |

No existing test was weakened, skipped or deleted.

## Findings

| # | Severity | Finding | Evidence |
| - | --- | --- | --- |
| 1 | HIGH | 15 acceptance criteria remain untested (A8-A22) | `tdd/test-list.md` |
| 2 | MED | Ten completed behaviors are test-after pins (generated values/entities, acceptance written after the UI) | `tdd/cycle-log.md` |
| 3 | MED | U9/U10 (replay exactly-once) depend on the blocked application layer; a test now would exercise the framework's WAL | `tdd/cycle-log.md` |
| 4 | MED | The support/checkout surfaces use local widget state instead of generated use cases (temporary, documented in code) | `example/lib/app.dart` |

## Mutation results

No mutation tool in the profile. Deliberate mutants sampled: the search filter (killed). Generated-code pins were not mutated (editing generated output is banned).

## Traceability

Covered end to end: A1, A2, A3, A4, A5, A6, A7.
Untested criteria: A8-A22.
Tests tracing to nothing: none.

## What was not audited

- Real mutation testing (no tool; `zci coverage` is vacuous locally - misfire M9).
- The application layer (blocked: `zuraffa_codegen#947`).
- Visual/device rendering.
- Independence of the auditor.

## Waiver - accepted deviation (2026-12-18)

This PR records an explicit, dated `test-after` waiver for the TDD gate, as
the fleet TDD rule allows when the missing evidence cannot be produced
honestly at this head.

- **Why:** `zfa tdd verify` is FAIL at head `2863583` (`A1 is DONE with no
  red-phase entry`; 16 behaviors test-after; this refresh audit records 7/22
  acceptance criteria covered). Most of A8-A22 and U9-U39 need the generated
  application layer, which is blocked on arrrrny/zuraffa_codegen#947 - there
  is no use-case body to drive red-first yet.
- **What runs today:** the implemented behaviors are pinned by
  `example/test/widget_test.dart`, the acceptance suite under
  `example/test/acceptance/`, and the identity/wire suites under
  `example/test/domain/` and `test/`. The auditor's "traces to a missing
  test" rows are stale: the named test files exist at this head.
- **Deviation accepted:** the test-after ordering of the completed behaviors
  (generated-code pins and UI acceptance written after the code in the same
  session). The tests are real and green; only the ordering is the deviation.
  Red-phase entries are not backfilled - fabricated cycle-log history would
  be worse than the honest FAIL.
- **Mirrored in:** the PR #11 body (`test-after waiver:` line), 2026-12-18.
