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

## Notes

- `pubspec_overrides.yaml` is machine-local and git-ignored; it is where every
  temporary resolution workaround lives so the published manifest stays clean.
- M1, M2 and M3 are the only entries that change what the umbrella can expose.
  M4-M6 are pinned or documented and do not block the surface.
