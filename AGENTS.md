<!-- fleet-agents-pointer:begin -->
# ⚠️ FLEET RULES — LOAD ~/.agents/AGENTS.md FIRST

Before applying any rule in this file, load and follow `~/.agents/AGENTS.md`
— the fleet-level rules file every machine carries (synced from
`arrrrny/skills`, the single source of truth, by `sync-skills` inside
`kimi-code-update`, 3x/day). It owns the fleet-wide HARD RULES: the
skills-sync rule (every merge-PR task must check the repo's exposed skills —
create or update them on exported-behavior changes — and auto-PR them to
`arrrrny/skills`), the English-only response rule, the GitHub account
spelling (`arrrrny` = a + exactly 4 r's + ny), and the machine bootstrap
contract (`arrrrny/scripts` + `arrrrny/skills`). Future fleet-wide rule
changes are made ONCE in that file — never by editing every repo. Where this
file and the fleet file disagree, the fleet file wins unless this file is
MORE restrictive for this repo.
<!-- fleet-agents-pointer:end -->

<!-- misfire-rule:begin -->
## ZURAFFA MISFIRE RULE (HARD, NON-NEGOTIABLE — HARDCODED TOP RULE)

**On ANY misfire (test failure, compilation error, runtime crash, unexpected output) related to zuraffa:**

1. **STOP IMMEDIATELY** on the first misfire.
2. **Report the issue** to zuraffa GitHub (`arrrrny/zuraffa`) with: the command that failed, expected vs actual output, and root cause.
3. **Continue with a workaround** to make the task pass (e.g., skip the failing test, use an alternative approach, or mock the failing component).
4. **Track the workaround rigidly** in the git-tracked `.workarounds/<slug>/workaround.md` folder (prefer `/skill:speckit-workaround-record`) with **why** (the misfire + root cause), **what** (exact files, lines, symbols, or skipped tests changed), the **opened GitHub issue link**, the **proper implementation plan**, and **exit criteria** — AND add an inline `WORKAROUND(<slug>): <issue-url> — .workarounds/<slug>/workaround.md` comment at every workaround site in the code.

**On ANY misfire related to the repo itself (not zuraffa):**

1. **STOP IMMEDIATELY** on the first misfire.
2. **Report the issue** to the repo's GitHub with full details.
3. **Continue with a workaround** to make the task pass.
4. **Track the workaround rigidly** in the git-tracked `.workarounds/<slug>/workaround.md` folder (prefer `/skill:speckit-workaround-record`) with **why**, **what**, the **opened GitHub issue link**, the **proper implementation plan**, and **exit criteria** — AND add an inline `WORKAROUND(<slug>): <issue-url> — .workarounds/<slug>/workaround.md` comment at every workaround site in the code.

When the upstream/tracking issue is resolved, remove the workaround and land the proper implementation with `/skill:workaround-whole <slug>`.

This rule takes precedence over all other rules. Never skip a misfire, rationalize it away, or leave an untracked workaround in code.
<!-- misfire-rule:end -->

# AGENTS.md — `zuraffa_commerce` Constitution (Full Zuraffa v8 Ecosystem Umbrella + Rich Showcase App)

> **Status:** Authoritative constitution for `arrrrny/zuraffa_commerce` (`zuraffa_commerce` published package + `example/` Shopify-like showcase app).
> **Default Branch:** `master` (never `main`).

---

## 1. Purpose & Package Topology

1. **Fat Umbrella Bundle (`lib/zuraffa_commerce.dart` + sub-barrels):**
   `zuraffa_commerce` is a published `pub.dev` umbrella package barrel-exporting **every public Zuraffa v8 fleet package** (`commerce.dart`, `ui.dart`, `plugins.dart`, `ai.dart`, `native.dart`, `testing.dart`), plus `ZuraffaCommerceBundle` (`ZfaModule`) wiring all modules with mock-first defaults in one call:
   - Core & UI: `zorphy_annotation`, `zuraffa_core`, `zuraffa`, `zuraffa_flutter`, `zuraffa_ui`
   - Commerce & GraphQL: `zuraffa_graphql`, `zuraffa_vendure`
   - Identity, Storage & Ops: `zuraffa_auth`, `zuraffa_session`, `zuraffa_purchase`, `zuraffa_subscriptions`, `zuraffa_storage` (`zuraffa_sqlite`), `zuraffa_minio`, `zuraffa_permissions`, `zuraffa_notifications`, `zuraffa_messaging`, `zuraffa_file_picker`, `zuraffa_intents`, `zuraffa_webview`, `zuraffa_observability`, `zuraffa_dashboard`
   - AI, Native, WASM & Terminal: `zuraffa_agent`, `zuraffa_markdown`, `zuraffa_code_editor`, `zuraffa_html_to_markdown_ffi`, `zuraffa_ffi`, `zuraffa_wasm`, `zuraffa_ocr`, `zuraffa_tesseract`, and `zuraffa_tui` (showcase CLI/TUI companion in `example/`)
2. **Rich Shopify-Like Example App (`example/`):**
   Exercises **all** bundled Zuraffa fleet packages in realistic storefront, checkout, merchant dashboard, AI shopper/assistant, OCR/Tesseract scanner, FFI HTML-to-Markdown import, WASM promo/VAT rules, SDUI code studio, and TUI admin workflows. Not `zik_zak` — a pure clean-room demonstration of the full ecosystem.

---

## 2. Non-Negotiable Rules

1. **Zero Legacy Dependencies (BANNED):**
   ZERO `go_router`, ZERO `get_it`, ZERO `provider`, ZERO `hive_ce`, ZERO `hive_ce_generator`, ZERO `json_serializable`, ZERO `zuraffa_inappwebview`.
2. **100% `zorphy` & `zfa` CLI Generation — Never Hand-Write Domain or Use Cases:**
   - Every entity, value object, and `@ZorphyIntent` MUST be generated with `zorphy create` + `zorphy build` into colocated `*.zorphy.dart` parts (zero `part '*.g.dart';`, zero hand edits).
   - Every repository, controller, use case, `AppComposition`, and router MUST be generated with `zfa make` / `zfa app` (zero hand-written domain/use-case files; `zfa doctor` / `zfa audit` clean).
3. **Zero-`go_router` Navigator 2.0 Routing & Zero-`get_it` Compile-Time DI:**
   - Routing uses generated `ZfaRouterDelegate`, `ZfaRouteInformationParser`, and `ZfaTabShellNavigator` implementing `ZfaNavigationPort` (`@ZfaRoute`, `ZfaRouteGuard`).
   - Dependency injection uses compile-time constructor-injected `AppComposition` + `ZfaModule` + `ZuraffaBootstrap` + `ZfaScope` (`zuraffa_flutter`).
4. **Single-Registry (`pub.dev`) Hygiene:**
   Published `zuraffa_commerce` `pubspec.yaml` MUST contain zero `pub.zuzu.dev` dependencies and zero `dependency_overrides` (`zci manifest-check` clean; zero `reverse-registry-leakage`). Private packages (`zuraffa_browser_core` / `zuraffa_browser_agent`) remain abstracted behind `CommerceBrowserAgentPort` until published on `pub.dev`.
5. **Mock-First `zuraffa_vendure` with 1-Line Live Swap:**
   Every commerce flow runs 100% offline/deterministically on `FakeGraphQLPort` + `MockScenarioPolicy` + `MockPiProvider` cassettes and 176-country `ZfaMarketContext` / `ZfaMoney`, swappable to a future live Vendure endpoint via `ZuraffaCommerceConfig(vendureEndpoint: ...)`.
6. **100% TDD, 100% Coverage, 100% Mutation Gate & 100% X-Ray E2E:**
   - Enforce `zfa tdd verify` (red-green-refactor cycle logs) on every PR.
   - Enforce `zci coverage` (**100%** executable line coverage), `zuraffa_ci` (`zci app-gate`, `scripts/local_ci.sh`, SHA-pinned `reusable-flutter.yml` / `reusable-zuraffa-app.yml`), `zuraffa_mutation_gate` (`reusable-mutation.yml` + `--auto-scope --auto-workspace`, **100%** kill floor), and `api.txt` public-surface goldens.
   - `example/coverage-floor.txt` carries the measured floor as a ratchet (now 100), enforced by `scripts/check_coverage.sh` from the example CI job. The previously uncovered line (the `Err` arm of the demo composition in `example/lib/app.dart`) is covered: the unwrap lives in `monetizationFrom`, whose `Ok` and `Err` arms are pinned by `example/test/application/checkout/monetization_test.dart`.
   - Enforce **100% X-Ray E2E** via `example/lib/src/xray/zfa_xray.dart` (`XrayTestClient`, `ext.zuraffa.*`, `UiNode` tree/diff, `ext.zuraffa.agent.*`) and release-mode tree-shaking (`ZFA020`).
7. **Typed Failures & Zero `StringBuffer` Codegen:**
   Zero bare `catch (e)` without an `on` clause; boundaries return `Result<T, AppFailure>` cleanly.
8. **Branch Convention:**
   Default branch is **`master`** (`git` history stays clean, `git push` targets feature branches -> PR -> `master`).
