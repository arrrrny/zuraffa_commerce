---
detected_at: 6ac5080
ecosystems: [dart]
default: dart
stacks:
  dart:
    cwd: .
    runner: flutter_test
    single: 'flutter test {file} --plain-name "{name}"'
    file: flutter test {file}
    suite: flutter test
    watch: null
    coverage: flutter test --coverage
    mutation: null
    acceptance: flutter test --tags acceptance --run-skipped {file}
    property: null
    approval: null
    contract: null
    test_glob: "test/**/*_test.dart"
    exemplar:
      unit: test/manifest_hygiene_test.dart
    helpers: []
  example:
    cwd: example
    runner: flutter_test
    single: 'flutter test {file} --plain-name "{name}"'
    file: flutter test {file}
    suite: flutter test
    watch: null
    coverage: flutter test --coverage
    mutation: null
    acceptance: flutter test {file}
    property: null
    approval: null
    contract: null
    test_glob: "test/**/*_test.dart"
    exemplar:
      unit: test/presentation/money_format_test.dart
      acceptance: test/acceptance/identity_merge_acceptance_test.dart
    helpers:
      - test/support/stores.dart
      - test/support/repo_root.dart
verified: [single, file, suite, coverage, acceptance]
suite_baseline: green
suite_seconds: 96
---

# TDD Stack Profile

Detected stack: Flutter 3.50.1 / Dart 3.14 on macOS (x64). Two stacks share one
repository: the umbrella package at the root and the Flutter example app in
`example/`. The root suite is ~5 s; the example suite was 174 tests in 1m36s
under load (much faster when the host is idle).

## Conventions to match

- Tests live in `test/`, named `<surface>_test.dart`, and import
  `package:flutter_test/flutter_test.dart` (`test`, `group`, `expect`).
- No doubles library beyond `flutter_test` (`Fake`, `StreamController`,
  `noSuchMethod` doubles). Prefer the fleet's own fakes and mocks
  (`FakeGraphqlTransport`, `MockCommerceBrowserAgentPort`,
  `MockMarkdownConversionPort`, ...) once they are exported.
- Root unit exemplar: `test/manifest_hygiene_test.dart`.
- Example unit exemplar: `test/presentation/money_format_test.dart` (narrow
  barrel import with `hide`, small focused tests).
- Example acceptance exemplar: `test/acceptance/identity_merge_acceptance_test.dart`
  (composed services, one journey per test).
- Shared example helpers: `test/support/stores.dart` (registry store + adapter
  factories) and `test/support/repo_root.dart` (repo-root resolver). Reuse them
  instead of hand-rolling.

## Notes and constraints

- `flutter test {file} --plain-name "{name}"` reports `No tests match ...` and
  exits **0** when the name matches nothing. Confirm the expected test id appears
  in the output; never treat exit 0 alone as green.
- `flutter test --coverage` writes `coverage/lcov.info`.
- Mutation testing is not configured in the profile (`mutation: null`); the
  `zuraffa_mutation_gate` dev tool is used at the feature gate.
- No watch mode on this runner.
- The example suite is the authoritative inner-loop suite for example behaviors; a
  per-cycle full run is viable but slow under host load - prefer per-file runs.
- CI gates: `.github/workflows/{ci,mutation}.yml` (SHA-pinned). Note the known
  `zci app-gate` drift (doc/fleet-misfires.md M17, M18).
- The TUI console runs under the same example suite and as
  `dart run bin/commerce_tui.dart <command>`.

## Proposed constitution principle (not applied - needs approval)

> Test-first is mandatory: every behavior's failing test is written and observed
> failing before its implementation, and the evidence is recorded in the feature's
> cycle log.
