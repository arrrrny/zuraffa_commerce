---
feature: 002-shopify-domain
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: ef565bd
behaviors: 61
proven: 4
likely: 0
test_after: 3
no_test: 54
high_smells: 0
criteria_total: 22
criteria_covered: 0
mutation_score: null # no mutation tool in the profile; generated-code pins cannot be mutated
mutants_survived: null
suite: 63 passed, 1 skipped, ~6s (example); 41 passed, 3 skipped (root)
---

# TDD Verification: ZC-002 Shopify-Like Domain

**Verdict: FAIL.** None of the 22 acceptance criteria has a test yet, and three of the seven completed behaviors are test-after pins. The feature is early: its domain layer is generated and proven, and its application layer is blocked upstream (`zuraffa_codegen#947`).

**Independence caveat:** audited in the session that wrote the tests; files were re-read, not graded from memory.

## Test-first evidence

| Behavior | Class | Evidence |
| --- | --- | --- |
| U1 | PROVEN | red `'StoreProduct' isn't a type` before generation |
| U2-U4 | PROVEN | batch red (13 compile errors) before one build |
| U5, U6 | TEST_AFTER | generated archetypes existed before the round-trip/boundary tests |
| U8 | TEST_AFTER | intents generated before the replay-safety pin |

No existing test was weakened, skipped or deleted.

## Findings

| # | Severity | Finding | Evidence |
| - | --- | --- | --- |
| 1 | HIGH | All 22 acceptance criteria are untested | `tdd/test-list.md` A1-A22 |
| 2 | MED | Three completed behaviors are test-after pins (generated code cannot be mutated) | `tdd/cycle-log.md` |
| 3 | MED | U9/U10 (replay exactly-once) depend on the blocked application layer; a test now would exercise the framework's WAL, not this feature | `tdd/cycle-log.md` |
| 4 | MED | U7 (no raw double in a money total) is pending although the domain exists | `tdd/test-list.md` |

## Mutation results

No mutation tool is recorded in the profile. Deliberate mutants were used only for the search filter (`contains(_query)` -> `contains('')`, killed). Generated-code pins were not mutated: editing generated output is banned.

## Traceability

Covered end to end: none.
Untested criteria: A1-A22.
Tests tracing to nothing: none.

## What was not audited

- Mutation testing with a real tool (no tool in the profile; local `zci coverage` is vacuous - misfire M9).
- The application layer (not generated yet: `zuraffa_codegen#947`).
- Visual/device rendering.
- Independence of the auditor.
