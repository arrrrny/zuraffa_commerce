# Quickstart: ZC-007

## Prerequisites

- Dart `^3.14.0`, Flutter `>=3.50.0`.
- Earlier phases present (this branch stacks on ZC-006).
- A pub.dev token only for the final, human-authorized publish.

## Validate end-to-end

```bash
cd /Users/arrrrny/Developer/zuraffa_commerce
git checkout 007-release-packaging
flutter pub get

# 1. The publish preflight (records each result)
bash scripts/release_checklist.sh
cat release-checklist.jsonl

# 2. The live-endpoint swap
cd example && flutter test test/acceptance/vendure_swap_acceptance_test.dart

# 3. The docs commands (each one runs as written)
bash ../scripts/release_checklist.sh --docs-only
```

Expected: the dry-run reports zero warnings, both package checks pass, the swap test proves the configured endpoint is used, an unreachable one fails typed, and the mock stays deterministic.

## Demo scenarios

1. Inject a `dependency_overrides` entry -> `zci manifest-check` fails; remove it -> passes.
2. Point the config at a local stub server -> requests hit it.
3. Point it at `http://127.0.0.1:1/graphql` -> typed failure naming the endpoint.
4. Read the README -> every barrel has a snippet; run one -> it works.
5. Launch the TUI as documented -> the console starts.

## The human-gated release

The agent stops after the preflight and the docs/validation. On the maintainer's authorization:

```bash
dart pub publish
git tag <version> && git push origin <version>
```

## Handoff to the pool

```bash
git push --no-verify
gh pr create --base master --head 007-release-packaging
cd ~/Developer/forklift && ./ingest.sh arrrrny/zuraffa_commerce <PR> --pr
```

Note: stacked on the 004/005/006 branches until they merge; re-target and rebase before ingest.
