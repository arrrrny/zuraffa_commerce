# Quickstart: ZC-006

## Prerequisites

- Dart `^3.14.0`, Flutter `>=3.50.0` (macOS desktop enabled).
- The ZC-005 work present (this branch stacks on it).
- Local fleet checkouts with the git-ignored `pubspec_overrides.yaml`, or hosted dev releases.

## Setup

```bash
cd /Users/arrrrny/Developer/zuraffa_commerce
git checkout 006-xray-e2e-proofs
flutter pub get && cd example && flutter pub get
```

## Validate end-to-end

```bash
# 1. The E2E journeys in both hosts
cd example
flutter test test/xray/            # widget host
dart test test/xray/              # VM host

# 2. The six proof planes
flutter test test/proofs/

# 3. The matrix
flutter test test/matrix/

# 4. Release-build safety
flutter test test/xray/release_safety_test.dart

# 5. Every strict gate, recorded
cd .. && bash scripts/gates.sh && cat gates.jsonl
```

Expected: every journey green in both hosts; six planes demonstrated; every matrix cell green or `not-run` with a reason; `gates.jsonl` carries one line per gate with its real exit code.

## Demo scenarios

1. Break a route guard, run `test/xray/` -> the journey fails on the navigation assertion; restore -> green.
2. Flip a flag off in the composition -> the store-count assertion names the missing entity.
3. Edit one SDUI node -> the tree diff names exactly that node.
4. Inject a crash into the WAL -> recovery completes exactly once.
5. Open a subscription and abandon the journey -> the leak detector fails in teardown.
6. Run the matrix -> every language × currency × viewport cell is named in the output.

## Handoff to the pool

```bash
git push --no-verify
gh pr create --base master --head 006-xray-e2e-proofs
cd ~/Developer/forklift && ./ingest.sh arrrrny/zuraffa_commerce <PR> --pr
```

Note: stacked on the 004/005 branches until they merge; re-target and rebase before ingest.
