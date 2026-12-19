# Implementation Plan: ZC-005 AI Assistant, OCR/Tesseract, FFI, WASM, Live SDUI Code Studio & TUI Console

**Branch**: `005-ai-sdui-studio` | **Date**: 2026-12-18 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/005-ai-sdui-studio/spec.md`

## Summary

Extend the `zuraffa_commerce` umbrella's example with Phase 5 of `IMPLEMENTATION_PLAN.md`: an AI assistant with two personas and approval-gated cart tools, OCR-driven scanning, FFI HTML import off the UI isolate, a time-bounded WASM promo/VAT sandbox, a live SDUI/promo studio, a TUI store-admin console, and the browser-agent seam. The domain and use cases are generated with `zorphy`/`zfa`; every external capability runs mock-first over production-shaped ports; boundaries return typed `AppFailure`s; each behavior lands red-first.

## Technical Context

**Language/Version**: Dart `^3.14.0`; Flutter `>=3.50.0` (example app)

**Primary Dependencies**: the umbrella's existing fleet packages - `zuraffa_agent` (agent runtime, governance, secret scrubbing, mock provider cassettes, X-Ray extensions), `zuraffa_ocr` + `zuraffa_tesseract` (scanning), `zuraffa_html_to_markdown_ffi` + `zuraffa_ffi` (HTML import), `zuraffa_wasm` (sandbox), `zuraffa_code_editor` (studio editor), `zuraffa_tui` (console), plus `zuraffa_core` compute pool and the ZC-004 composition. No new external dependency is required.

**Storage**: the ZC-004 `ZfaStore` tenant namespaces; agent transcripts and studio drafts persist through their adapters.

**Testing**: `flutter test` in `example/`; `dart test` for the pure-Dart console; `zfa tdd verify`; `zuraffa_mutation_gate`; X-Ray assertions.

**Target Platform**: macOS desktop Flutter example; Dart VM for the TUI console.

**Project Type**: library (umbrella) + example Flutter app + example CLI console.

**Performance Goals**: HTML conversion stays off the UI isolate; the WASM sandbox is time-bounded; everything else is deterministic fakes.

**Constraints**: zero go_router/get_it/provider/hive_ce/json_serializable/inappwebview; 100% generated domain/use cases; typed failures at every boundary; mock-first; English-only output.

**Scale/Scope**: 8 user stories (2 P1, 4 P2, 2 P3), 13 functional requirements, ~7 archetypes, ~10 ports, 4 new surfaces + 1 CLI.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Zero legacy dependencies** - PASS: no dependency added; every capability comes from the umbrella's fleet packages.
- **100% zorphy/zfa generation for domain & use cases** - PASS: agent/tool/scan/studio/console entities via `zorphy`; use cases via `zfa make`.
- **Navigator 2.0 routing / compile-time DI** - PASS: new destinations go through the generated route table; the console shares the same composition.
- **Single-registry hygiene** - PASS: nothing to add to `pubspec.yaml`.
- **Mock-first Vendure** - PASS: mock provider cassettes, fixture OCR, mock browser agent.
- **TDD, coverage, mutation, X-Ray** - PASS: red-first per behavior; the audit runs mutation and X-Ray checks.
- **Typed failures** - PASS: agent/OCR/FFI/sandbox/validation failures at every port.
- **Branch convention** - PASS: `005-ai-sdui-studio` -> PR -> `master` (stacked on 004 until it merges).

No violations. Complexity Tracking is empty.

## Project Structure

### Documentation (this feature)

```text
specs/005-ai-sdui-studio/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
│   └── public-api.md
├── tasks.md             # Phase 2 output (speckit-tasks)
└── tdd/                 # test-list.md, cycle-log.md, verification.md
```

### Source Code (repository root)

```text
lib/                               # umbrella barrels (unchanged unless a shared port appears)
example/
├── bin/commerce_tui.dart          # terminal store-admin companion
└── lib/src/
    ├── domain/                    # zorphy archetypes + intents
    │   ├── agent_session/
    │   ├── tool_call/
    │   ├── scan_result/
    │   ├── supplier_document/
    │   ├── promo_rule/
    │   ├── studio_draft/
    │   └── console_report/
    ├── application/
    │   ├── agent/                 # concierge + copywriter orchestration, approval gate
    │   ├── scanning/              # receipt/gift-card/barcode routing
    │   ├── importers/             # HTML -> Markdown off-UI
    │   ├── pricing/               # WASM promo/VAT evaluation
    │   ├── studio/                # document edit + validation + preview diff
    │   └── console/               # TUI commands over the shared composition
    ├── infrastructure/
    │   ├── agent/                 # mock provider cassette, secret scrubber, cost ledger
    │   ├── ocr/                   # fixture-driven OCR engine over the real port
    │   ├── ffi/                   # html->markdown converter over the compute pool
    │   ├── wasm/                  # sandbox runner with time bound
    │   ├── studio/                # schema validation + UiNode diff adapter
    │   └── browser/               # CommerceBrowserAgentPort mock wiring
    └── presentation/
        ├── concierge/             # chat + tool approval UI
        ├── studio/                # live editor + preview
        └── scanner/               # scan entry surfaces
example/test/                      # mirrors the tree: unit + widget + acceptance
```

**Structure Decision**: the example app carries the feature (same decision as ZC-002/003/004 - `zfa` resolves entities under the app's own `lib/`); the console is a second entry point in `example/bin/` sharing the same composition.

## Complexity Tracking

No constitution violations - table intentionally empty.
