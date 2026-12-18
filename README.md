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

### Importing one surface

```dart
import 'package:zuraffa_commerce/commerce.dart';  // core, GraphQL, Vendure, the bundle
import 'package:zuraffa_commerce/ui.dart';        // Flutter widget kit
import 'package:zuraffa_commerce/plugins.dart';   // auth, storage, media, notifications, ...
import 'package:zuraffa_commerce/ai.dart';        // the agent + the browser-agent port
import 'package:zuraffa_commerce/native.dart';    // FFI, WASM, OCR
import 'package:zuraffa_commerce/testing.dart';   // fakes and harnesses - tests only
```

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

## Walkthroughs

### X-Ray end-to-end

The debug-only probe reports route, tree and store state; the suite asserts them.

```bash
cd example && flutter test test/xray/
```

In a release build the probe registers nothing and is tree-shaken (`ZFA020`) - pinned by `test/xray/release_safety_test.dart`.

### Terminal store-admin console

```bash
cd example
dart run bin/commerce_tui.dart orders
dart run bin/commerce_tui.dart flags toggle checkout_v2
dart run bin/commerce_tui.dart queues
```

### Live Vendure swap

```dart
final bundle = ZuraffaCommerceBundle(
  config: ZuraffaCommerceConfig(
    vendureEndpoint: Uri.parse('https://your-vendure.example/shop-api'),
  ),
);
```

Only the GraphQL transport changes; every other registration stays identical, and the swap is validated by `example/test/acceptance/vendure_swap_acceptance_test.dart`.

### Demo scenarios

`cd example && flutter run -d macos` - the five-tab shell (Home, Search, Cart, Dashboard, Account), six markets with their currencies, and the five scenario states (happy path, empty, failure, timeout, cancelled) selectable on the Dashboard tab.

## Example

`example/` is the Shopify-like showcase app (five-tab shell, six markets, five scenario states). Run it:

```bash
cd example && flutter run -d macos
```

## Development

- Local fleet resolution lives in a git-ignored `pubspec_overrides.yaml` (see `docs/fleet-misfires.md`); the published manifest carries hosted constraints only.
- Gates: `flutter test`, `dart analyze --fatal-infos`, `zci manifest-check`, `zfa doctor` / `zfa proof check`, `api_summary --check`; CI uses the SHA-pinned reusable workflows in `.github/workflows/`.
- Spec-driven work: `specs/` (spec, plan, tasks and TDD evidence per feature), `docs/fleet-misfires.md` (upstream fixes and temporary workarounds), `IMPLEMENTATION_PLAN.md` (the seven-phase roadmap).
