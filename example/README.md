# zuraffa_commerce_example

The Shopify-like showcase app for `zuraffa_commerce`: it exercises the umbrella's barrels, the `ZuraffaCommerceBundle`, and the generated commerce domain.

## Run

```bash
cd example
flutter pub get
flutter run -d macos
```

## What the five tabs do

| Tab | Surface |
| --- | --- |
| Home | Catalog over the seeded six-currency catalog; the scenario selector drives its five states |
| Search | Live title filtering |
| Cart | `CartLine` list with exact minor-unit totals; WAL-backed checkout with retry/cancel |
| Dashboard | Scenario selector, stock nudger, agent tool-call inspector, feature-flag toggles with the breaker/connectivity banner and WAL/outbox counters, and the merchant gallery uploader |
| Account | Sign-in/out, Shopper ↔ Store Admin profile switch, camera-permission scan, gift card, Zuraffa Plus, and the six-market selector (currency + RTL flag) through `ZfaMarketScope` |

Tapping a product opens its detail screen: every variant with a market-formatted price and a stock badge; out-of-stock variants are listed but not addable.

The app bar carries two surfaces: the notification center (shipment and back-in-stock alerts; a tap routes to the order or product once, a dismiss marks read) and buyer ↔ support chat.

## Identity, storage and ops demo (ZC-004)

- Guest-cart merge on sign-in is journaled in `CartMergeRecord`; a repeat sign-in is a no-op.
- Profiles are isolated `ZfaStore` namespaces (`shopper`, `admin`); switching emits exactly one change event and admin operations under `shopper` fail with a typed authorization failure.
- Media flows through the mock-first `MediaBucketPort` (gallery upload, return-claim photos, invoice download).
- Permissions, notifications, messaging and CSV import run against production-shaped ports with in-memory adapters.
- The dashboard snapshot, feature-flag kill switches, version gate, breaker/connectivity banner and WAL/outbox counters come from live services; diagnostic export is PII-redacted.

## Tests

```bash
flutter test
```

The suite covers the domain identities, wire round-trips, money formatting, the X-Ray probe, and the acceptance flows that are provable today. Blocked work is tracked in `specs/` at the repository root.
