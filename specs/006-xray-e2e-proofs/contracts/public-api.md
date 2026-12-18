# Contracts: ZC-006

## Umbrella package contract

No public surface change: the testing barrel already exports both testing surfaces, and this phase adds only example test infrastructure and a gate script.

## Test infrastructure contracts (example)

```text
JourneyHost
  Future<void> start()                 // boots the app or the headless composition
  Future<void> go(String location)      // drives the router
  Future<void> settle()                // awaits settled state (never a fixed delay)
  XrayState read()                     // route, tree, store counts, agent state
  Future<void> dispose()

XrayJourney
  String get name
  List<JourneyStep> get steps
  Future<void> run(JourneyHost host)    // shared by both hosts
```

## Gate recording contract

`scripts/gates.sh` runs, in order:

1. `zci app-gate`
2. `zfa doctor`
3. `zfa audit`
4. `zfa tdd verify`
5. `zci coverage` (100% floor)
6. `zuraffa_mutation_gate --auto-scope --auto-workspace` (100% floor)
7. `flutter test` in `example/` (the matrix is part of the suite)
8. visual verification (macOS; iOS/Android only with a simulator)

Each writes `{"gate":..., "command":..., "exitCode":..., "outcome":..., "reason":..., "recordedAt":...}` to `gates.jsonl`. The script exits non-zero on the first red and stops; `not-run` is only allowed for gates whose environment is absent, with the reason recorded.

## Release-safety contract

- Debug: the X-Ray probe registers at least one `ext.zuraffa.*` extension (non-vacuous precondition).
- Release: zero registrations and no inspector state survive.
