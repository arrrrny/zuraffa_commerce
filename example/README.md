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
| Cart | `CartLine` list with exact minor-unit totals |
| Dashboard | The five-state `ScenarioDriver` selector |
| Account | Six-market selector (currency + RTL flag) through `ZfaMarketScope` |

Tapping a product opens its detail screen: every variant with a market-formatted price and a stock badge; out-of-stock variants are listed but not addable.

## Tests

```bash
flutter test
```

The suite covers the domain identities, wire round-trips, money formatting, the X-Ray probe, and the acceptance flows that are provable today. Blocked work is tracked in `specs/` at the repository root.

## Demo scenarios

- Five scenario states (happy path, empty, failure, timeout, cancelled): pick one on the Dashboard tab.
- Six markets with their currencies and RTL layouts: switch on the Account tab.
- X-Ray: `flutter test test/xray/` asserts route, tree and store state; release builds register nothing.
- Console: `dart run bin/commerce_tui.dart orders`, `... queues`, `... flags toggle <flag>`.
