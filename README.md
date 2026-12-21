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

The API key is a Shop API credential in effect: `/shop-api` accepts it, while
`/admin-api` answers `FORBIDDEN` for `{ channels { totalItems } }` even though
the key is documented as superadmin. Whether the key is meant to be shop-only
is unresolved, and the role/permission decision lives server-side on
`commerce.zuraffa.com`, outside this repository ([#20](https://github.com/arrrrny/zuraffa_commerce/issues/20), followed up in [#39](https://github.com/arrrrny/zuraffa_commerce/issues/39)).

Admin API access is proven with an admin login token instead: the `login`
mutation on `/admin-api` with `VENDURE_ADMIN_USERNAME`/`VENDURE_ADMIN_PASSWORD`
returns the `vendure-auth-token` header. The live test `the admin API
authorizes the superadmin API key` pins the expected superadmin behavior; it
stays red until the key's role carries Admin API authorization.

Known gaps are tracked as repository issues.

- Local fleet resolution lives in a git-ignored `pubspec_overrides.yaml` (see `docs/fleet-misfires.md`); the published manifest carries hosted constraints only.
- Gates: `flutter test`, `dart analyze --fatal-infos`, `zci manifest-check`, `zfa doctor` / `zfa proof check`, `api_summary --check`; CI uses the SHA-pinned reusable workflows in `.github/workflows/`.
- Spec-driven work: `specs/` (spec, plan, tasks and TDD evidence per feature), `docs/fleet-misfires.md` (upstream fixes and temporary workarounds), `IMPLEMENTATION_PLAN.md` (the seven-phase roadmap).
