# Quickstart Validation: ZC-003 Storefront Routing

Prerequisites: the 001/002 foundation available; fleet checkouts under `~/Developer`; `zfa`/`zorphy`/`zci` on `PATH`.

## 1. SDUI storefront

```bash
flutter test example/test/presentation/sdui_render_test.dart
flutter test example/test/presentation/sdui_diff_test.dart
```

Expected: a fixed document renders a deterministic tree; editing one node diffs exactly that node; an unknown slot degrades to the fallback.

## 2. PDP async states

```bash
flutter test example/test/presentation/pdp_states_test.dart
```

Expected: `idle`, `loading`, `ready`, `error` and `refreshing` each have a distinct asserted surface; markdown guides appear as blocks.

## 3. Offline sync

```bash
flutter test example/test/application/sync_outbox_test.dart
```

Expected: an offline toggle updates locally and queues; reconnect drains once; a crash mid-drain applies nothing twice; a conflict resolves local-wins.

## 4. WAL checkout

```bash
flutter test example/test/application/checkout_wal_test.dart
```

Expected: fault injection between every pair of steps yields exactly one order and one charge; a cancelled checkout restores the cart.

## 5. Routing and guards

```bash
flutter test example/test/routing/delegate_test.dart
flutter test example/test/routing/guards_test.dart
flutter test example/test/routing/deep_link_test.dart
```

Expected: per-tab nested stacks; `/checkout` redirects unauthenticated users; `/admin/*` refuses non-admins; a cold-start link opens the PDP.

## 6. Market matrix

```bash
flutter test example/test/presentation/market_matrix_test.dart
```

Expected: six demo locales render strings, currency and direction correctly; an unsupported country falls back; RTL keeps the currency attached to the amount.

## 7. Full gate

```bash
dart format --output=none --set-exit-if-changed lib test example
dart analyze --fatal-infos lib test example
dart run zuraffa_codegen:zfa tdd verify
dart run zuraffa_ci:zci coverage --min 100
dart run zuraffa_mutation_gate:zmutation_gate --auto-scope --auto-workspace --min-kill-rate 100
```

Expected: all green; `zfa doctor` clean.
