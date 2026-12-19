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
    mutation: 'dart run zuraffa_mutation_gate:zmutation_gate --config specs/004-identity-merchant-dashboard/mutation-scope.xml --run specs/004-identity-merchant-dashboard/mutation-scope.xml --out .dart_tool/mutation-004-bd9ccfda'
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

Detected stack: Flutter 3.50.1 / Dart 3.14 on macOS (x64), single package at the
repository root. The `example/` Flutter app is a second stack; it does not exist
yet and gets its own entry when it does (`/skill:speckit-tdd-setup refresh`).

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
- `flutter test --coverage` writes `coverage/lcov.info`. It is empty while
  `lib/` has no source, so coverage is verified as a command but its numbers are
  only meaningful once the umbrella sources exist.
- Mutation testing is not yet runnable: `zuraffa_mutation_gate` is a dev
  dependency, but there is no `lib/` source to scope it to. Recorded as `null`
  until the first source file lands.
- No watch mode is available on this runner (`flutter test` has none).
- The full suite is ~5 seconds, so a per-cycle full run is cheap.
- CI config does not exist yet in this repository; the local `flutter test` is
  the authoritative suite command until `.github/workflows/` lands.
