---
detected_at: 966d56c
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
    mutation: 'dart run zuraffa_mutation_gate:zmutation_gate --auto-scope --auto-workspace --changed-since origin/master --out .dart_tool/mutation'
    acceptance: flutter test --tags acceptance --run-skipped {file}
    property: null
    approval: null
    contract: null
    test_glob: "test/**/*_test.dart"
    exemplar:
      unit: test/manifest_hygiene_test.dart
    helpers: []
verified: [single, file, suite, coverage, acceptance]
suite_baseline: green
suite_seconds: 66
---

# TDD Stack Profile

Detected stack: Flutter / Dart, single package at the
repository root. The `example/` Flutter app is a second stack: run its
suites from `example/` (`cd example && flutter test --concurrency=2 …`).

## Conventions to match

- Tests live in `test/`, named `<surface>_test.dart`, and import
  `package:flutter_test/flutter_test.dart` (`test`, `group`, `expect`).
- There is no doubles library configured beyond what `flutter_test` provides
  (`Fake`, `StreamController`, hand-written fakes). Prefer the fleet's own fakes
  (`FakeGraphQLPort`, `MockScenarioPolicy` fixtures) once they are exported.
- `test/manifest_hygiene_test.dart` is the current unit exemplar: it reads a
  repository artifact and asserts a constitution contract with `expect`.
- No shared fixture helpers exist yet. When they appear, record them here so the
  loop reuses them instead of hand-rolling.

## Notes and constraints

- `flutter test {file} --plain-name "{name}"` reports `No tests match ...` and
  exits **0** when the name matches nothing. The loop must confirm the expected
  test id appears in the output; never treat exit 0 alone as green.
- `flutter test --coverage` writes `coverage/lcov.info` for the root package;
  the example app's coverage is collected from `example/`.
- Mutation runs through `zuraffa_mutation_gate`: the profile command
  auto-discovers the workspace scope (`--auto-scope --auto-workspace`), so it
  is feature-agnostic. A feature that pins its own scope passes
  `--config/--run specs/<feature>/mutation-scope.xml` on that run; never pin a
  feature's scope in this repo-wide file.
- No watch mode is available on this runner (`flutter test` has none).
- `suite_seconds` is the last observed full-suite baseline; re-run
  `/skill:speckit-tdd-setup refresh` to re-time it.
- CI lives in `.github/workflows/` and is simulated locally with
  `./scripts/local_ci.sh`; a per-slice `flutter test` stays the fast authority.
