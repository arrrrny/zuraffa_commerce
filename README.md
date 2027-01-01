# zuraffa_commerce

The fat umbrella bundle for the Zuraffa v8 ecosystem: one dependency and one import for commerce, UI, plugins, AI, native and testing surfaces - plus `ZuraffaCommerceBundle`, a single `ZfaModule` that wires the whole commerce stack mock-first with a one-line live-Vendure swap.

```dart
import 'package:zuraffa_commerce/zuraffa_commerce.dart';
```

## Barrels

| Barrel | Group |
| --- | --- |
| `commerce.dart` | core + GraphQL + the commerce bundle and config |
| `ui.dart` | `zuraffa_flutter`, `zuraffa_ui`, `zuraffa_markdown`, `zuraffa_code_editor` |
| `plugins.dart` | auth, session, purchase, subscriptions, storage, minio, permissions, notifications, messaging, file picker, intents, webview, observability, dashboard |
| `ai.dart` | `zuraffa_agent` and `CommerceBrowserAgentPort` |
| `native.dart` | ffi, html-to-markdown, wasm, ocr, tesseract |
| `testing.dart` | the fleet testing surface and commerce mock fixtures |

Cross-package name collisions are resolved once, at the root: the first sub-barrel exported owns a name and later ones `hide` it (`test/export_conflicts_test.dart` pins the set).

## Quick start

```dart
// Mock-first: fully offline, deterministic, no endpoint needed.
final config = ZuraffaCommerceConfig();

// The one-line live swap: every registration stays identical.
final live = ZuraffaCommerceConfig(
  vendureEndpoint: Uri.parse('https://your-vendure.example/shop-api'),
);

final bundle = ZuraffaCommerceBundle(config: config);
```

`ZuraffaCommerceConfig` is a Zorphy-generated value; `isMockFirst` and `validate()` live in `ZuraffaCommerceConfigX`.

## Example

`example/` is the Shopify-like showcase app (five-tab shell, six markets, five scenario states). Run it:

```bash
cd example && flutter run -d macos
```

## X-Ray E2E

The showcase app and the package ship a 100% X-Ray E2E harness in
`example/lib/src/xray/`: `XrayTestClient` drives probes over an `XrayProbeTransport`
— `XrayInProcessTransport` headless (direct probe calls in the `dart test` isolate)
or `XrayVmServiceTransport` live (generated `ext.zuraffa.*` VM-service extensions
on a running app, `kZfaXrayExtensionPrefix = 'ext.zuraffa.'`), with the `UiNode`
tree/diff and `ext.zuraffa.agent.*` completing the surface. Tests live in
`example/test/xray/` (`zfa_xray_test.dart`, `live_xray_e2e_test.dart`,
`zfa_xray_ui_hook_test.dart`, `commerce_tab_shell_binding_test.dart`).

## Companion TUI

The CLI/TUI companion is `example/bin/commerce_tui.dart` (with
`tui_composition_flutter.dart` / `tui_composition_vm.dart`):

```bash
cd example
dart run bin/commerce_tui.dart orders
dart run bin/commerce_tui.dart flags toggle checkout_v2
dart run bin/commerce_tui.dart queues
dart run bin/commerce_tui.dart --help   # prints usage, exits 64
```

## Quality gates — 100% TDD, coverage & mutation

- **100% TDD**: every behavior has a red-green-refactor cycle under
  `specs/<n>/tdd/cycle-log.md`; `zfa tdd verify` audits test/pairing discipline.
- **100% coverage**: `zci coverage` at a 100% floor, ratcheted in
  `example/coverage-floor.txt` (100) and enforced by `scripts/check_coverage.sh`.
- **100% mutation**: `zuraffa_mutation_gate` (`--auto-scope --auto-workspace`),
  100% kill floor, scoped by `mutation-scope.xml`.
- **Registry / publish gates** (zero warnings / overrides / leakage):
  `dart pub publish --dry-run`, `zci publish-check --package zuraffa_commerce@<version>`,
  `zci manifest-check --profile app` (see `release-checklist.jsonl`).
- **Public surface / static**: `api.txt` goldens, `dart analyze --fatal-infos`,
  `dart format`; CI runs the SHA-pinned reusable workflows in
  `.github/workflows/` (`./scripts/local_ci.sh` locally).

## Development

### Vendure integration tests

`test/vendure/` covers the exported `zuraffa_graphql`/`zuraffa_vendure` surfaces against a local fake Shop API (an `HttpServer` that records requests and plays scripted GraphQL replies):

```bash
# offline: transport wire contract, headers, session, facade, resilience
flutter test test/vendure/

# live: needs the shop endpoint and an API key; skips without them
VENDURE_ENDPOINT=https://your-vendure.example/shop-api \
VENDURE_API_KEY=<key> \
flutter test test/vendure/live_vendure_test.dart
```

### Vendure Admin API access

The API key authorizes the Admin API as well as the Shop API. Vendure reads it
from its configured `apiKeyHeaderKey` (`vendure-api-key` by default, the same
header the SDK sends on the Shop API) on both APIs; an `Authorization: Bearer`
header is ignored, and a request sent that way runs unauthenticated and
answers `FORBIDDEN` for `{ channels { totalItems } }`. With the key in
`vendure-api-key`, the Admin API answers the query.

The API key's user carries the superadmin role on the server, so the remaining
requirement is a key that exists: the demo deployment on `commerce.zuraffa.com`
resets its database to a pristine state on every start, which deletes API keys.
A key must be created after the server boots (Admin API `createApiKey`) and is
lost on the next restart. ([#20](https://github.com/arrrrny/zuraffa_commerce/issues/20), followed up in [#39](https://github.com/arrrrny/zuraffa_commerce/issues/39) and [#63](https://github.com/arrrrny/zuraffa_commerce/issues/63).)

Admin API access also works with an admin login token: the `login` mutation on
`/admin-api` with `VENDURE_ADMIN_USERNAME`/`VENDURE_ADMIN_PASSWORD` returns the
`vendure-auth-token` header. The live test `the admin API authorizes the
superadmin API key` runs whenever `VENDURE_ENDPOINT`/`VENDURE_API_KEY` are set
and pins the API-key behavior.

Known gaps are tracked as repository issues.

- Local fleet resolution lives in a git-ignored `pubspec_overrides.yaml` (see `doc/fleet-misfires.md`); the published manifest carries hosted constraints only.
- Gates: `flutter test`, `dart analyze --fatal-infos`, `zci manifest-check`, `zfa doctor` / `zfa proof check`, `api_summary --check`; CI uses the SHA-pinned reusable workflows in `.github/workflows/`.
- Spec-driven work: `specs/` (spec, plan, tasks and TDD evidence per feature), `doc/fleet-misfires.md` (upstream fixes and temporary workarounds), `IMPLEMENTATION_PLAN.md` (the seven-phase roadmap).
