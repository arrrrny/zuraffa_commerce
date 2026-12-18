# Quickstart: ZC-004

## Prerequisites

- Dart `^3.14.0`, Flutter `>=3.50.0` (macOS desktop enabled).
- Local fleet checkouts under `~/Developer` with the repo's `pubspec_overrides.yaml` (git-ignored) pointing at them; otherwise `flutter pub get` resolves hosted dev.49 releases.
- Pool credentials only if you hand the PR to the forklift pool (`POOL_TOKEN` in `~/Developer/forklift/.env`).

## Setup

```bash
cd /Users/arrrrny/Developer/zuraffa_commerce
git checkout 004-identity-merchant-dashboard
flutter pub get
cd example && flutter pub get
```

## Validate the feature end-to-end

```bash
# 1. The whole example suite (unit + widget + acceptance)
cd example && flutter test

# 2. Only this feature's acceptance tests
flutter test test/acceptance/identity_acceptance_test.dart

# 3. Umbrella root suite (barrels unchanged)
cd .. && flutter test

# 4. TDD audit evidence for the feature
zfa tdd verify --feature specs/004-identity-merchant-dashboard

# 5. Mutation gate on changed files
zuraffa_mutation_gate --auto-scope --auto-workspace
```

Expected: all green; the audit verdict PASS or PASS_WITH_GAPS with no blocking finding.

## Demo scenarios in the example app

1. **Guest merge**: add two products as guest → Account tab → sign in → Cart shows the union, no duplicates; restart the app → cart restored.
2. **Profile switch**: Account tab → switch to `Store Admin` → Dashboard becomes available, cart/wishlist hidden; switch back → shopper state restored.
3. **Media**: Dashboard → upload a gallery image → it appears as an asset; order detail → download invoice.
4. **Permissions**: trigger a QR scan with the fake dialog set to denied → typed denial message, no crash.
5. **Notifications**: queue a shipment push → tap it → order detail opens once.
6. **Support chat**: send a message → support echoes → add a reaction.
7. **CSV import**: pick a CSV with one malformed row → catalog gains the valid rows, the bad row is reported.
8. **Dashboard**: toggle a feature flag → affected surface changes; force offline → banner updates; WAL/outbox counters match.
9. **Diagnostics**: export → email/name redacted, order IDs/SKUs preserved.

## Handoff to the pool

```bash
git push --no-verify
gh pr create --base master --head 004-identity-merchant-dashboard
cd ~/Developer/forklift && ./ingest.sh arrrrny/zuraffa_commerce <PR> --pr
```
