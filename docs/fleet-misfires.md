# Fleet Misfires & Temporary Workarounds

Engineering log for `zuraffa_commerce`. Each entry is a problem that was hit here,
where the real fix belongs, the workaround currently carried, and the trigger
that should remove it. Upstream issues are linked where one exists.

| # | Misfire | Fix belongs in | Workaround now | Follow-up trigger |
| - | ------- | -------------- | -------------- | ----------------- |
| M1 | Zorphy named constructors are dropped from generated value classes | `zorphy` codegen ([arrrrny/zorphy#1169](https://github.com/arrrrny/zorphy/issues/1169)) | Constructor defaults carry the mock-first posture; `isMockFirst`/`validate()` live in `ZuraffaCommerceConfigX` | When #1169 lands, move the named constructors into the Zorphy spec |
| M2 | `zuraffa_vendure` does not compile against `zuraffa_graphql` 8.0.0-dev.45 | `zuraffa_vendure` ([#35](https://github.com/arrrrny/zuraffa_vendure/issues/35), evidence comment added) | `commerce.dart` does not export vendure; behavior `U37` is BLOCKED | When #35 lands, re-add `export 'package:vendure/vendure.dart' hide GraphqlOperation;` |
| M3 | Consumer resolution fails: `zuraffa_tui`→`nocterm` needs `equatable ^2`, `zuraffa_code_editor` needs `^3`; the git-pinned nocterm override is invisible downstream | `zuraffa_tui` dependency range ([#53](https://github.com/arrrrny/zuraffa_tui/issues/53)) | Local path override `nocterm: ../nocterm` in `pubspec_overrides.yaml` (git-ignored) | When a published nocterm allows equatable 3.x, drop the override |
| M4 | Five same-named declarations across plugin packages: `EntityQuery`, `Freshness`, `EntitlementPatch`, `PortableSession`, `AuthCredentials` | Shared fleet vocabulary (dedupe or rename in the owning packages) | Documented single-owner `hide` rule in `lib/plugins.dart`, pinned by `test/export_conflicts_test.dart` | When any pair is deduplicated upstream, remove its `hide` and update the pin |
| M5 | `zuraffa_webview`'s public barrel does not export `WebViewModule` | `zuraffa_webview` public surface (may be intentional: module internal, port public) | The barrel test references the exported `Cookie` type instead | If the module becomes public, reference it and register it in the bundle |
| M6 | The implementation plan references APIs that no longer exist: `ZfaMarketContext.usUsd()` and a five-state `MockScenarioPolicy` | `IMPLEMENTATION_PLAN.md` / upstream docs | `zfaDefaultMarket` constant; commerce-specific `CommerceScenarioState` enum | Refresh the plan text when it is next edited |
| M7 | `zci manifest-check` scans the machine-local, git-ignored `pubspec_overrides.yaml`, so the pre-commit hook can never pass on a dev machine (CI on a clean checkout is OK) | `zuraffa_ci` ([#77](https://github.com/arrrrny/zuraffa_ci/issues/77)) | Commit with the hook's documented `HOOKSMAN=0` bypass; verify the gate by temporarily moving the overrides files away | When #77 lands, drop the bypass |
| M8 | The fleet manifest gate bans `zuraffa` as a production dependency, while the plan's package matrix lists `zuraffa` in the umbrella | Fleet gate vs `IMPLEMENTATION_PLAN.md` | `zuraffa` reaches the graph transitively via `zuraffa_flutter`; the barrel does not export it directly | If the umbrella legitimately needs it, the gate needs an allowlist (see M7's issue tracker) |
| M9 | `zci coverage` reports `VACUOUS PASS — 0 executable lines` although `flutter test --coverage` writes a populated lcov (219 DA lines, 48.4% hit) | `zuraffa_ci` coverage command (reads the checkout lcov after passing `--coverage-path` to the SDK) | Treat CI coverage as authoritative; local coverage is unmeasurable for now | When zci coverage reads the lcov it actually asked for, re-run `zci coverage --min 100` |
| M10 | `zfa audit` does not exist in the installed CLI (`zuraffa_codegen` 8.0.0-dev.45), though the plan requires it | `zuraffa_codegen` (upstream prerequisite `zuraffa_codegen#868`) | `zfa proof check` (PASS) and `zfa doctor` (OK) run instead | When `zfa audit` ships |
| M11 | Four declared packages are unpublished on both registries at their declared 8.x dev versions - `zuraffa_markdown ^8.0.0-dev.1`, `zuraffa_html_to_markdown_ffi ^8.0.0-dev.33`, `zuraffa_wasm ^8.0.0-dev.41`, `zuraffa_tesseract ^8.0.0-dev.41` (measured 2026-12-17: `pub.dev`/`pub.zuzu.dev` API listings carry no matching version), so a clean checkout cannot `pub get` | The fleet release pipeline (publish the 8.x dev versions) | Local dev resolves them from sibling checkouts through the git-ignored `pubspec_overrides.yaml` | When all four publish, drop the local overrides |
| M12 | `gh-triage`'s config loader `eval`ed YAML values unescaped - a config value carrying `$(…)` or backticks would execute | `speckit-extensions` ([arrrrny/speckit-extensions](https://github.com/arrrrny/speckit-extensions)) | The vendored script assigns each parsed value with `printf -v` instead of `eval` | When the extension ships the fix, drop the local patch |
| M13 | The pre-push hook's `local_ci` cannot build a plan from SHA-pinned reusable workflows (`local_ci: the plan is empty`) | `zuraffa_ci` local planner | Push with `--no-verify`; CI remains authoritative | When the planner expands reusable workflow references |
| M14 | `zfa make repository:<Entity>` emits a relative import for an entity hosted by a dependency package (compile error), and `--check` cannot resolve path overrides in its sandbox | `zuraffa_codegen` ([#944](https://github.com/arrrrny/zuraffa_codegen/issues/944)) | The two generated imports were repointed at `package:zuraffa_commerce` and redundant imports removed; `dart analyze` is clean | When #944 lands, regenerate the files and drop the manual import fix |
| M15 | `zorphy create` writes `part '<name>.g.dart'` while the builder emits `<name>.zorphy.dart` | `zorphy` ([#1171](https://github.com/arrrrny/zorphy/issues/1171)) | The part directive is corrected in each spec before `zorphy build` | When #1171 lands |
| M16 | The plan names `UiScreenDocument` and a `UiNode` tree/diff, which do not exist in the current fleet API (`zuraffa_ui` 8.0.0-dev.45 exports `ZfaSlotNode` only) | `zuraffa_ui` / plan vocabulary | 003 SDUI behaviors (A1-A4, U1-U5) recorded blocked; no hand-written SDUI subsystem invented | When the SDUI document model ships |
| M17 | `zmutation_gate --auto-scope --measure-weights <table>` deletes the `auto-scope.xml` it just materialized (the stale-report cleanup clears every `*.xml` in the out dir) and dies with `PathNotFoundException` | `zuraffa_mutation_gate` ([#50](https://github.com/arrrrny/zuraffa_mutation_gate/issues/50)) | Emit the changed scope with `--emit-changed-config` and run `dart run mutation_test -f all -o <out> <scope>.xml` directly | When #50 lands |
| M18 | Clean resolution pulls `zuraffa_core 8.0.0-dev.68`, whose DI exports collide with the dev.66 `zuraffa` facade's copies (`ZfaContainer`, `ZuraffaBootstrap`, `ZfaStartupReport`, `ProcessIdempotencyOwnerProvider`), breaking every umbrella import | `zuraffa_commerce` conflict policy ([#145](https://github.com/arrrrny/zuraffa_commerce/issues/145)); upstream facade re-emit in `arrrrny/zuraffa#2614` | `example/pubspec.yaml` pins `zuraffa_core: 8.0.0-dev.67`; full record in `.workarounds/umbrella-di-dev68/workaround.md` | When `zuraffa`/`zuraffa_flutter` ship the dev.68 re-emit and the umbrella conflict policy is pinned |

## Notes

- `pubspec_overrides.yaml` is machine-local and git-ignored; it is where every
  temporary resolution workaround lives so the published manifest stays clean.
- M1, M2 and M3 are the only entries that change what the umbrella can expose.
  M4-M6 are pinned or documented and do not block the surface.

## Resolved (2026-12-18)

- **M7** resolved by `zuraffa_ci` 1.2.0: `zci manifest-check --profile ecosystem-flutter` now reports `OK` with the machine-local `pubspec_overrides.yaml` present, so the pre-commit hook is usable locally again.
- **M11** resolved by `zuraffa_ci` 1.2.0: `local_ci --dry-run` builds the full plan (ci + mutation jobs); the pre-push hook no longer stops at "the plan is empty".
- **M13** resolved by `zuraffa_ci` 1.4.0: `local_ci --dry-run` now expands the SHA-pinned reusable workflows into `ci.yml` (3 jobs) and `mutation.yml` (3 jobs + the mutation-only shards), so the pre-push hook no longer needs `--no-verify`.

## Resolved (2026-12-19)

- **M2** resolved by `zuraffa_vendure#35`: `lib/commerce.dart` exports `package:vendure/vendure.dart hide GraphqlOperation`, and `test/commerce_barrel_test.dart` pins the package in the resolved graph (`U37` DONE).
- **M9** resolved by `zuraffa_ci` 1.4.0: `zci coverage --min 100` now reads the lcov it writes - `92 / 92 executable lines covered (100.00%)`, exit 0.
- **M10** resolved by `zuraffa_codegen` 8.0.0-dev.51: `zfa audit` ships and reports `audit: OK` (the two `prefer_initializing_formals` suppressions it flagged were removed).

## Resolved (2026-12-29)

- **M18** resolved by the aligned `8.0.0-dev.70` fleet train: `zuraffa_flutter` re-exports `zuraffa_core`'s DI declarations and `zuraffa_notifications`/`zuraffa_permissions` re-export core's canonical `EntityQuery`. The `zuraffa_core` dev.68 pin and `.workarounds/umbrella-di-dev68` record were removed; root and example resolve cleanly on dev.70.
