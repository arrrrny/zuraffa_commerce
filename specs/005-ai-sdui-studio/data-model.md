# Data Model: ZC-005

Archetypes are Zorphy-generated under `example/lib/src/domain/<entity>/`; nothing here is hand-written Dart. Enum-like fields are `String` vocabularies, matching the ZC-002 practice.

## Entities

### AgentSession [agentSessionId]
- `agentSessionId: String`
- `persona: String` (`concierge` | `copywriter`)
- `marketCode: String`, `currencyCode: String`
- `costSpentMinor: int`, `costCapMinor: int`
- `startedAt: DateTime`

### ToolCall [toolCallId]
- `toolCallId: String`
- `agentSessionId: String`
- `toolName: String`, `argumentsJson: String`
- `state: String` (`proposed` | `approved` | `executed` | `rejected` | `failed`)
- `outcomeJson: String?`

### ScanResult [scanResultId]
- `scanResultId: String`
- `kind: String` (`receipt` | `giftCard` | `barcode`)
- `rawText: String`, `confidence: double`
- `parsedTotalMinor: int?`, `parsedGiftCode: String?`, `parsedSku: String?`
- `scannedAt: DateTime`

### SupplierDocument [documentId]
- `documentId: String`
- `rawHtml: String`, `markdown: String?`
- `outcome: String` (`converted` | `failed`)
- `convertedAt: DateTime?`

### PromoRule [ruleId]
- `ruleId: String`
- `source: String`, `regionCode: String`
- `lastOutcome: String?` (`ok` | `timeout` | `error`)
- `lastComputedTotalMinor: int?`

### StudioDraft [draftId]
- `draftId: String`
- `documentJson: String`, `ruleSnippet: String`
- `valid: bool`, `validationPath: String?`
- `lastValidTreeJson: String?`

### ConsoleReport [reportId]
- `reportId: String`
- `capturedAt: DateTime`
- `orderLines: List<String>`, `flagEntries: List<String>`
- `walDepth: int`, `outboxDepth: int`

## Intents (replay-safe)

- `AskAgentIntent` (agentSessionId, prompt)
- `ApproveToolCallIntent` (toolCallId)
- `RejectToolCallIntent` (toolCallId)
- `ScanDocumentIntent` (kind)
- `ImportSupplierHtmlIntent` (documentId)
- `EvaluatePromoRuleIntent` (ruleId, cartSampleJson)
- `EditStudioDraftIntent` (draftId, documentJson, ruleSnippet)
- `ToggleFlagIntent` (flag)

## Relationships

```text
AgentSession 1 ── * ToolCall
ScanResult    * ── 1 target (ReturnClaim | StoreProduct) via parsed fields
StudioDraft   1 ── 1 lastValidTree
ConsoleReport * ── 1 composition snapshot
```

## State transitions

- **ToolCall**: proposed → approved → executed | failed ; proposed → rejected (terminal).
- **SupplierDocument**: pending → converted | failed.
- **PromoRule**: idle → evaluating → ok | timeout | error.
- **StudioDraft**: editing → valid (tree updated) | invalid (last valid tree kept, path reported).

## Validation rules

- `costSpentMinor <= costCapMinor` before any tool execution.
- A `ToolCall` executes at most once (`executed` is terminal for its id).
- `ScanResult.parsedSku` must resolve in the catalog to open a product.
- `StudioDraft.documentJson` must parse and validate before `lastValidTreeJson` changes.
- `ConsoleReport` depths equal the stores at `capturedAt`.
