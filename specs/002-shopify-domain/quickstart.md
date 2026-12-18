# Quickstart Validation: ZC-002 Shopify-Like Domain

Prerequisites: ZC-001 branch merged or stacked; fleet checkouts under `~/Developer`; `zfa`/`zorphy`/`zci` on `PATH`.

## 1. Generate the domain

```bash
zorphy create -n StoreProduct --archetype entity --principal-key "sellerId,sku" --field "handle:String" ...
zorphy build
zfa doctor   # must be clean
```

Expected: every archetype has a colocated `.zorphy.dart` part; no hand-written entity exists.

## 2. Generate repositories, use cases and controllers

```bash
cd example
zfa make --spec '{"entity":"StoreProduct","repository":true,"usecases":["browse","search","bySlug"],"controller":true}'
zfa make --help   # the exact plugin spec per shape
```

Expected: `zfa doctor` clean; generated files under `example/lib/src/application/`.

## 3. Drive the five scenario states

```bash
flutter test test/infrastructure/scenario_states_test.dart
```

Expected: each transport-backed use case produces its documented outcome for `happyPath`, `empty`, `failure`, `timeout`, `cancelled`.

## 4. Cart and durable checkout proofs

```bash
flutter test test/application/cart_test.dart
flutter test test/application/checkout_durable_test.dart
```

Expected: idempotent add/promo; crash-between-steps yields exactly one order.

## 5. Market matrix

```bash
flutter test test/presentation/market_switch_test.dart
```

Expected: six currencies format correctly (including JPY zero-decimal), RTL for `ar`/`he`, cart survives the switch.

## 6. Boundary fuzz

```bash
flutter test test/domain/wire_boundary_fuzz_test.dart
```

Expected: `ZfaBoundaryFuzzRunner` green - malformed payloads are typed `BoundaryErr`s.

## 7. Full gate

```bash
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos lib test example
dart run zuraffa_codegen:zfa tdd verify
dart run zuraffa_ci:zci coverage --min 100
dart run zuraffa_mutation_gate:zmutation_gate --auto-scope --auto-workspace --min-kill-rate 100
```

Expected: all green; `zfa doctor` clean; zero hand-written domain/application classes.
