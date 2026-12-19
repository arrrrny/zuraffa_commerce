# Phase 0 Research: ZC-005

Package APIs are read from the local fleet checkouts at planning time; exact signatures are re-pinned by the loop before each behavior's test is written (the ZC-004 practice).

## D1. Deterministic AI over mock cassettes

- **Decision**: the assistant runs on `zuraffa_agent`'s mock provider with recorded cassettes; a given prompt + cassette yields an identical transcript and proposal list. Personas (concierge, copywriter) differ only in their system prompt and tool set.
- **Rationale**: determinism is what makes SC-001 testable and the demo reproducible offline.
- **Alternatives considered**: a live model (non-deterministic, needs credentials), hand-written canned strings (duplicates the agent runtime).

## D2. Approval-gated tool execution

- **Decision**: the cart-add tool is proposed, never executed, until the UI records an approval; the executor re-checks stock at execution time. Rejections are recorded in the transcript.
- **Rationale**: FR-002 / SC-002 - the only AI action touching real state must have an approval record, and a stock race must fail typed.
- **Alternatives considered**: auto-approve behind a flag (violates the spec's approval requirement).

## D3. Secret scrubbing and cost caps

- **Decision**: `SecretScrubber.commerceSafe()` scrubs prompts/logs while preserving SKUs and order ids; a `ZfaCostLedger` cap refuses (typed) a tool call that would exceed it, before execution.
- **Rationale**: FR-004; preserving SKUs is the commerce-specific twist a generic scrubber gets wrong.
- **Alternatives considered**: scrubbing after logging (secrets already persisted).

## D4. OCR through the real port, fixture-driven engine

- **Decision**: scanning goes through `zuraffa_ocr`'s engine port; tests inject a fixture engine (image fixture -> text), while the native `zuraffa_tesseract` engine is the demo implementation. Parse rules (total, gift code, barcode SKU) are pure and unit-tested; unreadable input is a typed failure.
- **Rationale**: FR-005 / SC-003; the tesseract binary is not VM-testable.
- **Alternatives considered**: running Tesseract in CI (platform-bound).

## D5. FFI import off the UI isolate

- **Decision**: `zuraffa_html_to_markdown_ffi` converts inside `ZfaComputePool`; a sanitizer pass strips scripts, and the pool seam is asserted in tests.
- **Rationale**: FR-006 / SC-004; the pool is the fleet's offload boundary.
- **Alternatives considered**: inline conversion (blocks the UI on large documents).

## D6. Time-bounded WASM sandbox

- **Decision**: promo/VAT rules run in the `zuraffa_wasm` sandbox with a wall-clock bound; exceeding it tears the sandbox down and returns a typed timeout failure. Host functions are allow-listed.
- **Rationale**: FR-007 / SC-005; arbitrary merchant code is the highest-risk surface.
- **Alternatives considered**: no timeout (a runaway script freezes the app).

## D7. Studio against the SDUI document model

- **Decision**: the studio edits a `UiScreenDocument` JSON plus a rule snippet, validates against the schema, and previews the tree, diffing by stable node id. The fleet model is currently absent (misfire M14), so the studio behaviors are specified against the contract and implemented when the model lands; the diff/validation adapters are written against the contract now.
- **Rationale**: FR-008/FR-009 / SC-006; inventing a private document model would fork the fleet.
- **Alternatives considered**: a private JSON shape (forbidden duplication).

## D8. TUI console on the shared composition

- **Decision**: `example/bin/commerce_tui.dart` builds the same composition as the app and exposes list-orders, toggle-flag and queue-depth commands; tests drive the command handlers directly on an in-memory composition.
- **Rationale**: FR-010 / SC-007; sharing the composition is the point.
- **Alternatives considered**: a separate backend (defeats the demo).

## D9. Browser-agent seam

- **Decision**: reuse ZC-001's `CommerceBrowserAgentPort` and five-state mock for competitor price and supplier stock; the real `zuraffa_browser_agent` swaps in when public.
- **Rationale**: FR-011; no new surface needed.

## D10. Telemetry

- **Decision**: agent/OCR/FFI/sandbox/studio operations emit spans through the ZC-004 `Telemetry` seam with statuses.
- **Rationale**: FR-013; one telemetry path for the whole app.
