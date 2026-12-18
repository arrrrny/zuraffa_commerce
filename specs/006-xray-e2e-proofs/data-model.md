# Data Model: ZC-006

This phase adds no product archetypes - its "model" is the test-side vocabulary, held as plain Dart records and enums in the test tree (not domain types, so no zorphy generation applies).

## Test-side types (`example/test/xray/support.dart`)

### JourneyStep
- `name: String`
- `route: String` (expected router location)
- `storeCounts: Map<String, int>` (expected entity counts by type)
- `tree: String` (expected X-Ray tree description)
- `agentTurnCount: int?`
- Invariants: every step asserts all four planes it names; a step that asserts nothing is invalid.

### GateResult
- `gate: String`, `command: String`, `exitCode: int`, `recordedAt: DateTime`
- `outcome: String` (`green` | `red` | `not-run`)
- `reason: String?` (required when `not-run`)
- Persisted as one JSON line in `gates.jsonl`.

### MatrixCell
- `language: String`, `rtl: bool`, `currencyCode: String`, `viewport: String` (`phone` | `tablet` | `desktop`)
- `outcome: String` (`green` | `red` | `not-run`), `reason: String?`

### ProofPlane
- `name: String` (`virtualClock` | `boundaryFuzz` | `worldDifferential` | `faultStore` | `signalLeak` | `scenarioPolicy`)
- `injectedDefect: String`
- `caught: bool` (must be true for the plane to count as demonstrated)

## Relationships

```text
XrayJourney 1 ── * JourneyStep
GateRun     1 ── * GateResult        (gates.jsonl)
MatrixRun   1 ── * MatrixCell
ProofSuite  1 ── 6 ProofPlane
```

## Validation rules

- A `GateResult` with `not-run` must carry a reason; it never counts as green.
- A `MatrixCell` is emitted for every configured combination - the matrix's cell count equals languages × currencies × viewports.
- A `ProofPlane.caught` is only true when the plane's test failed with the defect and passed after restoring it.
- `JourneyStep.storeCounts` must be non-empty for any step claiming a store assertion.
