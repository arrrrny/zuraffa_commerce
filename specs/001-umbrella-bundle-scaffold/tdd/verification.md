---
feature: 001-umbrella-bundle-scaffold
verdict: FAIL
standard: .specify/extensions/tdd/templates/tdd-test-quality-rubric.md
verified_at: c4899de
behaviors: 58
proven: 22
likely: 0
test_after: 15
no_test: 21
high_smells: 1
criteria_total: 19
criteria_covered: 4
mutation_score: null # no mutation tool in the profile; deliberate mutants sampled instead
mutants_survived: 0 # 4 sampled behaviors, all caught
suite: 31 passed, 2 skipped, ~10s (root); 11 passed (example)
---

# TDD Verification: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

**Verdict: FAIL.** Fourteen acceptance criteria have no test at all, and fifteen behaviors are test-after. The work so far is real and mostly disciplined, but the feature is not done by the rubric's own standard.

**Independence caveat:** this audit ran in the same session that wrote the tests. Every file was re-read rather than graded from memory, but the audit is not independent; a fresh-context pass before merge is recommended.

## Test-first evidence

| Behavior | Class | Evidence |
| --- | --- | --- |
| A1 | PROVEN | acceptance file added early; cycle log records the red; green only after `5e52a20` |
| A2 | TEST_AFTER | passed on first run; no red recorded |
| A3 | NO_TEST | validated by `dart analyze lib --fatal-infos` only; no test |
| A4 | TEST_AFTER | manifest pin passed on first run (no red possible) |
| A5-A9 | NO_TEST | no acceptance test exists |
| A10 | TEST_AFTER | widget test written after the shell |
| A11-A19 | NO_TEST | no acceptance test exists |
| U1-U7 | PROVEN | red recorded in the cycle log before each implementation |
| U8 | TEST_AFTER | pinning behavior; deliberate mutant recorded instead of a red |
| U9 | PROVEN | red `Undefined name 'ZuraffaCommerceConfig'` before generation |
| U10, U11, U14 | TEST_AFTER | admitted in the cycle log; generated code cannot be mutated |
| U12, U13 | PROVEN | `validate` reverted, red observed, re-added |
| U15 | PROVEN | red `getter 'isMockFirst' isn't defined` |
| U16-U20 | PROVEN | each state's red recorded (`UnimplementedError` or missing symbol) |
| U21 | TEST_AFTER | pin passed on first run after one correction |
| U22-U26 | TEST_AFTER | admitted; each proven with a deliberate mutant |
| U27 | NO_TEST | pending |
| U28-U30 | PROVEN | red `Method not found: 'ZfaXray'` before implementation |
| U31 | TEST_AFTER | widget test written after the shell |
| U32 | NO_TEST | pending |
| U33 | TEST_AFTER | manifest pin, no red possible |
| U34-U36 | NO_TEST | pending |
| U37 | NO_TEST | blocked on `zuraffa_vendure#35` |
| U38, U39 | PROVEN | red `Undefined name` before the export |

No existing test was weakened, skipped or deleted during the feature; the acceptance tag exclusion in `dart_test.yaml` is a routing decision for by-design-red outer tests, not a filter hiding a regression (the tagged tests run explicitly with `--run-skipped`).

## Findings

| # | Severity | Finding | Evidence |
| - | --- | --- | --- |
| 1 | HIGH | Barrel-surface tests assert only `expect(surface, hasLength(n))` - a vacuous assertion. The real proof is compilation; assert a distinguishing property per symbol or state the compile-time reason explicitly | `test/acceptance/umbrella_import_test.dart:15`, `test/commerce_barrel_test.dart:14`, `test/ai_barrel_test.dart:6`, `test/native_barrel_test.dart:12`, `test/plugins_barrel_test.dart:19`, `test/testing_barrel_test.dart:6` |
| 2 | HIGH | 14 acceptance criteria (A5-A9, A11-A19) have no test through the public entry point | `specs/001-umbrella-bundle-scaffold/tdd/test-list.md` |
| 3 | MED | `FakeGraphqlTransport` is barely exercised (1/11 lines): `send`, scripted response, `subscribe`, `close` uncovered | `coverage/lcov.info`, `lib/src/bundle/fake_graphql_transport.dart` |
| 4 | MED | Source-text tests are implementation coupled and mystery guests (they read repository files) | `test/root_barrel_test.dart`, `test/export_conflicts_test.dart`, `test/manifest_hygiene_test.dart` |
| 5 | MED | U27 (unreachable endpoint through the circuit breaker) has no test | `specs/001-umbrella-bundle-scaffold/tdd/test-list.md` |
| 6 | LOW | Timeout test waits a real 5 ms delay rather than a virtual clock | `test/commerce_browser_agent_port_test.dart` |

## Mutation results

No mutation tool is recorded in the profile (`zuraffa_mutation_gate` is a dev dependency but coverage/mutation runs are currently unmeasurable locally, see the misfire log M9). Deliberate mutants were used on a sample:

| Mutant | Behavior | Survived | Judgment |
| --- | --- | --- | --- |
| bundle `return Err(failure)` -> `continue` | U24 | No | Caught |
| bundle `_children.reversed` -> `_children` | U25 | No | Caught |
| bundle `config.isMockFirst` -> `!config.isMockFirst` | U26 | No | Caught |
| plugins `hide EntityQuery` removed | U8 | No | Caught (ambiguity error) |

Four behaviors sampled out of 37 `DONE` behaviors; this is a sample, not an exhaustive score.

## Traceability

| Criterion | Tests | End to end |
| --- | --- | --- |
| A1 | `test/acceptance/umbrella_import_test.dart` | Yes |
| A2 | `test/acceptance/commerce_only_import_test.dart` | Yes |
| A3 | `dart analyze lib --fatal-infos` (command) | Partial |
| A4 | `test/manifest_hygiene_test.dart` | Contract |
| A10 | `example/test/widget_test.dart` | Widget |

Untested criteria: A5, A6, A7, A8, A9, A11, A12, A13, A14, A15, A16, A17, A18, A19.
Tests tracing to nothing: the tab-switch widget test (extra coverage of U31's shell).

## What was not audited

- Mutation testing with a real tool: not runnable (no tool in the profile; `zci coverage` is vacuous locally, M9). Only four deliberate mutants were sampled.
- Performance and load behavior: no criterion, no test, not assessed.
- The example app's visual rendering on a device: only widget-host tests exist.
- The `vendure` export (U37): blocked upstream, nothing to audit.
- Independence: the auditor wrote the tests it graded.
