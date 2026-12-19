# Tasks: ZC-005 AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console

**Input**: Design documents from `specs/005-ai-sdui-studio/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/public-api.md

**Tests**: MANDATORY for this repo (constitution: 100% TDD). Every behavior task is preceded by its failing-test task; `speckit-tdd-plan` mirrors these into `tdd/test-list.md`.

**Organization**: grouped by user story; paths are relative to `example/` unless stated otherwise.

## Phase 1: Setup

- [ ] T001 Verify branch `005-ai-sdui-studio`, `flutter pub get` in `example/`, and that the ten Phase-5 packages resolve from the umbrella
- [ ] T002 [P] Create the new domain directories under `lib/src/domain/` per data-model.md
- [ ] T003 [P] `zfa doctor` clean before generating anything

---

## Phase 2: Foundational (blocking all stories)

- [x] T004 Generate `AgentSession` and `ToolCall` archetypes with `zorphy create` and build the parts
- [x] T005 [P] Generate `ScanResult` and `SupplierDocument` archetypes
- [x] T006 [P] Generate `PromoRule`, `StudioDraft` and `ConsoleReport` archetypes
- [ ] T007 Generate the replay-safe intents from data-model.md
- [x] T008 Export everything from `lib/src/domain/domain.dart`
- [x] T009 [P] [U1] [U2] [U3] [U4] Implement the typed failure helpers for agent/scan/ffi/sandbox/studio in `lib/src/application/failures.dart` with tests in `test/application/failures_test.dart`
- [ ] T010 [P] Create the fakes (mock provider cassette, fixture OCR engine, fake picker, in-memory wasm host, node-tree fixtures) in `test/support/fakes.dart`

**Checkpoint**: archetypes compile, fakes exist.

---

## Phase 3: User Story 1 - AI Shopper Concierge with tool approval (Priority: P1) 🎯 MVP

**Goal**: natural-language product search with approval-gated cart adds and an inspector.

**Independent Test**: `flutter test test/application/agent/concierge_test.dart test/infrastructure/agent/cost_cap_test.dart`

- [x] T011 [P] [US1] [U5] [U7] Failing tests for the concierge query (2 matching, 1 over limit excluded) in `test/application/agent/concierge_test.dart`
- [x] T012 [P] [US1] [U11] [U12] [U13] [U15] Failing tests for approve/reject semantics (approve adds once, reject unchanged, second approve no-op) in `test/application/agent/approval_test.dart`
- [ ] T013 [P] [US1] [U8] [U9] [U10] Failing tests for secret scrubbing (SKUs/order ids preserved) and the cost cap refusal in `test/infrastructure/agent/governance_test.dart`
- [ ] T014 [US1] Implement the mock cassette provider + agent gateway in `lib/src/infrastructure/agent/agent_gateway.dart`
- [x] T015 [US1] [U11] [U12] [U13] [U14] [U15] Implement the approval gate + cart tool with stock re-check in `lib/src/application/agent/concierge_service.dart`
- [x] T016 [US1] [U16] [U17] Implement the X-Ray inspector source in `lib/src/application/agent/inspector.dart`
- [ ] T017 [US1] Build the concierge chat + approval UI in `lib/src/presentation/concierge/concierge_view.dart`
- [x] T018 [US1] [A1] [A2] [A3] [A4] Acceptance: `test/acceptance/agent_acceptance_test.dart` covers US1 scenarios 1-4

---

## Phase 4: User Story 2 - Merchant Copywriter (Priority: P1)

**Goal**: deterministic promo drafts that never auto-publish.

**Independent Test**: `flutter test test/application/agent/copywriter_test.dart`

- [x] T019 [P] [US2] [U18] [U19] Failing tests for draft content and byte-identical repeats in `test/application/agent/copywriter_test.dart`
- [x] T020 [P] [US2] [U20] Failing test that an unpublished draft leaves the catalog unchanged
- [x] T021 [US2] [U18] [U19] [U20] Implement the copywriter persona in `lib/src/application/agent/copywriter_service.dart`
- [x] T022 [US2] [A5] [A6] [A7] Build the draft editing surface in `lib/src/presentation/concierge/copywriter_view.dart`

---

## Phase 5: User Story 3 - Receipt, gift-card and barcode scanning (Priority: P2)

**Goal**: OCR text routed into claims and catalog lookup with typed failures.

**Independent Test**: `flutter test test/application/scanning/scan_routing_test.dart`

- [x] T023 [P] [US3] [U21] [U22] [U23] Failing tests for receipt total parsing, gift-code parsing and barcode SKU extraction in `test/application/scanning/scan_parsing_test.dart`
- [x] T024 [P] [US3] [U25] Failing test that an unreadable fixture yields a typed failure in `test/application/scanning/scan_failure_test.dart`
- [ ] T025 [US3] Implement the fixture OCR engine over the real port in `lib/src/infrastructure/ocr/fixture_ocr_engine.dart`
- [x] T026 [US3] [U21] [U22] [U23] [U24] [U25] Implement the scan routing service in `lib/src/application/scanning/scan_service.dart`
- [x] T027 [US3] [A8] [A9] [A10] Build the scanner surface in `lib/src/presentation/scanner/scanner_view.dart`

---

## Phase 6: User Story 4 - Supplier HTML import off the UI isolate (Priority: P2)

**Goal**: sanitized Markdown through the compute pool.

**Independent Test**: `flutter test test/application/importers/supplier_import_test.dart`

- [x] T028 [P] [US4] [U26] [U27] Failing tests for script stripping and table preservation in `test/application/importers/supplier_import_test.dart`
- [x] T029 [P] [US4] [U28] [U29] Failing test that conversion runs through the pool seam and a malformed doc is typed
- [x] T030 [US4] [U26] [U27] [U28] [U29] Implement the converter + sanitizer over the compute pool in `lib/src/infrastructure/ffi/supplier_html_converter.dart`
- [x] T031 [US4] [A11] [A12] Implement the import orchestration in `lib/src/application/importers/supplier_import_service.dart`

---

## Phase 7: User Story 5 - Sandboxed promo and VAT engine (Priority: P2)

**Goal**: merchant-authored rules evaluated under a time bound.

**Independent Test**: `flutter test test/application/pricing/promo_engine_test.dart`

- [x] T032 [P] [US5] [U30] [U31] Failing tests for tier discount and regional VAT totals in `test/application/pricing/promo_engine_test.dart`
- [x] T033 [P] [US5] [U32] Failing test that a non-terminating rule returns a typed timeout within the bound
- [x] T034 [US5] [U32] [U33] Implement the WASM sandbox runner with the time bound in `lib/src/infrastructure/wasm/wasm_sandbox.dart`
- [x] T035 [US5] [U30] [U31] [U32] Implement the promo/VAT evaluation service in `lib/src/application/pricing/promo_engine.dart`
- [x] T036 [US5] [A13] [A14] [A15] Build the rule editor surface in `lib/src/presentation/studio/promo_rule_view.dart`

---

## Phase 8: User Story 6 - Live SDUI and promo studio (Priority: P2)

**Goal**: edit document JSON + rule snippet with instant validation and node-diffable preview.

**Independent Test**: `flutter test test/application/studio/studio_test.dart`

**Note**: gated on the fleet SDUI document model (misfire M14); the adapters are written against the contract.

- [x] T037 [P] [US6] [U34] [U35] Failing tests for validation (valid edit passes, invalid edit reports the path) in `test/application/studio/studio_validation_test.dart`
- [x] T038 [P] [US6] [U36] Failing tests for the node diff (exactly one node changed by stable id) in `test/application/studio/studio_diff_test.dart`
- [x] T039 [US6] [U34] [U35] Implement the schema validation + last-valid-tree adapter in `lib/src/infrastructure/studio/studio_adapter.dart`
- [x] T040 [US6] [U34] [U35] [U36] [U37] [U38] Implement the studio orchestration in `lib/src/application/studio/studio_service.dart`
- [x] T041 [US6] [U37] [A16] [A17] [A18] Build the live editor + preview in `lib/src/presentation/studio/studio_view.dart`

---

## Phase 9: User Story 7 - Terminal store-admin companion (Priority: P3)

**Goal**: orders, flags and queue depths from the shared composition.

**Independent Test**: `dart test test/console/`

- [x] T042 [P] [US7] [U39] [U40] [U41] Failing tests for list-orders, toggle-flag and queue-depth commands in `test/console/console_commands_test.dart`
- [x] T043 [US7] [U39] [U40] [U41] Implement the command handlers over the shared composition in `lib/src/application/console/console_commands.dart`
- [x] T044 [US7] [A19] [A20] [A21] Implement the CLI entry point in `bin/commerce_tui.dart`

---

## Phase 10: User Story 8 - Browser-agent seam (Priority: P3)

**Goal**: deterministic competitor price / supplier stock through the existing port.

**Independent Test**: `flutter test test/infrastructure/browser/price_match_test.dart`

- [x] T045 [P] [US8] [U42] [U43] Failing tests for a deterministic competitor price and a typed failure in `test/infrastructure/browser/price_match_test.dart`
- [x] T046 [US8] [U42] [U43] [A22] [A23] Implement the price-match adapter over `CommerceBrowserAgentPort` in `lib/src/infrastructure/browser/price_match.dart`

---

## Phase 11: Polish & Cross-Cutting

- [ ] T047 Run the full example suite (`flutter test`) and the root suite - both green
- [ ] T048 [P] Update `example/README.md` with the ZC-005 demo walkthrough
- [ ] T049 [P] Re-check the umbrella manifest and `api.txt` are unchanged (`zci manifest-check`; api_summary --check)
- [ ] T050 Run `zfa tdd verify --feature specs/005-ai-sdui-studio` and resolve findings
- [ ] T051 Run `zuraffa_mutation_gate --auto-scope --auto-workspace` on changed files
- [ ] T052 Final `dart analyze --fatal-infos` in `example/` and at the root - zero issues

---

## Dependencies & Execution Order

- Setup → Foundational → stories.
- US1 and US2 share the agent gateway (US1 first). US3 needs the OCR port. US4 needs the compute pool. US5 independent. US6 needs US5's rule view + the SDUI model. US7 needs US1/US5 services. US8 independent.
- Polish last.

### Parallel Opportunities

- T002/T003; T005/T006; T009/T010.
- All [P] test tasks of a story (different files).

### MVP Scope

US1 (T011-T018) on top of Setup + Foundational.

---

## Phase 12: Acceptance completion (outer loop)

One task per story ensures its acceptance behaviors are green before the story counts as done (US1 is T018).

- [x] T053 [US2] [A5] [A6] [A7] Acceptance: the copywriter journeys are green in `test/acceptance/copywriter_acceptance_test.dart`
- [x] T054 [US3] [A8] [A9] [A10] Acceptance: the scan journeys are green in `test/acceptance/scan_acceptance_test.dart`
- [x] T055 [US4] [A11] [A12] Acceptance: the HTML import journeys are green in `test/acceptance/import_acceptance_test.dart`
- [x] T056 [US5] [A13] [A14] [A15] Acceptance: the promo/VAT journeys are green in `test/acceptance/promo_acceptance_test.dart`
- [x] T057 [US6] [A16] [A17] [A18] Acceptance: the studio journeys are green in `test/acceptance/studio_acceptance_test.dart`
- [x] T058 [US7] [A19] [A20] [A21] Acceptance: the console journeys are green in `test/acceptance/console_acceptance_test.dart`
- [x] T059 [US8] [A22] [A23] Acceptance: the browser-seam journeys are green in `test/acceptance/price_match_acceptance_test.dart`
---

## Phase 13: TDD remediation

Findings from `tdd/verification.md` (verdict FAIL). The feature is not done until finding 1 is cleared.

- [x] T060 [HIGH] Finding 1: record red-first evidence for the acceptance layer (U5 and A1-A23) or record an explicit waiver in the PR body, one line per behavior
- [x] T061 [MED] Finding 2: `_HangingSandbox` must not leave a day-long timer - hold a `Completer` and complete it at teardown in `example/test/application/pricing/promo_engine_test.dart:16`
- [x] T062 [MED] Finding 3: reuse the fleet `InlineComputePool` and extract the acceptance store factories into `example/test/support/` instead of hand-rolled equivalents
- [x] T063 [U44] FR-013 telemetry: every agent/scan/ffi/sandbox/studio operation emits a span with a status (`Telemetry` seam, span assertions per family; the fleet now ships `TelemetrySpan`/`TelemetrySpanExporter` in `zuraffa_observability`, so the deferral reason is stale)

## Notes

- No task adds a dependency; no task hand-writes an entity or use case (constitution).
- [P] = different files, no dependency on an incomplete task.
- US6 is gated on the fleet SDUI document model (M14) - mark blocked rather than inventing a private model.