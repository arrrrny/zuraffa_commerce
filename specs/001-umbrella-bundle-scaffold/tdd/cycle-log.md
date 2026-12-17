# TDD Cycle Log: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

Append-only evidence. One entry per red→green cycle, written by the loop
(`/skill:speckit-tdd-run`). Never rewrite an entry.

## Baseline

- date: 2026-12-17
- commit: c33b7bb
- suite: `flutter test` → 3 passed, 0 failed, ~5s
- coverage: `flutter test --coverage` runs; `coverage/lcov.info` empty until `lib/` has source
- mutation: not runnable yet (no `lib/` source; `zuraffa_mutation_gate` is a dev dependency)

## Cycles

(no cycles yet)

## Suite command change (recorded before cycle A1)

- The suite command is now `flutter test --exclude-tags acceptance`: the outer-loop
  acceptance test is red by design and must not poison the inner-loop suite.
- Acceptance command: `flutter test --tags acceptance {file}` (both verified).
- The baseline entry above stays as recorded; `flutter test --exclude-tags acceptance`
  was re-run at this commit and reports 3 passed, 0 failed.

## Cycle A1: the root barrel reaches every bundled group (outer loop)

- test: `test/acceptance/umbrella_import_test.dart::the root barrel reaches every bundled group with no other import` (new)
- red: `flutter test --tags acceptance test/acceptance/umbrella_import_test.dart`
  -> `Error when reading 'lib/zuraffa_commerce.dart': No such file or directory` and
  `Undefined name 'ZfaWorldDifferentialGate'` (plus 4 more undefined symbols)
- green: pending - this is the outer loop; it stays RED until US1-US3 close
- refactor: pending
- commit: pending

## Cycle U1: root barrel exports exactly the six sub-barrels

- test: `test/root_barrel_test.dart::the root barrel exports exactly the six sub-barrels` (new)
- red: `flutter test test/root_barrel_test.dart --plain-name "the root barrel exports exactly the six sub-barrels"`
  -> `Expected: true` / `Actual: <false>` / `root barrel must exist` (1 failed)
- green: created `lib/zuraffa_commerce.dart` re-exporting the six sub-barrels plus
  the six empty sub-barrel files. Suite `flutter test --exclude-tags acceptance`
  -> 4 passed, 0 failed
- refactor: none needed, exports-only files
- commit: `ef79e9f`
