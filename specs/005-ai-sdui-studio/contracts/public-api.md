# Contracts: ZC-005

## Umbrella package contract

The barrels already export every package in scope (`agent` via `ai.dart`, OCR/FFI/WASM/editor/TUI via `plugins.dart`/`native.dart`). `api.txt` stays unchanged unless a shared port is added here - this plan avoids that.

## App-level ports (example app, constructor-injected)

Every method returns `Future<Result<T, AppFailure>>` or a typed value; no port throws.

```text
AgentGateway
  ask(AgentRequest request) -> Result<AgentTurn, AppFailure>          // deterministic cassette
  approve(String toolCallId) -> Result<ToolCall, AppFailure>          // executes the approved call once
  reject(String toolCallId) -> Result<ToolCall, AppFailure>
  transcript() -> List<AgentTurn>
  spans() -> List<SpanRecord>                                         // X-Ray inspector source

ScanPort
  scan(ScanKind kind, List<int> image) -> Result<ScanResult, AppFailure>

SupplierImportPort
  toMarkdown(String html) -> Result<String, AppFailure>               // runs through the compute pool

PromoEngine
  evaluate(PromoRule rule, CartSample cart) -> Result<PromoOutcome, AppFailure> // time-bounded

StudioPort
  validate(String documentJson) -> Result<StudioDraft, AppFailure>
  preview(StudioDraft draft) -> Result<UiNodeTree, AppFailure>
  diff(UiNodeTree before, UiNodeTree after) -> List<NodeDiff>         // by stable node id

ConsoleCommands
  listOrders() -> Result<List<String>, AppFailure>
  toggleFlag(String flag) -> Result<bool, AppFailure>
  queueDepths() -> Result<({int wal, int outbox}), AppFailure>

PriceMatchPort (CommerceBrowserAgentPort)
  competitorPrice(String sku) -> Result<ZfaMoney, AppFailure>
  supplierStock(String sku) -> Result<int, AppFailure>
```

## Typed failure map

| Failure | AppFailure variant | Source |
|---|---|---|
| Cassette missing / provider error | `transport` | AgentGateway |
| Cost cap exceeded, unapproved tool call | `policyDenied` | agent governance |
| Unreadable scan fixture | `boundaryViolation`/`unexpected` with scan context | ScanPort |
| Malformed HTML | `validation` | SupplierImportPort |
| Rule exceeds the sandbox bound | `timeout` | PromoEngine |
| Invalid document JSON | `boundaryViolation` with the offending path | StudioPort |
| Missing order/flag in console | `notFound` | ConsoleCommands |
| Browser agent failure | `transport` | PriceMatchPort |

## Approval contract

- A tool call has states: `proposed -> approved -> executed | rejected | failed`.
- `approve` executes at most once per tool call id; a second approval is a no-op.
- Cart mutation happens only in the `approved -> executed` transition, after a stock re-check.

## Console contract

- `commerce_tui` exits 0 on success, 2 on a typed command failure (message on stderr).
- Flag flips go through the same `FeatureFlagService` instance the GUI composition builds.
