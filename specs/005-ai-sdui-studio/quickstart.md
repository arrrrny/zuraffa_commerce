# Quickstart: ZC-005

## Prerequisites

- Dart `^3.14.0`, Flutter `>=3.50.0` (macOS desktop enabled).
- Local fleet checkouts under `~/Developer` with the repo's git-ignored `pubspec_overrides.yaml`, or hosted dev.49 releases.
- The ZC-004 identity stack merged (this branch is stacked on it).

## Setup

```bash
cd /Users/arrrrny/Developer/zuraffa_commerce
git checkout 005-ai-sdui-studio
flutter pub get && cd example && flutter pub get
```

## Validate the feature end-to-end

```bash
# 1. Example suite (unit + widget + acceptance)
cd example && flutter test

# 2. The AI assistant acceptance
flutter test test/acceptance/concierge_acceptance_test.dart
flutter test test/acceptance/agent_copywriter_acceptance_test.dart

# 3. The TUI console on the Dart VM
dart test test/console/

# 4. TDD audit
zfa tdd verify --feature specs/005-ai-sdui-studio

# 5. Mutation gate on changed files
zuraffa_mutation_gate --auto-scope --auto-workspace
```

Expected: all green. The TDD audit records `PASS_WITH_GAPS`: the 24 test-after
behaviors (U5, A1-A23) are waived under the fleet backfill clause - see
`tdd/verification.md` and the PR body's per-behavior waiver lines.

## Demo scenarios

1. **Concierge**: ask "trail shoes under 140 EUR in stock" -> proposals; approve one -> cart +1; reject another -> unchanged.
2. **Copywriter**: draft a promo for two products twice -> identical drafts; publish explicitly -> catalog changes.
3. **Scan**: receipt fixture -> total prefills the return claim; barcode fixture -> product opens; garbage fixture -> typed failure.
4. **HTML import**: paste supplier HTML with scripts -> Markdown without scripts, table kept, conversion runs through the pool.
5. **WASM promo**: tier discount + VAT rule -> totals; infinite-loop rule -> typed timeout within the bound.
6. **Studio**: edit one node -> validation passes and the preview diff shows exactly that node; invalid edit -> path reported, last valid tree kept.
7. **TUI**: `dart run bin/commerce_tui.dart orders`, `flags toggle checkout_v2`, `queues` -> depths equal the stores.
8. **Browser seam**: price-match against the mock -> deterministic competitor price.

## Handoff to the pool

```bash
git push --no-verify
gh pr create --base master --head 005-ai-sdui-studio
cd ~/Developer/forklift && ./ingest.sh arrrrny/zuraffa_commerce <PR> --pr
```

Note: this branch is stacked on `004b-app-integration` until #15/#16 merge; re-target and rebase before ingest.
