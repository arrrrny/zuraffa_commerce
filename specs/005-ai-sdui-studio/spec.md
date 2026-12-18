# Feature Specification: ZC-005 AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console

**Feature Branch**: `005-ai-sdui-studio`

**Created**: 2026-12-18

**Status**: Draft

**Input**: User description: "ZC-005 AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console for zuraffa_commerce (IMPLEMENTATION_PLAN.md Phase 5, GitHub issue #5)"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - AI Shopper Concierge with tool approval (Priority: P1)

A shopper asks for something in plain language ("find trail shoes under 140 EUR in stock"). The assistant searches the catalog with tools, proposes matching products, and asks for approval before adding anything to the cart. Every tool call and approval is visible in the agent inspector.

**Why this priority**: It is the flagship AI surface and the one place where an AI action touches real state (the cart), so approval-before-mutation is the core safety behavior.

**Independent Test**: Drive the agent over a deterministic mock provider cassette: ask the query, assert the proposed products, approve one, assert the cart gained exactly one line; reject another and assert the cart is unchanged.

**Acceptance Scenarios**:

1. **Given** a catalog with two in-stock trail shoes under the limit and one over, **When** the shopper asks for trail shoes under 140 EUR in stock, **Then** the assistant proposes only the two matching products.
2. **Given** a proposal to add a product, **When** the shopper approves it, **Then** exactly that product is added once to the cart.
3. **Given** a proposal, **When** the shopper rejects it, **Then** the cart is unchanged and the rejection is recorded in the transcript.
4. **Given** any tool call, **When** it runs, **Then** the inspector lists it with its input and outcome.

---

### User Story 2 - Merchant Copywriter (Priority: P1)

A merchant asks the assistant to draft a promo description for selected products. The draft comes back as editable text, never auto-published, and the same deterministic cassette yields the same draft.

**Why this priority**: The second AI persona proves the assistant is a general agent surface, not a one-off; determinism makes it testable.

**Independent Test**: Run the copywriter twice over the same cassette and assert byte-identical drafts; assert nothing is written to the catalog without an explicit publish action.

**Acceptance Scenarios**:

1. **Given** two selected products, **When** the merchant asks for a promo description, **Then** a draft mentioning both products is returned.
2. **Given** the same request twice, **When** both run on the same cassette, **Then** the drafts are identical.
3. **Given** a draft, **When** the merchant has not published it, **Then** the catalog is unchanged.

---

### User Story 3 - Receipt, gift-card and barcode scanning (Priority: P2)

A shopper scans a receipt, a gift-card code, or a product barcode. The text is extracted and used to prefill a return claim or jump to the matching catalog product.

**Why this priority**: It closes the return-claim loop from ZC-002/004 and demos OCR without a camera dependency in tests.

**Independent Test**: Feed fixture images through a fake OCR engine: a receipt fixture yields the total and feeds a claim; a barcode fixture yields a SKU that opens the product.

**Acceptance Scenarios**:

1. **Given** a receipt fixture, **When** it is scanned, **Then** the extracted total is shown and offered to the return-claim form.
2. **Given** a barcode fixture for an existing SKU, **When** it is scanned, **Then** the matching product opens.
3. **Given** an unreadable fixture, **When** it is scanned, **Then** the result is a typed failure and the app does not crash.

---

### User Story 4 - Supplier HTML import off the UI isolate (Priority: P2)

A merchant pastes or picks raw supplier HTML and gets sanitized Markdown product copy, produced in a background compute pool.

**Why this priority**: It proves the FFI integration and the compute-pool boundary.

**Independent Test**: Convert a fixture document and assert the Markdown (scripts stripped, tables kept); assert the conversion runs through the pool seam.

**Acceptance Scenarios**:

1. **Given** supplier HTML with scripts and a spec table, **When** it is imported, **Then** the Markdown keeps the table text and contains no script content.
2. **Given** a malformed document, **When** it is imported, **Then** a typed failure is reported, not a crash.

---

### User Story 5 - Sandboxed promo and VAT engine (Priority: P2)

A merchant edits a promo/VAT rule and sees the computed price on a sample cart. A runaway rule is stopped by the sandbox's time bound and reported as a typed failure.

**Why this priority**: It is the only place arbitrary merchant-authored logic executes, so the sandbox bound is a safety requirement.

**Independent Test**: Evaluate tier discounts and a regional VAT script on a sample cart; then evaluate an infinite-loop script and assert a typed timeout failure within the bound.

**Acceptance Scenarios**:

1. **Given** a tier-discount rule, **When** it runs on a sample cart, **Then** the discounted total is returned.
2. **Given** a VAT rule for a region, **When** it runs, **Then** the tax line matches the region's rate.
3. **Given** a rule that never terminates, **When** it runs, **Then** it is stopped at the time bound with a typed failure.

---

### User Story 6 - Live SDUI and promo studio (Priority: P2)

An admin edits a screen document as JSON and a WASM rule snippet side by side, gets instant schema validation, and previews the storefront live; the preview diff is asserted node by node.

**Why this priority**: It is the flagship admin surface, and it depends on the SDUI document model being available.

**Independent Test**: Edit one node's text, assert the schema validates, and assert the preview's node diff shows exactly that node changed by its stable id.

**Acceptance Scenarios**:

1. **Given** a valid screen document, **When** one node's text is edited, **Then** validation passes and the preview shows the change.
2. **Given** an invalid document, **When** it is edited, **Then** validation reports the offending path and the preview keeps the last valid tree.
3. **Given** a rule snippet edit, **When** it is saved, **Then** the promo preview recomputes with the new rule.

---

### User Story 7 - Terminal store-admin companion (Priority: P3)

An operator launches a terminal console that shares the app's composition to inspect orders, flip feature flags, and look at WAL/outbox queues.

**Why this priority**: It shares the same bundle and X-Ray API as the GUI, which is the point, but it is the least user-visible surface.

**Independent Test**: Run the console commands against an in-memory composition: list orders, toggle a flag, print queue depths.

**Acceptance Scenarios**:

1. **Given** seeded orders, **When** the operator lists them, **Then** each order's id and total print.
2. **Given** a feature flag, **When** the operator flips it, **Then** the same service instance the app would use reports the new value.
3. **Given** pending WAL/outbox entries, **When** the operator inspects the queues, **Then** the printed depths equal the store depths.

---

### User Story 8 - Browser-agent seam (Priority: P3)

The app checks a competitor price or supplier stock through a browser-agent port; the mock answers deterministically today and a real browser agent can replace it without touching callers.

**Why this priority**: It is a seam demo; nothing depends on it yet.

**Independent Test**: Run the price-match query against the mock and assert a deterministic answer; assert the port is the only type the caller sees.

**Acceptance Scenarios**:

1. **Given** a product and the mock agent, **When** price-match runs, **Then** a competitor price is returned deterministically.
2. **Given** the agent fails, **When** price-match runs, **Then** a typed failure is returned.

### Edge Cases

- An approved cart-add racing a stock change: the add is re-checked and may fail with a typed out-of-stock result.
- OCR fixture with mixed languages: extraction keeps the numeric total.
- HTML import with a 1 MB document: still off the UI isolate.
- WASM rule touching an undefined host function: typed failure, sandbox torn down.
- Studio edit while a preview is mid-render: last valid tree wins.
- TUI flag flip while the GUI holds a snapshot: the next snapshot reflects it.
- Agent tool call that would exceed the cost cap: refused before execution, recorded.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST run an AI assistant with at least two personas (shopper concierge, merchant copywriter) over a deterministic mock provider, replaying the same cassette to the same output.
- **FR-002**: The assistant MUST propose cart additions and MUST require explicit approval before mutating the cart; rejections leave state unchanged and are recorded.
- **FR-003**: The assistant MUST expose every tool call and approval to an inspector view.
- **FR-004**: The assistant MUST scrub secrets from prompts and logs while preserving SKUs and order ids, propagate the market context, and refuse a tool call that would exceed the configured cost cap.
- **FR-005**: The system MUST extract text from receipt, gift-card and barcode fixtures (OCR) and route a receipt total to the return-claim form and a SKU to the product page.
- **FR-006**: The system MUST convert supplier HTML to sanitized Markdown through an off-UI compute pool, stripping scripts.
- **FR-007**: The system MUST evaluate merchant-authored promo/VAT rules in a time-bounded sandbox and return a typed failure when the bound is hit.
- **FR-008**: The system MUST provide a live studio where a screen document and a rule snippet are edited with instant schema validation and a live preview whose node diff is assertable by stable node id.
- **FR-009**: The studio MUST keep the last valid preview when an edit is invalid and report the offending path.
- **FR-010**: The system MUST provide a terminal companion sharing the app's composition to list orders, toggle feature flags and report WAL/outbox depths.
- **FR-011**: The system MUST expose a browser-agent port with a deterministic mock for competitor price and supplier stock queries.
- **FR-012**: All boundary failures in this feature MUST be typed `AppFailure` variants (agent, OCR, FFI, sandbox, validation, permission), never bare exceptions.
- **FR-013**: Agent, OCR, FFI, sandbox and studio operations MUST emit telemetry spans with a status.

### Key Entities

- **AgentSession**: one conversation with its persona, market context, cost ledger and transcript.
- **ToolCall**: a proposed or executed tool invocation with input, approval state and outcome.
- **ScanResult**: extracted text, parsed fields (total, gift-card code, SKU) and confidence.
- **SupplierDocument**: raw HTML, sanitized Markdown and conversion outcome.
- **PromoRule**: rule source, region, and evaluation outcome with the computed lines.
- **StudioDraft**: the screen document JSON, the rule snippet, validity state and the last valid tree.
- **ConsoleReport**: orders, flags and queue depths as printed by the TUI.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of assistant runs on a given cassette produce identical transcripts and proposals.
- **SC-002**: 0 cart mutations happen without an approval record, across every approval/rejection scenario.
- **SC-003**: Every scan fixture (readable or not) yields a typed result - 0 uncaught exceptions, as asserted by the boundary fuzz harness.
- **SC-004**: Every oversized HTML fixture converts without blocking the UI isolate (conversion runs through the pool seam in 100% of cases).
- **SC-005**: A non-terminating rule is stopped at the sandbox bound in 100% of runs, with a typed failure.
- **SC-006**: A one-node studio edit produces a node diff of exactly one changed node, in 100% of sampled edits.
- **SC-007**: Console queue depths equal store depths in 100% of sampled states.
- **SC-008**: All feature behaviors are covered by red-green-refactor evidence and the feature's audit verdict is PASS or PASS_WITH_GAPS with no blocking finding.

## Assumptions

- Mock-first: the AI provider is a deterministic cassette-driven mock; the OCR engine is a fixture-driven fake over the real port; the browser agent is the mock until `zuraffa_browser_agent` is public.
- Upstream dependencies noted by the implementation plan: `arrrrny/zuraffa_webview#58` (Phase 3), `arrrrny/zuraffa_agent#298` and `#280`, `arrrrny/zuraffa_browser_agent#2`. The SDUI document model (`UiScreenDocument`/`UiNode`) is currently absent from the fleet (misfire M14) - the studio story is specified against the contract and lands when the model does.
- The ZC-004 identity/session/storage stack is merged; the assistant and console reuse its composition and X-Ray.
- The TUI console runs on the Dart VM in tests and on a terminal in the demo.
- The repo constitution applies: generated domain/use cases, no go_router/get_it/provider/hive_ce/json_serializable, typed failures, English-only output.
