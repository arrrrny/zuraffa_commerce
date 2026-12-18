# Quickstart Validation: ZC-001 Umbrella Bundle + Clean-Room `example/` Scaffold

Prerequisites: macOS host with Flutter 3.50.1 / Dart 3.14, the local Zuraffa fleet checkouts under `~/Developer`, and the `zfa`/`zorphy`/`zci` CLIs on `PATH`.

## 1. Resolve the workspace

```bash
cd zuraffa_commerce
flutter pub get
(cd example && flutter pub get)
```

Expected: resolution succeeds using the local sibling checkouts (via the git-ignored `pubspec_overrides.yaml`), and `pubspec.yaml` itself still shows only hosted constraints.

## 2. Verify the published manifest stays clean

```bash
dart run zuraffa_ci:zci manifest-check --profile ecosystem-flutter
```

Expected: PASS with zero `pub.zuzu.dev` dependencies and zero `dependency_overrides` in the published manifest.

## 3. Verify the umbrella surface

```bash
dart test test/barrels_test.dart
```

Expected: every sub-barrel imports and resolves; representative symbols from every bundled package are reachable from the root barrel; no conflicting re-export.

## 4. Verify the bundle and the 1-line swap

```bash
dart test test/bundle_test.dart test/config_test.dart test/commerce_browser_agent_port_test.dart
```

Expected: mock-first boot needs no network; `liveVendure(endpoint)` changes only the GraphQL transport; unreachable endpoint yields typed failure; the port adapter passes all five mock scenario states.

## 5. Run the example app

```bash
cd example
flutter run -d macos
```

Expected: app boots through `ZuraffaBootstrap`, mounts the initial tab of the tab shell, and `zfa_xray.dart` is available in debug/profile.

## 6. Day-1 X-Ray smoke E2E

```bash
cd example
flutter test test/xray/bootstrap_smoke_test.dart
dart test test/xray/bootstrap_smoke_vm_test.dart
```

Expected: both hosts assert bootstrap completion and initial tab mount through `XrayTestClient`; release-mode audit asserts the probe is unregistered (`ZFA020`).

## 7. Full quality gate

```bash
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos lib test example
dart run api_summary:api_summary --check api.txt
dart run zuraffa_codegen:zfa doctor
dart run zuraffa_codegen:zfa audit
dart run zuraffa_codegen:zfa tdd verify
dart run zuraffa_ci:zci coverage --min 100
dart run zuraffa_mutation_gate:zmutation_gate --auto-scope --auto-workspace --min-kill-rate 100
./scripts/local_ci.sh
```

Expected: every gate green. CI (`.github/workflows/ci.yml`, `mutation.yml`) runs the same pinned workflows on the PR.

## 8. Negative checks (prove the gates bite)

- Add a public symbol without regenerating `api.txt` → the API check fails.
- Add `dependency_overrides` to the published `pubspec.yaml` → manifest check fails.
- Register an X-Ray extension unconditionally → release audit fails.
- Hand-edit a generated `*.zorphy.dart` part → `zfa audit` fails.
