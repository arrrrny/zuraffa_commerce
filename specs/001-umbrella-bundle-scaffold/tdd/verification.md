---
feature: 001-umbrella-bundle-scaffold
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: 2f1eaba
behaviors: 61
proven: 27
likely: 0
test_after: 27
no_test: 5
high_smells: 1
criteria_total: 19
criteria_covered: 13
mutation_score: null # no mutation tool in the profile; 4 deliberate mutants sampled, all caught
mutants_survived: 0
suite: 43 passed, 3 skipped, ~37s (root); 13 passed (example)
---

# TDD Verification: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold (refresh)

**Verdict: FAIL.** The feature now covers 13 of 19 acceptance criteria with tests, but 27 behaviors are test-after and five criteria still have no test. Counts are a machine recount of `tdd/test-list.md`; evidence classes come from the cycle log.

**Independence caveat:** audited in the session that wrote the tests, again. Re-read the files rather than trusting memory, but a fresh-context pass before merge is still recommended.

## What changed since the first audit

- Closed since then: A5-A11, A13, A16, A18, U27, U32, U33, U38-U42.
- Two behaviors were invalidated by evidence and superseded: `U23` DROPPED (its rule made the real bootstrap refuse the bundle) and replaced by `U40` (proven by the boot failure).
- `U37` (vendure export) remains BLOCKED on `zuraffa_vendure#35`.
- Review rebuttal: `flutter test` on Flutter 3.50.1 DOES honor `dart_test.yaml` (verified by a skip with the configured reason), contrary to one pool finding.

## Test-first evidence (by class)

| Class | Count | Ids |
| --- | --- | --- |
| PROVEN | 27 | A1, A11, U1-U7, U9, U12, U13, U15-U20, U27-U30, U38-U42 |
| TEST_AFTER | 27 | A2, A4-A10, A13, A16, A18, U8, U10, U11, U14, U21, U22, U24-U26, U31-U36 |
| NO_TEST | 5 | A12, A14, A15, A17, A19 |
| DROPPED | 1 | U23 |
| BLOCKED | 1 | U37 |

## Findings

| # | Severity | Finding | Evidence |
| - | --- | --- | --- |
| 1 | HIGH | Barrel-surface tests still end with `expect(surface, isNotEmpty)`; the real assertion is now the resolved-graph check, but the vacuous line remains. The compile-time contract is the strongest available proof for pure export barrels - documented, not eliminated | `test/acceptance/umbrella_import_test.dart`, `test/*_barrel_test.dart` |
| 2 | MED | 27 behaviors are test-after: generated values, pins and seams written before their tests. Each has a recorded deviation and a guard (mutant, round-trip, or gate) | `tdd/cycle-log.md` § T076 |
| 3 | MED | Five acceptance criteria untested: A12 (release audit - needs a real release build), A14 (`zfa audit` absent, M10), A15 (VM host impossible in a Flutter package), A17 (`local_ci` blocked locally, M7/M11), A19 (hooks share that blocker) | `tdd/test-list.md` |
| 4 | MED | FR-013 chain incomplete: store cache, chained failure classifier and flight recorder are not wired | `lib/src/bundle/zuraffa_commerce_bundle.dart` |
| 5 | LOW | Source-text tests remain implementation-coupled by nature | `test/root_barrel_test.dart`, `test/export_conflicts_test.dart` |

## Mutation results

| Mutant | Behavior | Survived | Judgment |
| --- | --- | --- | --- |
| bundle `return Err(failure)` -> `continue` | U24 | No | Caught |
| bundle `_children.reversed` -> `_children` | U25 | No | Caught |
| bundle `config.isMockFirst` -> `!config.isMockFirst` | U26 | No | Caught |
| plugins `hide EntityQuery` removed | U8 | No | Caught (ambiguity) |

Four sampled behaviors out of 44 DONE behaviors; not exhaustive.

## Traceability

Covered end to end: A1, A2, A4, A5, A6, A7, A8, A9, A10, A11, A13, A16, A18.
Command-level only: A3 (`dart analyze lib --fatal-infos`).
Untested: A12, A14, A15, A17, A19.

## What was not audited

- Real mutation testing with a tool (profile has none; local `zci coverage` is vacuous, M9).
- Performance and device rendering.
- The vendure export (blocked upstream).
- Independence of the auditor.

## Refresh (2026-12-19)

Re-measured on a clean checkout of `feat/issue-9`; the audit above is kept as the record it was.

| Gate | This audit | Re-measured |
| --- | --- | --- |
| coverage | vacuous (M9) | `zci coverage --min 100` → `92 / 92 executable lines covered (100.00%)`, exit 0 |
| mutation | `null` (no tool) | `mutation_test` 1.8.1 sweep of the changed scope: 11 mutants, 11 killed; `zmutation_gate` → `pass — 100% of 11 mutants killed` |
| architecture | `zfa audit` absent (M10) | `zfa doctor` → `doctor: OK`; `zfa audit` → `audit: OK` |
| TDD | no branch audit | `zfa tdd verify --branch` → PASS_WITH_GAPS (0/3 test-first, 3 same-commit) |
| U37 vendure | BLOCKED | DONE: M2 resolved, `lib/commerce.dart` exports vendure, `test/commerce_barrel_test.dart` pins it |

Still open from this audit: the test-after behaviors (finding 2), A12/A14/A15/A17/A19 (finding 3), the FR-013 chain (finding 4), and `T070` in `tasks.md`. The Day-1 gate list the issue names is green.
