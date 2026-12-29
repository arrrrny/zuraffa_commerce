# Workaround: Dart-VM CLI cannot import the Flutter-coupled commerce composition

- **Slug:** `zuraffa-purchase-flutter-barrel`
- **Recorded:** 2026-12-29
- **Issues:** https://github.com/arrrrny/zuraffa_commerce/issues/165,
  https://github.com/arrrrny/zuraffa_purchase/issues/77
- **Status:** Active

## Why

`example/bin/commerce_tui.dart` must run on the plain Dart VM (`dart run
bin/commerce_tui.dart --help|queues`, REQ-10), while its composition is bound
to the Flutter-coupled `ZuraffaCommerceBundle` + `ZfaXray` (#128). Loading that
composition on the Dart VM fails:

- `lib/src/bundle/zuraffa_commerce_bundle.dart` imports the whole
  `lib/plugins.dart` barrel, which exports Flutter-dependent plugins
  (`zuraffa_intents`, `zuraffa_webview`) → `dart:ui`.
- `package:zuraffa_purchase/zuraffa_purchase.dart` exports
  `src/in_app_purchase_client.dart`, which imports
  `package:flutter/services.dart` → `dart:ui`
  (upstream `arrrrny/zuraffa_purchase#77`).

```text
Error: Dart library 'dart:ui' is not available on this platform.
```

## What

- `example/bin/commerce_tui.dart` selects its composition through a
  conditional import/export: `tui_composition_flutter.dart` on Flutter
  (`dart.library.ui`), `tui_composition_vm.dart` on the Dart VM.
- `example/bin/tui_composition_flutter.dart` keeps the exact
  `ZuraffaCommerceBundle` / `ZuraffaBootstrap` / `ZfaXray` composition the app
  and `commerce_tui_composition_test.dart` exercise.
- `example/bin/tui_composition_vm.dart` boots the same pure-Dart
  `ZuraffaBootstrap` store/WAL/outbox stack the bundle wires so `dart run`
  works with the same commands and queues.
- No tests were skipped, weakened, or commented out.

Inline marker:

```text
// WORKAROUND(zuraffa-purchase-flutter-barrel): https://github.com/arrrrny/zuraffa_purchase/issues/77 — .workarounds/zuraffa-purchase-flutter-barrel/workaround.md
```

## Proper implementation plan

1. Fix `arrrrny/zuraffa_purchase#77` (keep the package barrel pure Dart) and
   `arrrrny/zuraffa_commerce#165` (bundle imports only the module libraries it
   uses, so `commerce.dart` loads on the Dart VM).
2. Collapse the two composition files back into `example/bin/commerce_tui.dart`
   with a direct `package:zuraffa_commerce/commerce.dart` import, delete the
   conditional VM/Flutter files, and remove the inline marker.
3. Run the root analyze/tests and the example suite plus `dart run
   bin/commerce_tui.dart --help|queues`.
4. Delete this workaround directory.

## Exit criteria

- [ ] `arrrrny/zuraffa_commerce#165` and `arrrrny/zuraffa_purchase#77` landed
      and published.
- [ ] `example/bin/commerce_tui.dart` imports `commerce.dart` unconditionally
      and runs under `dart run` with one composition file.
- [ ] This workaround record is removed.
