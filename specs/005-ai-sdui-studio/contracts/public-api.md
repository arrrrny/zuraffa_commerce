# Contracts: ZC-005

## Umbrella package contract

The barrels already export every package in scope (`agent` via `ai.dart`, OCR/FFI/WASM/editor/TUI via `plugins.dart`/`native.dart`). `api.txt` stays unchanged unless a shared port is added here - this plan avoids that.

## App-level ports (example app, constructor-injected)

Every method returns `Future<Result<T, AppFailure>>` or a typed value; no port throws.

```text
AgentGateway
  start({ZfaContext? context, AgentSpawner? spawner}) -> Result<void, AppFailure>
  ask(String prompt) -> Result<void, AppFailure>                      // deterministic cassette
  close() -> Future<void>

ToolApprovalService
  propose({agentSessionId, toolName, argumentsJson}) -> Result<ToolCall, AppFailure>
  approve(String toolCallId) -> Result<ToolCall, AppFailure>          // executes the approved call once
  reject(String toolCallId) -> Result<ToolCall, AppFailure>

ScanService
  scan(String kind, List<int> image) -> Result<({ScanResult scan, String? resolvedProductTitle}), AppFailure>

SupplierImportService
  import({documentId, html}) -> Result<SupplierDocument, AppFailure>  // runs through the compute pool

PromoEngine
  evaluate({source, regionCode, subtotalMinor}) -> Result<({int totalMinor, int discountMinor, int taxMinor}), AppFailure> // time-bounded

StudioPort
  validate(String documentJson) -> Result<String, AppFailure>        // canonical tree JSON

StudioService
  edit({draftId, documentJson, ruleSnippet}) -> Result<StudioDraft, AppFailure>
  load(String draftId) -> Result<StudioDraft, AppFailure>
  diff(String beforeJson, String afterJson) -> List<String>          // by stable node id

ConsoleCommands
  listOrders() -> Result<List<String>, AppFailure>
  toggleFlag(String flag) -> Result<bool, AppFailure>
  inspectQueues() -> Result<({int wal, int outbox}), AppFailure>

PriceMatchService (CommerceBrowserAgentPort)
  competitorPrice(Uri productUrl) -> Result<ZfaMoney, AppFailure>
```

FR-013 telemetry (a `spans()` surface) is deferred - see `tdd/verification.md`.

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

- A tool call has states: `proposed` (initial), `approved` (reserved), `executed` | `rejected` | `failed` (terminal).
- `approve` executes at most once per tool call id: it moves `proposed -> executed` after a stock re-check; a second approval answers a typed `policyDenied` failure and never mutates the cart.
- `reject` moves `proposed -> rejected`; on a terminal call it answers the same `policyDenied` failure.
- Cart mutation happens only in the `proposed -> executed` transition, after the stock re-check.
- Approvals run serialized per service, so two concurrent approvals cannot both pass the `proposed` check.

## Console contract

- `commerce_tui` exits 0 on success, 2 on a typed command failure (message on stderr).
- Flag flips go through the same `FeatureFlagService` instance the GUI composition builds.
