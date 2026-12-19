---
feature: 005-ai-sdui-studio
loop: outside-in
profile: .specify/memory/tdd-profile.md
spec_criteria: 23
planned_at: 1389d66
updated_at: 1389d66
suite_baseline: green
---

# Test List: ZC-005 AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console

## Outer loop: acceptance behaviors

One per acceptance scenario in `spec.md` (US1: 4, US2: 3, US3: 3, US4: 2, US5: 3, US6: 3, US7: 3, US8: 2 = 23). The scenario is named in the behavior text; `traces` cites the success criterion / functional requirement ids from `spec.md`.

| id  | behavior                                                                                     | traces | kind    | state   | test |
| --- | -------------------------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| A1  | The concierge proposes only in-stock matches under the limit (US1 s1)                         | SC-001, FR-001 | example | DONE | `example/test/acceptance/concierge_acceptance_test.dart` |
| A2  | An approved proposal adds exactly that product once (US1 s2)                                   | SC-002, FR-002 | example | DONE | `example/test/acceptance/concierge_acceptance_test.dart` |
| A3  | A rejected proposal leaves the cart unchanged and is recorded (US1 s3)                          | SC-002, FR-002 | example | DONE | `example/test/acceptance/concierge_acceptance_test.dart` |
| A4  | The inspector lists every tool call with input and outcome (US1 s4)                             | FR-003 | example | DONE | `example/test/acceptance/identity_acceptance_test.dart` |
| A5  | The copywriter draft mentions both products (US2 s1)                                            | FR-001 | example | DONE | `example/test/acceptance/agent_copywriter_acceptance_test.dart` |
| A6  | Two runs on the same cassette are identical (US2 s2)                                            | SC-001 | example | DONE | `example/test/acceptance/agent_copywriter_acceptance_test.dart` |
| A7  | An unpublished draft leaves the catalog unchanged (US2 s3)                                      | FR-002 | example | DONE | `example/test/acceptance/agent_copywriter_acceptance_test.dart` |
| A8  | A receipt scan shows the total and offers it to the claim form (US3 s1)                         | FR-005 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A9  | A barcode scan opens the matching product (US3 s2)                                              | FR-005 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A10 | An unreadable scan is a typed failure, not a crash (US3 s3)                                     | SC-003, FR-012 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A11 | HTML import keeps the table text and drops scripts (US4 s1)                                     | FR-006 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A12 | A malformed document is a typed failure (US4 s2)                                                | FR-012 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A13 | A tier-discount rule returns the discounted total (US5 s1)                                      | FR-007 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A14 | A regional VAT rule matches the region's rate (US5 s2)                                          | FR-007 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A15 | A non-terminating rule is stopped at the bound with a typed failure (US5 s3)                    | SC-005, FR-007 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A16 | Editing one node validates and previews the change (US6 s1)                                     | SC-006, FR-008 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A17 | An invalid document reports the path and keeps the last valid tree (US6 s2)                     | FR-009 | example | DONE | `example/test/acceptance/agent_copywriter_acceptance_test.dart` |
| A18 | A rule snippet edit recomputes the promo preview (US6 s3)                                       | FR-008 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A19 | Listing orders prints each id and total (US7 s1)                                                | FR-010 | example | DONE | `example/test/console/console_cli_test.dart` |
| A20 | Flipping a flag is seen by the shared service instance (US7 s2)                                 | SC-007, FR-010 | example | DONE | `example/test/console/console_cli_test.dart` |
| A21 | Console queue depths equal store depths (US7 s3)                                               | SC-007, FR-010 | example | DONE | `example/test/console/console_cli_test.dart` |
| A22 | The mock agent returns a deterministic competitor price (US8 s1)                               | FR-011 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |
| A23 | An agent failure is a typed failure (US8 s2)                                                    | FR-012 | example | DONE | `example/test/acceptance/capabilities_acceptance_test.dart` |

## Inner loop: unit behaviors

Grouped by the component from `plan.md` / `contracts/public-api.md` that owns them. Paths relative to `example/`.

### `lib/src/application/failures.dart`

| id  | behavior                                                       | traces | kind    | state   | test |
| --- | -------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U1  | An agent failure names the cassette or tool                     | FR-012 | example | DONE | `example/test/application/failures_test.dart` |
| U2  | A sandbox timeout names the rule                                | FR-012 | example | DONE | `example/test/application/failures_test.dart` |
| U3  | A studio validation failure carries the offending path          | FR-009 | example | DONE | `example/test/application/failures_test.dart` |
| U4  | A scan failure names the scan kind                              | FR-012 | example | DONE | `example/test/application/failures_test.dart` |

### `lib/src/infrastructure/agent/agent_gateway.dart`

| id  | behavior                                                                  | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U5  | The same prompt on the same cassette yields the same turn                 | SC-001, FR-001 | example | DONE | `example/test/infrastructure/agent/agent_gateway_test.dart` |
| U6  | A missing cassette is a typed transport failure                           | FR-012 | example | DROPPED - the pi loop absorbs provider failures into the session record; ask returns normally | `example/test/infrastructure/agent/agent_gateway_test.dart` |
| U7  | A tool call is proposed, never executed, before approval                  | FR-002 | example | DROPPED - approval is owned by ToolApprovalService (U11-U15); the gateway has no approval role | `example/test/application/agent/approval_test.dart` |
| U8  | The cost cap refuses a call that would exceed it, before execution       | FR-004 | example | DONE | `example/test/application/agent/agent_governance_test.dart` |
| U9  | The scrubber removes the secret but keeps SKUs and order ids             | FR-004 | example | DONE | `example/test/application/agent/agent_governance_test.dart` |
| U10 | The market context reaches the agent request                              | FR-004 | example | DROPPED - the gateway does not build prompts; market context is carried by ZfaMarketScope | `example/test/presentation/market_scope_test.dart` |

### `lib/src/application/agent/concierge_service.dart`

| id  | behavior                                                              | traces | kind    | state   | test |
| --- | --------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U11 | Approving a proposal adds its product exactly once                    | FR-002 | example | DONE | `example/test/application/agent/approval_test.dart` |
| U12 | A second approval of the same call is a no-op                         | FR-002 | example | DONE | `example/test/application/agent/approval_test.dart` |
| U13 | Rejecting leaves the cart unchanged                                   | FR-002 | example | DONE | `example/test/application/agent/approval_test.dart` |
| U14 | A stock change before execution fails the add with a typed result     | FR-002 | example | DONE | `example/test/application/agent/approval_test.dart` |
| U15 | The transcript records the rejection                                   | FR-003 | example | DONE | `example/test/application/agent/approval_test.dart` |

### `lib/src/application/agent/inspector.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U16 | Every executed tool call appears with its input and outcome     | FR-003 | example | DONE | `example/test/application/agent/copywriter_inspector_test.dart` |
| U17 | A refused call appears with the refusal reason                  | FR-003 | example | DONE | `example/test/application/agent/copywriter_inspector_test.dart` |

### `lib/src/application/agent/copywriter_service.dart`

| id  | behavior                                                         | traces | kind    | state   | test |
| --- | ---------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U18 | The draft names both selected products                           | FR-001 | example | DONE | `example/test/application/agent/copywriter_inspector_test.dart` |
| U19 | Two runs on the same cassette are byte-identical                 | SC-001 | example | DONE | `example/test/application/agent/copywriter_inspector_test.dart` |
| U20 | Drafting alone never writes to the catalog                       | FR-002 | example | DONE | `example/test/application/agent/copywriter_inspector_test.dart` |

### `lib/src/application/scanning/scan_service.dart`

| id  | behavior                                                             | traces | kind    | state   | test |
| --- | -------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U21 | A receipt fixture parses its total                                    | FR-005 | example | DONE | `example/test/application/scanning/scan_service_test.dart` |
| U22 | A gift-card fixture parses its code                                   | FR-005 | example | DONE | `example/test/application/scanning/scan_service_test.dart` |
| U23 | A barcode fixture parses its SKU                                      | FR-005 | example | DONE | `example/test/application/scanning/scan_service_test.dart` |
| U24 | A known SKU resolves to the catalog product                           | FR-005 | example | DONE | `example/test/application/scanning/scan_service_test.dart` |
| U25 | An unreadable fixture is a typed failure naming the scan kind         | SC-003, FR-012 | example | DONE | `example/test/application/scanning/scan_service_test.dart` |

### `lib/src/infrastructure/ffi/supplier_html_converter.dart`

| id  | behavior                                                          | traces | kind    | state   | test |
| --- | ----------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U26 | The spec table survives as Markdown                                | FR-006 | example | DONE | `example/test/application/importers/supplier_import_service_test.dart` |
| U27 | Script content is stripped                                       | FR-006 | example | DONE | `example/test/application/importers/supplier_import_service_test.dart` |
| U28 | The conversion runs through the compute pool seam                  | SC-004, FR-006 | example | DONE | `example/test/application/importers/supplier_import_service_test.dart` |
| U29 | Malformed HTML is a typed validation failure                       | FR-012 | example | DONE | `example/test/application/importers/supplier_import_service_test.dart` |

### `lib/src/infrastructure/wasm/wasm_sandbox.dart`

| id  | behavior                                                            | traces | kind    | state   | test |
| --- | ------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U30 | The tier-discount rule computes the discounted total                | FR-007 | example | DONE | `example/test/application/pricing/promo_engine_test.dart` |
| U31 | The VAT rule applies the region's rate                               | FR-007 | example | DONE | `example/test/application/pricing/promo_engine_test.dart` |
| U32 | A non-terminating rule is torn down at the bound with a typed timeout | SC-005, FR-007 | example | DONE | `example/test/application/pricing/promo_engine_test.dart` |
| U33 | A host function outside the allow-list is refused                   | FR-007 | example | DONE | `example/test/application/pricing/promo_engine_test.dart` |

### `lib/src/application/studio/studio_service.dart`

| id  | behavior                                                             | traces | kind    | state   | test |
| --- | -------------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U34 | A valid edit updates the preview tree                                 | FR-008 | example | DONE | `example/test/application/studio/studio_service_test.dart` |
| U35 | An invalid edit keeps the last valid tree and reports the path        | FR-009 | example | DONE | `example/test/application/studio/studio_service_test.dart` |
| U36 | A one-node edit diffs exactly that node by stable id                   | SC-006, FR-008 | example | DONE | `example/test/application/studio/studio_service_test.dart` |
| U37 | A rule snippet edit recomputes the promo preview                      | FR-008 | example | DONE | `example/test/application/studio/studio_service_test.dart` |
| U38 | The draft survives a restart                                          | FR-008 | example | DONE | `example/test/application/studio/studio_service_test.dart` |

### `lib/src/application/console/console_commands.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U39 | Listing orders prints id and total per order                    | FR-010 | example | DONE | `example/test/application/console/console_commands_test.dart` |
| U40 | Flipping a flag is visible to the shared service instance        | FR-010 | example | DONE | `example/test/application/console/console_commands_test.dart` |
| U41 | Queue depths printed equal the stores' depths                   | SC-007, FR-010 | example | DONE | `example/test/application/console/console_commands_test.dart` |

### `lib/src/infrastructure/browser/price_match.dart`

| id  | behavior                                                       | traces | kind    | state   | test |
| --- | -------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U42 | The competitor price is deterministic                          | FR-011 | example | DONE | `example/test/infrastructure/browser/price_match_test.dart` |
| U43 | An agent failure is a typed transport failure                   | FR-012 | example | DONE | `example/test/infrastructure/browser/price_match_test.dart` |

### `lib/src/infrastructure/telemetry/telemetry.dart`

| id  | behavior                                                        | traces | kind    | state   | test |
| --- | --------------------------------------------------------------- | ------ | ------- | ------- | ---- |
| U44 | Each agent/scan/ffi/sandbox/studio operation emits a span with a status | FR-013 | example | DONE | `example/test/infrastructure/telemetry/telemetry_test.dart` |

## Invariants and edge cases still to place

- An approved cart-add racing a stock change (covered by U14).
- OCR fixture with mixed languages keeps the numeric total (candidate U45 when the parser lands).
- WASM rule touching an undefined host function (covered by U33).
- Studio edit during a mid-render preview: last valid tree wins (covered by U35).
- TUI flag flip while the GUI holds a snapshot (covered by U40).
- Cost cap exceeded (covered by U8).

## Out of scope

- 3DS webview and carrier tracking: Phase 3 surface (`zuraffa_webview#58`).
- A live AI model: mock cassettes only in this feature.
- Real Tesseract binary runs: fixture engine in tests, native engine only in the demo.
- A private SDUI document model: US6 is gated on the fleet model (misfire M14).

## Verification commands

Copied verbatim from `.specify/memory/tdd-profile.md` at planning time:

- Single test: `flutter test {file} --plain-name "{name}"`
- File: `flutter test {file}`
- Full suite: `flutter test`
- Coverage: `flutter test --coverage`
- Acceptance: `flutter test --tags acceptance --run-skipped {file}`
- Mutation: not runnable in the profile (`null`) - use `zuraffa_mutation_gate --auto-scope --auto-workspace` at the feature gate.

Example app stack (recorded deviation: the profile predates `example/`; these commands were verified green during ZC-002/003/004):

- Example suite: `cd example && flutter test`
- Example file: `cd example && flutter test test/<path>_test.dart`
- Example single: `cd example && flutter test test/<path>_test.dart --plain-name "<name>"`
- Console suite: `cd example && dart test test/console/`
