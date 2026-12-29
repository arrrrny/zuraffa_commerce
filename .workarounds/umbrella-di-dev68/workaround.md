# Workaround: umbrella DI conflict on `zuraffa_core` 8.0.0-dev.68

- **Slug:** `umbrella-di-dev68`
- **Recorded:** 2026-12-28
- **Issue:** https://github.com/arrrrny/zuraffa_commerce/issues/145
- **Upstream tracker:** https://github.com/arrrrny/zuraffa/issues/2614
- **Status:** Active

## Why

A clean `flutter pub get` (no local `pubspec_overrides.yaml`) resolves
`zuraffa_core 8.0.0-dev.68` because the umbrella allows `^8.0.0-dev.58`. That
release carries the #562 DI move: `zuraffa_core` now exports `ZfaContainer`,
`ZuraffaBootstrap`, `ZfaStartupReport`, and `ProcessIdempotencyOwnerProvider`.
The still-dev.66 `zuraffa` facade pulled in through `zuraffa_flutter` exports
its own copies of the same four names. Compiling `lib/zuraffa_commerce.dart`
(or any file importing `package:zuraffa_commerce/zuraffa_commerce.dart`) then
fails with ambiguous-export errors:

```text
lib/zuraffa_commerce.dart:14:1: Error: 'ProcessIdempotencyOwnerProvider' is exported from both 'package:zuraffa/src/data/providers/process_idempotency_owner_provider.dart' and 'package:zuraffa_core/src/di/process_idempotency_owner_provider.dart'.
lib/zuraffa_commerce.dart:14:1: Error: 'ZfaContainer' is exported from both 'package:zuraffa/src/di/zfa_container.dart' and 'package:zuraffa_core/src/di/zfa_container.dart'.
lib/zuraffa_commerce.dart:14:1: Error: 'ZuraffaBootstrap' is exported from both 'package:zuraffa/src/di/zuraffa_bootstrap.dart' and 'package:zuraffa_core/src/di/zuraffa_bootstrap.dart'.
lib/zuraffa_commerce.dart:14:1: Error: 'ZfaStartupReport' is exported from both 'package:zuraffa/src/di/zuraffa_bootstrap.dart' and 'package:zuraffa_core/src/di/zuraffa_bootstrap.dart'.
```

The same failure breaks the root `test/export_conflicts_test.dart` and the
example verification suite. The workaround keeps the example on the coherent
dev.66 train while the upstream facade re-emit lands.

## What

- `example/pubspec.yaml`: pinned `zuraffa_core` from `^8.0.0-dev.58` to
  `8.0.0-dev.67`, the last pre-DI-move core release. It matches the
  `zuraffa_core@8.0.0-dev.67` proof headers in the generated durable stores
  (`jsonl_durable_storage.dart`, `sqlite_durable_storage.dart`, which fail
  `zci manifest-check` on any other version) and avoids the duplicate DI
  exports in `zuraffa`/`zuraffa_flutter` `8.0.0-dev.66`.
- No tests were skipped, weakened, or commented out.
- `example/test/example_verification_test.dart` now passes all 10 requirements
  under the pin, including the single-umbrella-import check in REQ-01.

Inline marker:

```text
# WORKAROUND(umbrella-di-dev68): https://github.com/arrrrny/zuraffa_commerce/issues/145 — .workarounds/umbrella-di-dev68/workaround.md
```

## Proper implementation plan

1. Wait for `arrrrny/zuraffa` to publish the dev.68 facade re-emit tracked by
   `arrrrny/zuraffa#2614` (and the corresponding `zuraffa_flutter` release).
2. Restore `zuraffa_core: ^8.0.0-dev.58` (or the aligned train constraint) in
   `example/pubspec.yaml` and remove the inline marker.
3. Fix `lib/zuraffa_commerce.dart` conflict policy if any duplicate remains
   (explicit `hide` clause or bounded dependency constraint), and pin it in
   `test/export_conflicts_test.dart`.
4. Run clean-resolution gates: root `flutter pub get` + `flutter test
   --concurrency=2 test/export_conflicts_test.dart`, then the example
   verification and full example suite.
5. Delete this workaround directory.

## Exit criteria

- [ ] `arrrrny/zuraffa#2614` (and the `zuraffa_flutter` re-emit) has shipped.
- [ ] A clean `flutter pub get` resolves without duplicate DI exports for
      `zuraffa_commerce`.
- [ ] Root `test/export_conflicts_test.dart` and `test/acceptance/umbrella_import_test.dart`
      pass on a clean checkout.
- [ ] `example/pubspec.yaml` no longer contains the `zuraffa_core` pin or the
      `WORKAROUND(umbrella-di-dev68)` marker.
- [ ] This workaround record is removed.
